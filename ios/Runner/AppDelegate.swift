import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerInstagramStoryChannel(messenger: engineBridge.applicationRegistrar.messenger())
  }

  // MARK: - Instagram Story + image share

  private func registerInstagramStoryChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.yakku.app/instagram_story",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      if call.method == "openDirect" {
        let text = (call.arguments as? [String: Any])?["text"] as? String
        AppDelegate.openInstagramDirect(text: text, result: result)
        return
      }
      if call.method == "shareImage" {
        guard
          let args = call.arguments as? [String: Any],
          let imagePath = args["imagePath"] as? String,
          let target = args["target"] as? String, !target.isEmpty
        else {
          result(FlutterError(code: "bad_args", message: "imagePath and target are required", details: nil))
          return
        }
        AppDelegate.shareImage(imagePath: imagePath, target: target, result: result)
        return
      }
      guard call.method == "shareToStory" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let args = call.arguments as? [String: Any],
        let imagePath = args["imagePath"] as? String,
        let appId = args["appId"] as? String, !appId.isEmpty
      else {
        result(FlutterError(code: "bad_args", message: "imagePath and appId are required", details: nil))
        return
      }
      let linkText = args["linkText"] as? String
      AppDelegate.shareToInstagramStory(
        imagePath: imagePath, appId: appId, linkText: linkText, result: result)
    }
  }

  /// Opens Instagram's Direct inbox, where a message can be sent. The link is
  /// on the pasteboard so it can be pasted into the chat.
  private static func openInstagramDirect(text: String?, result: @escaping FlutterResult) {
    if let text, !text.isEmpty {
      UIPasteboard.general.string = text
    }
    guard let url = URL(string: "instagram://direct-inbox") else {
      result(FlutterError(code: "bad_url", message: "Could not build Instagram URL", details: nil))
      return
    }
    guard UIApplication.shared.canOpenURL(url) else {
      result("notInstalled")
      return
    }
    UIApplication.shared.open(url, options: [:]) { opened in
      if opened {
        result("opened")
      } else {
        result(FlutterError(code: "open_failed", message: "Could not open Instagram", details: nil))
      }
    }
  }

  /// Shares a PNG via the system share sheet. Returns notInstalled when the
  /// target app scheme is not available on the device.
  private static func shareImage(
    imagePath: String,
    target: String,
    result: @escaping FlutterResult
  ) {
    guard isTargetInstalled(target) else {
      result("notInstalled")
      return
    }
    guard let image = UIImage(contentsOfFile: imagePath) else {
      result(FlutterError(code: "missing_file", message: "Image not found", details: nil))
      return
    }
    guard let root = rootViewController() else {
      result(FlutterError(code: "no_presenter", message: "No view controller to present share sheet", details: nil))
      return
    }
    let controller = UIActivityViewController(activityItems: [image], applicationActivities: nil)
    if let pop = controller.popoverPresentationController {
      pop.sourceView = root.view
      pop.sourceRect = CGRect(x: root.view.bounds.midX, y: root.view.bounds.midY, width: 1, height: 1)
      pop.permittedArrowDirections = []
    }
    root.present(controller, animated: true) {
      result("opened")
    }
  }

  private static func isTargetInstalled(_ target: String) -> Bool {
    let scheme: String?
    switch target {
    case "instagram": scheme = "instagram://"
    case "whatsapp": scheme = "whatsapp://"
    case "snapchat": scheme = "snapchat://"
    case "facebook": scheme = "fb://"
    default: return false
    }
    guard let scheme, let url = URL(string: scheme) else { return false }
    return UIApplication.shared.canOpenURL(url)
  }

  private static func rootViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    for scene in scenes {
      if let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController {
        return topViewController(from: root)
      }
    }
    return UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController
      .map(topViewController(from:))
  }

  private static func topViewController(from root: UIViewController) -> UIViewController {
    if let presented = root.presentedViewController {
      return topViewController(from: presented)
    }
    if let nav = root as? UINavigationController, let visible = nav.visibleViewController {
      return topViewController(from: visible)
    }
    if let tab = root as? UITabBarController, let selected = tab.selectedViewController {
      return topViewController(from: selected)
    }
    return root
  }

  /// Puts the PNG on the pasteboard in Instagram's Story format, then opens
  /// `instagram-stories://share`. The link rides along as plain text in the same
  /// pasteboard item (setting the pasteboard would otherwise wipe the copied
  /// link); Instagram reads the image type, the user can still paste the text.
  private static func shareToInstagramStory(
    imagePath: String,
    appId: String,
    linkText: String?,
    result: @escaping FlutterResult
  ) {
    var components = URLComponents(string: "instagram-stories://share")
    components?.queryItems = [URLQueryItem(name: "source_application", value: appId)]
    guard let url = components?.url else {
      result(FlutterError(code: "bad_url", message: "Could not build Instagram URL", details: nil))
      return
    }
    guard UIApplication.shared.canOpenURL(url) else {
      result("notInstalled")
      return
    }
    guard let imageData = try? Data(contentsOf: URL(fileURLWithPath: imagePath)) else {
      result(FlutterError(code: "missing_file", message: "Story image not found", details: nil))
      return
    }
    var item: [String: Any] = ["com.instagram.sharedSticker.backgroundImage": imageData]
    if let linkText, !linkText.isEmpty {
      item["public.utf8-plain-text"] = linkText
    }
    UIPasteboard.general.setItems([item], options: [:])
    UIApplication.shared.open(url, options: [:]) { opened in
      if opened {
        result("opened")
      } else {
        result(FlutterError(code: "open_failed", message: "Could not open Instagram", details: nil))
      }
    }
  }
}
