package app.liftright.liftright

import android.app.Application
import android.content.Context
import android.os.Build
import android.util.Log
import java.io.File

/**
 * Saves the stack trace of any crash so [LauncherActivity] can show it on the
 * next launch. Installed in attachBaseContext so it also covers crashes in
 * library start-up code that runs before onCreate.
 */
class LiftRightApplication : Application() {
    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            try {
                crashFile(base).writeText(
                    "Thread: ${thread.name}\n" +
                        "Device: ${Build.MANUFACTURER} ${Build.MODEL}, Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})\n\n" +
                        Log.getStackTraceString(error),
                )
            } catch (_: Throwable) {
            }
            previous?.uncaughtException(thread, error)
        }
    }

    companion object {
        fun crashFile(context: Context) = File(context.filesDir, "last_crash.txt")
    }
}
