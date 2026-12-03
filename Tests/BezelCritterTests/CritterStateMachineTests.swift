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

        if case .retreating(let startled) = sm.state {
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
}
