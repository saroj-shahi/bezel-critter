import XCTest
@testable import BezelCritter

final class CritterStateMachineTests: XCTestCase {
    private func makeNotchedAnchor() -> NotchAnchor {
        NotchGeometry.computeAnchor(
            screenFrame: CGRect(x: 0, y: 0, width: 1512, height: 982),
            safeAreaTop: 37,
            auxLeft: CGRect(x: 0, y: 945, width: 656, height: 37),
            auxRight: CGRect(x: 856, y: 945, width: 656, height: 37)
        )
    }

    func testHardwareNotchGeometry() {
        let anchor = makeNotchedAnchor()
        XCTAssertTrue(anchor.hasHardwareNotch)
        XCTAssertEqual(anchor.notchRectInScreen.width, 200, accuracy: 0.5)
        XCTAssertEqual(anchor.notchRectInScreen.height, 37, accuracy: 0.5)
        XCTAssertEqual(anchor.notchRectInScreen.midX, 756, accuracy: 0.5)
        XCTAssertEqual(anchor.overlayFrameInScreen.maxY, 982, accuracy: 0.5)
    }

    func testFallbackGeometryForNonNotchedScreen() {
        let anchor = NotchGeometry.computeAnchor(
            screenFrame: CGRect(x: 0, y: 0, width: 1920, height: 1080),
            safeAreaTop: 0,
            auxLeft: nil,
            auxRight: nil
        )
        XCTAssertFalse(anchor.hasHardwareNotch)
        XCTAssertEqual(anchor.notchRectInScreen.midX, 960, accuracy: 0.5)
        XCTAssertEqual(anchor.overlayFrameInScreen.maxY, 1080, accuracy: 0.5)
    }

    func testSummonAndBoopTriggersCallbackAndParticles() {
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 30)
        var boopedCount = 0
        sm.onBoop = { boopedCount += 1 }

        sm.summonNow()
        XCTAssertTrue(sm.isVisible)

        let didBoop = sm.boop()
        XCTAssertTrue(didBoop)
        XCTAssertEqual(boopedCount, 1)
        XCTAssertFalse(sm.particles.isEmpty)

