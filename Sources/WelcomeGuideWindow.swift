import Foundation
import AppKit
import QuartzCore

/// Clean native macOS segmented control pill switching between Solo and Duo (`搭档模式`).
private final class WelcomeSegmentedSwitch: NSView {
    private let soloButton = NSButton()
    private let duoButton = NSButton()
    private let activePill = NSView()
    private var pillLeadingToSolo: NSLayoutConstraint?
    private var pillLeadingToDuo: NSLayoutConstraint?

    var onSelectDuo: ((Bool) -> Void)?
    var isDuoSelected: Bool = false {
        didSet {
            updateSelection(animated: window?.isVisible == true)
        }
    }

    override var mouseDownCanMoveWindow: Bool { false }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
        layer?.cornerRadius = 9
        layer?.backgroundColor = NSColor(calibratedWhite: 0.0, alpha: 0.24).cgColor
        layer?.borderWidth = 0.75
        layer?.borderColor = NSColor(calibratedWhite: 1.0, alpha: 0.08).cgColor

        activePill.translatesAutoresizingMaskIntoConstraints = false
        activePill.wantsLayer = true
        activePill.layer?.cornerRadius = 7
        activePill.layer?.backgroundColor = NSColor(calibratedWhite: 1.0, alpha: 0.16).cgColor
        activePill.layer?.borderWidth = 0.5
        activePill.layer?.borderColor = NSColor(calibratedWhite: 1.0, alpha: 0.18).cgColor
        addSubview(activePill)

        for (btn, tag) in [(soloButton, 0), (duoButton, 1)] {
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.isBordered = false
            btn.setButtonType(.momentaryChange)
            btn.font = .systemFont(ofSize: 12.5, weight: .medium)
            btn.tag = tag
            btn.target = self
            btn.action = #selector(segmentClicked(_:))
            addSubview(btn)
        }

        let toSolo = activePill.leadingAnchor.constraint(equalTo: soloButton.leadingAnchor)
        let toDuo = activePill.leadingAnchor.constraint(equalTo: duoButton.leadingAnchor)
        pillLeadingToSolo = toSolo
        pillLeadingToDuo = toDuo

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 32),

            soloButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 3),
            soloButton.topAnchor.constraint(equalTo: topAnchor, constant: 3),
            soloButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3),

            duoButton.leadingAnchor.constraint(equalTo: soloButton.trailingAnchor, constant: 2),
            duoButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3),
            duoButton.topAnchor.constraint(equalTo: topAnchor, constant: 3),
            duoButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3),
            duoButton.widthAnchor.constraint(equalTo: soloButton.widthAnchor),

            activePill.topAnchor.constraint(equalTo: soloButton.topAnchor),
            activePill.bottomAnchor.constraint(equalTo: soloButton.bottomAnchor),
            activePill.widthAnchor.constraint(equalTo: soloButton.widthAnchor),
            toSolo
        ])

        updateSelection(animated: false)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setTitles(solo: String, duo: String) {
        applyButtonTitle(soloButton, text: solo, active: !isDuoSelected)
        applyButtonTitle(duoButton, text: duo, active: isDuoSelected)
    }

    private func applyButtonTitle(_ button: NSButton, text: String, active: Bool) {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        button.attributedTitle = NSAttributedString(
            string: text,
            attributes: [
                .font: NSFont.systemFont(ofSize: 12.5, weight: active ? .semibold : .medium),
                .foregroundColor: active ? NSColor.white : NSColor(calibratedWhite: 1.0, alpha: 0.62),
                .paragraphStyle: style
            ]
        )
    }

    private func updateSelection(animated: Bool) {
        pillLeadingToSolo?.isActive = !isDuoSelected
        pillLeadingToDuo?.isActive = isDuoSelected
        applyButtonTitle(soloButton, text: soloButton.attributedTitle.string, active: !isDuoSelected)
        applyButtonTitle(duoButton, text: duoButton.attributedTitle.string, active: isDuoSelected)

        if animated {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.16
                ctx.allowsImplicitAnimation = true
                layoutSubtreeIfNeeded()
            }
        } else {
            layoutSubtreeIfNeeded()
        }
    }

    @objc private func segmentClicked(_ sender: NSButton) {
        let wantDuo = (sender.tag == 1)
        guard wantDuo != isDuoSelected else { return }
        isDuoSelected = wantDuo
        onSelectDuo?(wantDuo)
    }
}

/// Clean macOS-style inline pop-up selector pill for picking a cat coat.
private final class WelcomeCatPickerButton: NSView {
    private let titleLabel = NSTextField(labelWithString: "")
    private let chevronView = NSImageView()

    var onPress: ((WelcomeCatPickerButton) -> Void)?

    private var isHovered = false { didSet { updateAppearance() } }
    private var isMenuOpen = false { didSet { updateAppearance() } }
    private var trackingAreaRef: NSTrackingArea?

    override var mouseDownCanMoveWindow: Bool { false }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
        layer?.cornerRadius = 7.5
        layer?.masksToBounds = true

