import Flutter
import UIKit
import AVFAudio

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // -----------------------------------------
    // 🔊 REQUIRED FOR WEBRTC AUDIO ON iOS
    // -----------------------------------------
    configureAudioSession()

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func configureAudioSession() {
    do {
      let session = AVAudioSession.sharedInstance()

      try session.setCategory(
        .playAndRecord,
        mode: .voiceChat,
        options: [.mixWithOthers, .allowBluetooth, .defaultToSpeaker]
      )

      try session.setActive(true)

      print("🔊 iOS Audio Session configured successfully")

    } catch {
      print("❌ Failed to configure audio session: \(error)")
    }
  }
}
