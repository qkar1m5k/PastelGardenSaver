import Cocoa

final class ConfigureSheetController: NSObject {
    private let settings: SaverSettings
    private let onApply: () -> Void

    private lazy var panel: NSPanel = {
        let p = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 510, height: 630),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        p.title = "PastelGarden Settings"
        p.isFloatingPanel = false
        buildUI(in: p)
        return p
    }()

    private var newYearModeCheckbox: NSButton!
    private var snowflakesCheckbox: NSButton!
    private var palettePopup: NSPopUpButton!
    private var densitySegmented: NSSegmentedControl!
    private var styleGroupSegmented: NSSegmentedControl!
    private var classicGrid: NSGridView!
    private var newYearGrid: NSGridView!
    private var kindCheckboxes: [ArtKind: NSButton] = [:]
    private var speedSlider: NSSlider!
    private var speedLabel: NSTextField!
    private var holdSlider: NSSlider!
    private var holdLabel: NSTextField!
    private var fontSlider: NSSlider!
    private var fontLabel: NSTextField!
    private var shimmerCheckbox: NSButton!

    init(settings: SaverSettings, onApply: @escaping () -> Void) {
        self.settings = settings
        self.onApply = onApply
        super.init()
    }

    var window: NSWindow {
        let p = panel
        syncFromSettings()
        return p
    }

    private func buildUI(in window: NSPanel) {
        let content = NSView(frame: window.contentRect(forFrameRect: window.frame))
        window.contentView = content

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 22),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -22),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: content.bottomAnchor, constant: -16)
        ])

        // New Year & Snowflakes Toggles
        newYearModeCheckbox = NSButton(
            checkboxWithTitle: "New Year Mode — Enable 15 holiday artworks",
            target: self,
            action: #selector(newYearModeToggled)
        )
        snowflakesCheckbox = NSButton(
            checkboxWithTitle: "Add falling snowflakes onto artworks",
            target: nil,
            action: nil
        )
        let holidayStack = NSStackView(views: [newYearModeCheckbox, snowflakesCheckbox])
        holidayStack.orientation = .vertical
        holidayStack.alignment = .leading
        holidayStack.spacing = 6
        stack.addArrangedSubview(makeLabeledRow(title: "New Year:", control: holidayStack, alignTop: true))

        // Palette
        palettePopup = NSPopUpButton(frame: .zero, pullsDown: false)
        for p in PastelPaletteID.allCases {
            palettePopup.addItem(withTitle: p.displayName)
            palettePopup.lastItem?.representedObject = p.rawValue
        }
        stack.addArrangedSubview(makeLabeledRow(title: "Color Palette:", control: palettePopup))

        // Density
        densitySegmented = NSSegmentedControl(
            labels: ArtDensity.allCases.map { $0.displayName },
            trackingMode: .selectOne,
            target: nil,
            action: nil
        )
        stack.addArrangedSubview(makeLabeledRow(title: "Detail Density:", control: densitySegmented))

        // Art Styles Group Switcher + 2-column Grids
        styleGroupSegmented = NSSegmentedControl(
            labels: ["New Year (15)", "Classic (14)"],
            trackingMode: .selectOne,
            target: self,
            action: #selector(styleGroupChanged)
        )
        newYearGrid = buildCheckboxGrid(for: ArtKind.newYearCases)
        classicGrid = buildCheckboxGrid(for: ArtKind.classicCases)

        let stylesContainer = NSStackView(views: [styleGroupSegmented, newYearGrid, classicGrid])
        stylesContainer.orientation = .vertical
        stylesContainer.alignment = .leading
        stylesContainer.spacing = 8
        stack.addArrangedSubview(makeLabeledRow(title: "Art Styles:", control: stylesContainer, alignTop: true))

        // Growth Speed
        speedSlider = NSSlider(value: 1.0, minValue: 0.4, maxValue: 2.5, target: self, action: #selector(sliderChanged))
        speedLabel = NSTextField(labelWithString: "1.0x")
        speedLabel.alignment = .right
        speedLabel.widthAnchor.constraint(equalToConstant: 48).isActive = true
        stack.addArrangedSubview(makeSliderRow(title: "Growth Speed:", slider: speedSlider, valueLabel: speedLabel))

        // Hold Duration
        holdSlider = NSSlider(value: 5.0, minValue: 2.0, maxValue: 15.0, target: self, action: #selector(sliderChanged))
        holdLabel = NSTextField(labelWithString: "5.0s")
        holdLabel.alignment = .right
        holdLabel.widthAnchor.constraint(equalToConstant: 48).isActive = true
        stack.addArrangedSubview(makeSliderRow(title: "Bloom Pause:", slider: holdSlider, valueLabel: holdLabel))

        // Font Size
        fontSlider = NSSlider(value: 15.0, minValue: 11.0, maxValue: 24.0, target: self, action: #selector(sliderChanged))
        fontLabel = NSTextField(labelWithString: "15 pt")
        fontLabel.alignment = .right
        fontLabel.widthAnchor.constraint(equalToConstant: 48).isActive = true
        stack.addArrangedSubview(makeSliderRow(title: "ASCII Scale:", slider: fontSlider, valueLabel: fontLabel))

        // Shimmer Toggle
        shimmerCheckbox = NSButton(checkboxWithTitle: "Soft pastel shimmer while blooming", target: nil, action: nil)
        stack.addArrangedSubview(shimmerCheckbox)

        // Buttons
        let buttonRow = NSStackView()
        buttonRow.orientation = .horizontal
        buttonRow.spacing = 10

        let resetBtn = NSButton(title: "Reset Defaults", target: self, action: #selector(resetTapped))
        let allStylesBtn = NSButton(title: "All Styles", target: self, action: #selector(selectAllStylesTapped))

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let cancelBtn = NSButton(title: "Cancel", target: self, action: #selector(cancelTapped))
        cancelBtn.keyEquivalent = "\u{1b}"

        let okBtn = NSButton(title: "Save", target: self, action: #selector(saveTapped))
        okBtn.keyEquivalent = "\r"

        buttonRow.addArrangedSubview(resetBtn)
        buttonRow.addArrangedSubview(allStylesBtn)
        buttonRow.addArrangedSubview(spacer)
        buttonRow.addArrangedSubview(cancelBtn)
        buttonRow.addArrangedSubview(okBtn)
        stack.addArrangedSubview(buttonRow)
        buttonRow.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
    }

    private func buildCheckboxGrid(for kinds: [ArtKind]) -> NSGridView {
        let grid = NSGridView()
        grid.rowSpacing = 5
        grid.columnSpacing = 16
        for idx in stride(from: 0, to: kinds.count, by: 2) {
            var rowViews: [NSView] = []
            for offset in 0..<2 where idx + offset < kinds.count {
                let kind = kinds[idx + offset]
                let cb = NSButton(checkboxWithTitle: kind.displayName, target: self, action: #selector(kindCheckboxToggled(_:)))
                kindCheckboxes[kind] = cb
                rowViews.append(cb)
            }
            grid.addRow(with: rowViews)
        }
        return grid
    }

    private func makeLabeledRow(title: String, control: NSView, alignTop: Bool = false) -> NSStackView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.alignment = alignTop ? .top : .centerY
        row.spacing = 10
        let label = NSTextField(labelWithString: title)
        label.alignment = .right
        label.widthAnchor.constraint(equalToConstant: 110).isActive = true
        row.addArrangedSubview(label)
        row.addArrangedSubview(control)
        return row
    }

    private func makeSliderRow(title: String, slider: NSSlider, valueLabel: NSTextField) -> NSStackView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 10
        let label = NSTextField(labelWithString: title)
        label.alignment = .right
        label.widthAnchor.constraint(equalToConstant: 110).isActive = true
        slider.widthAnchor.constraint(greaterThanOrEqualToConstant: 230).isActive = true
        row.addArrangedSubview(label)
        row.addArrangedSubview(slider)
        row.addArrangedSubview(valueLabel)
        return row
    }

    private func syncFromSettings() {
        newYearModeCheckbox.state = settings.newYearMode ? .on : .off
        snowflakesCheckbox.state = settings.snowflakesEnabled ? .on : .off

        let pIndex = PastelPaletteID.allCases.firstIndex(of: settings.paletteID) ?? 0
        palettePopup.selectItem(at: pIndex)

        let dIndex = ArtDensity.allCases.firstIndex(of: settings.density) ?? 1
        densitySegmented.selectedSegment = dIndex

        let enabledClassic = settings.enabledKinds
        let enabledNewYear = settings.enabledNewYearKinds
        for (kind, cb) in kindCheckboxes {
            let activeSet = kind.isNewYear ? enabledNewYear : enabledClassic
            cb.state = activeSet.contains(kind) ? .on : .off
        }

        styleGroupSegmented.selectedSegment = settings.newYearMode ? 0 : 1
        updateVisibleStyleGrid()

        speedSlider.doubleValue = settings.growthSpeed
        holdSlider.doubleValue = settings.holdDuration
        fontSlider.doubleValue = settings.fontSize
        shimmerCheckbox.state = settings.shimmerEnabled ? .on : .off
        updateSliderLabels()
    }

    private func updateVisibleStyleGrid() {
        let showNewYear = (styleGroupSegmented.selectedSegment == 0)
        newYearGrid.isHidden = !showNewYear
        classicGrid.isHidden = showNewYear
    }

    @objc private func newYearModeToggled() {
        styleGroupSegmented.selectedSegment = (newYearModeCheckbox.state == .on) ? 0 : 1
        updateVisibleStyleGrid()
    }

    @objc private func styleGroupChanged() {
        updateVisibleStyleGrid()
    }

    @objc private func kindCheckboxToggled(_ sender: NSButton) {
        guard let toggledKind = kindCheckboxes.first(where: { $0.value === sender })?.key else { return }
        let groupKinds = toggledKind.isNewYear ? ArtKind.newYearCases : ArtKind.classicCases
        let anyOn = groupKinds.contains { kindCheckboxes[$0]?.state == .on }
        if !anyOn {
            sender.state = .on
        }
    }

    @objc private func sliderChanged() {
        updateSliderLabels()
    }

    private func updateSliderLabels() {
        speedLabel.stringValue = String(format: "%.1fx", speedSlider.doubleValue)
        holdLabel.stringValue = String(format: "%.1fs", holdSlider.doubleValue)
        fontLabel.stringValue = String(format: "%.0f pt", fontSlider.doubleValue)
    }

    @objc private func resetTapped() {
        settings.resetToDefaults()
        syncFromSettings()
    }

    @objc private func selectAllStylesTapped() {
        let targetKinds = (styleGroupSegmented.selectedSegment == 0) ? ArtKind.newYearCases : ArtKind.classicCases
        for kind in targetKinds {
            kindCheckboxes[kind]?.state = .on
        }
    }

    @objc private func cancelTapped() {
        dismissSheet()
    }

    @objc private func saveTapped() {
        settings.newYearMode = (newYearModeCheckbox.state == .on)
        settings.snowflakesEnabled = (snowflakesCheckbox.state == .on)

        if let raw = palettePopup.selectedItem?.representedObject as? String,
           let pid = PastelPaletteID(rawValue: raw) {
            settings.paletteID = pid
        }
        let dIdx = densitySegmented.selectedSegment
        if dIdx >= 0 && dIdx < ArtDensity.allCases.count {
            settings.density = ArtDensity.allCases[dIdx]
        }

        let selectedClassic = Set(ArtKind.classicCases.filter { kindCheckboxes[$0]?.state == .on })
        let selectedNewYear = Set(ArtKind.newYearCases.filter { kindCheckboxes[$0]?.state == .on })
        settings.enabledKinds = selectedClassic
        settings.enabledNewYearKinds = selectedNewYear

        settings.growthSpeed = speedSlider.doubleValue
        settings.holdDuration = holdSlider.doubleValue
        settings.fontSize = round(fontSlider.doubleValue)
        settings.shimmerEnabled = (shimmerCheckbox.state == .on)

        onApply()
        dismissSheet()
    }

    private func dismissSheet() {
        if let parent = panel.sheetParent {
            parent.endSheet(panel)
        } else {
            panel.close()
        }
    }
}
