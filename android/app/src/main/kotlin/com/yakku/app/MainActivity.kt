package com.yakku.app

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORY_CHANNEL)
            .setMethodCallHandler { call, result ->
                Log.d(TAG, "channel call: ${call.method}")
                when (call.method) {
                    "openDirect" -> {
                        openInstagramDirect(call.argument<String>("text"), result)
                    }
                    "shareToStory" -> {
                        val imagePath = call.argument<String>("imagePath")
                        val appId = call.argument<String>("appId")
                        Log.d(TAG, "args: imagePath=$imagePath appId=$appId")
                        if (imagePath.isNullOrEmpty() || appId.isNullOrEmpty()) {
                            result.error("bad_args", "imagePath and appId are required", null)
                            return@setMethodCallHandler
                        }
                        shareToInstagramStory(imagePath, appId, result)
                    }
                    "shareImage" -> {
                        val imagePath = call.argument<String>("imagePath")
                        val target = call.argument<String>("target")
                        if (imagePath.isNullOrEmpty() || target.isNullOrEmpty()) {
                            result.error("bad_args", "imagePath and target are required", null)
                            return@setMethodCallHandler
                        }
                        shareImageToApp(imagePath, target, call.argument<String>("text"), result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Opens Instagram's Story composer with the PNG at [imagePath] as background. */
    private fun shareToInstagramStory(
        imagePath: String,
        appId: String,
        result: MethodChannel.Result,
    ) {
        try {
            val file = File(imagePath)
            Log.d(TAG, "file exists=${file.exists()} size=${file.length()} path=${file.absolutePath}")
            if (!file.exists()) {
                result.error("missing_file", "Story image not found: $imagePath", null)
                return
            }
            if (!isPackageInstalled(INSTAGRAM_PACKAGE)) {
                Log.w(TAG, "Instagram package not visible/installed")
                result.success("notInstalled")
                return
            }
            val uri = FileProvider.getUriForFile(this, "$packageName.storyfileprovider", file)
            Log.d(TAG, "content uri=$uri")
            val intent = Intent(STORY_ACTION).apply {
                setDataAndType(uri, "image/png")
                setPackage(INSTAGRAM_PACKAGE)
                putExtra("source_application", appId)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            val resolved = intent.resolveActivity(packageManager)
            Log.d(TAG, "resolved activity=$resolved")
            if (resolved == null) {
                result.error(
                    "no_handler",
                    "Instagram has no activity for $STORY_ACTION (image/png)",
                    null,
                )
                return
            }
            // Explicit grant as well: some devices ignore the intent flag alone.
            grantUriPermission(INSTAGRAM_PACKAGE, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            startActivity(intent)
            Log.d(TAG, "startActivity returned")
            result.success("opened")
        } catch (e: Exception) {
            Log.e(TAG, "shareToInstagramStory failed", e)
            result.error("share_failed", "${e.javaClass.simpleName}: ${e.message}", null)
        }
    }

    /**
     * Opens Instagram's send screen with [text] ready to send, and falls back
     * to the Direct inbox when that share screen is not available.
     */
    private fun openInstagramDirect(text: String?, result: MethodChannel.Result) {
        try {
            if (!isPackageInstalled(INSTAGRAM_PACKAGE)) {
                result.success("notInstalled")
                return
            }
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text ?: "")
                setPackage(INSTAGRAM_PACKAGE)
            }
            if (send.resolveActivity(packageManager) != null) {
                startActivity(send)
                result.success("opened")
                return
            }
            val inbox = Intent(Intent.ACTION_VIEW, Uri.parse("instagram://direct-inbox")).apply {
                setPackage(INSTAGRAM_PACKAGE)
            }
            if (inbox.resolveActivity(packageManager) == null) {
                result.success("notInstalled")
                return
            }
            startActivity(inbox)
            result.success("opened")
        } catch (e: Exception) {
            Log.e(TAG, "openInstagramDirect failed", e)
            result.error("direct_failed", "${e.javaClass.simpleName}: ${e.message}", null)
        }
    }

    /**
     * Shares a PNG to a specific installed app via ACTION_SEND + FileProvider.
     * [target] is one of: instagram, whatsapp, snapchat, facebook.
     * [text], when present, is sent along as the image caption.
     */
    private fun shareImageToApp(
        imagePath: String,
        target: String,
        text: String?,
        result: MethodChannel.Result,
    ) {
        try {
            val targetPackage = packageForTarget(target)
            if (targetPackage == null) {
                result.error("bad_args", "Unknown share target: $target", null)
                return
            }
            val file = File(imagePath)
            if (!file.exists()) {
                result.error("missing_file", "Image not found: $imagePath", null)
                return
            }
            if (!isPackageInstalled(targetPackage)) {
                result.success("notInstalled")
                return
            }
            val uri = FileProvider.getUriForFile(this, "$packageName.storyfileprovider", file)
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "image/png"
                putExtra(Intent.EXTRA_STREAM, uri)
                if (!text.isNullOrEmpty()) putExtra(Intent.EXTRA_TEXT, text)
                setPackage(targetPackage)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                clipData = android.content.ClipData.newUri(contentResolver, "yakku", uri)
            }
            if (intent.resolveActivity(packageManager) == null) {
                result.success("notInstalled")
                return
            }
            grantUriPermission(targetPackage, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            startActivity(intent)
            result.success("opened")
        } catch (e: Exception) {
            Log.e(TAG, "shareImageToApp failed target=$target", e)
            result.error("share_failed", "${e.javaClass.simpleName}: ${e.message}", null)
        }
    }

    private fun packageForTarget(target: String): String? =
        when (target) {
            "instagram" -> INSTAGRAM_PACKAGE
            "whatsapp" -> WHATSAPP_PACKAGE
            "snapchat" -> SNAPCHAT_PACKAGE
            "facebook" -> FACEBOOK_PACKAGE
            else -> null
        }

    private fun isPackageInstalled(pkg: String): Boolean =
        try {
            packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }

    private companion object {
        const val TAG = "YakkuStoryShare"
        const val STORY_CHANNEL = "com.yakku.app/instagram_story"
        const val STORY_ACTION = "com.instagram.share.ADD_TO_STORY"
        const val INSTAGRAM_PACKAGE = "com.instagram.android"
        const val WHATSAPP_PACKAGE = "com.whatsapp"
        const val SNAPCHAT_PACKAGE = "com.snapchat.android"
        const val FACEBOOK_PACKAGE = "com.facebook.katana"
    }
}
