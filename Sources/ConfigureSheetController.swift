import Cocoa

final class ConfigureSheetController: NSObject {
    private let settings: SaverSettings
    private let onApply: () -> Void

    private lazy var panel: NSPanel = {
        let p = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 470, height: 550),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        p.title = "PastelGarden Settings"
        p.isFloatingPanel = false
        buildUI(in: p)
        return p
    }()

    private var palettePopup: NSPopUpButton!
    private var kindCheckboxes: [ArtKind: NSButton] = [:]
    private var densitySegmented: NSSegmentedControl!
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
        stack.spacing = 13
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 22),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -22),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: content.bottomAnchor, constant: -18)
        ])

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

        // Art Styles Checkboxes (2-column grid)
        let stylesGrid = NSGridView()
        stylesGrid.rowSpacing = 6
        stylesGrid.columnSpacing = 18
        let allKinds = ArtKind.allCases
        var rows: [[NSView]] = []
        for idx in stride(from: 0, to: allKinds.count, by: 2) {
            var rowViews: [NSView] = []
            for offset in 0..<2 where idx + offset < allKinds.count {
                let kind = allKinds[idx + offset]
                let cb = NSButton(checkboxWithTitle: kind.displayName, target: self, action: #selector(kindCheckboxToggled(_:)))
                kindCheckboxes[kind] = cb
                rowViews.append(cb)
            }
            rows.append(rowViews)
        }
        for r in rows {
            stylesGrid.addRow(with: r)
        }
        stack.addArrangedSubview(makeLabeledRow(title: "Art Styles:", control: stylesGrid, alignTop: true))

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

        // Toggles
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

    private func makeLabeledRow(title: String, control: NSView, alignTop: Bool = false) -> NSStackView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.alignment = alignTop ? .top : .centerY
        row.spacing = 10
        let label = NSTextField(labelWithString: title)
        label.alignment = .right
        label.widthAnchor.constraint(equalToConstant: 115).isActive = true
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
        label.widthAnchor.constraint(equalToConstant: 115).isActive = true
        slider.widthAnchor.constraint(greaterThanOrEqualToConstant: 210).isActive = true
        row.addArrangedSubview(label)
        row.addArrangedSubview(slider)
        row.addArrangedSubview(valueLabel)
        return row
    }

    private func syncFromSettings() {
        let pIndex = PastelPaletteID.allCases.firstIndex(of: settings.paletteID) ?? 0
        palettePopup.selectItem(at: pIndex)

        let dIndex = ArtDensity.allCases.firstIndex(of: settings.density) ?? 1
        densitySegmented.selectedSegment = dIndex

        let enabled = settings.enabledKinds
        for (kind, cb) in kindCheckboxes {
            cb.state = enabled.contains(kind) ? .on : .off
        }

        speedSlider.doubleValue = settings.growthSpeed
        holdSlider.doubleValue = settings.holdDuration
        fontSlider.doubleValue = settings.fontSize
        shimmerCheckbox.state = settings.shimmerEnabled ? .on : .off
        updateSliderLabels()
    }

    @objc private func kindCheckboxToggled(_ sender: NSButton) {
        // Ensure at least one art style stays enabled
        let anyOn = kindCheckboxes.values.contains { $0.state == .on }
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
        for cb in kindCheckboxes.values {
            cb.state = .on
        }
    }

    @objc private func cancelTapped() {
        dismissSheet()
    }

    @objc private func saveTapped() {
        if let raw = palettePopup.selectedItem?.representedObject as? String,
           let pid = PastelPaletteID(rawValue: raw) {
            settings.paletteID = pid
        }
        let dIdx = densitySegmented.selectedSegment
        if dIdx >= 0 && dIdx < ArtDensity.allCases.count {
            settings.density = ArtDensity.allCases[dIdx]
        }

        let selectedKinds = Set(kindCheckboxes.compactMap { $0.value.state == .on ? $0.key : nil })
        settings.enabledKinds = selectedKinds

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
