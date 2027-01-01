import XCTest
@testable import Aether

/// "Hey Aether" has to be found in what speech recognition hears, and only as its own words.
final class VoiceTests: XCTestCase {
    private func command(_ text: String) -> String? {
        guard let end = VoiceIn.wakeWordEnd(in: text) else { return nil }
        return VoiceIn.command(after: text, from: end)
    }

    func testWakeWord() {
        XCTAssertEqual(command("Hey Aether turn on the lights"), "turn on the lights")
        XCTAssertEqual(command("so hey aether, what's the time"), "what's the time")
        XCTAssertEqual(command("Hey Aether"), "")
        XCTAssertEqual(command("hey, Aether. Start the vacuum"), "Start the vacuum")
        XCTAssertEqual(command("hey aether stop hey aether set a timer"), "set a timer", "The last one wins")
        XCTAssertNil(command("hey aethers are high"))
        XCTAssertNil(command("hello there"))
        XCTAssertNil(command("aether is cool"))
        XCTAssertNil(command("hey ace turn on the lights"), "The old name doesn't wake it any more")
    }

    /// Speech recognition doesn't always know the name, so the ways it writes it down count too.
    func testWakeWordWrittenDownWrong() {
        for heard in ["hey ether", "Hey either", "hay aether", "hey aither", "hey eather", "Hey Ather"] {
            XCTAssertEqual(command(heard + " what's the time"), "what's the time", heard)
        }
        XCTAssertNil(command("they either win or lose"), "\"hey\" has to be its own word")
        XCTAssertNil(command("either one is fine"))
        XCTAssertNil(command("what is ether"))
    }

    func testFixHeardPutsTheNameBack() {
        XCTAssertEqual(AppName.fixHeard("hey either what's the time"), "hey Aether what's the time")
        XCTAssertEqual(AppName.fixHeard("Hello ether, tell me a joke"), "Hello Aether, tell me a joke")
        XCTAssertEqual(AppName.fixHeard("thanks ether"), "thanks Aether")
        XCTAssertEqual(AppName.fixHeard("Goodnight ether"), "Goodnight Aether")
        // The real words stay as they are.
        for text in ["okay either one works", "they either win or lose", "what is ether", "I don't want either"] {
            XCTAssertEqual(AppName.fixHeard(text), text)
        }
    }

    func testHandsFreeWords() {
        if case .handsFree(let on) = IntentRouter.parse("turn on hands free mode") { XCTAssertTrue(on) } else { XCTFail("hands free on") }
        if case .handsFree(let on) = IntentRouter.parse("stop listening") { XCTAssertFalse(on) } else { XCTFail("stop listening") }
    }
}
