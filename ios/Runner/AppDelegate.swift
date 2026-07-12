import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let smsChannelName = "app.wuduh.finance/sms"
  private var smsChannel: FlutterMethodChannel?
  private var pendingSms: String?
  private var pendingAction: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let launchUrl = launchOptions?[.url] as? URL {
      pendingSms = extractSms(from: launchUrl)
      pendingAction = extractAction(from: launchUrl)
    }
    if let shortcutItem = launchOptions?[.shortcutItem] as? UIApplicationShortcutItem {
      pendingAction = shortcutItem.type
    }

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: smsChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else {
          result(nil)
          return
        }
        if call.method == "getPendingSms" {
          result(self.pendingSms)
          self.pendingSms = nil
          return
        }
        if call.method == "getPendingAction" {
          result(self.pendingAction)
          self.pendingAction = nil
          return
        }
        if call.method == "getSmsMessages" {
          result([])
          return
        }
        if call.method == "openNotificationAccessSettings" {
          result(false)
          return
        }
        if call.method == "openShortcutInstaller" {
          let arguments = call.arguments as? [String: Any]
          let configuredUrl = (arguments?["url"] as? String) ?? ""
          let target = configuredUrl.isEmpty ? "shortcuts://" : configuredUrl
          result(self.openUrl(target))
          return
        }
        if call.method == "openShortcutsApp" {
          result(self.openUrl("shortcuts://"))
          return
        }
        if call.method == "openExternalUrl" {
          let arguments = call.arguments as? [String: Any]
          result(self.openUrl(arguments?["url"] as? String))
          return
        }
        result(FlutterMethodNotImplemented)
      }
      smsChannel = channel
    }

    return super.application(
      application,
      didFinishLaunchingWithOptions: launchOptions
    )
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if let message = extractSms(from: url) {
      if let channel = smsChannel {
        channel.invokeMethod("smsReceived", arguments: message)
      } else {
        pendingSms = message
      }
      return true
    }
    if let action = extractAction(from: url) {
      deliverAction(action)
      return true
    }
    return super.application(app, open: url, options: options)
  }

  override func application(
    _ application: UIApplication,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    deliverAction(shortcutItem.type)
    completionHandler(true)
  }

  private func extractSms(from url: URL) -> String? {
    guard url.scheme == "wuduh", url.host == "sms" else { return nil }
    return URLComponents(url: url, resolvingAgainstBaseURL: false)?
      .queryItems?
      .first(where: { $0.name == "body" })?
      .value
  }

  private func extractAction(from url: URL) -> String? {
    guard url.scheme == "wuduh", url.host == "action" else { return nil }
    return URLComponents(url: url, resolvingAgainstBaseURL: false)?
      .queryItems?
      .first(where: { $0.name == "name" })?
      .value
  }

  private func deliverAction(_ action: String) {
    if let channel = smsChannel {
      channel.invokeMethod("shortcutReceived", arguments: action)
    } else {
      pendingAction = action
    }
  }

  private func openUrl(_ rawUrl: String?) -> Bool {
    guard let rawUrl = rawUrl, let url = URL(string: rawUrl) else {
      return false
    }
    UIApplication.shared.open(url)
    return true
  }
}
