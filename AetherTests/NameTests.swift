import XCTest
@testable import Aether

/// The app used to be called Ace. These check that it says Aether now, and that the old name stayed
/// in the few hidden places where changing it would lose what people saved.
final class NameTests: XCTestCase {
    // MARK: What people see

    func testTheAppIsCalledAether() {
        let info = Bundle.main.infoDictionary ?? [:]
        XCTAssertEqual(info["CFBundleDisplayName"] as? String, "Aether")
        XCTAssertEqual(info["CFBundleName"] as? String, "Aether")
        // The reasons shown when the app asks to use something.
        let reasons = info.filter { $0.key.hasSuffix("UsageDescription") }.compactMap { $0.value as? String }
        XCTAssertGreaterThanOrEqual(reasons.count, 8)
        for text in reasons {
            XCTAssertTrue(text.contains("Aether"), text)
            XCTAssertFalse(Self.saysOldName(text), text)
        }
    }

    func testNoFileTheAppReadsFromSaysAce() throws {
        // Every reply, sassy line and What's new note. (Trivia and scripts can talk about playing cards.)
        for name in ["replies", "sass_pack"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
            let text = try String(contentsOf: url, encoding: .utf8)
            XCTAssertFalse(Self.saysOldName(text), "\(name).json")
            XCTAssertTrue(text.contains("Aether"), "\(name).json")
        }
        // Only the note about the new name may mention the old one.
        for release in WhatsNew.load() where release.build != 61 {
            for item in release.items { XCTAssertFalse(Self.saysOldName(item), item) }
        }
        XCTAssertTrue(WhatsNew.load().first { $0.build == 61 }?.items.first?.contains("Aether") == true)
    }

    @MainActor
    func testItKnowsItsName() async {
        let brain = Brain()
        for question in ["who are you", "what is aether", "what is your name"] {
            let r = await brain.respond(to: question, onThought: { _ in })
            XCTAssertFalse(Self.saysOldName(r.text), "\(question): \(r.text)")
        }
        let changed = await brain.respond(to: "what happened to ace", onThought: { _ in })
        XCTAssertTrue(changed.text.contains("I'm Aether"), changed.text)
    }

    private static func saysOldName(_ text: String) -> Bool {
        text.range(of: #"\bAce\b"#, options: .regularExpression) != nil
    }

    // MARK: What has to stay, so an update keeps everything

    func testSavedThingsAreStillFound() throws {
        XCTAssertEqual(Bundle.main.bundleIdentifier, "com.stormblazerplayz.ace", "A new ID would be a new app to Apple")
        XCTAssertEqual(Persistence.folder.lastPathComponent, "Ace", "Chats and memories are saved here")
        let allowed = Bundle.main.object(forInfoDictionaryKey: "BGTaskSchedulerPermittedIdentifiers") as? [String]
        XCTAssertEqual(allowed, [BackgroundWake.id])
        // A chat saved before the rename still opens, with its speaker.
        XCTAssertEqual(try JSONDecoder().decode([Speaker].self, from: Data(#"["ace","user"]"#.utf8)), [.ace, .user])
    }

    @MainActor
    func testTheHandsFreeSwitchKeepsItsSetting() {
        // Saved as "heyAce" before the rename. Losing it would quietly turn hands-free off.
        let d = UserDefaults.standard
        let before = d.object(forKey: "heyAce")
        defer { if let before { d.set(before, forKey: "heyAce") } else { d.removeObject(forKey: "heyAce") } }
        d.set(true, forKey: "heyAce")
        XCTAssertTrue(SettingsStore().heyAether)
        d.set(false, forKey: "heyAce")
        XCTAssertFalse(SettingsStore().heyAether)
    }

    func testOldLinksStillOpenTheApp() {
        let types = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]]
        let schemes = types?.first?["CFBundleURLSchemes"] as? [String]
        XCTAssertEqual(schemes, ["aether", "ace"])
    }
}
