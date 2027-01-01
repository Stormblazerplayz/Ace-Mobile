import XCTest
import SwiftUI
@testable import Aether

/// The bouncy UI: the springs, the cascade timing, the press squish and the setting behind it.
@MainActor
final class MotionTests: XCTestCase {

    // MARK: Springs

    func testEveryKindIsARealBouncySpring() {
        for kind in AetherMotion.Kind.allCases {
            let s = AetherMotion.spring(kind)
            XCTAssertGreaterThan(s.response, 0.1, "\(kind) should take a moment to move")
            XCTAssertLessThan(s.response, 0.8, "\(kind) shouldn't feel slow")
            XCTAssertGreaterThan(s.damping, 0.3, "\(kind) shouldn't wobble forever")
            XCTAssertLessThan(s.damping, 1, "\(kind) has to overshoot a little to feel bouncy")
        }
    }

    func testPopIsTheBounciestAndSnappyIsTheQuickest() {
        let pop = AetherMotion.spring(.pop), snappy = AetherMotion.spring(.snappy), gentle = AetherMotion.spring(.gentle)
        for kind in AetherMotion.Kind.allCases {
            XCTAssertLessThanOrEqual(pop.damping, AetherMotion.spring(kind).damping)
            XCTAssertLessThanOrEqual(snappy.response, AetherMotion.spring(kind).response)
        }
        XCTAssertGreaterThan(gentle.damping, pop.damping)
    }

    func testReduceMotionMeansNoAnimationAtAll() {
        for kind in AetherMotion.Kind.allCases {
            XCTAssertNil(AetherMotion.animation(kind, bouncy: true, reduceMotion: true))
            XCTAssertNil(AetherMotion.animation(kind, bouncy: false, reduceMotion: true))
        }
    }

    func testThereIsAlwaysAnAnimationWithoutReduceMotion() {
        for kind in AetherMotion.Kind.allCases {
            XCTAssertNotNil(AetherMotion.animation(kind, bouncy: true, reduceMotion: false))
            XCTAssertNotNil(AetherMotion.animation(kind, bouncy: false, reduceMotion: false), "Off is calm, not frozen")
        }
        XCTAssertLessThanOrEqual(AetherMotion.calmDuration, 0.3)
    }

    func testThingsOnlyMoveAroundWithTheBounceOnAndReduceMotionOff() {
        XCTAssertTrue(AetherMotion.moves(bouncy: true, reduceMotion: false))
        XCTAssertFalse(AetherMotion.moves(bouncy: false, reduceMotion: false))
        XCTAssertFalse(AetherMotion.moves(bouncy: true, reduceMotion: true))
        XCTAssertFalse(AetherMotion.moves(bouncy: false, reduceMotion: true))
    }

    // MARK: Cascades

    func testRowsCascadeInOrder() {
        XCTAssertEqual(AetherMotion.stagger(0), 0)
        XCTAssertEqual(AetherMotion.stagger(1), 0.04, accuracy: 0.0001)
        XCTAssertEqual(AetherMotion.stagger(3), 0.12, accuracy: 0.0001)
        for i in 0..<12 {
            XCTAssertLessThanOrEqual(AetherMotion.stagger(i), AetherMotion.stagger(i + 1))
        }
    }

    func testALongListNeverMakesYouWait() {
        XCTAssertEqual(AetherMotion.stagger(500), 0.48, accuracy: 0.0001)
        XCTAssertEqual(AetherMotion.stagger(17), AetherMotion.stagger(1_000), accuracy: 0.0001)
        XCTAssertEqual(AetherMotion.stagger(4, step: 0.1, cap: 0.25), 0.25, accuracy: 0.0001)
    }

    func testANegativeRowStartsRightAway() {
        XCTAssertEqual(AetherMotion.stagger(-3), 0)
    }

    // MARK: Pressing

    func testButtonsSquishOnlyWhilePressedAndOnlyWhenMoving() {
        XCTAssertEqual(AetherMotion.pressScale(pressed: true, moving: true), 0.92, accuracy: 0.0001)
        XCTAssertEqual(AetherMotion.pressScale(pressed: false, moving: true), 1)
        XCTAssertEqual(AetherMotion.pressScale(pressed: true, moving: false), 1)
        XCTAssertEqual(AetherMotion.pressScale(pressed: true, moving: true, depth: 0.8), 0.8, accuracy: 0.0001)
    }

    func testTheSwitchIsTheUsualSize() {
        XCTAssertEqual(BouncySwitch.size.width, 51)
        XCTAssertEqual(BouncySwitch.size.height, 31)
    }

    // MARK: The setting

    func testBouncyIsOnByDefaultAndSaves() {
        let d = UserDefaults.standard
        let before = d.object(forKey: AetherMotion.settingKey)
        defer {
            if let before { d.set(before, forKey: AetherMotion.settingKey) } else { d.removeObject(forKey: AetherMotion.settingKey) }
        }

        d.removeObject(forKey: AetherMotion.settingKey)
        XCTAssertTrue(AetherMotion.isOn, "Bouncy is on until you turn it off")
        XCTAssertTrue(SettingsStore().bouncyMotion)

        let settings = SettingsStore()
        settings.bouncyMotion = false
        XCTAssertFalse(AetherMotion.isOn)
        XCTAssertFalse(SettingsStore().bouncyMotion, "It stays off next time Aether opens")

        settings.bouncyMotion = true
        XCTAssertTrue(AetherMotion.isOn)
    }

    func testTheNewsMentionsTheBounce() {
        let releases = WhatsNew.load()
        guard let notes = releases.first(where: { $0.build == 59 }) else {
            return XCTFail("Build 59 should have notes")
        }
        XCTAssertTrue(notes.items.contains { $0.contains("Bouncy animations") })
        XCTAssertEqual(releases.map(\.build), releases.map(\.build).sorted(by: >), "Newest build first")
    }
}
