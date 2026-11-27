package de.braininger.lite

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle

/** Unsichtbare Zwischenseite: startet oder stoppt die Aufnahme (auch bei gesperrtem Bildschirm). */
class StartActivity : Activity() {
    companion object {
        const val EXTRA_WAS = "was"
        const val STARTEN = "starten"
        const val STOPPEN = "stoppen"
        /**
         * Nur vom Laptop per adb (Manifest verlangt WRITE_SECURE_SETTINGS): holt die App aus dem Zustand „gestoppt“.
         * Am 27.11.2026 beendete Android die App wegen Speichermangel, danach stand sie auf stopped=true. In diesem
         * Zustand kommen Broadcasts nicht an (auf MuditaOS K 2.0 auch nicht mit --include-stopped-packages), nur das
         * Öffnen einer Seite weckt sie. Die Aufnahme von 08:32 lag deshalb zwei Stunden am Kompakt.
         */
        const val WECKEN = "wecken"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        setShowWhenLocked(true)
        super.onCreate(savedInstanceState)
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            startActivity(Intent(this, LiteActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            finish()
            return
        }
        when (intent.getStringExtra(EXTRA_WAS)) {
            STARTEN -> if (!AufnahmeDienst.laeuft) AufnahmeDienst.starten(this)
            STOPPEN -> AufnahmeDienst.stoppen(this)
            WECKEN -> {
                Lager.protokoll(this, "Vom Laptop geweckt")
                AufnahmeDienst.bereitHalten(this)
                AbgleichJob.planen(this)
                val app = applicationContext
                Thread { Abgleich.laufen(app) }.start()
            }
        }
        finish()
    }
}
