import 'dart:async';

import 'package:flutter/services.dart';

class ImportedSms {
  const ImportedSms({
    required this.body,
    required this.sender,
    required this.receivedAt,
  });

  final String body;
  final String sender;
  final DateTime receivedAt;
}

class SmsImportService {
  static const _channel = MethodChannel('app.wuduh.finance/sms');
  static const iosShortcutInstallerUrl = String.fromEnvironment(
    'WUDUH_IOS_SHORTCUT_URL',
    defaultValue: '',
  );

  Future<List<ImportedSms>> importRecentMessages() async {
    try {
      final result = await _channel
          .invokeListMethod<Map<dynamic, dynamic>>('getSmsMessages')
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
      return (result ?? []).map((item) {
        final milliseconds = item['date'] as int?;
        return ImportedSms(
          body: (item['body'] as String?) ?? '',
          sender: (item['sender'] as String?) ?? 'Bank',
          receivedAt: milliseconds == null
              ? DateTime.now()
              : DateTime.fromMillisecondsSinceEpoch(milliseconds),
        );
      }).toList();
    } on PlatformException {
      rethrow;
    } on MissingPluginException {
      return const [];
    }
  }

  Future<bool> openAndroidNotificationAccessSettings() =>
      _invokeBool('openNotificationAccessSettings');

  Future<bool> openShortcutInstaller() =>
      _invokeBool('openShortcutInstaller', {'url': iosShortcutInstallerUrl});

  Future<bool> openShortcutsApp() => _invokeBool('openShortcutsApp');

  Future<bool> openExternalUrl(String url) =>
      _invokeBool('openExternalUrl', {'url': url});

  Future<bool> _invokeBool(
    String method, [
    Map<String, Object?> arguments = const {},
  ]) async {
    try {
      return await _channel.invokeMethod<bool>(method, arguments) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<String?> getPendingMessage() async {
    try {
      return await _channel.invokeMethod<String>('getPendingSms');
    } on MissingPluginException {
      return null;
    }
  }

  Future<String?> getPendingAction() async {
    try {
      return await _channel.invokeMethod<String>('getPendingAction');
    } on MissingPluginException {
      return null;
    }
  }

  void listenForMessages(
    ValueChanged<String> onMessage, {
    ValueChanged<String>? onAction,
  }) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'smsReceived' && call.arguments is String) {
        onMessage(call.arguments as String);
      }
      if (call.method == 'shortcutReceived' && call.arguments is String) {
        onAction?.call(call.arguments as String);
      }
    });
  }
}
