import SwiftUI
import UserNotifications

@main
struct AetherApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var settings: SettingsStore
    @StateObject private var core: AetherCore
    @Environment(\.scenePhase) private var scenePhase

    init() {
        let s = SettingsStore()
        _settings = StateObject(wrappedValue: s)
        _core = StateObject(wrappedValue: AetherCore(settings: s))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(core)
                .onOpenURL { url in handle(url) }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: core.becameActive()
            case .background: core.wentToBackground()
            default: break
            }
        }
        .backgroundTask(.appRefresh(BackgroundWake.id)) {
            await BackgroundWake.run()
        }
    }

    /// aether://check wakes Aether up right away. aether://talk just opens the chat. aether://call starts a voice call.
    /// aether://ask?q=... asks Aether something (used by the widgets).
    private func handle(_ url: URL) {
        guard ["aether", "ace"].contains(url.scheme ?? "") else { return }
        switch url.host ?? "" {
        case "check":
            Task { await core.wakeUp(reason: .manual) }
        case "call":
            IntentInbox.shared.postCall()
        case "ask":
            let q = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "q" }?.value ?? ""
            IntentInbox.shared.post(q)
        default:
            break
        }
    }
}

/// Lets Aether's own notifications show as banners even while the app is open.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        UIDevice.current.isBatteryMonitoringEnabled = true
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .list])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}
