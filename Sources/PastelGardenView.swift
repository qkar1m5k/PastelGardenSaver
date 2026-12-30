import Cocoa
import ScreenSaver

@objc(PastelGardenView)
final class PastelGardenView: ScreenSaverView {
    private enum LifecyclePhase {
        case seed
        case growing
        case blooming
        case shrinking
    }

    private let settings = SaverSettings()
    private let generator = ASCIIGenerator()
    private var configureController: ConfigureSheetController?

    private var phase: LifecyclePhase = .seed
    private var phaseTime: TimeInterval = 0
    private var totalTime: TimeInterval = 0
    private var lastTick: TimeInterval = ProcessInfo.processInfo.systemUptime

    private var currentPalette: PastelPalette = PastelPalette.palette(for: .matchaSakura)
    private var nextPalette: PastelPalette = PastelPalette.palette(for: .matchaSakura)
    private var cycleIndex: Int = 0

    private struct SnowParticle {
        var col: Double
        var row: Double
        var speed: Double
        var swayPhase: Double
        var swayAmplitude: Double
        var character: Character
        var alpha: Double
        var isAccent: Bool
    }

    private var artwork: ASCIIArtwork?
    private var snowParticles: [SnowParticle] = []
    private var cellWidth: CGFloat = 10
    private var cellHeight: CGFloat = 18
    private var gridCols: Int = 80
    private var gridRows: Int = 40
    private var renderFont: NSFont = NSFont.monospacedSystemFont(ofSize: 15, weight: .regular)

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        animationTimeInterval = 1.0 / 30.0
        wantsLayer = true
        applySettingsAndReset(immediate: true)
    }

    override var hasConfigureSheet: Bool {
        true
    }

    override var configureSheet: NSWindow? {
        if configureController == nil {
            configureController = ConfigureSheetController(settings: settings) { [weak self] in
                self?.applySettingsAndReset(immediate: true)
            }
        }
        return configureController?.window
    }

    override func startAnimation() {
        super.startAnimation()
        lastTick = ProcessInfo.processInfo.systemUptime
    }

    override func stopAnimation() {
        super.stopAnimation()
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        recomputeGridMetrics()
    }

    private func applySettingsAndReset(immediate: Bool) {
        let baseSize = CGFloat(settings.fontSize)
        let effectiveSize = isPreview ? max(8.0, baseSize * 0.55) : baseSize
        renderFont = NSFont(name: "SFMono-Regular", size: effectiveSize)
            ?? NSFont(name: "Menlo-Regular", size: effectiveSize)
            ?? NSFont.monospacedSystemFont(ofSize: effectiveSize, weight: .regular)

        let sample = NSAttributedString(string: "W", attributes: [.font: renderFont]).size()
        cellWidth = max(6, ceil(sample.width * 1.06))
        cellHeight = max(10, ceil(sample.height * 1.12))

        recomputeGridMetrics()
        selectInitialPalette()
        rebuildSnowParticles()

        if immediate {
            startNewCycle()
        }
    }

    private func recomputeGridMetrics() {
        guard bounds.width > 0, bounds.height > 0 else { return }
        let newCols = max(32, Int(bounds.width / cellWidth))
        let newRows = max(18, Int(bounds.height / cellHeight))
        if newCols != gridCols || newRows != gridRows {
            gridCols = newCols
            gridRows = newRows
            rebuildSnowParticles()
            if artwork != nil {
                startNewCycle()
            }
        }
    }

    private func rebuildSnowParticles() {
        guard settings.snowflakesEnabled else {
            snowParticles = []
            return
        }
        let area = gridCols * gridRows
        let baseCount = max(14, Int(Double(area) / 95.0 * settings.density.multiplier))
        let count = isPreview ? max(10, baseCount / 2) : min(140, baseCount)
        let chars: [Character] = ["❅", "❆", "✻", "✽", "·", "°", "*"]
        snowParticles = (0..<count).map { idx in
            SnowParticle(
                col: Double.random(in: 0..<Double(max(1, gridCols))),
                row: Double.random(in: 0..<Double(max(1, gridRows))),
                speed: Double.random(in: 1.4...3.6),
                swayPhase: Double.random(in: 0...(2 * .pi)),
                swayAmplitude: Double.random(in: 0.35...1.15),
                character: chars[idx % chars.count],
                alpha: Double.random(in: 0.32...0.85),
                isAccent: idx % 4 == 0
            )
        }
    }

    private func selectInitialPalette() {
        if settings.paletteID == .cycleAll {
            let all = PastelPaletteID.concretePalettes
            cycleIndex = Int.random(in: 0..<all.count)
            currentPalette = PastelPalette.palette(for: all[cycleIndex])
            nextPalette = currentPalette
        } else {
            currentPalette = PastelPalette.palette(for: settings.paletteID)
            nextPalette = currentPalette
        }
    }

    private func advancePaletteIfCycling() {
        if settings.paletteID == .cycleAll {
            let all = PastelPaletteID.concretePalettes
            cycleIndex = (cycleIndex + 1) % all.count
            nextPalette = PastelPalette.palette(for: all[cycleIndex])
        } else {
            let fixed = PastelPalette.palette(for: settings.paletteID)
            currentPalette = fixed
            nextPalette = fixed
        }
    }

    private func startNewCycle() {
        currentPalette = nextPalette
        artwork = generator.generateRandom(
            cols: gridCols,
            rows: gridRows,
            enabledKinds: settings.activeEnabledKinds,
            density: settings.density
        )
        phase = .seed
        phaseTime = 0
        advancePaletteIfCycling()
    }

    override func animateOneFrame() {
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(0.1, max(0.001, now - lastTick))
        lastTick = now

        phaseTime += dt
        totalTime += dt

        let speed = settings.growthSpeed
        let seedDuration = 0.85 / speed
        let growDuration = 4.2 / speed
        let bloomDuration = settings.holdDuration
        let shrinkDuration = 2.6 / speed

        switch phase {
        case .seed:
            if phaseTime >= seedDuration {
                phase = .growing
                phaseTime = 0
            }
        case .growing:
            if phaseTime >= growDuration {
                phase = .blooming
                phaseTime = 0
            }
        case .blooming:
            if phaseTime >= bloomDuration {
                phase = .shrinking
                phaseTime = 0
            }
        case .shrinking:
            if phaseTime >= shrinkDuration {
                startNewCycle()
            }
        }

        updateSnowParticles(dt: dt)
        needsDisplay = true
    }

    private func updateSnowParticles(dt: TimeInterval) {
        guard settings.snowflakesEnabled, !snowParticles.isEmpty else { return }
        let maxCols = Double(max(1, gridCols))
        let maxRows = Double(max(1, gridRows))
        for idx in snowParticles.indices {
            snowParticles[idx].row += snowParticles[idx].speed * dt
            if snowParticles[idx].row >= maxRows {
                snowParticles[idx].row -= maxRows
                snowParticles[idx].col = Double.random(in: 0..<maxCols)
            }
        }
    }

    override func draw(_ rect: NSRect) {
        let bgColor: NSColor
        if phase == .shrinking {
            let shrinkDuration = 2.6 / settings.growthSpeed
            let t = min(1.0, phaseTime / shrinkDuration)
            bgColor = PastelPalette.lerp(currentPalette.background, nextPalette.background, t: t)
        } else {
            bgColor = currentPalette.background
        }
        bgColor.setFill()
        rect.fill()

        guard let artwork = artwork else { return }

        let totalGridW = CGFloat(gridCols) * cellWidth
        let totalGridH = CGFloat(gridRows) * cellHeight
        let originX = (bounds.width - totalGridW) * 0.5
        let originY = (bounds.height - totalGridH) * 0.5

        func pointForGrid(col: CGFloat, row: CGFloat) -> NSPoint {
            let x = originX + col * cellWidth
            // Flip Y so row 0 is at the top of the screen
            let y = originY + (CGFloat(gridRows - 1) - row) * cellHeight
            return NSPoint(x: x, y: y)
        }

        let seedPoint = pointForGrid(col: CGFloat(artwork.seedCol), row: CGFloat(artwork.seedRow))
        let speed = settings.growthSpeed

        switch phase {
        case .seed:
            let seedDuration = 0.85 / speed
            let progress = min(1.0, phaseTime / seedDuration)
            drawSeed(at: seedPoint, progress: progress, shrinking: false)

        case .growing:
            let growDuration = 4.2 / speed
            let progress = min(1.0, phaseTime / growDuration)
            drawSeed(at: seedPoint, progress: 1.0 - progress * 0.5, shrinking: false)

            for cell in artwork.cells {
                let startAt = cell.depth * 0.82
                let span = 0.18
                let local = max(0.0, min(1.0, (progress - startAt) / span))
                if local <= 0.001 { continue }

                let eased = easeOutCubic(local)
                let targetPt = pointForGrid(col: CGFloat(cell.col), row: CGFloat(cell.row))
                let pull = 1.0 - eased
                let drawX = targetPt.x + (seedPoint.x - targetPt.x) * CGFloat(pull * 0.18)
                let drawY = targetPt.y + (seedPoint.y - targetPt.y) * CGFloat(pull * 0.18)

                let baseColor = currentPalette.color(for: cell.role, depth: cell.depth)
                let color = baseColor.withAlphaComponent(CGFloat(eased))
                drawChar(cell.character, at: NSPoint(x: drawX, y: drawY), color: color)
            }

        case .blooming:
            for cell in artwork.cells {
                let pt = pointForGrid(col: CGFloat(cell.col), row: CGFloat(cell.row))
                let shimmer: Double
                if settings.shimmerEnabled && (cell.role == .petalPrimary || cell.role == .petalSecondary || cell.role == .accent) {
                    shimmer = sin(totalTime * 1.6 + cell.shimmerPhase) * 0.28
                } else {
                    shimmer = 0.0
                }
                let color = currentPalette.color(for: cell.role, depth: cell.depth, shimmer: shimmer)
                drawChar(cell.character, at: pt, color: color)
            }

        case .shrinking:
            let shrinkDuration = 2.6 / speed
            let progress = min(1.0, phaseTime / shrinkDuration)

            for cell in artwork.cells {
                // Outermost cells (depth ~ 1.0) retract first, inner cells last
                let startAt = (1.0 - cell.depth) * 0.65
                let span = 0.35
                let local = max(0.0, min(1.0, (progress - startAt) / span))

                let targetPt = pointForGrid(col: CGFloat(cell.col), row: CGFloat(cell.row))
                let drawPt: NSPoint
                let alpha: Double

                if local <= 0.001 {
                    drawPt = targetPt
                    alpha = 1.0
                } else {
                    let eased = easeInOutCubic(local)
                    let dx = seedPoint.x - targetPt.x
                    let dy = seedPoint.y - targetPt.y
                    drawPt = NSPoint(
                        x: targetPt.x + dx * CGFloat(eased),
                        y: targetPt.y + dy * CGFloat(eased)
                    )
                    alpha = max(0.0, 1.0 - eased * 0.95)
                }

                if alpha > 0.01 {
                    let color = currentPalette.color(for: cell.role, depth: cell.depth).withAlphaComponent(CGFloat(alpha))
                    drawChar(cell.character, at: drawPt, color: color)
                }
            }

            // Emergent seed waiting at the core as everything pulls back in
            if progress > 0.35 {
                let seedFade = min(1.0, (progress - 0.35) / 0.65)
                drawSeed(at: seedPoint, progress: seedFade, shrinking: true)
            }
        }

        if settings.snowflakesEnabled {
            drawSnowParticles(originX: originX, originY: originY)
        }
    }

    private func drawSnowParticles(originX: CGFloat, originY: CGFloat) {
        let maxRow = CGFloat(gridRows - 1)
        let baseTint = PastelPalette.lerp(currentPalette.petalSecondary, currentPalette.accent, t: 0.45)
        let frostTint = PastelPalette.lerp(baseTint, NSColor.white, t: 0.35)

        for flake in snowParticles {
            let swayCol = flake.col + sin(totalTime * 1.1 + flake.swayPhase) * flake.swayAmplitude
            let wrappedCol = swayCol.truncatingRemainder(dividingBy: Double(gridCols))
            let col = wrappedCol < 0 ? wrappedCol + Double(gridCols) : wrappedCol

            // Soft edge fade near top and bottom so flakes never pop abruptly
            let edgeFadeTop = min(1.0, flake.row / 2.5)
            let edgeFadeBottom = min(1.0, (Double(gridRows) - flake.row) / 2.5)
            let alpha = flake.alpha * max(0.0, min(edgeFadeTop, edgeFadeBottom))
            if alpha <= 0.02 { continue }

            let x = originX + CGFloat(col) * cellWidth
            let y = originY + (maxRow - CGFloat(flake.row)) * cellHeight
            let color = (flake.isAccent ? currentPalette.accent : frostTint).withAlphaComponent(CGFloat(alpha))
            drawChar(flake.character, at: NSPoint(x: x, y: y), color: color)
        }
    }

    private func drawSeed(at point: NSPoint, progress: Double, shrinking: Bool) {
        let pulse = 0.65 + 0.35 * sin(totalTime * 4.0)
        let color = (shrinking ? PastelPalette.lerp(currentPalette.seedColor, nextPalette.seedColor, t: progress) : currentPalette.seedColor)
            .withAlphaComponent(CGFloat(max(0.15, min(1.0, progress * pulse))))
        let ch: Character = progress < 0.45 ? "·" : (progress < 0.8 ? "◦" : "✦")
        drawChar(ch, at: point, color: color)
    }

    private func drawChar(_ ch: Character, at point: NSPoint, color: NSColor) {
        let str = String(ch) as NSString
        str.draw(at: point, withAttributes: [
            .font: renderFont,
            .foregroundColor: color
        ])
    }

    private func easeOutCubic(_ x: Double) -> Double {
        let inv = 1.0 - x
        return 1.0 - inv * inv * inv
    }

    private func easeInOutCubic(_ x: Double) -> Double {
        if x < 0.5 {
            return 4.0 * x * x * x
        } else {
            let f = -2.0 * x + 2.0
            return 1.0 - (f * f * f) / 2.0
        }
    }
}
