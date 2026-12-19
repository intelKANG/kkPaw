import Foundation
import AppKit
import CryptoKit
import Security

/// Zero-dependency native GitHub Releases updater for `intelKANG/kkPaw`.
final class UpdateManager {
    static let shared = UpdateManager()

    private static let ephemeralSession: URLSession = {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.urlCache = nil
        cfg.requestCachePolicy = .reloadIgnoringLocalCacheData
        cfg.httpCookieAcceptPolicy = .never
        cfg.httpShouldSetCookies = false
        return URLSession(configuration: cfg)
    }()

    private let latestReleaseURL = URL(string: "https://api.github.com/repos/intelKANG/kkPaw/releases/latest")!
    private let latestReleaseWebURL = URL(string: "https://github.com/intelKANG/kkPaw/releases/latest")!
    private let releasesPageURL = URL(string: "https://github.com/intelKANG/kkPaw/releases")!

    private let lastCheckKey = "kkPaw.LastUpdateCheckTime"
    private let lastFailedAttemptKey = "kkPaw.LastFailedUpdateCheckTime"

    private let autoCheckInterval: TimeInterval = 3 * 24 * 60 * 60
    private let retryBackoffInterval: TimeInterval = 6 * 60 * 60
    private let autoCheckDelay: TimeInterval = 8.0
    private let wakeAutoCheckDelay: TimeInterval = 18.0

    private static let allowedGitHubHosts: Set<String> = [
        "github.com",
        "objects.githubusercontent.com",
        "release-assets.githubusercontent.com"
    ]

    /// Enforces HTTPS and an explicit GitHub host allowlist for update release pages and asset downloads.
    static func isAllowedGitHubURL(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https",
              let host = url.host?.lowercased() else {
            return false
        }
        return allowedGitHubHosts.contains(host)
    }

    private var isChecking = false
    private var activeCheckIsManual = false
    private var isUpdating = false
    private var installedVersion: String?

    enum CompletionAction { case restart, ask, deferUntilNextLaunch }
    static func completionAction(silent: Bool, restart: Bool) -> CompletionAction {
        if restart { return .restart }
        return silent ? .deferUntilNextLaunch : .ask
    }

    static func matchesRelease(_ version: String, app: URL) -> Bool {
        let plist = app.appendingPathComponent("Contents/Info.plist")
        guard let info = NSDictionary(contentsOf: plist),
              let actual = info["CFBundleShortVersionString"] as? String else { return false }
        return !version.isEmpty && normalizeVersion(actual) == normalizeVersion(version)
    }

    private var isAutoCheckPending = false
    private var workspaceObservers: [NSObjectProtocol] = []
    private var activeUpdatePanel: UpdateAvailablePanel?

    private struct GitHubRelease: Decodable {
        let tagName: String
        let name: String?
        let body: String?
        let htmlURL: String?
        let assets: [GitHubAsset]

        enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
            case name
            case body
            case htmlURL = "html_url"
            case assets
        }
    }

    private struct GitHubAsset: Decodable {
        let name: String
        let browserDownloadURL: String
        let size: Int?
        let digest: String?

        enum CodingKeys: String, CodingKey {
            case name
            case browserDownloadURL = "browser_download_url"
            case size
            case digest
        }
    }

    private init() {
        setupWakeObservers()
    }

    deinit {
        let wsCenter = NSWorkspace.shared.notificationCenter
        for observer in workspaceObservers {
            wsCenter.removeObserver(observer)
        }
    }

    private func setupWakeObservers() {
        let wsCenter = NSWorkspace.shared.notificationCenter
        let onWake: (Notification) -> Void = { [weak self] _ in
            guard let self else { return }
            self.scheduleAutomaticCheck(delay: self.wakeAutoCheckDelay)
        }
        workspaceObservers.append(
            wsCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main, using: onWake)
        )
        workspaceObservers.append(
            wsCenter.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main, using: onWake)
        )
    }

    // MARK: - Version Helpers

    var currentVersion: String {
        let raw = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0.0"
        return Self.normalizeVersion(raw)
    }

    /// Strips leading `kkPaw-v`, `kkPaw-`, `v`, or `V` prefixes and trims whitespace.
    static func normalizeVersion(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let prefixes = ["kkPaw-v", "kkPaw-V", "kkPaw-", "kkpaw-v", "kkpaw-", "v", "V"]
        for prefix in prefixes {
            if s.hasPrefix(prefix) {
                s = String(s.dropFirst(prefix.count))
                break
            }
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private struct ParsedSemVer {
        let core: [Int]
        let prerelease: [String]
    }

    private static func parseSemVer(_ raw: String) -> ParsedSemVer {
        let normalized = normalizeVersion(raw)
        let withoutBuild = normalized.split(separator: "+", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? normalized
        let parts = withoutBuild.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false)
        let coreStr = String(parts[0])
        let coreComponents = coreStr.split(separator: ".", omittingEmptySubsequences: false).map { seg -> Int in
            if let value = Int(seg), value >= 0 {
                return value
            }
            return 0
        }
        let core = coreComponents.isEmpty ? [0] : coreComponents
        let prerelease: [String]
        if parts.count > 1 && !parts[1].isEmpty {
            prerelease = parts[1].split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        } else {
            prerelease = []
        }
        return ParsedSemVer(core: core, prerelease: prerelease)
    }

    /// Parses positional numeric SemVer components (e.g. "1.4.0-beta.1" -> [1, 4, 0]); non-numeric components map to 0 rather than shifting subsequent positions.
    static func parseSemVerTuple(_ raw: String) -> [Int] {
        parseSemVer(raw).core
    }

    /// Returns true if `remote` is strictly newer than `local` per SemVer 2.0.0 (including prerelease < stable).
    static func isVersion(_ remote: String, newerThan local: String) -> Bool {
        let r = parseSemVer(remote)
        let l = parseSemVer(local)
        let count = max(r.core.count, l.core.count)
        for i in 0..<count {
            let rv = i < r.core.count ? r.core[i] : 0
            let lv = i < l.core.count ? l.core[i] : 0
            if rv != lv {
                return rv > lv
            }
        }
        if r.prerelease.isEmpty && l.prerelease.isEmpty {
            return false
        }
        if r.prerelease.isEmpty != l.prerelease.isEmpty {
            return r.prerelease.isEmpty
        }
        let shared = min(r.prerelease.count, l.prerelease.count)
        for i in 0..<shared {
            let rp = r.prerelease[i]
            let lp = l.prerelease[i]
            if rp == lp { continue }
            let rNum = Int(rp)
            let lNum = Int(lp)
            switch (rNum, lNum) {
            case let (rn?, ln?):
                return rn > ln
            case (nil, _?):
                return true
            case (_?, nil):
                return false
            case (nil, nil):
                return rp > lp
            }
        }
        return r.prerelease.count > l.prerelease.count
    }

    // MARK: - Public Entry Points

    /// Schedules a gentle silent update check after 8s on launch/toggle (or 18s after system/screen wake)
    /// when auto-check is enabled, >= 72h have elapsed since last check, and >= 6h since any failed silent check.
    func scheduleAutomaticCheckIfNeeded() {
        scheduleAutomaticCheck(delay: autoCheckDelay)
    }

    /// Live-refreshes any currently visible update window when the user changes kkPaw's language.
    func refreshLanguage() {
        let work: () -> Void = { [weak self] in
            self?.activeUpdatePanel?.refreshLanguage()
        }
        if Thread.isMainThread {
            work()
        } else {
            DispatchQueue.main.async(execute: work)
        }
    }

    private func isAutoCheckDue(now: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        guard CatSettings.shared.autoCheckUpdates else { return false }
        let defaults = UserDefaults.standard

        let lastCheck = defaults.double(forKey: lastCheckKey)
        if lastCheck > 0 && now >= lastCheck && (now - lastCheck) < autoCheckInterval {
            return false
        }

        let lastFailed = defaults.double(forKey: lastFailedAttemptKey)
        if lastFailed > 0 && now >= lastFailed && (now - lastFailed) < retryBackoffInterval {
            return false
        }

        return true
    }

    private func scheduleAutomaticCheck(delay: TimeInterval) {
        let run = { [weak self] in
            guard let self else { return }
            guard !self.isAutoCheckPending, !self.isChecking, !self.isUpdating else { return }
            guard self.isAutoCheckDue() else { return }

            self.isAutoCheckPending = true
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self else { return }
                self.isAutoCheckPending = false
                guard self.isAutoCheckDue() else { return }
                self.checkForUpdates(manual: false)
            }
        }

        if Thread.isMainThread {
            run()
        } else {
            DispatchQueue.main.async(execute: run)
        }
    }

    /// Checks GitHub Releases for a newer version of kkPaw, with automatic HTML redirect fallback on API 403/errors.
    func checkForUpdates(manual: Bool) {
        let run = { [weak self] in
            guard let self else { return }
            guard !self.isUpdating else { return }
            if self.isChecking {
                if manual {
                    self.activeCheckIsManual = true
                }
                return
            }
            self.isChecking = true
            self.activeCheckIsManual = manual

            var request = URLRequest(url: self.latestReleaseURL)
            request.httpMethod = "GET"
            request.timeoutInterval = 15
            request.cachePolicy = .reloadIgnoringLocalCacheData
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            request.setValue("kkPaw", forHTTPHeaderField: "User-Agent")

            let task = Self.ephemeralSession.dataTask(with: request) { [weak self] data, response, error in
                guard let self else { return }
                DispatchQueue.main.async {
                    let effectiveManual = manual || self.activeCheckIsManual

                    if let error {
                        self.fetchLatestViaHTMLRedirect(
                            manual: effectiveManual,
                            primaryErrorDetail: error.localizedDescription
                        )
                        return
                    }

                    if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                        self.fetchLatestViaHTMLRedirect(
                            manual: effectiveManual,
                            primaryErrorDetail: L10n.updateHTTPError(http.statusCode)
                        )
                        return
                    }

                    guard let data, !data.isEmpty else {
                        self.fetchLatestViaHTMLRedirect(
                            manual: effectiveManual,
                            primaryErrorDetail: L10n.updateEmptyResponse
                        )
                        return
                    }

                    do {
                        let release = try JSONDecoder().decode(GitHubRelease.self, from: data)
                        self.isChecking = false
                        self.activeCheckIsManual = false
                        self.recordSuccessfulCheck()
                        self.handleFetchedRelease(release, manual: effectiveManual)
                    } catch {
                        self.fetchLatestViaHTMLRedirect(
                            manual: effectiveManual,
                            primaryErrorDetail: error.localizedDescription
                        )
                    }
                }
            }
            task.resume()
        }

        if Thread.isMainThread {
            run()
        } else {
            DispatchQueue.main.async(execute: run)
        }
    }

    /// Lightweight fallback when `api.github.com` hits IP rate-limits (403) or transient API errors:
    /// follows `https://github.com/intelKANG/kkPaw/releases/latest` -> `/releases/tag/<tag>`.
    private func fetchLatestViaHTMLRedirect(
        manual: Bool,
        primaryErrorDetail: String? = nil,
        useGET: Bool = false
    ) {
        var request = URLRequest(url: latestReleaseWebURL)
        request.httpMethod = useGET ? "GET" : "HEAD"
        request.timeoutInterval = 15
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("kkPaw", forHTTPHeaderField: "User-Agent")

        let task = Self.ephemeralSession.dataTask(with: request) { [weak self] _, response, error in
            guard let self else { return }
            DispatchQueue.main.async {
                let effectiveManual = manual || self.activeCheckIsManual

                if !useGET,
                   let http = response as? HTTPURLResponse,
                   http.statusCode == 405 {
                    self.fetchLatestViaHTMLRedirect(
                        manual: effectiveManual,
                        primaryErrorDetail: primaryErrorDetail,
                        useGET: true
                    )
                    return
                }

                if error == nil,
                   let http = response as? HTTPURLResponse,
                   (200...399).contains(http.statusCode),
                   let finalURL = http.url,
                   let tag = Self.extractReleaseTag(from: finalURL) {
                    let normalizedVer = Self.normalizeVersion(tag)
                    if !normalizedVer.isEmpty, normalizedVer.first?.isNumber == true {
                        let assetName = "kkPaw-v\(normalizedVer)-macOS-Universal.zip"
                        let assetDownloadURL = "https://github.com/intelKANG/kkPaw/releases/download/\(tag)/\(assetName)"
                        let fallbackRelease = GitHubRelease(
                            tagName: tag,
                            name: "kkPaw v\(normalizedVer)",
                            body: nil,
                            htmlURL: finalURL.absoluteString,
                            assets: [
                                GitHubAsset(name: assetName, browserDownloadURL: assetDownloadURL, size: nil, digest: nil)
                            ]
                        )
                        self.isChecking = false
                        self.activeCheckIsManual = false
                        self.recordSuccessfulCheck()
                        self.handleFetchedRelease(fallbackRelease, manual: effectiveManual)
                        return
                    }
                }

                self.isChecking = false
                self.activeCheckIsManual = false

                if effectiveManual {
                    let fallbackDetail: String
                    if let primaryErrorDetail {
                        fallbackDetail = primaryErrorDetail
                    } else if let error {
                        fallbackDetail = error.localizedDescription
                    } else if let http = response as? HTTPURLResponse {
                        fallbackDetail = L10n.updateHTTPError(http.statusCode)
                    } else {
                        fallbackDetail = L10n.updateEmptyResponse
                    }
                    self.showNetworkErrorAlert(detail: fallbackDetail)
                } else {
                    self.recordFailedAutoAttempt()
                }
            }
        }
        task.resume()
    }

    /// Extracts `<tag>` from a redirected GitHub release URL like `https://github.com/intelKANG/kkPaw/releases/tag/kkPaw-v1.6.0`.
    static func extractReleaseTag(from url: URL) -> String? {
        guard url.scheme?.lowercased() == "https",
              url.host?.lowercased() == "github.com" else {
            return nil
        }
        let path = url.path
        let requiredPrefix = "/intelKANG/kkPaw/releases/tag/"
        guard path.lowercased().hasPrefix(requiredPrefix.lowercased()) else { return nil }
        let suffix = path.dropFirst(requiredPrefix.count)
        guard let rawSegment = suffix.split(separator: "/").first else { return nil }
        let rawTag = String(rawSegment)
        let decoded = (rawTag.removingPercentEncoding ?? rawTag).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !decoded.isEmpty, !decoded.contains("/"), !decoded.contains("..") else { return nil }
        return decoded
    }

    private func recordSuccessfulCheck() {
        let defaults = UserDefaults.standard
        defaults.set(Date().timeIntervalSince1970, forKey: lastCheckKey)
        defaults.removeObject(forKey: lastFailedAttemptKey)
    }

    private func recordFailedAutoAttempt() {
        // A successful metadata fetch must not delay a failed download by three days.
        UserDefaults.standard.removeObject(forKey: lastCheckKey)
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: lastFailedAttemptKey)
    }

    // MARK: - Release Notes Sanitizer

    /// Converts raw GitHub Markdown release notes into crisp single-language plain text for the update panel,
    /// removing Markdown syntax and CJK vertical presentation glyphs (`︶`/`︵` etc.) that render as tofu in San Francisco.
    static func cleanReleaseNotes(
        _ raw: String,
        preferChinese: Bool,
        traditionalChinese: Bool = false
    ) -> String {
        let normalized = raw
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return "" }

        // 1. Split across bilingual horizontal-rule dividers (`---`, `***`, `___`, `- - -`) and pick the active language block.
        var blocks: [String] = []
        var currentBlockLines: [String] = []
        var fenceOpen = false

        for line in normalized.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") {
                fenceOpen.toggle()
            }
            if !fenceOpen, isHorizontalRule(trimmed) {
                let candidate = currentBlockLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                if !candidate.isEmpty {
                    blocks.append(candidate)
                }
                currentBlockLines.removeAll(keepingCapacity: true)
                continue
            }
            currentBlockLines.append(line)
        }
        let trailingBlock = currentBlockLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        if !trailingBlock.isEmpty {
            blocks.append(trailingBlock)
        }

        // 1b. Fallback: if no HR divider separated bilingual sections, split on explicit bilingual section headings.
        if blocks.count == 1, let single = blocks.first {
            let headingBlocks = splitOnBilingualHeadings(single)
            if headingBlocks.count >= 2 {
                blocks = headingBlocks
            }
        }

        let selectedBlock: String
        if blocks.count >= 2 {
            let scored = blocks.map { (text: $0, hanCount: countCJKScalars(in: $0)) }
            let substantive = scored.filter { !isChecksumOnlyBlock($0.text) }
            let pool = substantive.isEmpty ? scored : substantive
            if preferChinese {
                if let best = pool.max(by: { $0.hanCount < $1.hanCount }), best.hanCount > 0 {
                    selectedBlock = best.text
                } else {
                    selectedBlock = pool.first?.text ?? blocks.first!
                }
            } else {
                let zeroCJK = pool.filter { $0.hanCount == 0 }
                if let longestEnglish = zeroCJK.max(by: { $0.text.count < $1.text.count }) {
                    selectedBlock = longestEnglish.text
                } else {
                    selectedBlock = pool.min(by: { $0.hanCount < $1.hanCount })?.text ?? blocks.first!
                }
            }
        } else {
            selectedBlock = blocks.first ?? normalized
        }

        // 2. Clean Markdown line-by-line.
        var cleanedLines: [String] = []
        var inCodeFence = false

        for rawLine in selectedBlock.components(separatedBy: "\n") {
            let trimmed = rawLine.trimmingCharacters(in: .whitespaces)

            if trimmed.hasPrefix("```") {
                inCodeFence.toggle()
                continue
            }
            if trimmed.hasPrefix("<!--") && trimmed.hasSuffix("-->") {
                continue
            }
            if trimmed.isEmpty {
                if let last = cleanedLines.last, !last.isEmpty {
                    cleanedLines.append("")
                }
                continue
            }
            if !inCodeFence,
               trimmed.count >= 3,
               (trimmed.allSatisfy({ $0 == "-" }) || trimmed.allSatisfy({ $0 == "*" }) || trimmed.allSatisfy({ $0 == "_" })) {
                continue
            }

            // Skip redundant `#` / `##` heading lines (version & "What's New" / "更新内容" already in alert title)
            if !inCodeFence && trimmed.hasPrefix("#") {
                let hashes = trimmed.prefix(while: { $0 == "#" })
                let afterHashes = trimmed.dropFirst(hashes.count)
                if afterHashes.isEmpty || afterHashes.first == " " || afterHashes.first == "\t" {
                    if hashes.count <= 2 {
                        continue
                    }
                    let headingBody = cleanInlineMarkdown(String(afterHashes))
                    let lower = headingBody.lowercased()
                    if headingBody.isEmpty
                        || lower.contains("what's new")
                        || lower.contains("release notes")
                        || headingBody.contains("更新内容") {
                        continue
                    }
                    cleanedLines.append(headingBody)
                    continue
                }
            }

            // Measure leading indentation for sub-bullets
            var leadingSpaces = 0
            for ch in rawLine {
                if ch == " " { leadingSpaces += 1 }
                else if ch == "\t" { leadingSpaces += 2 }
                else { break }
            }
            let bulletPrefix = leadingSpaces >= 2 ? "  • " : "• "

            var working = trimmed
            var prefixToApply = ""

            if !inCodeFence {
                if working.hasPrefix("- ") || working.hasPrefix("* ") || working.hasPrefix("+ ") || working.hasPrefix("• ") {
                    working = String(working.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                    prefixToApply = bulletPrefix
                } else if working.hasPrefix("> ") {
                    working = String(working.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                }
            }

            let sanitized = cleanInlineMarkdown(working)
            if !sanitized.isEmpty {
                cleanedLines.append(prefixToApply + sanitized)
            }
        }

        while cleanedLines.last?.isEmpty == true {
            cleanedLines.removeLast()
        }

        // Keep bullet lists tight without extra blank lines between consecutive bullet items
        var compactLines: [String] = []
        for (idx, line) in cleanedLines.enumerated() {
            if line.isEmpty {
                let prevIsBullet = compactLines.last?.trimmingCharacters(in: .whitespaces).hasPrefix("• ") == true
                let nextIsBullet = (idx + 1 < cleanedLines.count)
                    && cleanedLines[idx + 1].trimmingCharacters(in: .whitespaces).hasPrefix("• ")
                if prevIsBullet && nextIsBullet {
                    continue
                }
            }
            compactLines.append(line)
        }

        let joined = compactLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        let truncated = truncateReleaseNotes(joined, lines: compactLines, maxChars: 1500)
        if preferChinese && traditionalChinese && !truncated.isEmpty {
            let mutable = NSMutableString(string: truncated)
            CFStringTransform(mutable, nil, "Hans-Hant" as CFString, false)
            return mutable as String
        }
        return truncated
    }

    private static func isHorizontalRule(_ trimmed: String) -> Bool {
        let compact = trimmed.filter { $0 != " " && $0 != "\t" }
        guard compact.count >= 3 else { return false }
        return compact.allSatisfy({ $0 == "-" })
            || compact.allSatisfy({ $0 == "*" })
            || compact.allSatisfy({ $0 == "_" })
    }

    private static func isBilingualSectionHeading(_ trimmed: String) -> Bool {
        guard trimmed.hasPrefix("#") else { return false }
        let hashes = trimmed.prefix(while: { $0 == "#" })
        guard hashes.count <= 3 else { return false }
        let after = trimmed.dropFirst(hashes.count)
        guard after.first == " " || after.first == "\t" else { return false }
        let title = String(after).trimmingCharacters(in: .whitespaces).lowercased()
        return title.contains("what's new")
            || title.contains("highlights (english)")
            || title.contains("english release")
            || title.contains("更新内容")
            || title.contains("更新说明")
            || title.contains("更新亮点")
            || title.contains("中文更新")
    }

    private static func splitOnBilingualHeadings(_ text: String) -> [String] {
        var sections: [String] = []
        var current: [String] = []
        var fenceOpen = false
        var sawHeading = false

        for line in text.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") {
                fenceOpen.toggle()
            }
            if !fenceOpen, isBilingualSectionHeading(trimmed) {
                if sawHeading {
                    let candidate = current.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                    if !candidate.isEmpty {
                        sections.append(candidate)
                    }
                    current.removeAll(keepingCapacity: true)
                } else {
                    current.removeAll(keepingCapacity: true)
                    sawHeading = true
                }
            }
            current.append(line)
        }
        let tail = current.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        if !tail.isEmpty {
            sections.append(tail)
        }
        return sections
    }

    private static func isChecksumOnlyBlock(_ text: String) -> Bool {
        let lower = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return lower.hasPrefix("### checksum")
            || lower.hasPrefix("## checksum")
            || lower.hasPrefix("### verification")
            || lower.hasPrefix("## verification")
    }

    private static func countCJKScalars(in text: String) -> Int {
        var count = 0
        for scalar in text.unicodeScalars {
            let v = scalar.value
            if (0x4E00...0x9FFF).contains(v)
                || (0x3400...0x4DBF).contains(v)
                || (0xF900...0xFAFF).contains(v) {
                count += 1
            }
        }
        return count
    }

    private static func cleanInlineMarkdown(_ text: String) -> String {
        var s = text

        // Images `![alt](url)` -> `alt` and links `[label](url)` -> `label`
        s = s.replacingOccurrences(of: #"!\[([^\]]*)\]\([^\)]+\)"#, with: "$1", options: .regularExpression)
        s = s.replacingOccurrences(of: #"\[([^\]]+)\]\([^\)]+\)"#, with: "$1", options: .regularExpression)

        // Strip inline code backticks, bold/underline/strikethrough markers, and single-asterisk italics
        s = s.replacingOccurrences(of: "`", with: "")
        s = s.replacingOccurrences(of: "**", with: "")
        s = s.replacingOccurrences(of: "__", with: "")
        s = s.replacingOccurrences(of: "~~", with: "")
        s = s.replacingOccurrences(
            of: #"(?<!\*)\*([^\*\s](?:[^\*]*?[^\*\s])?)\*(?!\*)"#,
            with: "$1",
            options: .regularExpression
        )

        // Strip CJK vertical presentation forms (`U+FE35...U+FE44` like `︶`/`︵`, `U+FE10...U+FE19`),
        // character tie `⁀` (`U+2040`), replacement chars (`\u{FFFD}`), PUA glyphs, and non-printable control chars.
        var filtered = String.UnicodeScalarView()
        filtered.reserveCapacity(s.unicodeScalars.count)
        for scalar in s.unicodeScalars {
            let v = scalar.value
            if (v < 0x20 && v != 0x09 && v != 0x0A) || (0x7F...0x9F).contains(v) {
                continue
            }
            if v == 0xFEFF || v == 0x2040 || v == 0xFFFC || v == 0xFFFD {
                continue
            }
            if (0xFE10...0xFE19).contains(v) || (0xFE30...0xFE4F).contains(v) {
                continue
            }
            if (0xE000...0xF8FF).contains(v)
                || (0xF0000...0xFFFFD).contains(v)
                || (0x100000...0x10FFFD).contains(v) {
                continue
            }
            filtered.append(scalar)
        }
        s = String(filtered)

        // Clean up empty parentheses left behind after stripping vertical presentation kaomoji like `(`︶ ︶`)`
        s = s.replacingOccurrences(of: #"\(\s*\)"#, with: "", options: .regularExpression)
        s = s.replacingOccurrences(of: #"（\s*）"#, with: "", options: .regularExpression)

        // Collapse duplicate horizontal whitespace and tidy spaces before closing punctuation
        s = s.replacingOccurrences(of: #"[ \t]{2,}"#, with: " ", options: .regularExpression)
        s = s.replacingOccurrences(of: #" +([，。；：！？])"#, with: "$1", options: .regularExpression)
        s = s.replacingOccurrences(of: #" +([,.;:!?])(?=\s|$)"#, with: "$1", options: .regularExpression)

        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func truncateReleaseNotes(_ joined: String, lines: [String], maxChars: Int) -> String {
        guard joined.count > maxChars else { return joined }

        // Prefer truncating cleanly on whole bullet/line boundaries when substantial content fits
        var keptLines: [String] = []
        var runningCount = 0
        for line in lines {
            let sep = keptLines.isEmpty ? 0 : 1
            // Reserve 2 chars for "\n…"
            if runningCount + sep + line.count + 2 <= maxChars {
                keptLines.append(line)
                runningCount += sep + line.count
            } else {
                break
            }
        }
        while keptLines.last?.isEmpty == true {
            let removed = keptLines.removeLast()
            runningCount -= (keptLines.isEmpty ? removed.count : removed.count + 1)
        }
        if !keptLines.isEmpty && runningCount >= 120 {
            return keptLines.joined(separator: "\n") + "\n…"
        }

        // Fallback: truncate on sentence/word/character boundary <= maxChars
        let limit = max(1, maxChars - 1)
        var slice = String(joined.prefix(limit))
        let tailWindow = min(60, slice.count / 2)
        if tailWindow > 0 {
            let searchStart = slice.index(slice.endIndex, offsetBy: -tailWindow)
            let breakChars: Set<Character> = ["\n", "。", "！", "？", "；", " ", "，", ","]
            if let breakIdx = slice[searchStart...].lastIndex(where: { breakChars.contains($0) }) {
                let keepPunct: Set<Character> = ["。", "！", "？"]
                let cutIdx = keepPunct.contains(slice[breakIdx])
                    ? slice.index(after: breakIdx)
                    : breakIdx
                slice = String(slice[..<cutIdx])
            }
        }

        let trimSet = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "，,、；;：:"))
        slice = slice.trimmingCharacters(in: trimSet)
        return slice + "…"
    }

    // MARK: - Release Handling & UI Alerts

    private func handleFetchedRelease(_ release: GitHubRelease, manual: Bool) {
        guard manual || CatSettings.shared.autoCheckUpdates else { return }
        let localVersion = installedVersion ?? currentVersion
        let remoteVersion = Self.normalizeVersion(release.tagName)

        guard Self.isVersion(remoteVersion, newerThan: localVersion) else {
            if manual {
                showUpToDateAlert(currentVersion: localVersion)
            }
            return
        }

        let zipAsset = release.assets.first { asset in
            let lower = asset.name.lowercased()
            guard lower.contains("kkpaw") && lower.hasSuffix(".zip") else { return false }
            guard let url = URL(string: asset.browserDownloadURL) else { return false }
            return Self.isAllowedGitHubURL(url)
        }

        let releaseURL: URL
        if let rawHTML = release.htmlURL,
           let parsed = URL(string: rawHTML),
           Self.isAllowedGitHubURL(parsed) {
            releaseURL = parsed
        } else {
            releaseURL = releasesPageURL
        }

        let hasValidDigest = zipAsset?.digest.flatMap(Self.parseSHA256Hex) != nil
        let isPinnedBuild: Bool
        if case .pinned = Self.runningAppSigningRequirement() {
            isPinnedBuild = true
        } else {
            isPinnedBuild = false
        }

        if !manual {
            if isPinnedBuild, hasValidDigest, let zipAsset {
                downloadAndInstallUpdate(
                    asset: zipAsset,
                    version: remoteVersion,
                    releasePageURL: releaseURL,
                    silent: true
                )
                return
            }
            // Refuse silent auto-install when running an ad-hoc build or when SHA-256 digest is absent:
            // surface the update panel directing the user to the release page instead.
            showUpdateAvailableAlert(
                remoteVersion: remoteVersion,
                localVersion: localVersion,
                releaseNotes: release.body,
                zipAsset: nil,
                releasePageURL: releaseURL,
                manual: false
            )
            return
        }

        showUpdateAvailableAlert(
            remoteVersion: remoteVersion,
            localVersion: localVersion,
            releaseNotes: release.body,
            zipAsset: zipAsset,
            releasePageURL: releaseURL,
            manual: true
        )
    }

    private func showUpToDateAlert(currentVersion: String) {
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = L10n.updateUpToDateTitle
        alert.informativeText = L10n.updateUpToDateBody(currentVersion)
        alert.addButton(withTitle: L10n.ok)
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    private func showNetworkErrorAlert(detail: String) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = L10n.updateCheckFailedTitle
        alert.informativeText = L10n.updateCheckFailedBody(detail)
        alert.addButton(withTitle: L10n.openReleases)
        alert.addButton(withTitle: L10n.cancel)
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(releasesPageURL)
        }
    }

    private func showUpdateAvailableAlert(
        remoteVersion: String,
        localVersion: String,
        releaseNotes: String?,
        zipAsset: GitHubAsset?,
        releasePageURL: URL,
        manual: Bool
    ) {
        activeUpdatePanel?.closeSilently()
        activeUpdatePanel = nil

        let panel = UpdateAvailablePanel(
            remoteVersion: remoteVersion,
            localVersion: localVersion,
            rawReleaseNotes: releaseNotes,
            hasDirectDownload: zipAsset != nil,
            onUpdateNow: { [weak self] in
                guard let self, let zipAsset else { return }
                self.activeUpdatePanel = nil
                self.downloadAndInstallUpdate(
                    asset: zipAsset,
                    version: remoteVersion,
                    releasePageURL: releasePageURL,
                    silent: false
                )
            },
            onOpenReleases: { [weak self] in
                self?.activeUpdatePanel = nil
                NSWorkspace.shared.open(releasePageURL)
            },
            onLater: { [weak self] in
                self?.activeUpdatePanel = nil
            }
        )
        activeUpdatePanel = panel
        panel.present(activateApp: manual)
    }

    // MARK: - Download, Verify & Atomic Install

    private struct InstallErrorMessages {
        let versionMismatch: String
        let checksumMismatch: String
        let downloadedFileMissing: String
        let extractFailed: String
        let appNotFound: String
        let signatureFailed: String
        let notAppBundle: String
    }

    private func downloadAndInstallUpdate(
        asset: GitHubAsset,
        version: String,
        releasePageURL: URL,
        silent: Bool = false
    ) {
        guard !isUpdating else { return }
        let safeReleasePageURL = Self.isAllowedGitHubURL(releasePageURL) ? releasePageURL : releasesPageURL
        guard let downloadURL = URL(string: asset.browserDownloadURL),
              Self.isAllowedGitHubURL(downloadURL) else {
            if silent {
                recordFailedAutoAttempt()
            } else {
                showInstallErrorAlert(
                    detail: L10n.updateInvalidDownloadURL,
                    releasePageURL: safeReleasePageURL
                )
            }
            return
        }

        // Snapshot localized strings on the main thread before dispatching background work.
        let errorMessages = InstallErrorMessages(
            versionMismatch: L10n.updateVersionMismatch,
            checksumMismatch: Self.localizedChecksumMismatchError,
            downloadedFileMissing: L10n.updateDownloadedFileMissing,
            extractFailed: L10n.updateExtractFailed,
            appNotFound: L10n.updateAppNotFound,
            signatureFailed: L10n.updateSignatureFailed,
            notAppBundle: L10n.updateNotAppBundle
        )

        isUpdating = true

        var request = URLRequest(url: downloadURL)
        request.timeoutInterval = 120
        request.setValue("kkPaw", forHTTPHeaderField: "User-Agent")

        let task = Self.ephemeralSession.downloadTask(with: request) { [weak self] tempURL, response, error in
            guard let self else { return }

            if let error {
                self.finishInstallWithError(error.localizedDescription, releasePageURL: safeReleasePageURL, silent: silent)
                return
            }

            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                let statusCode = http.statusCode
                DispatchQueue.main.async {
                    self.isUpdating = false
                    if silent {
                        self.recordFailedAutoAttempt()
                    } else {
                        self.showInstallErrorAlert(
                            detail: L10n.updateDownloadHTTPError(statusCode),
                            releasePageURL: safeReleasePageURL
                        )
                    }
                }
                return
            }

            guard let tempURL else {
                self.finishInstallWithError(
                    errorMessages.downloadedFileMissing,
                    releasePageURL: safeReleasePageURL,
                    silent: silent
                )
                return
            }

            // Copy out of URLSession's ephemeral location before completion handler returns
            let fm = FileManager.default
            let stagingDir = fm.temporaryDirectory.appendingPathComponent("kkPaw-update-\(UUID().uuidString)", isDirectory: true)
            let stagedZip = stagingDir.appendingPathComponent("update.zip")

            do {
                try fm.createDirectory(at: stagingDir, withIntermediateDirectories: true)
                try fm.copyItem(at: tempURL, to: stagedZip)
            } catch {
                try? fm.removeItem(at: stagingDir)
                self.finishInstallWithError(error.localizedDescription, releasePageURL: safeReleasePageURL, silent: silent)
                return
            }

            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self else {
                    try? fm.removeItem(at: stagingDir)
                    return
                }
                self.extractVerifyAndSwap(
                    stagedZip: stagedZip,
                    stagingDir: stagingDir,
                    expectedDigest: asset.digest,
                    version: version,
                    releasePageURL: safeReleasePageURL,
                    errorMessages: errorMessages,
                    silent: silent
                )
            }
        }
        task.resume()
    }

    // MARK: - Cryptographic Digest & Code-Signing Verification

    static var localizedChecksumMismatchError: String {
        switch AppLanguage.current {
        case .en, .auto:
            return "SHA-256 checksum verification failed. The downloaded archive may be corrupted or tampered with."
        case .zhHans:
            return "安装包 SHA-256 校验失败，文件可能已损坏或被篡改，已中止更新。"
        case .zhHant:
            return "安裝套件 SHA-256 驗證失敗，檔案可能已損毀或遭竄改，已中止更新。"
        case .ja:
            return "SHA-256 チェックサム検証に失敗しました。ダウンロードしたアーカイブが破損または改ざんされている可能性があります。"
        case .ko:
            return "SHA-256 체크섬 검증에 실패했습니다. 다운로드한 압축 파일이 손상되었거나 변조되었을 수 있습니다."
        case .es:
            return "Error en la verificación SHA-256. El archivo descargado puede estar dañado o alterado."
        case .fr:
            return "Échec de la vérification SHA-256. L'archive téléchargée est peut-être corrompue ou altérée."
        case .de:
            return "SHA-256-Prüfsummenüberprüfung fehlgeschlagen. Das heruntergeladene Archiv ist möglicherweise beschädigt oder manipuliert."
        }
    }

    /// Normalizes a GitHub asset digest (`"sha256:<64-hex>"` or bare `<64-hex>`) to a 64-character lowercase hex string.
    static func parseSHA256Hex(_ rawDigest: String) -> String? {
        var candidate = rawDigest.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if candidate.hasPrefix("sha256:") {
            candidate = String(candidate.dropFirst("sha256:".count))
        } else if candidate.contains(":") {
            return nil
        }
        guard candidate.count == 64,
              candidate.unicodeScalars.allSatisfy({
                  ($0.value >= 0x30 && $0.value <= 0x39) || ($0.value >= 0x61 && $0.value <= 0x66)
              }) else {
            return nil
        }
        return candidate
    }

    /// Computes the lowercase 64-character hex SHA-256 digest of a file on disk using `CryptoKit.SHA256`.
    static func computeSHA256Hex(of fileURL: URL) throws -> String {
        let data = try Data(contentsOf: fileURL, options: .mappedIfSafe)
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// Verifies `fileURL`'s SHA-256 digest against `expectedDigest` when `expectedDigest` is non-empty.
    static func verifySHA256(of fileURL: URL, expectedDigest: String?) -> Bool {
        guard let raw = expectedDigest?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            return true
        }
        guard let expectedHex = parseSHA256Hex(raw),
              let actualHex = try? computeSHA256Hex(of: fileURL) else {
            return false
        }
        return actualHex == expectedHex
    }

    private enum SelfSigningRequirement {
        case adHoc(SecRequirement)
        case pinned(SecRequirement)
        case unavailable
    }

    private static func runningAppSigningRequirement() -> SelfSigningRequirement {
        var bundleIDReq: SecRequirement?
        let expectedID = Bundle.main.bundleIdentifier ?? "com.kang.kkpaw"
        guard SecRequirementCreateWithString("identifier \"\(expectedID)\"" as CFString, [], &bundleIDReq) == errSecSuccess,
              let bundleIDReq else {
            return .unavailable
        }

        guard Bundle.main.bundleURL.pathExtension.lowercased() == "app" else {
            return .adHoc(bundleIDReq)
        }

        var selfCode: SecCode?
        guard SecCodeCopySelf([], &selfCode) == errSecSuccess, let selfCode else {
            return .unavailable
        }
        var staticSelf: SecStaticCode?
        guard SecCodeCopyStaticCode(selfCode, [], &staticSelf) == errSecSuccess, let staticSelf else {
            return .unavailable
        }
        var infoRef: CFDictionary?
        guard SecCodeCopySigningInformation(
            staticSelf,
            SecCSFlags(rawValue: kSecCSSigningInformation),
            &infoRef
        ) == errSecSuccess,
        let info = infoRef as? [String: Any] else {
            return .unavailable
        }

        let flags = (info[kSecCodeInfoFlags as String] as? NSNumber)?.uint32Value ?? 0
        if (flags & SecCodeSignatureFlags.adhoc.rawValue) != 0 || info[kSecCodeInfoCertificates as String] == nil {
            return .adHoc(bundleIDReq)
        }

        var designatedReq: SecRequirement?
        guard SecCodeCopyDesignatedRequirement(staticSelf, [], &designatedReq) == errSecSuccess,
              let designatedReq else {
            return .unavailable
        }
        return .pinned(designatedReq)
    }

    /// Verifies the extracted `.app` bundle's code signature across all architectures and nested code,
    /// enforcing the running app's `SecStaticCode` designated requirement when certificate-signed.
    static func verifyCodeSignature(of appURL: URL) -> Bool {
        var staticCode: SecStaticCode?
        guard SecStaticCodeCreateWithPath(appURL as CFURL, [], &staticCode) == errSecSuccess,
              let staticCode else {
            return false
        }
        let flags = SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSStrictValidate | kSecCSCheckNestedCode)
        switch runningAppSigningRequirement() {
        case .adHoc(let identifierReq):
            return SecStaticCodeCheckValidity(staticCode, flags, identifierReq) == errSecSuccess
        case .pinned(let designatedReq):
            return SecStaticCodeCheckValidity(staticCode, flags, designatedReq) == errSecSuccess
        case .unavailable:
            return false
        }
    }

    private func extractVerifyAndSwap(
        stagedZip: URL,
        stagingDir: URL,
        expectedDigest: String?,
        version: String,
        releasePageURL: URL,
        errorMessages: InstallErrorMessages,
        silent: Bool = false
    ) {
        let fm = FileManager.default
        defer { try? fm.removeItem(at: stagingDir) }

        // 0. Verify SHA-256 digest of downloaded .zip before extraction.
        // Silent auto-install strictly requires both a certificate-pinned running build and a valid SHA-256 digest.
        if silent {
            guard case .pinned = Self.runningAppSigningRequirement(),
                  let rawDigest = expectedDigest?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !rawDigest.isEmpty,
                  Self.verifySHA256(of: stagedZip, expectedDigest: rawDigest) else {
                finishInstallWithError(errorMessages.checksumMismatch, releasePageURL: releasePageURL, silent: false)
                return
            }
        } else if let rawDigest = expectedDigest?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !rawDigest.isEmpty {
            guard Self.verifySHA256(of: stagedZip, expectedDigest: rawDigest) else {
                finishInstallWithError(errorMessages.checksumMismatch, releasePageURL: releasePageURL, silent: false)
                return
            }
        }

        let extractDir = stagingDir.appendingPathComponent("extracted", isDirectory: true)
        do {
            try fm.createDirectory(at: extractDir, withIntermediateDirectories: true)
        } catch {
            finishInstallWithError(error.localizedDescription, releasePageURL: releasePageURL, silent: silent)
            return
        }

        // 1. Unzip via /usr/bin/ditto -xk
        let unzipResult = runProcess("/usr/bin/ditto", arguments: ["-xk", stagedZip.path, extractDir.path])
        guard unzipResult.status == 0 else {
            let msg = unzipResult.stderr.isEmpty ? errorMessages.extractFailed : unzipResult.stderr
            finishInstallWithError(msg, releasePageURL: releasePageURL, silent: silent)
            return
        }

        // 2. Locate kkPaw.app inside extracted directory (rejecting symlinks & path escapes)
        guard let extractedAppURL = locateAppBundle(in: extractDir) else {
            finishInstallWithError(errorMessages.appNotFound, releasePageURL: releasePageURL, silent: silent)
            return
        }

        // 3. Verify SecStaticCode designated requirement + strict deep codesign check
        guard Self.verifyCodeSignature(of: extractedAppURL) else {
            finishInstallWithError(errorMessages.signatureFailed, releasePageURL: releasePageURL, silent: silent)
            return
        }
        let signResult = runProcess("/usr/bin/codesign", arguments: ["--verify", "--deep", "--strict", extractedAppURL.path])
        guard signResult.status == 0 else {
            let msg = signResult.stderr.isEmpty ? errorMessages.signatureFailed : signResult.stderr
            finishInstallWithError(msg, releasePageURL: releasePageURL, silent: silent)
            return
        }

        guard Self.matchesRelease(version, app: extractedAppURL) else {
            finishInstallWithError(errorMessages.versionMismatch, releasePageURL: releasePageURL, silent: silent)
            return
        }

        // 4. Atomically replace current Bundle.main.bundleURL
        let currentAppURL = Bundle.main.bundleURL
        guard currentAppURL.pathExtension.lowercased() == "app" else {
            finishInstallWithError(errorMessages.notAppBundle, releasePageURL: releasePageURL, silent: silent)
            return
        }

        if silent && !DispatchQueue.main.sync(execute: { CatSettings.shared.autoCheckUpdates }) {
            DispatchQueue.main.async { self.isUpdating = false }
            return
        }
        do {
            _ = try fm.replaceItemAt(currentAppURL, withItemAt: extractedAppURL, backupItemName: nil, options: [])
        } catch {
            finishInstallWithError(error.localizedDescription, releasePageURL: releasePageURL, silent: silent)
            return
        }

        DispatchQueue.main.async {
            self.isUpdating = false
            self.installedVersion = version
            switch Self.completionAction(silent: silent, restart: CatSettings.shared.autoRestartOnUpdate) {
            case .restart:
                self.relaunchApp(at: currentAppURL, releasePageURL: releasePageURL)
            case .ask:
                self.showUpdateInstalledAlert(version: version, appURL: currentAppURL, releasePageURL: releasePageURL)
            case .deferUntilNextLaunch:
                break
            }
        }
    }

    private func isSafeAppBundle(_ candidate: URL, inside root: URL) -> Bool {
        guard let values = try? candidate.resourceValues(forKeys: [.isSymbolicLinkKey, .isDirectoryKey]),
              values.isSymbolicLink != true,
              values.isDirectory == true else {
            return false
        }
        let resolvedRoot = root.resolvingSymlinksInPath().standardizedFileURL.path
        let rootPrefix = resolvedRoot.hasSuffix("/") ? resolvedRoot : resolvedRoot + "/"
        let resolvedCandidate = candidate.resolvingSymlinksInPath().standardizedFileURL.path
        return resolvedCandidate.hasPrefix(rootPrefix)
    }

    private func locateAppBundle(in directory: URL) -> URL? {
        let fm = FileManager.default
        let direct = directory.appendingPathComponent("kkPaw.app", isDirectory: true)
        if fm.fileExists(atPath: direct.path) && isSafeAppBundle(direct, inside: directory) {
            return direct
        }

        guard let enumerator = fm.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }

        var fallbackApp: URL?
        for case let url as URL in enumerator {
            if let values = try? url.resourceValues(forKeys: [.isSymbolicLinkKey]),
               values.isSymbolicLink == true {
                enumerator.skipDescendants()
                continue
            }
            guard url.pathExtension.lowercased() == "app" else { continue }
            enumerator.skipDescendants()
            guard isSafeAppBundle(url, inside: directory) else { continue }
            if url.lastPathComponent.lowercased() == "kkpaw.app" {
                return url
            }
            if fallbackApp == nil && url.lastPathComponent.lowercased().contains("kkpaw") {
                fallbackApp = url
            }
        }
        return fallbackApp
    }

    private func runProcess(_ launchPath: String, arguments: [String]) -> (status: Int32, stderr: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: launchPath)
        process.arguments = arguments

        let errPipe = Pipe()
        process.standardError = errPipe
        process.standardOutput = FileHandle.nullDevice

        do {
            try process.run()
            let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            let errText = String(data: errData, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return (process.terminationStatus, errText)
        } catch {
            return (-1, error.localizedDescription)
        }
    }

    private func finishInstallWithError(_ detail: String, releasePageURL: URL, silent: Bool = false) {
        DispatchQueue.main.async {
            self.isUpdating = false
            if silent {
                self.recordFailedAutoAttempt()
            } else {
                self.showInstallErrorAlert(detail: detail, releasePageURL: releasePageURL)
            }
        }
    }

    private func showInstallErrorAlert(detail: String, releasePageURL: URL) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = L10n.updateFailedTitle
        alert.informativeText = L10n.updateFailedBody(detail)
        alert.addButton(withTitle: L10n.openReleases)
        alert.addButton(withTitle: L10n.close)
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(releasePageURL)
        }
    }

    private func showUpdateInstalledAlert(version: String, appURL: URL, releasePageURL: URL) {
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = L10n.updateInstalledTitle(version)
        alert.informativeText = L10n.updateInstalledBody
        alert.addButton(withTitle: L10n.restartNow)
        alert.addButton(withTitle: L10n.later)
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            relaunchApp(at: appURL, releasePageURL: releasePageURL)
        }
    }

    private func relaunchApp(at appURL: URL, releasePageURL: URL? = nil) {
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: appURL, configuration: config) { [weak self] _, error in
            DispatchQueue.main.async {
                if let error {
                    guard let self else { return }
                    self.showInstallErrorAlert(
                        detail: error.localizedDescription,
                        releasePageURL: releasePageURL ?? self.releasesPageURL
                    )
                } else {
                    NSApp.terminate(nil)
                }
            }
        }
    }
}

