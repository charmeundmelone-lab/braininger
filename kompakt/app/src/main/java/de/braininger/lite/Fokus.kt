package de.braininger.lite

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Fokus-Zeit (Pomodoro, Jans Wunsch 27.11.2026): 25 Minuten an einer Sache dranbleiben, dann 5 Minuten Pause.
 * Das Ende meldet der Wecker von Android (läuft auch bei dunklem Bildschirm und im Tiefschlaf) mit Vibration und
 * einem Hinweis. Gespeichert wird nur: Phase, Ende, woran Jan arbeitet.
 */
object Fokus {
    const val MINUTEN = 25
    const val PAUSE = 5
    private const val PREFS = "lite_fokus"
    private const val KANAL = "fokus"

    enum class Phase { FOKUS, PAUSE }
    class Stand(val phase: Phase, val ende: Long, val was: String) {
        /** Restminuten, aufgerundet („noch 1 Min“ bis zum Schluss). */
        val minuten: Int get() = (((ende - System.currentTimeMillis()) + 59_999) / 60_000).toInt().coerceAtLeast(0)
    }

    fun stand(c: Context): Stand? {
        val p = c.getSharedPreferences(PREFS, 0)
        val ende = p.getLong("ende", 0L)
        if (ende <= System.currentTimeMillis()) return null
        val phase = if (p.getString("phase", "fokus") == "pause") Phase.PAUSE else Phase.FOKUS
        return Stand(phase, ende, p.getString("was", "").orEmpty())
    }

    fun starten(c: Context, was: String) = setzen(c, Phase.FOKUS, MINUTEN, was).also { Summer.start(c) }

    fun beenden(c: Context) {
        c.getSharedPreferences(PREFS, 0).edit().clear().apply()
        c.getSystemService(AlarmManager::class.java)?.cancel(wecker(c))
        c.getSystemService(NotificationManager::class.java)?.cancel(7)
    }

    private fun setzen(c: Context, phase: Phase, minuten: Int, was: String) {
        val ende = System.currentTimeMillis() + minuten * 60_000L
        c.getSharedPreferences(PREFS, 0).edit()
            .putLong("ende", ende).putString("phase", if (phase == Phase.PAUSE) "pause" else "fokus").putString("was", was)
            .apply()
        val am = c.getSystemService(AlarmManager::class.java) ?: return
        try {
            if (am.canScheduleExactAlarms()) am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, ende, wecker(c))
            else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, ende, wecker(c))
        } catch (_: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, ende, wecker(c))
        }
    }

    private fun wecker(c: Context) = PendingIntent.getBroadcast(
        c, 7, Intent(c, FokusEmpfaenger::class.java), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    /** Vom Wecker gerufen: nach der Fokus-Zeit beginnt die Pause, nach der Pause ist Schluss. */
    fun weckerKlingelt(c: Context) {
        val p = c.getSharedPreferences(PREFS, 0)
        val war = p.getString("phase", null) ?: return
        val was = p.getString("was", "").orEmpty()
        if (war == "fokus") {
            setzen(c, Phase.PAUSE, PAUSE, was)
            Summer.geschafft(c)
            hinweis(c, "$MINUTEN Minuten geschafft", "Jetzt $PAUSE Minuten Pause. Aufstehen, trinken, durchatmen.")
        } else {
            p.edit().clear().apply()
            Summer.start(c)
            hinweis(c, "Pause vorbei", "Weiter geht's, wenn du magst.")
        }
        AufnahmeDienst.anstossen()
    }

    private fun hinweis(c: Context, titel: String, text: String) {
        val nm = c.getSystemService(NotificationManager::class.java) ?: return
        nm.createNotificationChannel(NotificationChannel(KANAL, "Fokus-Zeit", NotificationManager.IMPORTANCE_DEFAULT).apply {
            enableVibration(false) // vibriert schon über Summer, sonst doppelt
            setSound(null, null)
        })
        val oeffnen = PendingIntent.getActivity(c, 8, Intent(c, LiteActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        nm.notify(7, Notification.Builder(c, KANAL)
            .setSmallIcon(R.drawable.symbol)
            .setContentTitle(titel)
            .setContentText(text)
            .setContentIntent(oeffnen)
            .setAutoCancel(true)
            .build())
    }
}

class FokusEmpfaenger : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) = Fokus.weckerKlingelt(c)
}
