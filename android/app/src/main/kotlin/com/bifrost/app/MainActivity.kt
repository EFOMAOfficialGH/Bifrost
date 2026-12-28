package com.bifrost.app

import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.net.wifi.WifiManager
import android.provider.OpenableColumns
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val sharedFiles = mutableListOf<String>()
    private val multicastLockTokens = mutableSetOf<String>()
    private lateinit var shareChannel: MethodChannel
    private lateinit var discoveryChannel: MethodChannel
    private lateinit var appTransferPlugin: AppTransferPlugin
    private var multicastLock: WifiManager.MulticastLock? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val appTransferChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AppTransferPlugin.CHANNEL)
        appTransferPlugin = AppTransferPlugin(this, appTransferChannel)
        appTransferChannel.setMethodCallHandler(appTransferPlugin)
        AppTransferReceiverRegistry.handler = appTransferPlugin::onInstallBroadcast
        shareChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bifrost/share")
        shareChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getSharedFiles" -> {
                    result.success(sharedFiles.toList())
                    sharedFiles.clear()
                }
                "shareBifrostApk" -> shareInstalledApk(result)
                "shareBifrostWindows" -> shareWindowsInstaller(result)
                else -> result.notImplemented()
            }
        }
        discoveryChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bifrost/discovery")
        discoveryChannel.setMethodCallHandler { call, result ->
            val token = call.argument<String>("token")
            if (token.isNullOrBlank()) {
                result.error("INVALID_LOCK_TOKEN", "A discovery lock token is required.", null)
                return@setMethodCallHandler
            }
            try {
                when (call.method) {
                    "acquireMulticastLock" -> {
                        if (multicastLockTokens.add(token)) {
                            val lock = multicastLock ?: (applicationContext.getSystemService(WIFI_SERVICE) as WifiManager)
                                .createMulticastLock("BifrostDiscovery").also {
                                    it.setReferenceCounted(false)
                                    multicastLock = it
                                }
                            if (!lock.isHeld) lock.acquire()
                        }
                        result.success(null)
                    }
                    "releaseMulticastLock" -> {
                        multicastLockTokens.remove(token)
                        if (multicastLockTokens.isEmpty()) {
                            multicastLock?.let { if (it.isHeld) it.release() }
                            multicastLock = null
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                if (call.method == "acquireMulticastLock") multicastLockTokens.remove(token)
                result.error("DISCOVERY_MULTICAST_LOCK_FAILED", error.message, null)
            }
        }
        collectSharedFiles(intent)
    }

    override fun onDestroy() {
        AppTransferReceiverRegistry.handler = null
        if (::discoveryChannel.isInitialized) discoveryChannel.setMethodCallHandler(null)
        multicastLockTokens.clear()
        multicastLock?.let { if (it.isHeld) it.release() }
        multicastLock = null
        super.onDestroy()
    }

    private fun shareInstalledApk(result: MethodChannel.Result) {
        try {
            val installedApk = File(applicationInfo.sourceDir)
            val shareableApk = File(cacheDir, "Bifrost-${BuildConfig.VERSION_NAME}.apk")
            installedApk.copyTo(shareableApk, overwrite = true)
            val uri = FileProvider.getUriForFile(this, "${BuildConfig.APPLICATION_ID}.fileprovider", shareableApk)
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = "application/vnd.android.package-archive"
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(Intent.createChooser(shareIntent, "Share Bifrost"))
            result.success(null)
        } catch (error: Exception) {
            result.error("SHARE_APK_FAILED", error.message, null)
        }
    }

    private fun shareWindowsInstaller(result: MethodChannel.Result) {
        try {
            val shareableInstaller = File(cacheDir, "Bifrost-Windows-${BuildConfig.VERSION_NAME}.exe")
            assets.open("bifrost-windows-installer.exe").use { input ->
                shareableInstaller.outputStream().use { output -> input.copyTo(output) }
            }
            val uri = FileProvider.getUriForFile(this, "${BuildConfig.APPLICATION_ID}.fileprovider", shareableInstaller)
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = "application/vnd.microsoft.portable-executable"
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(Intent.createChooser(shareIntent, "Share Bifrost Windows installer"))
            result.success(null)
        } catch (error: Exception) {
            result.error("SHARE_WINDOWS_FAILED", "The Windows installer is not included in this build.", error.message)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        collectSharedFiles(intent)
        if (::shareChannel.isInitialized && sharedFiles.isNotEmpty()) {
            shareChannel.invokeMethod("sharedFiles", sharedFiles.toList())
            sharedFiles.clear()
        }
    }

    private fun collectSharedFiles(intent: Intent?) {
        if (intent == null) return
        val uris = mutableListOf<Uri>()
        val stream = intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
        if (stream != null) uris.add(stream)
        val clipData = intent.clipData
        if (clipData != null) {
            for (index in 0 until clipData.itemCount) uris.add(clipData.getItemAt(index).uri)
        }
        uris.distinct().forEach { uri -> copyToShareCache(uri)?.let(sharedFiles::add) }
    }

    private fun copyToShareCache(uri: Uri): String? {
        return try {
            val originalName = queryDisplayName(uri) ?: "shared-file"
            val safeName = originalName.replace(Regex("[^a-zA-Z0-9._ -]"), "_").ifBlank { "shared-file" }
            val target = File(cacheDir, "bifrost-share-${System.currentTimeMillis()}-$safeName")
            contentResolver.openInputStream(uri)?.use { input -> target.outputStream().use { output -> input.copyTo(output) } }
            if (target.exists() && target.length() > 0) target.absolutePath else null
        } catch (_: Exception) {
            null
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        if (uri.scheme == "file") return uri.lastPathSegment
        val cursor: Cursor? = contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
        return cursor?.use { if (it.moveToFirst()) it.getString(0) else null }
    }
}
