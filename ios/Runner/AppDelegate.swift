import UIKit
import Flutter
import AVFoundation
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private static let appSoundChannelName = "com.easysalary.hours/app_sound"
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
    setupAppSoundChannel()
    if appSoundChannel == nil {
      DispatchQueue.main.async { [weak self] in
        self?.setupAppSoundChannel()
      }
    }

    return launched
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
}
