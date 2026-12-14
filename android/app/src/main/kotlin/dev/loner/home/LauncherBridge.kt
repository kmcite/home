package dev.loner.home

import android.app.ActivityManager
import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import android.os.Process
import android.provider.Settings
import java.io.File
import java.io.FileOutputStream

/** PackageManager helpers used by the Pigeon [LauncherApi] host. */
object LauncherBridge {
    private var appContext: Context? = null
    private var iconsDir: File? = null

    fun init(context: Context) {
        val ctx = context.applicationContext
        appContext = ctx
        iconsDir = File(ctx.cacheDir, "launcher_icons").apply { mkdirs() }
    }

    fun getInstalledApps(): List<InstalledApp> {
        val ctx = appContext ?: return emptyList()
        val pm = ctx.packageManager
        val mainIntent =
            Intent(Intent.ACTION_MAIN, null).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
            }
        val activities = pm.queryIntentActivities(mainIntent, PackageManager.MATCH_ALL)
        val byPackage = LinkedHashMap<String, InstalledApp>()
        for (resolveInfo in activities) {
            val pkg = resolveInfo.activityInfo.packageName
            if (byPackage.containsKey(pkg)) continue
            val label = resolveInfo.loadLabel(pm).toString()
            val iconPath = cacheIcon(pkg, resolveInfo.loadIcon(pm))
            byPackage[pkg] =
                InstalledApp(name = label, packageName = pkg, iconPath = iconPath)
        }
        return byPackage.values.sortedBy { it.name.lowercase() }
    }

    private fun cacheIcon(packageName: String, drawable: Drawable): String {
        val dir = iconsDir ?: return ""
        val file = File(dir, "$packageName.png")
        if (file.exists()) return file.absolutePath
        val bitmap = drawableToBitmap(drawable)
        FileOutputStream(file).use { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 92, out)
        }
        return file.absolutePath
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable && drawable.bitmap != null) {
            return drawable.bitmap
        }
        val width = if (drawable.intrinsicWidth > 0) drawable.intrinsicWidth else 96
        val height = if (drawable.intrinsicHeight > 0) drawable.intrinsicHeight else 96
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }

    fun launchPackage(packageName: String): Boolean {
        val ctx = appContext ?: return false
        val launch = ctx.packageManager.getLaunchIntentForPackage(packageName) ?: return false
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ctx.startActivity(launch)
        return true
    }

    fun openDefaultHomeSettings() {
        val ctx = appContext ?: return
        val intent = Intent(Settings.ACTION_HOME_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ctx.startActivity(intent)
    }

    fun hasRunningAppsAccess(): Boolean {
        val ctx = appContext ?: return false
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP_MR1) {
            return true
        }
        return hasUsageStatsAccess(ctx)
    }

    fun openRunningAppsAccessSettings() {
        val ctx = appContext ?: return
        val intent =
            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ctx.startActivity(intent)
    }

    fun getRunningAppIds(): List<String> {
        val ctx = appContext ?: return emptyList()
        val packages = LinkedHashSet<String>()
        packages.addAll(collectFromRunningProcesses(ctx))
        if (hasUsageStatsAccess(ctx)) {
            packages.addAll(collectFromUsageStats(ctx))
        }
        packages.remove(ctx.packageName)
        return packages.sorted()
    }

    private fun hasUsageStatsAccess(context: Context): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                appOps.unsafeCheckOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            } else {
                @Suppress("DEPRECATION")
                appOps.checkOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun collectFromRunningProcesses(context: Context): Set<String> {
        val activityManager =
            context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val packages = LinkedHashSet<String>()
        val maxImportance = ActivityManager.RunningAppProcessInfo.IMPORTANCE_PERCEPTIBLE
        for (process in activityManager.runningAppProcesses.orEmpty()) {
            if (process.importance > maxImportance) continue
            val fromPkgList = process.pkgList?.filter { it.isNotEmpty() }.orEmpty()
            if (fromPkgList.isNotEmpty()) {
                packages.addAll(fromPkgList)
            } else {
                process.processName
                    ?.substringBefore(':')
                    ?.takeIf { it.isNotEmpty() }
                    ?.let { packages.add(it) }
            }
        }
        return packages
    }

    private fun collectFromUsageStats(context: Context): Set<String> {
        val usageStatsManager =
            context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()
        val windowStart = now - 30_000
        val foreground = LinkedHashSet<String>()

        val usageEvents = usageStatsManager.queryEvents(windowStart, now)
        val event = UsageEvents.Event()
        while (usageEvents.hasNextEvent()) {
            usageEvents.getNextEvent(event)
            val pkg = event.packageName ?: continue
            when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED,
                UsageEvents.Event.MOVE_TO_FOREGROUND,
                -> foreground.add(pkg)

                UsageEvents.Event.ACTIVITY_PAUSED,
                UsageEvents.Event.MOVE_TO_BACKGROUND,
                -> foreground.remove(pkg)
            }
        }

        val stats =
            usageStatsManager.queryUsageStats(
                UsageStatsManager.INTERVAL_BEST,
                now - 60_000,
                now,
            )
        for (stat in stats.orEmpty()) {
            if (stat.lastTimeUsed > now - 8_000) {
                foreground.add(stat.packageName)
            }
        }

        return foreground
    }

    fun isDefaultHome(): Boolean {
        val ctx = appContext ?: return false
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val resolved = ctx.packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
            ?: return false
        return resolved.activityInfo.packageName == ctx.packageName
    }
}