        titleLabel.font = .systemFont(ofSize: 12.5, weight: .medium)
        titleLabel.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.94)
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.maximumNumberOfLines = 1
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        chevronView.translatesAutoresizingMaskIntoConstraints = false
        chevronView.imageScaling = .scaleProportionallyDown
        if let chevron = NSImage(systemSymbolName: "chevron.up.chevron.down", accessibilityDescription: nil) {
            let cfg = NSImage.SymbolConfiguration(pointSize: 9.5, weight: .semibold)
            chevronView.image = chevron.withSymbolConfiguration(cfg) ?? chevron
        }
        chevronView.contentTintColor = NSColor(calibratedWhite: 1.0, alpha: 0.54)

        addSubview(titleLabel)
        addSubview(chevronView)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 28),

            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(equalTo: chevronView.leadingAnchor, constant: -6),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),

            chevronView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            chevronView.centerYAnchor.constraint(equalTo: centerYAnchor),
            chevronView.widthAnchor.constraint(equalToConstant: 11),
            chevronView.heightAnchor.constraint(equalToConstant: 11)
        ])

        updateAppearance()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setCatTitle(_ text: String) {
        titleLabel.stringValue = text
    }

    private func updateAppearance() {
        let bgAlpha: CGFloat = isMenuOpen ? 0.18 : (isHovered ? 0.13 : 0.08)
        let borderAlpha: CGFloat = isMenuOpen ? 0.28 : (isHovered ? 0.20 : 0.12)
        layer?.backgroundColor = NSColor(calibratedWhite: 1.0, alpha: bgAlpha).cgColor
        layer?.borderWidth = 0.75
        layer?.borderColor = NSColor(calibratedWhite: 1.0, alpha: borderAlpha).cgColor
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = trackingAreaRef {
            removeTrackingArea(existing)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingAreaRef = area
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .pointingHand)
    }

    override func mouseEntered(with event: NSEvent) {
        isHovered = true
    }

    override func mouseExited(with event: NSEvent) {
        isHovered = false
    }

    override func mouseDown(with event: NSEvent) {
        isMenuOpen = true
        onPress?(self)
        isMenuOpen = false
        if let win = window {
            let loc = convert(win.mouseLocationOutsideOfEventStream, from: nil)
            isHovered = bounds.contains(loc)
        } else {
            isHovered = false
        }
    }
}

/// Restrained macOS native primary CTA button (solid crisp white pill, no neon glow or sparkles).
private final class WelcomeActionButton: NSButton {
    private var isHovered = false { didSet { updateAppearance() } }
    private var trackingAreaRef: NSTrackingArea?

    override var mouseDownCanMoveWindow: Bool { false }

    init(target: AnyObject?, action: Selector?) {
        super.init(frame: .zero)
        self.target = target
        self.action = action
        translatesAutoresizingMaskIntoConstraints = false
        isBordered = false
        wantsLayer = true
        setButtonType(.momentaryChange)
        layer?.cornerRadius = 9.5
        font = .systemFont(ofSize: 13.5, weight: .semibold)
        updateAppearance()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setStyledTitle(_ text: String) {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        attributedTitle = NSAttributedString(
            string: text,
            attributes: [
                .font: NSFont.systemFont(ofSize: 13.5, weight: .semibold),
                .foregroundColor: NSColor(calibratedWhite: 0.08, alpha: 1.0),
                .paragraphStyle: style
            ]
        )
    }

    private func updateAppearance() {
        let alpha: CGFloat = isHovered ? 1.0 : 0.92
        layer?.backgroundColor = NSColor(calibratedWhite: 1.0, alpha: alpha).cgColor
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = trackingAreaRef {
            removeTrackingArea(existing)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingAreaRef = area
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .pointingHand)
    }

    override func mouseEntered(with event: NSEvent) {
        isHovered = true
    }

    override func mouseExited(with event: NSEvent) {
        isHovered = false
    }
}

/// Borderless vibrant floating panel supporting keyboard Return / Escape dismissal.
private final class WelcomeGuidePanel: NSPanel {
    var onEscapeDismiss: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        onEscapeDismiss?()
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { // Escape
            onEscapeDismiss?()
            return
        }
        super.keyDown(with: event)
    }
}

/// First-launch & on-demand Quick Guide floating sheet.
/// Clean macOS-native layout:
/// 1. Minimalist cat silhouette header
/// 2. Unified companion card (Solo / Duo segmented toggle + live cat pickers)
/// 3. Unified setup card (Launch at Login toggle + top menu bar settings guidance)
final class WelcomeGuideWindowController: NSObject, NSWindowDelegate {
    static let shared = WelcomeGuideWindowController()

    private static let panelWidth: CGFloat = 392
    private static let horizontalMargin: CGFloat = 18
    private static let innerContentWidth: CGFloat = panelWidth - horizontalMargin * 2

