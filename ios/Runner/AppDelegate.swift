import UIKit
import Flutter
import AVFoundation
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private static let clockShortcutChannelName = "com.easysalary.hours/clock_shortcut"
  private static let appSoundChannelName = "com.easysalary.hours/app_sound"
  private var pendingClockToggle = false
  private var clockShortcutChannel: FlutterMethodChannel?
  private var appSoundChannel: FlutterMethodChannel?
  private var coinPlayer: AVAudioPlayer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // Required by flutter_local_notifications:
    // Set UNUserNotificationCenter delegate so the plugin can handle notification
    // callbacks while the app is running.
    UNUserNotificationCenter.current().delegate = self

    let launched = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    setupClockShortcutChannel()
    setupAppSoundChannel()
    if clockShortcutChannel == nil || appSoundChannel == nil {
      DispatchQueue.main.async { [weak self] in
        self?.setupClockShortcutChannel()
        self?.setupAppSoundChannel()
      }
    }

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(onClockShortcutToggleNotification),
      name: ClockShortcutBridge.didToggleNotification,
      object: nil
    )

    // Merge any pending flag left by App Intent / previous launch.
    if ClockShortcutBridge.consumePendingToggle() {
      pendingClockToggle = true
    }

    if let url = launchOptions?[.url] as? URL {
      _ = handleClockShortcutURL(url, notifyFlutter: false)
    }

    if #available(iOS 16.0, *) {
      EasySalaryAppShortcuts.updateAppShortcutParameters()
    }

    return launched
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if handleClockShortcutURL(url, notifyFlutter: true) {
      return true
    }
    return super.application(app, open: url, options: options)
  }

  @objc private func onClockShortcutToggleNotification() {
    // Clear UserDefaults so a later resume consume won't double-fire.
    _ = ClockShortcutBridge.consumePendingToggle()
    if clockShortcutChannel != nil {
      clockShortcutChannel?.invokeMethod("onShortcutToggle", arguments: nil)
    } else {
      pendingClockToggle = true
    }
  }

  private func setupClockShortcutChannel() {
    guard clockShortcutChannel == nil else { return }
    guard let controller = resolveFlutterController() else {
      return
    }
    let channel = FlutterMethodChannel(
      name: Self.clockShortcutChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(FlutterError(code: "UNAVAILABLE", message: nil, details: nil))
        return
      }
      switch call.method {
      case "consumePendingToggle":
        // Prefer in-memory flag; also absorb any App Intent UserDefaults write.
        var pending = self.pendingClockToggle
        self.pendingClockToggle = false
        if ClockShortcutBridge.consumePendingToggle() {
          pending = true
        }
        result(pending)
      case "openShortcutsApp":
        // Prefer deep-link into this app's shortcuts list when possible.
        let candidates = [
          "shortcuts://",
          "shortcuts://app",
        ]
        self.openFirstAvailableURL(candidates) { opened in
          result(opened)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    clockShortcutChannel = channel
  }

  private func setupAppSoundChannel() {
    guard appSoundChannel == nil else { return }
    guard let controller = resolveFlutterController() else {
      return
    }
    let channel = FlutterMethodChannel(
      name: Self.appSoundChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "playCoinDrop":
        do {
          try self?.playCoinDrop()
          result(nil)
        } catch {
          result(
            FlutterError(
              code: "PLAY",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    appSoundChannel = channel
  }

  /// AVAudioPlayer + playback：响度跟系统音量键，不手写倍率。
  private func playCoinDrop() throws {
    guard let url = Bundle.main.url(forResource: "coin_drop", withExtension: "mp3") else {
      throw NSError(
        domain: "AppSound",
        code: 404,
        userInfo: [NSLocalizedDescriptionKey: "coin_drop.mp3 missing"]
      )
    }
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playback, options: [.mixWithOthers])
    try session.setActive(true, options: [])

    coinPlayer?.stop()
    let player = try AVAudioPlayer(contentsOf: url)
    player.volume = 1.0
    player.prepareToPlay()
    coinPlayer = player
    player.play()
  }

  private func openFirstAvailableURL(
    _ candidates: [String],
    completion: @escaping (Bool) -> Void
  ) {
    guard let first = candidates.first, let url = URL(string: first) else {
      completion(false)
      return
    }
    UIApplication.shared.open(url, options: [:]) { opened in
      if opened {
        completion(true)
      } else if candidates.count > 1 {
        self.openFirstAvailableURL(Array(candidates.dropFirst()), completion: completion)
      } else {
        completion(false)
      }
    }
  }

  private func resolveFlutterController() -> FlutterViewController? {
    if let controller = window?.rootViewController as? FlutterViewController {
      return controller
    }
    return UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .compactMap { $0.rootViewController as? FlutterViewController }
      .first
  }

  /// Handles `easysalary://clock` (fallback / advanced). Prefer App Shortcuts for home-screen taps.
  @discardableResult
  private func handleClockShortcutURL(_ url: URL, notifyFlutter: Bool) -> Bool {
    guard url.scheme?.lowercased() == "easysalary" else { return false }
    let host = (url.host ?? "").lowercased()
    let path = url.path.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    let isClockToggle =
      host == "clock" ||
      host == "clock-toggle" ||
      path == "clock" ||
      path == "clock-toggle"
    guard isClockToggle else { return false }

    ClockShortcutBridge.markPendingToggle()
    pendingClockToggle = true
    if notifyFlutter {
      clockShortcutChannel?.invokeMethod("onShortcutToggle", arguments: nil)
    }
    return true
  }
}