/// Non-blocking native update panel that live-updates its title, buttons, and bilingual release notes
/// whenever the user switches kkPaw's language.
private final class UpdateAvailablePanel: NSPanel, NSWindowDelegate {
    private let remoteVersion: String
    private let localVersion: String
    private let rawReleaseNotes: String?
    private let hasDirectDownload: Bool

    private let onUpdateNow: () -> Void
    private let onOpenReleases: () -> Void
    private let onLater: () -> Void

    private let titleLabel = NSTextField(labelWithString: "")
    private let versionLabel = NSTextField(labelWithString: "")
    private let notesScrollView = NSScrollView()
    private let notesTextView = NSTextView()
    private let updateNowButton = NSButton(title: "", target: nil, action: nil)
    private let openReleasesButton = NSButton(title: "", target: nil, action: nil)
    private let laterButton = NSButton(title: "", target: nil, action: nil)

    private var notesHeightConstraint: NSLayoutConstraint?
    private var defaultsObserver: NSObjectProtocol?
    private var lastAppliedLanguage: AppLanguage?
    private var handledAction = false

    init(
        remoteVersion: String,
        localVersion: String,
        rawReleaseNotes: String?,
        hasDirectDownload: Bool,
        onUpdateNow: @escaping () -> Void,
        onOpenReleases: @escaping () -> Void,
        onLater: @escaping () -> Void
    ) {
        self.remoteVersion = remoteVersion
        self.localVersion = localVersion
        self.rawReleaseNotes = rawReleaseNotes
        self.hasDirectDownload = hasDirectDownload
        self.onUpdateNow = onUpdateNow
        self.onOpenReleases = onOpenReleases
        self.onLater = onLater

        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 470, height: 344),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )

        self.title = "kkPaw"
        self.level = .floating
        self.isReleasedWhenClosed = false
        self.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        self.delegate = self

        setupUI()
        refreshLanguage()

        defaultsObserver = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: UserDefaults.standard,
            queue: .main
        ) { [weak self] _ in
            self?.refreshLanguage()
        }
    }

    deinit {
        if let observer = defaultsObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    private func setupUI() {
        let root = NSView()
        root.translatesAutoresizingMaskIntoConstraints = false
        contentView = root

        let iconView = NSImageView()
        let icon = NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)
        icon.size = NSSize(width: 48, height: 48)
        iconView.image = icon
        iconView.imageScaling = .scaleProportionallyUpOrDown
        iconView.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .labelColor
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        versionLabel.font = .systemFont(ofSize: 12, weight: .regular)
        versionLabel.textColor = .secondaryLabelColor
        versionLabel.lineBreakMode = .byTruncatingTail
        versionLabel.translatesAutoresizingMaskIntoConstraints = false

        let headerTextStack = NSStackView(views: [titleLabel, versionLabel])
        headerTextStack.orientation = .vertical
        headerTextStack.alignment = .leading
        headerTextStack.spacing = 4
        headerTextStack.translatesAutoresizingMaskIntoConstraints = false

        notesScrollView.translatesAutoresizingMaskIntoConstraints = false
        notesScrollView.hasVerticalScroller = true
        notesScrollView.hasHorizontalScroller = false
        notesScrollView.autohidesScrollers = true
        notesScrollView.borderType = .bezelBorder
        notesScrollView.drawsBackground = true
        notesScrollView.backgroundColor = .textBackgroundColor

        notesTextView.isEditable = false
        notesTextView.isSelectable = true
        notesTextView.drawsBackground = true
        notesTextView.backgroundColor = .textBackgroundColor
        notesTextView.textContainerInset = NSSize(width: 8, height: 8)
        notesTextView.isVerticallyResizable = true
        notesTextView.isHorizontallyResizable = false
        notesTextView.autoresizingMask = [.width]
        notesTextView.textContainer?.widthTracksTextView = true
        notesScrollView.documentView = notesTextView

        laterButton.bezelStyle = .rounded
        laterButton.target = self
        laterButton.action = #selector(handleLater)
        laterButton.keyEquivalent = "\u{1b}"

        openReleasesButton.bezelStyle = .rounded
        openReleasesButton.target = self
        openReleasesButton.action = #selector(handleOpenReleases)
        if !hasDirectDownload {
            openReleasesButton.keyEquivalent = "\r"
        }

        updateNowButton.bezelStyle = .rounded
        updateNowButton.target = self
        updateNowButton.action = #selector(handleUpdateNow)
        updateNowButton.keyEquivalent = "\r"
        updateNowButton.isHidden = !hasDirectDownload

        let buttonRow = NSStackView(views: [laterButton, openReleasesButton, updateNowButton])
        buttonRow.orientation = .horizontal
        buttonRow.alignment = .centerY
        buttonRow.spacing = 8
        buttonRow.translatesAutoresizingMaskIntoConstraints = false

        root.addSubview(iconView)
        root.addSubview(headerTextStack)
        root.addSubview(notesScrollView)
        root.addSubview(buttonRow)

        let notesH = notesScrollView.heightAnchor.constraint(equalToConstant: 196)
        notesHeightConstraint = notesH

        NSLayoutConstraint.activate([
            root.widthAnchor.constraint(equalToConstant: 470),

            iconView.topAnchor.constraint(equalTo: root.topAnchor, constant: 18),
            iconView.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 18),
            iconView.widthAnchor.constraint(equalToConstant: 48),
            iconView.heightAnchor.constraint(equalToConstant: 48),

            headerTextStack.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 14),
            headerTextStack.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -18),
            headerTextStack.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),

            notesScrollView.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 14),
            notesScrollView.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 18),
            notesScrollView.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -18),
            notesH,

            buttonRow.topAnchor.constraint(equalTo: notesScrollView.bottomAnchor, constant: 14),
            buttonRow.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -18),
            buttonRow.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -16)
        ])
    }

    func refreshLanguage() {
        let activeLang = AppLanguage.current
        guard activeLang != lastAppliedLanguage else { return }
        lastAppliedLanguage = activeLang
        let preferChinese = (activeLang == .zhHans || activeLang == .zhHant)

        titleLabel.stringValue = L10n.updateAvailableTitle(remoteVersion)
        versionLabel.stringValue = L10n.updateAvailableVersionLine(local: localVersion, remote: remoteVersion)
        updateNowButton.title = L10n.updateNow
        openReleasesButton.title = L10n.openReleases
        laterButton.title = L10n.later

        let cleaned = rawReleaseNotes.map {
            UpdateManager.cleanReleaseNotes(
                $0,
                preferChinese: preferChinese,
                traditionalChinese: activeLang == .zhHant
            )
        } ?? ""

        if cleaned.isEmpty {
            notesScrollView.isHidden = true
            notesHeightConstraint?.constant = 0
        } else {
            notesScrollView.isHidden = false
            notesHeightConstraint?.constant = 196
            let para = NSMutableParagraphStyle()
            para.lineSpacing = 3.5
            para.paragraphSpacing = 4.0
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 12.5, weight: .regular),
                .foregroundColor: NSColor.labelColor,
                .paragraphStyle: para
            ]
            notesTextView.textStorage?.setAttributedString(NSAttributedString(string: cleaned, attributes: attrs))
            notesTextView.scrollToBeginningOfDocument(nil)
        }
        layoutIfNeeded()
    }

    func present(activateApp: Bool) {
        refreshLanguage()
        center()
        if activateApp {
            NSApp.activate(ignoringOtherApps: true)
            makeKeyAndOrderFront(nil)
        } else {
            orderFrontRegardless()
        }
    }

    func closeSilently() {
        handledAction = true
        close()
    }

    @objc private func handleUpdateNow() {
        guard !handledAction else { return }
        handledAction = true
        close()
        onUpdateNow()
    }

    @objc private func handleOpenReleases() {
        guard !handledAction else { return }
        handledAction = true
        close()
        onOpenReleases()
    }

    @objc private func handleLater() {
        guard !handledAction else { return }
        handledAction = true
        close()
        onLater()
    }

    func windowWillClose(_ notification: Notification) {
        guard !handledAction else { return }
        handledAction = true
        onLater()
    }
}