    private static let featuredCoats: [CatCoatTheme] = [
        .silverShaded,
        .silverWuhua,
        .tabbyMittens,
        .tabbyNaonao,
        .exoticMimi,
        .chinchillaYige,
        .munchkinDobby,
        .goldenDatou,
        .ragdollTagore,
        .blueWhiteGougou,
        .devonRex
    ]
    private static let classicCoats: [CatCoatTheme] = [
        .classicBlack,
        .siamese,
        .shorthair,
        .orangeWhite
    ]

    private var panel: WelcomeGuidePanel?
    private var settings: CatSettings = .shared
    private var onChanged: (() -> Void)?

    // Header
    private var titleLabel: NSTextField?
    private var subtitleLabel: NSTextField?

    // Companion card
    private var modeSwitch: WelcomeSegmentedSwitch?
    private var primarySlotLabel: NSTextField?
    private var primaryPickerButton: WelcomeCatPickerButton?
    private var partnerDividerRow: NSView?
    private var partnerRow: NSView?
    private var partnerSlotLabel: NSTextField?
    private var partnerPickerButton: WelcomeCatPickerButton?

    // Setup & Menu Bar guide card
    private var launchAtLoginTitleLabel: NSTextField?
    private var launchAtLoginDescLabel: NSTextField?
    private var launchAtLoginSwitch: NSSwitch?
    private var menuBarTipTitleLabel: NSTextField?
    private var menuBarTipBodyLabel: NSTextField?

    // Footer
    private var gestureFootnoteLabel: NSTextField?
    private var startButton: WelcomeActionButton?

    private var isAnimatingOut = false

    var isVisible: Bool { panel?.isVisible ?? false }

    private override init() {
        super.init()
    }

