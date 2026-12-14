package dev.loner.home

import android.content.Context

class LauncherApiHost(context: Context) : LauncherApi {
    init {
        LauncherBridge.init(context)
    }

    override suspend fun getInstalledApps(): List<InstalledApp> =
        LauncherBridge.getInstalledApps()

    override suspend fun launchApp(packageName: String): Boolean =
        LauncherBridge.launchPackage(packageName)

    override suspend fun isDefaultHome(): Boolean = LauncherBridge.isDefaultHome()

    override suspend fun openDefaultHomeSettings() {
        LauncherBridge.openDefaultHomeSettings()
    }

    override suspend fun getRunningAppIds(): List<String> =
        LauncherBridge.getRunningAppIds()

    override suspend fun hasRunningAppsAccess(): Boolean =
        LauncherBridge.hasRunningAppsAccess()

    override suspend fun openRunningAppsAccessSettings() {
        LauncherBridge.openRunningAppsAccessSettings()
    }
}