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
        guard let send = app.buttons.matching(NSPredicate(format: "label == %@", "Send")).allElementsBoundByIndex.first(where: { $0.frame.width < 60 && $0.isHittable }) else { shot("nosend-\(name)"); return }
        send.tap()
        sleep(5); alerts(name); shot(name)
    }
    func tap(_ label: String) -> Bool {
        let b = app.buttons[label].firstMatch
        guard b.waitForExistence(timeout: 5), b.isHittable else { shot("missing-\(label)"); return false }
        b.tap(); return true
    }

    func open() { continueAfterFailure = true; app.launch(); sleep(4); alerts("launch"); sleep(3) }

    func test1Chat() {
        open(); shot("01-chat")
        say("what happened to ace", "02-renamed")
        say("rock paper scissors", "03-rps")
        say("rock", "04-rps-round")
        say("open aether games", "05-games")
    }
}
