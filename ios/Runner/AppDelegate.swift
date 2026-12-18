import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "EsaDepo") {
      let depo = FlutterMethodChannel(
        name: "com.orgis.esa/depo", binaryMessenger: registrar.messenger())
      depo.setMethodCallHandler { call, result in
        guard let args = call.arguments as? [String: Any], let k = args["k"] as? String else {
          result(FlutterMethodNotImplemented)
          return
        }
        if call.method == "oku" {
          result(UserDefaults.standard.string(forKey: "esa_" + k))
        } else if call.method == "yaz" {
          UserDefaults.standard.set(args["v"] as? String, forKey: "esa_" + k)
          result(nil)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
    if let registrar = self.registrar(forPlugin: "EsaPaylas") {
      let kanal = FlutterMethodChannel(
        name: "com.orgis.esa/paylas", binaryMessenger: registrar.messenger())
      kanal.setMethodCallHandler { call, result in
        guard call.method == "paylas",
          let args = call.arguments as? [String: Any],
          let metin = args["metin"] as? String,
          var ekran = UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController
        else {
          result(FlutterMethodNotImplemented)
          return
        }
        while let ust = ekran.presentedViewController { ekran = ust }
        let menu = UIActivityViewController(activityItems: [metin], applicationActivities: nil)
        // iPad için açılır pencerenin konumu zorunludur.
        menu.popoverPresentationController?.sourceView = ekran.view
        menu.popoverPresentationController?.sourceRect = CGRect(
          x: args["x"] as? Double ?? 0, y: args["y"] as? Double ?? 0,
          width: args["w"] as? Double ?? 1, height: args["h"] as? Double ?? 1)
        ekran.present(menu, animated: true)
        result(nil)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
