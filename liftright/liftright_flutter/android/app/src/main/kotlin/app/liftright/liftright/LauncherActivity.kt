package app.liftright.liftright

import android.app.Activity
import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Entry point. Normally it opens [MainActivity] at once. If the app crashed
 * last time, it first shows what happened, so a tester can share the report.
 */
class LauncherActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val report = lastCrashReport()
        if (report == null) {
            openApp()
            return
        }
        val pad = (16 * resources.displayMetrics.density).toInt()
        val text = TextView(this).apply {
            setTextIsSelectable(true)
            textSize = 12f
            setText("LiftRight closed unexpectedly last time.\nPlease tap Share and send this report.\n\n$report")
        }
        val share = Button(this).apply {
            setText("Share report")
            setOnClickListener {
                startActivity(
                    Intent.createChooser(
                        Intent(Intent.ACTION_SEND).setType("text/plain")
                            .putExtra(Intent.EXTRA_SUBJECT, "LiftRight crash report")
                            .putExtra(Intent.EXTRA_TEXT, report),
                        "Share report",
                    ),
                )
            }
        }
        val again = Button(this).apply {
            setText("Try again")
            setOnClickListener { openApp() }
        }
        setContentView(
            ScrollView(this).apply {
                addView(
                    LinearLayout(this@LauncherActivity).apply {
                        orientation = LinearLayout.VERTICAL
                        setPadding(pad, pad * 2, pad, pad)
                        addView(share)
                        addView(again)
                        addView(text)
                    },
                )
            },
        )
    }

    private fun openApp() {
        startActivity(Intent(this, MainActivity::class.java))
        finish()
    }

    /** The saved Java crash, else (Android 11+) a native crash or ANR the system recorded. Each is shown once. */
    private fun lastCrashReport(): String? {
        val file = LiftRightApplication.crashFile(this)
        if (file.exists()) {
            val text = runCatching { file.readText() }.getOrNull()
            file.delete()
            if (!text.isNullOrBlank()) return text
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return null
        val prefs = getSharedPreferences("crash_report", Context.MODE_PRIVATE)
        val seen = prefs.getLong("seen", 0L)
        val am = getSystemService(ActivityManager::class.java) ?: return null
        val exit = runCatching { am.getHistoricalProcessExitReasons(packageName, 0, 1).firstOrNull() }
            .getOrNull() ?: return null
        prefs.edit().putLong("seen", exit.timestamp).apply()
        if (exit.timestamp <= seen) return null
        val kind = when (exit.reason) {
            ApplicationExitInfo.REASON_CRASH -> "Java crash"
            ApplicationExitInfo.REASON_CRASH_NATIVE -> "Native crash"
            ApplicationExitInfo.REASON_ANR -> "App not responding"
            ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "Start-up failure"
            else -> return null
        }
        return "$kind\nDevice: ${Build.MANUFACTURER} ${Build.MODEL}, Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})\n" +
            "Status: ${exit.status}\nDescription: ${exit.description}"
    }
}