        if case .booped = sm.state {
            // expected
        } else {
            XCTFail("Expected .booped state, got \(sm.state)")
        }
    }

    func testFastMouseSwipeStartlesCritter() {
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 30)
        sm.summonNow()

        // Step downward a bit so critter is dangling out in the open
        let farCursor = CGPoint(x: 0, y: 0)
        for _ in 0..<25 {
            sm.step(context: CritterUpdateContext(
                deltaTime: 1.0 / 60.0,
                cursorInOverlay: farCursor,
                activeWindowTopInOverlay: nil,
                species: .spider,
                frequency: .occasional,
                shyness: .normal,
                isPaused: false
            ))
        }

        let center = sm.critterCenterInOverlay

        // Simulate a fast swipe right across the critter
        sm.step(context: CritterUpdateContext(
            deltaTime: 1.0 / 60.0,
            cursorInOverlay: CGPoint(x: center.x - 40, y: center.y),
            activeWindowTopInOverlay: nil,
            species: .spider,
            frequency: .occasional,
            shyness: .normal,
            isPaused: false
        ))
        sm.step(context: CritterUpdateContext(
            deltaTime: 1.0 / 60.0,
            cursorInOverlay: CGPoint(x: center.x + 10, y: center.y),
            activeWindowTopInOverlay: nil,
            species: .spider,
            frequency: .occasional,
            shyness: .normal,
            isPaused: false
        ))

        if case .retreating(let startled, _) = sm.state {
            XCTAssertTrue(startled)
        } else {
            XCTFail("Expected .retreating(startled: true), got \(sm.state)")
        }
    }

    func testRetreatReturnsToHidden() {
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 30)
        sm.summonNow()
        sm.startle()

        for _ in 0..<120 {
            sm.step(context: CritterUpdateContext(
                deltaTime: 1.0 / 60.0,
                cursorInOverlay: .zero,
                activeWindowTopInOverlay: nil,
                species: .spider,
                frequency: .occasional,
                shyness: .normal,
                isPaused: false
            ))
        }

        if case .hidden = sm.state {
            XCTAssertEqual(sm.depth, 0, accuracy: 0.01)
        } else {
            XCTFail("Expected .hidden state after retreat, got \(sm.state)")
        }
    }

    func testNotchHangerAndHoveringSpeciesTargets() {
        let anchor = makeNotchedAnchor()

        let batSM = CritterStateMachine(anchor: anchor, initialWait: 30)
        batSM.summonNow(species: .bat)
        if case .descending(let targetDepth, _) = batSM.state {
            XCTAssertLessThanOrEqual(targetDepth, 50)
        } else {
            XCTFail("Expected descending state for bat")
        }

        let mothSM = CritterStateMachine(anchor: anchor, initialWait: 30)
        mothSM.summonNow(species: .moth)
        if case .descending(let targetDepth, _) = mothSM.state {
            XCTAssertGreaterThanOrEqual(targetDepth, 60)
        } else {
            XCTFail("Expected descending state for moth")
        }

        XCTAssertTrue(CritterSpecies.moth.isHovering)
        XCTAssertTrue(CritterSpecies.robot.isHovering)
        XCTAssertTrue(CritterSpecies.deity.isHovering)
        XCTAssertTrue(CritterSpecies.bat.isNotchHanger)
        XCTAssertTrue(CritterSpecies.frog.isGlassClimber)
        XCTAssertTrue(CritterSpecies.gecko.isGlassClimber)
    }

    func testDropReachAndVisitEndedCallback() {
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 30)
        var visitEndedCount = 0
        sm.onVisitEnded = { visitEndedCount += 1 }

        sm.summonNow(species: .spider, dropReach: .peekOnly)
        if case .descending(let targetDepth, _) = sm.state {
            XCTAssertLessThanOrEqual(targetDepth, 40)
        } else {
            XCTFail("Expected descending state with peekOnly reach")
        }

        sm.hideNow()
        for _ in 0..<120 {
            sm.step(context: CritterUpdateContext(
                deltaTime: 1.0 / 60.0,
                cursorInOverlay: .zero,
                activeWindowTopInOverlay: nil,
                species: .spider,
                frequency: .veryRare,
                visitDuration: .brief,
                dropReach: .peekOnly,
                scaleFactor: 0.75,
                shyness: .normal,
                isPaused: false
            ))
        }

        XCTAssertEqual(visitEndedCount, 1)
        if case .hidden(let waitRemaining) = sm.state {
            XCTAssertGreaterThanOrEqual(waitRemaining, 850)
        } else {
            XCTFail("Expected hidden state with long veryRare wait, got \(sm.state)")
        }
    }

    func testSemanticVersionComparison() {
        XCTAssertTrue(AboutAndUpdateController.isVersion("1.1.0", newerThan: "1.0.0"))
        XCTAssertTrue(AboutAndUpdateController.isVersion("2.0.0", newerThan: "1.9.9"))
        XCTAssertTrue(AboutAndUpdateController.isVersion("1.0.1", newerThan: "1.0.0"))
        XCTAssertFalse(AboutAndUpdateController.isVersion("1.0.0", newerThan: "1.0.0"))
        XCTAssertFalse(AboutAndUpdateController.isVersion("0.9.9", newerThan: "1.0.0"))
    }

    func testAdvanceHiddenWaitClampsAndTransitionsToPeeking() {
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 1200)
        XCTAssertTrue(sm.isIdle)
        XCTAssertEqual(sm.hiddenWaitRemaining ?? 0, 1200, accuracy: 0.01)

        // Switching to .playful (max 25s) and advancing by 10s clamps to 25s then subtracts 10s -> 15s remaining.
        let wokeEarly = sm.advanceHiddenWait(by: 10, frequency: .playful)
        XCTAssertFalse(wokeEarly)
        XCTAssertTrue(sm.isIdle)
        XCTAssertEqual(sm.hiddenWaitRemaining ?? 0, 15, accuracy: 0.01)

        // Advancing past remaining wait transitions directly to .peeking.
        let wokeNow = sm.advanceHiddenWait(by: 16, frequency: .playful)
        XCTAssertTrue(wokeNow)
        XCTAssertFalse(sm.isIdle)
        if case .peeking = sm.state {
            // expected
        } else {
            XCTFail("Expected .peeking after hidden wait elapsed, got \(sm.state)")
        }
    }

    @MainActor
    func testCanvasViewSuspendsRenderLoopWhileIdleAndWakesOnSummon() {
        let suiteName = "com.sarojshahi.bezelcritter.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = CritterSettings(defaults: defaults)
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 120)
        let canvas = CritterCanvasView(
            frame: CGRect(origin: .zero, size: anchor.overlayFrameInScreen.size),
            stateMachine: sm,
            settings: settings
        )
        sm.onWakeRequested = { [weak canvas] in
            canvas?.wakeForActivity()
        }

        canvas.startAnimationLoop()
        XCTAssertFalse(canvas.isRenderLoopActive, "60 Hz render loop must stay suspended while critter is hidden")

        sm.summonNow(species: .spider, dropReach: .normal)
        XCTAssertTrue(canvas.isRenderLoopActive, "60 Hz render loop must wake immediately on summon")

        canvas.stopAnimationLoop()
        XCTAssertFalse(canvas.isRenderLoopActive)
    }

    @MainActor
    func testSettingsWriteThroughAndPersistence() {
        let suiteName = "com.sarojshahi.bezelcritter.settings.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let settings = CritterSettings(defaults: defaults)
        var changeCount = 0
        settings.onChange = { changeCount += 1 }

        settings.species = .gecko
        settings.species = .gecko // identical value should not trigger redundant onChange
        settings.frequency = .playful
        settings.isPaused = true

        XCTAssertEqual(changeCount, 3)

        let reloaded = CritterSettings(defaults: defaults)
        XCTAssertEqual(reloaded.species, .gecko)
        XCTAssertEqual(reloaded.frequency, .playful)
        XCTAssertTrue(reloaded.isPaused)
    }

    func testVirtualBezelLipAppearsOnlyOnNonNotchedScreensWhileEmerging() {
        let notched = makeNotchedAnchor()
        XCTAssertNil(notched.virtualBezelLipRectInOverlay(forDepth: 20, overlayHeight: 420))

        let nonNotched = NotchGeometry.computeAnchor(
            screenFrame: CGRect(x: 0, y: 0, width: 1920, height: 1080),
            safeAreaTop: 0,
            auxLeft: nil,
            auxRight: nil
        )
        XCTAssertNil(nonNotched.virtualBezelLipRectInOverlay(forDepth: 0, overlayHeight: 420))

        let partialLip = nonNotched.virtualBezelLipRectInOverlay(forDepth: 4, overlayHeight: 420)
        XCTAssertNotNil(partialLip)
        XCTAssertGreaterThan(partialLip?.height ?? 0, 0)
        XCTAssertLessThan(partialLip?.height ?? 99, nonNotched.notchHeight)

        let fullLip = nonNotched.virtualBezelLipRectInOverlay(forDepth: 16, overlayHeight: 420)
        XCTAssertNotNil(fullLip)
        XCTAssertEqual(fullLip?.height ?? 0, nonNotched.notchHeight, accuracy: 0.01)
        XCTAssertEqual(fullLip?.maxY ?? 0, 420, accuracy: 0.01)
    }

    func testDoubleBoopSpawnsExtraGlintsAndFiresDoubleBoopEvent() {
        let anchor = makeNotchedAnchor()
        let sm = CritterStateMachine(anchor: anchor, initialWait: 30)
        var events: [Bool] = []
        sm.onBoopEvent = { events.append($0) }

        sm.summonNow(species: .spider)
        XCTAssertTrue(sm.boop())
        XCTAssertEqual(events, [false])
        let firstGlintCount = sm.particles.filter { $0.kind == .glint }.count
        XCTAssertEqual(firstGlintCount, 2)

        // Advance past the 0.22s cooldown, still within the 1.6s double-boop window
        for _ in 0..<18 {
            sm.step(context: CritterUpdateContext(
                deltaTime: 1.0 / 60.0,
                cursorInOverlay: .zero,
                activeWindowTopInOverlay: nil,
                species: .spider,
                frequency: .occasional,
                shyness: .normal,
                isPaused: false
            ))
        }

        XCTAssertTrue(sm.boop())
        XCTAssertEqual(events, [false, true])
        XCTAssertTrue(sm.lastBoopWasDouble)
        let secondGlintCount = sm.particles.filter { $0.kind == .glint }.count
        XCTAssertGreaterThanOrEqual(secondGlintCount, 5)
    }

    @MainActor
    func testHoverPeekZoneAndPeekFromHover() {
        let anchor = makeNotchedAnchor()
        let zone = NotchHoverMonitor.hoverZoneInScreen(for: anchor)
        XCTAssertTrue(zone.contains(CGPoint(x: anchor.notchRectInScreen.midX, y: anchor.notchRectInScreen.minY - 8)))
        XCTAssertFalse(zone.contains(CGPoint(x: anchor.notchRectInScreen.midX, y: anchor.notchRectInScreen.minY - 80)))

        let sm = CritterStateMachine(anchor: anchor, initialWait: 300)
        var woke = false
        sm.onWakeRequested = { woke = true }

        XCTAssertTrue(sm.peekFromHover(species: .gecko))
        XCTAssertTrue(woke)
        if case .peeking = sm.state {
            // expected
        } else {
            XCTFail("Expected .peeking from hover, got \(sm.state)")
        }
    }
}
