package org.mediqore.mediqore

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.telephony.SmsManager
import android.telephony.SmsMessage
import android.telephony.TelephonyManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * M5 FE-2, FE-4: what the emergency screen needs from Android itself: an SMS
 * with its real sent and delivery reports, the alarm tone with vibration, and
 * whether the phone has cellular coverage (docs/decisions/0008-emergency-sms.md).
 */
class EmergencyChannel(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "org.mediqore/emergency")
    private val main = Handler(Looper.getMainLooper())
    private val sentAction = "${context.packageName}.SMS_SENT"
    private val deliveredAction = "${context.packageName}.SMS_DELIVERED"
    private var nextRequest = (System.currentTimeMillis() and 0xFFFFFFF).toInt()
    private var ringtone: Ringtone? = null

    /** The parts of one message that are still to be reported. */
    private class Parts(var toSend: Int, var toDeliver: Int, var failed: Boolean = false)

    private val messages = HashMap<String, Parts>()

    private val reports = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val id = intent.getStringExtra("id") ?: return
            val parts = messages[id] ?: return
            if (intent.action == sentAction) {
                if (parts.failed) return
                if (resultCode != Activity.RESULT_OK) {
                    parts.failed = true
                    report(id, "failed")
                } else if (--parts.toSend == 0) {
                    report(id, "sent")
                }
            } else {
                // GSM 03.40 status: below 32 the message arrived, below 64 the network is still trying.
                val status = deliveryStatus(intent)
                if (status >= 64) {
                    parts.failed = true
                    report(id, "failed")
                } else if (status < 32 && !parts.failed && --parts.toDeliver == 0) {
                    messages.remove(id)
                    report(id, "delivered")
                }
            }
        }
    }

    init {
        channel.setMethodCallHandler(this)
        val filter = IntentFilter().apply {
            addAction(sentAction)
            addAction(deliveredAction)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(reports, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            context.registerReceiver(reports, filter)
        }
    }

    fun dispose() {
        stopAlarm()
        channel.setMethodCallHandler(null)
        context.unregisterReceiver(reports)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "sendSms" -> {
                    sendSms(call.argument<String>("id")!!, call.argument<String>("number")!!, call.argument<String>("text")!!)
                    result.success(null)
                }
                "hasCellular" -> result.success(hasCellular())
                "startAlarm" -> {
                    startAlarm(call.argument<Int>("seconds")!!)
                    result.success(null)
                }
                "stopAlarm" -> {
                    stopAlarm()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            // For example no SEND_SMS permission; the message has patient details, so only the type.
            result.error("EMERGENCY_CHANNEL", error.javaClass.simpleName, null)
        }
    }

    private fun report(id: String, status: String) = channel.invokeMethod("smsReport", mapOf("id" to id, "status" to status))

    private fun sendSms(id: String, number: String, text: String) {
        val manager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(SmsManager::class.java)
        } else {
            @Suppress("DEPRECATION")
            SmsManager.getDefault()
        }
        val parts = manager.divideMessage(text)
        messages[id] = Parts(parts.size, parts.size)
        try {
            manager.sendMultipartTextMessage(
                number,
                null,
                parts,
                ArrayList(parts.map { pending(sentAction, id) }),
                ArrayList(parts.map { pending(deliveredAction, id) }),
            )
        } catch (error: Exception) {
            messages.remove(id)
            throw error
        }
    }

    // A new request code each time, or Android would reuse the previous message's intent.
    private fun pending(action: String, id: String): PendingIntent {
        val intent = Intent(action).setPackage(context.packageName).putExtra("id", id)
        // Android adds the delivery report to the intent, so it has to be mutable.
        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        return PendingIntent.getBroadcast(context, nextRequest++, intent, PendingIntent.FLAG_ONE_SHOT or mutable)
    }

    private fun deliveryStatus(intent: Intent): Int {
        val pdu = intent.getByteArrayExtra("pdu") ?: return 0
        return SmsMessage.createFromPdu(pdu, intent.getStringExtra("format"))?.status ?: 0
    }

    private fun hasCellular(): Boolean {
        val phone = context.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        return phone.simState == TelephonyManager.SIM_STATE_READY && !phone.networkOperator.isNullOrEmpty()
    }

    private fun startAlarm(seconds: Int) {
        stopAlarm()
        val sound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        ringtone = RingtoneManager.getRingtone(context, sound)?.apply {
            audioAttributes = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build()
            play()
        }
        val pattern = longArrayOf(0, 600, 400)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator().vibrate(VibrationEffect.createWaveform(pattern, 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator().vibrate(pattern, 0)
        }
        main.postDelayed(::stopAlarm, seconds * 1000L)
    }

    private fun stopAlarm() {
        main.removeCallbacksAndMessages(null)
        ringtone?.stop()
        ringtone = null
        vibrator().cancel()
    }

    @Suppress("DEPRECATION")
    private fun vibrator() = context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
}
