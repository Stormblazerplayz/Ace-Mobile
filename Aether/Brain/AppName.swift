import Foundation

/// The app's name, and the ways people and speech recognition say it.
///
/// The app used to be called Ace. A few things you never see still use the old name on purpose,
/// because changing them would lose what's saved on the iPad or make Apple treat this as a new app:
/// the bundle ID, the background check's ID, the keychain service, the Application Support folder,
/// saved setting keys ("ace.games.scores"), the widgets' kinds and the Siri actions' type names.
enum AppName {
    static let name = "Aether"

    /// The name inside a rule's pattern. "ace" still works in the chat, so old habits aren't a dead end.
    static let said = "(?:aether|ace)"

    /// Ways speech recognition writes "Aether". Only ever used next to a word like "hey" or "call",
    /// because "either" and "ether" are real words.
    static let heardAs = "(?:aether|ether|either|eether|eather|aither|ather)"

    /// Words to listen out for, so "Hey Aether" isn't written down as "hey either".
    static let speechHints = ["Aether", "Hey Aether", "Call Aether"]

    /// Puts the name back where speech recognition misheard it: "hey either what's the time" is "hey Aether what's the time".
    /// Only for spoken words. What you type is never changed.
    static func fixHeard(_ spoken: String) -> String {
        spoken
            .replacingOccurrences(of: #"(?i)\b(hey|hi|hello|yo)(,?\s+)\#(heardAs)\b"#, with: "$1$2\(name)", options: .regularExpression)
            // After these, "either" is usually the real word ("okay either one"), so only the odd spellings change.
            .replacingOccurrences(of: #"(?i)\b(ok|okay|thanks|thank you|bye|goodbye|good ?night|good morning)(,?\s+)(?:ether|eether|eather|aither|ather)\b"#,
                                  with: "$1$2\(name)", options: .regularExpression)
    }
}
