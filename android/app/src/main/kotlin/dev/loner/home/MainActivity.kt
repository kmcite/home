package dev.loner.home

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var launcherHost: LauncherApiHost? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val host = LauncherApiHost(applicationContext)
        launcherHost = host
        LauncherApi.setUp(flutterEngine.dartExecutor.binaryMessenger, host)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        LauncherApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        launcherHost = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}