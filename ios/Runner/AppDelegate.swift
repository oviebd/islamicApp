import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets iOS show a reminder while the app is open, and report its tap.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // The home screen widget reads what is kept here. It has no buttons yet, so
    // there are never taps to hand back.
    FlutterMethodChannel(
      name: "sunnah/widget",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      switch call.method {
      case "save":
        UserDefaults(suiteName: "group.com.habiburrahmanovie.sunnahamol")?.set(call.arguments, forKey: "data")
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      case "taps":
        result("[]")
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
