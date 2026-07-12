package app.wuduh.finance

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "app.wuduh.finance/sms"
        private const val QUEUE_PREFS = "wuduh_notification_queue"
        private const val QUEUE_KEY = "messages"
    }

    private lateinit var smsChannel: MethodChannel
    private var pendingSms: String? = null
    private var pendingAction: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingSms = extractSms(intent)
        pendingAction = extractAction(intent)
        smsChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        )
        smsChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getSmsMessages" -> result.success(readQueuedMessages())
                "getPendingSms" -> {
                    result.success(pendingSms)
                    pendingSms = null
                }
                "getPendingAction" -> {
                    result.success(pendingAction)
                    pendingAction = null
                }
                "openNotificationAccessSettings" -> {
                    openNotificationAccessSettings()
                    result.success(true)
                }
                "openShortcutInstaller" -> {
                    result.success(false)
                }
                "openShortcutsApp" -> {
                    result.success(false)
                }
                "openExternalUrl" -> {
                    val url = call.argument<String>("url")
                    result.success(openExternalUrl(url))
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val message = extractSms(intent)
        if (message != null) {
            if (::smsChannel.isInitialized) {
                smsChannel.invokeMethod("smsReceived", message)
            } else {
                pendingSms = message
            }
            return
        }
        val action = extractAction(intent) ?: return
        if (::smsChannel.isInitialized) {
            smsChannel.invokeMethod("shortcutReceived", action)
        } else {
            pendingAction = action
        }
    }

    private fun extractSms(intent: Intent?): String? {
        val data = intent?.data
        if (data?.scheme == "wuduh" && data.host == "sms") {
            return data.getQueryParameter("body")?.takeIf { it.isNotBlank() }
        }
        if (intent?.action == Intent.ACTION_SEND && intent.type == "text/plain") {
            return intent.getStringExtra(Intent.EXTRA_TEXT)?.takeIf { it.isNotBlank() }
        }
        return null
    }

    private fun extractAction(intent: Intent?): String? {
        val data = intent?.data ?: return null
        if (data.scheme != "wuduh" || data.host != "action") return null
        return data.getQueryParameter("name")?.takeIf { it.isNotBlank() }
    }

    private fun readQueuedMessages(): List<Map<String, Any>> {
        val preferences = getSharedPreferences(QUEUE_PREFS, MODE_PRIVATE)
        val raw = preferences.getString(QUEUE_KEY, "[]") ?: "[]"
        val array = JSONArray(raw)
        val messages = mutableListOf<Map<String, Any>>()
        for (index in 0 until array.length()) {
            val item = array.optJSONObject(index) ?: continue
            val body = item.optString("body").trim()
            if (body.isBlank()) continue
            messages.add(
                mapOf(
                    "body" to body,
                    "sender" to item.optString("sender", "Bank"),
                    "date" to item.optLong("date", System.currentTimeMillis()),
                ),
            )
        }
        if (messages.isNotEmpty()) {
            preferences.edit().putString(QUEUE_KEY, "[]").apply()
        }
        return messages
    }

    private fun openNotificationAccessSettings() {
        val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
    }

    private fun openExternalUrl(url: String?): Boolean {
        if (url.isNullOrBlank()) return false
        return try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }
}
