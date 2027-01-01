import XCTest

final class ShotsTests: XCTestCase {
    let app = XCUIApplication()
    let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
    }
    /// Takes a picture of any permission alert (they show the app's name), then allows it.
    func alerts(_ name: String) {
        for i in 0..<5 {
            let alert = board.alerts.firstMatch
            guard alert.waitForExistence(timeout: 2) else { return }
            shot("\(name)-alert\(i)")
            let yes = alert.buttons.matching(NSPredicate(format: "label IN %@", ["Allow", "OK", "Allow Full Access", "Allow While Using App", "Continue"])).firstMatch
            if yes.exists { yes.tap() } else { alert.buttons.element(boundBy: alert.buttons.count - 1).tap() }
        }
    }
    func say(_ text: String, _ name: String) {
        let f = app.descendants(matching: .any).matching(NSPredicate(format: "placeholderValue == 'Talk to Aether'")).firstMatch
        guard f.waitForExistence(timeout: 5) else { shot("nofield-\(name)"); return }
        f.tap(); f.typeText(text)
        app.buttons["Send"].tap()
        sleep(5); alerts(name); shot(name)
    }
    func tap(_ label: String) -> Bool {
        let b = app.buttons[label].firstMatch
        guard b.waitForExistence(timeout: 5), b.isHittable else { shot("missing-\(label)"); return false }
        b.tap(); return true
    }

    func testShots() {
        continueAfterFailure = true
        app.launch()
        sleep(4); alerts("launch"); sleep(3); shot("01-chat")
        say("what happened to ace", "02-renamed")
        say("rock paper scissors", "03-rps")
        say("rock", "04-rps-round")
        say("open ether games", "05-games")
        app.terminate(); app.launch(); sleep(6)
        if tap("Aether apps") {
            sleep(2); shot("06-apps")
            let piano = app.buttons["app-piano"]
            if piano.waitForExistence(timeout: 3) { piano.tap(); sleep(3); shot("07-piano") }
        }
        app.terminate(); app.launch(); sleep(6)
        let orb = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Aether, '")).firstMatch
        if orb.waitForExistence(timeout: 5) {
            orb.tap(); sleep(3); shot("08-settings")
            for i in 0..<6 { app.swipeUp(); sleep(1); shot("09-settings-\(i)") }
        } else { shot("no-orb") }
        app.terminate(); app.launch(); sleep(6)
        if tap("Call Aether") { sleep(2); alerts("call"); sleep(4); shot("10-call") }
        XCUIDevice.shared.press(.home); sleep(2); shot("11-home")
        for i in 0..<3 {
            if board.icons["Aether"].exists && board.icons["Aether"].isHittable { shot("12-home-icon"); break }
            board.swipeLeft(); sleep(1); shot("12-home-\(i)")
        }
        XCTAssertTrue(board.icons["Aether"].exists, "The icon says Aether")
        XCTAssertFalse(board.icons["Ace"].exists)
    }
}