    func show(
        settings: CatSettings = .shared,
        avoidingFrame: NSRect? = nil,
        onChanged: @escaping () -> Void
    ) {
        self.settings = settings
        self.onChanged = onChanged
        self.isAnimatingOut = false

        // On first-launch onboarding, enable Launch at Login by default and register immediately
        if !settings.hasShownWelcomeGuide && !LaunchAtLoginManager.isEnabled {
            _ = LaunchAtLoginManager.setEnabled(true, openSettingsIfApprovalNeeded: false)
        }

        let win = ensurePanel()
        refreshCopy()
        resizePanelToFitContent(animated: false)
        positionOnActiveScreen(win, avoidingFrame: avoidingFrame)
        win.alphaValue = 0.0
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.20
            win.animator().alphaValue = 1.0
        }
    }

    /// Renders the welcome sheet into a CGImage for offline visual QA without mutating user settings.
    func makePreviewBitmap(duoMode: Bool) -> NSBitmapImageRep? {
        let savedDuo = settings.duoMode
        defer {
            settings.duoMode = savedDuo
            refreshCopy()
        }
        settings.duoMode = duoMode
        let win = ensurePanel()
        refreshCopy()
        resizePanelToFitContent(animated: false)
        guard let view = win.contentView else { return nil }
        view.layoutSubtreeIfNeeded()
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }

    func closeIfOpen() {
        guard let win = panel, win.isVisible else { return }
        dismissPanel(markShown: false, notifyChanged: false)
    }

    func refreshLanguage() {
        guard panel != nil else { return }
        refreshCopy()
        resizePanelToFitContent(animated: panel?.isVisible == true)
    }

    func windowWillClose(_ notification: Notification) {
        settings.hasShownWelcomeGuide = true
    }

    private func makeCatSilhouetteImage() -> NSImage {
        let size = NSSize(width: 24, height: 24)
        let img = NSImage(size: size, flipped: true) { _ in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.setFillColor(NSColor(calibratedWhite: 1.0, alpha: 0.92).cgColor)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 4.0, y: 11.4))
            path.addLine(to: CGPoint(x: 4.7, y: 3.4))
            path.addLine(to: CGPoint(x: 9.6, y: 8.0))
            path.addQuadCurve(to: CGPoint(x: 14.4, y: 8.0), control: CGPoint(x: 12.0, y: 7.3))
            path.addLine(to: CGPoint(x: 19.3, y: 3.4))
            path.addLine(to: CGPoint(x: 20.0, y: 11.4))
            path.addCurve(to: CGPoint(x: 12.0, y: 20.6), control1: CGPoint(x: 21.3, y: 17.0), control2: CGPoint(x: 17.3, y: 20.6))
            path.addCurve(to: CGPoint(x: 4.0, y: 11.4), control1: CGPoint(x: 6.7, y: 20.6), control2: CGPoint(x: 2.7, y: 17.0))
            path.closeSubpath()

            path.addEllipse(in: CGRect(x: 7.2, y: 11.8, width: 3.1, height: 2.9))
            path.addEllipse(in: CGRect(x: 13.7, y: 11.8, width: 3.1, height: 2.9))

            ctx.addPath(path)
            ctx.fillPath(using: .evenOdd)
            return true
        }
        return img
    }

    private func makeGroupedCard() -> NSView {
        let card = NSView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.wantsLayer = true
        card.layer?.cornerRadius = 11
        card.layer?.backgroundColor = NSColor(calibratedWhite: 1.0, alpha: 0.055).cgColor
        card.layer?.borderWidth = 0.75
        card.layer?.borderColor = NSColor(calibratedWhite: 1.0, alpha: 0.10).cgColor
        return card
    }

    private func makeHairlineDivider(inset: CGFloat = 12) -> NSView {
        let container = NSView()
        container.translatesAutoresizingMaskIntoConstraints = false
        let line = NSView()
        line.translatesAutoresizingMaskIntoConstraints = false
        line.wantsLayer = true
        line.layer?.backgroundColor = NSColor(calibratedWhite: 1.0, alpha: 0.09).cgColor
        container.addSubview(line)
        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: Self.innerContentWidth),
            container.heightAnchor.constraint(equalToConstant: 1),
            line.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: inset),
            line.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -inset),
            line.topAnchor.constraint(equalTo: container.topAnchor),
            line.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        return container
    }

    private func ensurePanel() -> WelcomeGuidePanel {
        if let existing = panel {
            return existing
        }

        let initialSize = NSSize(width: Self.panelWidth, height: 390)
        let win = WelcomeGuidePanel(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        win.delegate = self
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = true
        win.isMovableByWindowBackground = true
        win.hidesOnDeactivate = false
        win.level = .floating
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        win.isReleasedWhenClosed = false
        win.onEscapeDismiss = { [weak self] in
            self?.dismissPanel(markShown: true, notifyChanged: false)
        }

        let effect = NSVisualEffectView(frame: NSRect(origin: .zero, size: initialSize))
        effect.material = .hudWindow
        effect.blendingMode = .behindWindow
        effect.state = .active
        effect.appearance = NSAppearance(named: .vibrantDark)
        effect.wantsLayer = true
        effect.layer?.cornerRadius = 16
        effect.layer?.masksToBounds = true
        effect.layer?.borderWidth = 0.75
        effect.layer?.borderColor = NSColor(calibratedWhite: 1.0, alpha: 0.14).cgColor
        win.contentView = effect

        // 1. Minimalist native header (cat silhouette matching menu bar icon + title + close button)
        let catMark = NSImageView(image: makeCatSilhouetteImage())
        catMark.translatesAutoresizingMaskIntoConstraints = false
        catMark.imageScaling = .scaleProportionallyDown

        let title = NSTextField(labelWithString: "")
        title.font = .systemFont(ofSize: 16, weight: .semibold)
        title.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.96)
        title.lineBreakMode = .byTruncatingTail
        title.maximumNumberOfLines = 1
        title.translatesAutoresizingMaskIntoConstraints = false

        let headerTextMaxWidth = Self.panelWidth - 18 - 26 - 10 - 8 - 22 - 14
        let subtitle = NSTextField(wrappingLabelWithString: "")
        subtitle.font = .systemFont(ofSize: 12, weight: .regular)
        subtitle.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.58)
        subtitle.maximumNumberOfLines = 1
        subtitle.preferredMaxLayoutWidth = headerTextMaxWidth
        subtitle.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        subtitle.translatesAutoresizingMaskIntoConstraints = false

        let headerTextStack = NSStackView(views: [title, subtitle])
        headerTextStack.orientation = .vertical
        headerTextStack.alignment = .leading
        headerTextStack.spacing = 1.5
        headerTextStack.translatesAutoresizingMaskIntoConstraints = false

        let closeButton = NSButton(title: "✕", target: self, action: #selector(closeTapped))
        closeButton.bezelStyle = .inline
        closeButton.isBordered = false
        closeButton.font = .systemFont(ofSize: 11.5, weight: .semibold)
        closeButton.contentTintColor = NSColor(calibratedWhite: 1.0, alpha: 0.52)
        closeButton.wantsLayer = true
        closeButton.layer?.cornerRadius = 11
        closeButton.layer?.backgroundColor = NSColor(calibratedWhite: 1.0, alpha: 0.06).cgColor
        closeButton.translatesAutoresizingMaskIntoConstraints = false

        // 2. Unified Companion Card: Segmented Solo/Duo toggle + live cat selector row(s)
        let companionCard = makeGroupedCard()

        let segContainer = NSView()
        segContainer.translatesAutoresizingMaskIntoConstraints = false
        let segSwitch = WelcomeSegmentedSwitch()
        segSwitch.onSelectDuo = { [weak self] duo in
            self?.selectMode(duo: duo)
        }
        segContainer.addSubview(segSwitch)
        NSLayoutConstraint.activate([
            segContainer.widthAnchor.constraint(equalToConstant: Self.innerContentWidth),
            segSwitch.leadingAnchor.constraint(equalTo: segContainer.leadingAnchor, constant: 10),
            segSwitch.trailingAnchor.constraint(equalTo: segContainer.trailingAnchor, constant: -10),
            segSwitch.topAnchor.constraint(equalTo: segContainer.topAnchor, constant: 10),
            segSwitch.bottomAnchor.constraint(equalTo: segContainer.bottomAnchor, constant: -10)
        ])

        let modeDivider = makeHairlineDivider(inset: 12)

        let primarySlot = makeSlotLabel()
        let primaryPicker = WelcomeCatPickerButton()
        primaryPicker.onPress = { [weak self] sender in
            self?.presentCoatMenu(forPartner: false, anchorView: sender)
        }
        let primaryRowView = makePickerRow(slotLabel: primarySlot, pickerButton: primaryPicker)

        let partnerDivider = makeHairlineDivider(inset: 12)

        let partnerSlot = makeSlotLabel()
        let partnerPicker = WelcomeCatPickerButton()
        partnerPicker.onPress = { [weak self] sender in
            self?.presentCoatMenu(forPartner: true, anchorView: sender)
        }
        let partnerRowView = makePickerRow(slotLabel: partnerSlot, pickerButton: partnerPicker)

        let companionStack = NSStackView(views: [segContainer, modeDivider, primaryRowView, partnerDivider, partnerRowView])
        companionStack.orientation = .vertical
        companionStack.alignment = .leading
        companionStack.spacing = 0
        companionStack.detachesHiddenViews = true
        companionStack.translatesAutoresizingMaskIntoConstraints = false
        companionCard.addSubview(companionStack)

        // 3. Unified Setup Card: Launch at Login switch + Top Menu Bar settings guide
        let setupCard = makeGroupedCard()

        let launchRow = NSView()
        launchRow.translatesAutoresizingMaskIntoConstraints = false

        let launchTitle = NSTextField(labelWithString: "")
        launchTitle.font = .systemFont(ofSize: 12.5, weight: .medium)
        launchTitle.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.94)
        launchTitle.lineBreakMode = .byTruncatingTail
        launchTitle.maximumNumberOfLines = 1
        launchTitle.translatesAutoresizingMaskIntoConstraints = false

        let launchDesc = NSTextField(wrappingLabelWithString: "")
        launchDesc.font = .systemFont(ofSize: 11, weight: .regular)
        launchDesc.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.56)
        launchDesc.maximumNumberOfLines = 2
        launchDesc.preferredMaxLayoutWidth = Self.innerContentWidth - 12 - 52 - 12
        launchDesc.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        launchDesc.translatesAutoresizingMaskIntoConstraints = false

        let launchTextStack = NSStackView(views: [launchTitle, launchDesc])
        launchTextStack.orientation = .vertical
        launchTextStack.alignment = .leading
        launchTextStack.spacing = 1.5
        launchTextStack.translatesAutoresizingMaskIntoConstraints = false

        let launchToggle = NSSwitch()
        launchToggle.controlSize = .small
        launchToggle.target = self
        launchToggle.action = #selector(launchAtLoginToggled(_:))
        launchToggle.translatesAutoresizingMaskIntoConstraints = false

        launchRow.addSubview(launchTextStack)
        launchRow.addSubview(launchToggle)

        NSLayoutConstraint.activate([
            launchRow.widthAnchor.constraint(equalToConstant: Self.innerContentWidth),
            launchToggle.trailingAnchor.constraint(equalTo: launchRow.trailingAnchor, constant: -12),
            launchToggle.centerYAnchor.constraint(equalTo: launchRow.centerYAnchor),

            launchTextStack.leadingAnchor.constraint(equalTo: launchRow.leadingAnchor, constant: 12),
            launchTextStack.trailingAnchor.constraint(lessThanOrEqualTo: launchToggle.leadingAnchor, constant: -10),
            launchTextStack.topAnchor.constraint(equalTo: launchRow.topAnchor, constant: 10),
            launchTextStack.bottomAnchor.constraint(equalTo: launchRow.bottomAnchor, constant: -10)
        ])

        let setupDivider = makeHairlineDivider(inset: 12)

        let menuBarRow = NSView()
        menuBarRow.translatesAutoresizingMaskIntoConstraints = false

        let menuBarIcon = NSImageView()
        menuBarIcon.translatesAutoresizingMaskIntoConstraints = false
        menuBarIcon.imageScaling = .scaleProportionallyDown
        if let sym = NSImage(systemSymbolName: "menubar.rectangle", accessibilityDescription: nil) {
            let cfg = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
            menuBarIcon.image = sym.withSymbolConfiguration(cfg) ?? sym
        }
        menuBarIcon.contentTintColor = NSColor(calibratedWhite: 1.0, alpha: 0.64)

        let menuBarTextWidth = Self.innerContentWidth - 12 - 18 - 10 - 12
        let menuBarTitle = NSTextField(labelWithString: "")
        menuBarTitle.font = .systemFont(ofSize: 12.5, weight: .medium)
        menuBarTitle.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.94)
        menuBarTitle.lineBreakMode = .byTruncatingTail
        menuBarTitle.maximumNumberOfLines = 1
        menuBarTitle.translatesAutoresizingMaskIntoConstraints = false

        let menuBarBody = NSTextField(wrappingLabelWithString: "")
        menuBarBody.font = .systemFont(ofSize: 11.5, weight: .regular)
        menuBarBody.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.62)
        menuBarBody.maximumNumberOfLines = 0
        menuBarBody.preferredMaxLayoutWidth = menuBarTextWidth
        menuBarBody.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        menuBarBody.translatesAutoresizingMaskIntoConstraints = false

        let menuBarTextStack = NSStackView(views: [menuBarTitle, menuBarBody])
        menuBarTextStack.orientation = .vertical
        menuBarTextStack.alignment = .leading
        menuBarTextStack.spacing = 2.5
        menuBarTextStack.translatesAutoresizingMaskIntoConstraints = false

        menuBarRow.addSubview(menuBarIcon)
        menuBarRow.addSubview(menuBarTextStack)

        NSLayoutConstraint.activate([
            menuBarRow.widthAnchor.constraint(equalToConstant: Self.innerContentWidth),
            menuBarIcon.leadingAnchor.constraint(equalTo: menuBarRow.leadingAnchor, constant: 12),
            menuBarIcon.topAnchor.constraint(equalTo: menuBarRow.topAnchor, constant: 11),
            menuBarIcon.widthAnchor.constraint(equalToConstant: 18),
            menuBarIcon.heightAnchor.constraint(equalToConstant: 18),

            menuBarTextStack.leadingAnchor.constraint(equalTo: menuBarIcon.trailingAnchor, constant: 10),
            menuBarTextStack.trailingAnchor.constraint(equalTo: menuBarRow.trailingAnchor, constant: -12),
            menuBarTextStack.topAnchor.constraint(equalTo: menuBarRow.topAnchor, constant: 10),
            menuBarTextStack.bottomAnchor.constraint(equalTo: menuBarRow.bottomAnchor, constant: -11)
        ])

        let setupStack = NSStackView(views: [launchRow, setupDivider, menuBarRow])
        setupStack.orientation = .vertical
        setupStack.alignment = .leading
        setupStack.spacing = 0
        setupStack.translatesAutoresizingMaskIntoConstraints = false
        setupCard.addSubview(setupStack)

        // 4. Honest 1-line gesture hint & clean native white CTA button
        let footnote = NSTextField(wrappingLabelWithString: "")
        footnote.font = .systemFont(ofSize: 11, weight: .regular)
        footnote.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.46)
        footnote.alignment = .center
        footnote.maximumNumberOfLines = 2
        footnote.preferredMaxLayoutWidth = Self.innerContentWidth
        footnote.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        footnote.translatesAutoresizingMaskIntoConstraints = false

        let startBtn = WelcomeActionButton(target: self, action: #selector(startTapped))
        startBtn.keyEquivalent = "\r"

        effect.addSubview(catMark)
        effect.addSubview(headerTextStack)
        effect.addSubview(closeButton)
        effect.addSubview(companionCard)
        effect.addSubview(setupCard)
        effect.addSubview(footnote)
        effect.addSubview(startBtn)

        let m = Self.horizontalMargin
        NSLayoutConstraint.activate([
            catMark.topAnchor.constraint(equalTo: effect.topAnchor, constant: 20),
            catMark.leadingAnchor.constraint(equalTo: effect.leadingAnchor, constant: m),
            catMark.widthAnchor.constraint(equalToConstant: 26),
            catMark.heightAnchor.constraint(equalToConstant: 26),

            headerTextStack.leadingAnchor.constraint(equalTo: catMark.trailingAnchor, constant: 10),
            headerTextStack.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),
            headerTextStack.topAnchor.constraint(equalTo: effect.topAnchor, constant: 16),

            closeButton.topAnchor.constraint(equalTo: effect.topAnchor, constant: 15),
            closeButton.trailingAnchor.constraint(equalTo: effect.trailingAnchor, constant: -15),
            closeButton.widthAnchor.constraint(equalToConstant: 22),
            closeButton.heightAnchor.constraint(equalToConstant: 22),

            companionCard.topAnchor.constraint(equalTo: headerTextStack.bottomAnchor, constant: 15),
            companionCard.leadingAnchor.constraint(equalTo: effect.leadingAnchor, constant: m),
            companionCard.trailingAnchor.constraint(equalTo: effect.trailingAnchor, constant: -m),

            companionStack.topAnchor.constraint(equalTo: companionCard.topAnchor),
            companionStack.bottomAnchor.constraint(equalTo: companionCard.bottomAnchor),
            companionStack.leadingAnchor.constraint(equalTo: companionCard.leadingAnchor),
            companionStack.trailingAnchor.constraint(equalTo: companionCard.trailingAnchor),

            setupCard.topAnchor.constraint(equalTo: companionCard.bottomAnchor, constant: 12),
            setupCard.leadingAnchor.constraint(equalTo: effect.leadingAnchor, constant: m),
            setupCard.trailingAnchor.constraint(equalTo: effect.trailingAnchor, constant: -m),

            setupStack.topAnchor.constraint(equalTo: setupCard.topAnchor),
            setupStack.bottomAnchor.constraint(equalTo: setupCard.bottomAnchor),
            setupStack.leadingAnchor.constraint(equalTo: setupCard.leadingAnchor),
            setupStack.trailingAnchor.constraint(equalTo: setupCard.trailingAnchor),

            footnote.topAnchor.constraint(equalTo: setupCard.bottomAnchor, constant: 12),
            footnote.leadingAnchor.constraint(equalTo: effect.leadingAnchor, constant: m),
            footnote.trailingAnchor.constraint(equalTo: effect.trailingAnchor, constant: -m),

            startBtn.topAnchor.constraint(equalTo: footnote.bottomAnchor, constant: 12),
            startBtn.leadingAnchor.constraint(equalTo: effect.leadingAnchor, constant: m),
            startBtn.trailingAnchor.constraint(equalTo: effect.trailingAnchor, constant: -m),
            startBtn.heightAnchor.constraint(equalToConstant: 36),
            startBtn.bottomAnchor.constraint(equalTo: effect.bottomAnchor, constant: -16)
        ])

        self.titleLabel = title
        self.subtitleLabel = subtitle
        self.modeSwitch = segSwitch
        self.primarySlotLabel = primarySlot
        self.primaryPickerButton = primaryPicker
        self.partnerDividerRow = partnerDivider
        self.partnerRow = partnerRowView
        self.partnerSlotLabel = partnerSlot
        self.partnerPickerButton = partnerPicker
        self.launchAtLoginTitleLabel = launchTitle
        self.launchAtLoginDescLabel = launchDesc
        self.launchAtLoginSwitch = launchToggle
        self.menuBarTipTitleLabel = menuBarTitle
        self.menuBarTipBodyLabel = menuBarBody
        self.gestureFootnoteLabel = footnote
        self.startButton = startBtn
        self.panel = win
        return win
    }

    private func makeSlotLabel() -> NSTextField {
        let label = NSTextField(labelWithString: "")
        label.font = .systemFont(ofSize: 12.5, weight: .medium)
        label.textColor = NSColor(calibratedWhite: 1.0, alpha: 0.84)
        label.lineBreakMode = .byTruncatingTail
        label.maximumNumberOfLines = 1
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func makePickerRow(
        slotLabel: NSTextField,
        pickerButton: WelcomeCatPickerButton
    ) -> NSView {
        let row = NSView()
        row.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(slotLabel)
        row.addSubview(pickerButton)

        NSLayoutConstraint.activate([
            row.widthAnchor.constraint(equalToConstant: Self.innerContentWidth),
            row.heightAnchor.constraint(equalToConstant: 42),

            slotLabel.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            slotLabel.trailingAnchor.constraint(lessThanOrEqualTo: pickerButton.leadingAnchor, constant: -10),
            slotLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),

            pickerButton.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -10),
            pickerButton.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            pickerButton.widthAnchor.constraint(equalToConstant: 210)
        ])
        return row
    }

    private func refreshCopy() {
        let isDuo = settings.duoMode

        titleLabel?.stringValue = L10n.welcomeGuideTitle
        subtitleLabel?.stringValue = L10n.welcomeGuideSubtitle

        modeSwitch?.isDuoSelected = isDuo
        modeSwitch?.setTitles(solo: L10n.welcomeModeSoloTitle, duo: L10n.welcomeModeDuoTitle)

        primarySlotLabel?.stringValue = isDuo
            ? L10n.welcomeDuoLeftSlotLabel
            : L10n.welcomeSoloCatSlotLabel
        primaryPickerButton?.setCatTitle(L10n.buddyName(settings.coatTheme))

        partnerDividerRow?.isHidden = !isDuo
        partnerRow?.isHidden = !isDuo
        partnerSlotLabel?.stringValue = L10n.welcomeDuoRightSlotLabel
        partnerPickerButton?.setCatTitle(L10n.buddyName(settings.partnerCoatTheme))

        launchAtLoginTitleLabel?.stringValue = L10n.welcomeLaunchAtLoginTitle
        let autoStartOn = LaunchAtLoginManager.isEnabled
        launchAtLoginSwitch?.state = autoStartOn ? .on : .off
        launchAtLoginDescLabel?.stringValue = (autoStartOn && LaunchAtLoginManager.requiresSystemApproval)
            ? L10n.welcomeLaunchAtLoginNeedsApproval
            : L10n.welcomeLaunchAtLoginDesc

        menuBarTipTitleLabel?.stringValue = L10n.welcomeAccessoriesTipTitle
        menuBarTipBodyLabel?.stringValue = L10n.welcomeAccessoriesTipBody

        gestureFootnoteLabel?.stringValue = L10n.welcomeGestureFootnote
        startButton?.setStyledTitle(L10n.welcomeActionStart)
    }

    private func resizePanelToFitContent(animated: Bool) {
        guard let win = panel, let contentView = win.contentView else { return }
        contentView.layoutSubtreeIfNeeded()
        let fittedHeight = ceil(max(320, contentView.fittingSize.height))
        let targetSize = NSSize(width: Self.panelWidth, height: fittedHeight)

        var frame = win.frame
        if abs(frame.size.width - targetSize.width) < 0.5 && abs(frame.size.height - targetSize.height) < 0.5 {
            return
        }

        let oldMaxY = frame.maxY
        frame.size = targetSize
        frame.origin.y = oldMaxY - targetSize.height

        if let visible = (win.screen ?? NSScreen.main ?? NSScreen.screens.first)?.visibleFrame {
            if frame.minY < visible.minY + 12 {
                frame.origin.y = visible.minY + 12
            }
            if frame.maxY > visible.maxY - 12 {
                frame.origin.y = visible.maxY - targetSize.height - 12
            }
        }

        if animated && win.isVisible {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.16
                ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                win.animator().setFrame(frame, display: true)
            }
        } else {
            win.setFrame(frame, display: true)
        }
    }

    private func positionOnActiveScreen(_ win: NSPanel, avoidingFrame: NSRect?) {
        let screen = NSScreen.main ?? NSScreen.screens.first
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let size = win.frame.size
        var origin = CGPoint(
            x: visible.midX - size.width * 0.5,
            y: visible.minY + (visible.height - size.height) * 0.48
        )

        if let avoid = avoidingFrame {
            let proposed = NSRect(origin: origin, size: size)
            if proposed.intersects(avoid.insetBy(dx: -12, dy: -12)) {
                let aboveY = avoid.maxY + 18
                if aboveY + size.height <= visible.maxY - 12 {
                    origin.y = aboveY
                } else {
                    origin.y = max(visible.minY + 16, visible.maxY - size.height - 24)
                }
            }
        }

        origin.x = max(visible.minX + 12, min(visible.maxX - size.width - 12, origin.x))
        origin.y = max(visible.minY + 12, min(visible.maxY - size.height - 12, origin.y))
        win.setFrameOrigin(origin)
    }

    private func dismissPanel(markShown: Bool, notifyChanged: Bool) {
        if markShown {
            settings.hasShownWelcomeGuide = true
        }
        guard let win = panel else {
            if notifyChanged { onChanged?() }
            return
        }
        guard win.isVisible, !isAnimatingOut else {
            if notifyChanged { onChanged?() }
            return
        }
        isAnimatingOut = true
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.16
            win.animator().alphaValue = 0.0
        }, completionHandler: { [weak self] in
            guard let self else { return }
            win.orderOut(nil)
            self.isAnimatingOut = false
            if notifyChanged {
                self.onChanged?()
            }
        })
    }

    private func selectMode(duo: Bool) {
        settings.duoMode = duo
        refreshCopy()
        resizePanelToFitContent(animated: true)
        onChanged?()
    }

    private func presentCoatMenu(forPartner: Bool, anchorView: NSView) {
        let menu = NSMenu()
        menu.minimumWidth = max(210, anchorView.bounds.width)
        let selectedCoat = forPartner ? settings.partnerCoatTheme : settings.coatTheme
        let action = forPartner ? #selector(selectPartnerCoat(_:)) : #selector(selectPrimaryCoat(_:))

        for coat in Self.featuredCoats {
            let item = NSMenuItem(
                title: L10n.buddyName(coat),
                action: action,
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = coat.rawValue
            item.state = (selectedCoat == coat) ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        for coat in Self.classicCoats {
            let item = NSMenuItem(
                title: L10n.buddyName(coat),
                action: action,
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = coat.rawValue
            item.state = (selectedCoat == coat) ? .on : .off
            menu.addItem(item)
        }

        let anchor = NSPoint(x: 0, y: -4)
        menu.popUp(positioning: nil, at: anchor, in: anchorView)
    }

    @objc private func selectPrimaryCoat(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let coat = CatCoatTheme(rawValue: raw) else { return }
        settings.coatTheme = coat
        settings.eyeTheme = coat.defaultEyeTheme
        primaryPickerButton?.setCatTitle(L10n.buddyName(coat))
        onChanged?()
    }

    @objc private func selectPartnerCoat(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let coat = CatCoatTheme(rawValue: raw) else { return }
        settings.partnerCoatTheme = coat
        settings.partnerEyeTheme = coat.defaultEyeTheme
        partnerPickerButton?.setCatTitle(L10n.buddyName(coat))
        onChanged?()
    }

    @objc private func launchAtLoginToggled(_ sender: NSSwitch) {
        let enable = (sender.state == .on)
        _ = LaunchAtLoginManager.setEnabled(enable, openSettingsIfApprovalNeeded: enable)
        let actualOn = LaunchAtLoginManager.isEnabled
        sender.state = actualOn ? .on : .off
        launchAtLoginDescLabel?.stringValue = (actualOn && LaunchAtLoginManager.requiresSystemApproval)
            ? L10n.welcomeLaunchAtLoginNeedsApproval
            : L10n.welcomeLaunchAtLoginDesc
        onChanged?()
    }

    @objc private func startTapped() {
        dismissPanel(markShown: true, notifyChanged: true)
    }

    @objc private func closeTapped() {
        dismissPanel(markShown: true, notifyChanged: false)
    }
}
