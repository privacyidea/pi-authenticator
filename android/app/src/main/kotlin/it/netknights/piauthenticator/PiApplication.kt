package it.netknights.piauthenticator

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.annotation.Keep
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.concurrent.TimeUnit

class PiApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        createPushNotificationChannel()
        // Keep a far-future no-op WorkRequest permanently enqueued so WorkManager never
        // disables RescheduleReceiver. Without this, toggling the receiver fires
        // ACTION_PACKAGE_CHANGED which causes AppWidgetServiceImpl to reset all widget
        // RemoteViews (flashing the initialLayout) and re-send ACTION_APPWIDGET_UPDATE.
        // See: https://issuetracker.google.com/issues/115575872
        val request = OneTimeWorkRequestBuilder<KeepAliveWorker>()
            .setInitialDelay(3650, TimeUnit.DAYS)
            .build()
        WorkManager.getInstance(this)
            .enqueueUniqueWork("rescheduleReceiverKeepAlive", ExistingWorkPolicy.KEEP, request)
    }

    /// FCM delivers notifications that open the app (cold start / background)
    /// to its fallback channel, which is created with IMPORTANCE_DEFAULT and
    /// therefore never shows a heads-up banner on Android 8+. Create our own
    /// high-importance channel (referenced from AndroidManifest.xml as the
    /// default notification channel) so push challenges appear on screen.
    private fun createPushNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channel = NotificationChannel(
            PUSH_NOTIFICATION_CHANNEL_ID,
            "Push authentication",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Sign-in requests requiring confirmation"
            enableLights(true)
        }
        manager.createNotificationChannel(channel)
    }

    companion object {
        const val PUSH_NOTIFICATION_CHANNEL_ID = "pi_push_auth"
    }
}

@Keep
class KeepAliveWorker(context: Context, params: WorkerParameters) : Worker(context, params) {
    override fun doWork(): Result = Result.success()
}
