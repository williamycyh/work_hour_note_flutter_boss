import Foundation
import AppIntents

/// Shared bridge so App Intents / URL schemes / Flutter all share one pending flag.
enum ClockShortcutBridge {
  static let pendingKey = "easysalary.pending_clock_toggle"
  static let didToggleNotification = Notification.Name("easysalary.clockShortcutToggle")

  static func markPendingToggle() {
    UserDefaults.standard.set(true, forKey: pendingKey)
    NotificationCenter.default.post(name: didToggleNotification, object: nil)
  }

  static func consumePendingToggle() -> Bool {
    let pending = UserDefaults.standard.bool(forKey: pendingKey)
    if pending {
      UserDefaults.standard.set(false, forKey: pendingKey)
    }
    return pending
  }
}

/// Toggle clock in/out. No parameters — required for reliable Shortcuts donation.
@available(iOS 16.0, *)
struct ClockToggleIntent: AppIntent {
  static var title: LocalizedStringResource = LocalizedStringResource(
    "clock_app_shortcut_title",
    defaultValue: "Clock In/Out"
  )
  static var description = IntentDescription(
    LocalizedStringResource(
      "clock_app_shortcut_description",
      defaultValue: "Clock in or clock out"
    )
  )
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    ClockShortcutBridge.markPendingToggle()
    return .result()
  }
}

/// Donates one fixed App Shortcut under this app in the Shortcuts app.
///
/// Apple limitation: static `AppShortcut` only accepts SF Symbols via `systemImageName`.
/// Custom PNG (`ic_launcher_shortcut`) cannot be set here without a parameterized
/// `AppEntity` + iOS 17 `ParameterPresentation`, which previously caused the app to
/// vanish from Shortcuts. Home Screen can still use the user PNG via the in-app guide.
@available(iOS 16.0, *)
struct EasySalaryAppShortcuts: AppShortcutsProvider {
  static var shortcutTileColor: ShortcutTileColor { .blue }

  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: ClockToggleIntent(),
      phrases: [
        "Clock with \(.applicationName)",
        "Clock in with \(.applicationName)",
        "Clock out with \(.applicationName)",
      ],
      shortTitle: LocalizedStringResource(
        "clock_app_shortcut_title",
        defaultValue: "Clock In/Out"
      ),
      systemImageName: "clock.arrow.circlepath"
    )
  }
}
