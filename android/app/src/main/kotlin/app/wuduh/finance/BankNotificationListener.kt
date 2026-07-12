package app.wuduh.finance

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.text.TextUtils
import org.json.JSONArray
import org.json.JSONObject

class BankNotificationListener : NotificationListenerService() {
    companion object {
        private const val QUEUE_PREFS = "wuduh_notification_queue"
        private const val QUEUE_KEY = "messages"
        private const val MAX_QUEUED_MESSAGES = 50

        private val messageAppPackages = setOf(
            "com.google.android.apps.messaging",
            "com.samsung.android.messaging",
            "com.android.mms",
            "com.android.messaging",
            "com.huawei.message",
            "com.miui.mms",
        )

        private val transactionWords = Regex(
            "(debited|credited|purchase|withdrawn|paid|pos|salary|refund|deposited|transfer|خصم|ايداع|إيداع|شراء|راتب)",
            RegexOption.IGNORE_CASE,
        )
        private val currencyWords = Regex(
            "(omr|rial|ر\\.ع|درهم|aed|sar|qar|bhd|kwd|usd|eur|gbp|\\bkd\\b|\\bqr\\b|\\bsr\\b|ر\\.?س)",
            RegexOption.IGNORE_CASE,
        )
        private val amountPattern = Regex("""\d+[,.]?\d{0,3}""")
        private val bankWords = Regex(
            "(bank|muscat|nbo|dhofar|sohar|ahli|hsbc|meethaq|bankdhofar|bmussms|بنك)",
            RegexOption.IGNORE_CASE,
        )
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null || !shouldInspectPackage(sbn.packageName)) return

        val extras = sbn.notification.extras
        val title = extras.getCharSequence("android.title")?.toString().orEmpty()
        val text = extras.getCharSequence("android.text")?.toString().orEmpty()
        val bigText = extras.getCharSequence("android.bigText")?.toString().orEmpty()
        val lines = extras.getCharSequenceArray("android.textLines")
            ?.mapNotNull { it?.toString() }
            .orEmpty()

        val body = listOf(title, text, bigText)
            .plus(lines)
            .map { it.trim() }
            .filter { it.isNotBlank() }
            .distinct()
            .joinToString("\n")
            .trim()

        if (body.isBlank() || !looksLikeBankTransaction(body)) return

        queueMessage(
            body = body,
            sender = title.ifBlank { sbn.packageName },
            date = sbn.postTime,
        )
    }

    private fun shouldInspectPackage(packageName: String): Boolean {
        return messageAppPackages.contains(packageName) ||
            packageName.contains("sms", ignoreCase = true) ||
            packageName.contains("message", ignoreCase = true)
    }

    private fun looksLikeBankTransaction(body: String): Boolean {
        val compact = TextUtils.join(" ", body.lines()).trim()
        if (!amountPattern.containsMatchIn(compact)) return false
        val hasTransactionWord = transactionWords.containsMatchIn(compact)
        val hasMoneyWord = currencyWords.containsMatchIn(compact)
        val hasBankWord = bankWords.containsMatchIn(compact)
        return hasTransactionWord && (hasMoneyWord || hasBankWord)
    }

    private fun queueMessage(body: String, sender: String, date: Long) {
        val preferences = getSharedPreferences(QUEUE_PREFS, MODE_PRIVATE)
        val array = JSONArray(preferences.getString(QUEUE_KEY, "[]") ?: "[]")

        for (index in 0 until array.length()) {
            val existing = array.optJSONObject(index) ?: continue
            if (existing.optString("body") == body) return
        }

        array.put(
            JSONObject()
                .put("body", body)
                .put("sender", sender)
                .put("date", date),
        )

        while (array.length() > MAX_QUEUED_MESSAGES) {
            array.remove(0)
        }

        preferences.edit().putString(QUEUE_KEY, array.toString()).apply()
    }
}
