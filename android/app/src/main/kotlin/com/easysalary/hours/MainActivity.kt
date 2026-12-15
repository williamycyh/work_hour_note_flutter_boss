package com.easysalary.hours

import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat

class MainActivity : FlutterActivity() {
    companion object {
        const val CHANNEL = "com.easysalary.hours/clock_shortcut"
        const val SOUND_CHANNEL = "com.easysalary.hours/app_sound"
        const val SHORTCUT_ID = "clock_toggle"
        const val EXTRA_CLOCK_SHORTCUT = "clock_shortcut_toggle"
        private const val TAG = "AppSound"

        private var pendingToggle = false
    }

    private var coinPlayer: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isPinSupported" ->
                        result.success(
                            ShortcutManagerCompat.isRequestPinShortcutSupported(this),
                        )
                    "isPinned" -> result.success(isShortcutPinned())
                    "requestPin" -> {
                        val label = call.argument<String>("label") ?: "Clock"
                        val longLabel = call.argument<String>("longLabel") ?: label
                        result.success(requestPinShortcut(label, longLabel))
                    }
                    "updateLabel" -> {
                        val label = call.argument<String>("label")
                            ?: return@setMethodCallHandler result.error(
                                "ARG",
                                "label required",
                                null,
                            )
                        val longLabel = call.argument<String>("longLabel") ?: label
                        updateShortcutLabel(label, longLabel)
                        result.success(true)
                    }
                    "consumePendingToggle" -> {
                        val pending = pendingToggle
                        pendingToggle = false
                        result.success(pending)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SOUND_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playCoinDrop" -> {
                        try {
                            playCoinDrop()
                            result.success(null)
                        } catch (e: Exception) {
                            Log.e(TAG, "playCoinDrop failed", e)
                            result.error("PLAY", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        handleShortcutIntent(intent)
    }

    /**
     * 系统 MediaPlayer + USAGE_MEDIA：输出直接跟 STREAM_MUSIC（媒体音量）走，
     * 不经过 audioplayers，也不手写 volume 倍率。
     */
    private fun playCoinDrop() {
        try {
            coinPlayer?.run {
                stop()
                release()
            }
        } catch (_: Exception) {
        }
        coinPlayer = null

        val mp = MediaPlayer()
        coinPlayer = mp
        mp.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build(),
        )

        // 请求短暂媒体焦点，让侧键优先调媒体音量
        val am = getSystemService(AUDIO_SERVICE) as AudioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            am.requestAudioFocus(
                android.media.AudioFocusRequest.Builder(
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK,
                )
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_MEDIA)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                            .build(),
                    )
                    .setAcceptsDelayedFocusGain(false)
                    .build(),
            )
        } else {
            @Suppress("DEPRECATION")
            am.requestAudioFocus(
                null,
                AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK,
            )
        }

        val afd = resources.openRawResourceFd(R.raw.coin_drop)
        mp.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
        afd.close()
        // 不要 setVolume：保留 1.0，让系统媒体滑条控制实际响度
        mp.setOnCompletionListener { player ->
            try {
                player.release()
            } catch (_: Exception) {
            }
            if (coinPlayer === player) coinPlayer = null
        }
        mp.prepare()
        mp.start()
    }

    override fun onDestroy() {
        try {
            coinPlayer?.release()
        } catch (_: Exception) {
        }
        coinPlayer = null
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleShortcutIntent(intent)
    }

    private fun handleShortcutIntent(intent: Intent?) {
        if (intent?.getBooleanExtra(EXTRA_CLOCK_SHORTCUT, false) != true) return
        intent.removeExtra(EXTRA_CLOCK_SHORTCUT)
        pendingToggle = true
    }

    private fun buildShortcutIntent(): Intent {
        return Intent(this, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            putExtra(EXTRA_CLOCK_SHORTCUT, true)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
    }

    private fun buildShortcutInfo(label: String, longLabel: String): ShortcutInfoCompat {
        return ShortcutInfoCompat.Builder(this, SHORTCUT_ID)
            .setShortLabel(label)
            .setLongLabel(longLabel)
            .setIcon(IconCompat.createWithResource(this, R.mipmap.ic_clock_shortcut))
            .setIntent(buildShortcutIntent())
            .build()
    }

    private fun requestPinShortcut(label: String, longLabel: String): Boolean {
        if (!ShortcutManagerCompat.isRequestPinShortcutSupported(this)) return false
        val shortcut = buildShortcutInfo(label, longLabel)
        return ShortcutManagerCompat.requestPinShortcut(this, shortcut, null)
    }

    private fun updateShortcutLabel(label: String, longLabel: String) {
        val shortcut = buildShortcutInfo(label, longLabel)
        ShortcutManagerCompat.updateShortcuts(this, listOf(shortcut))
        ShortcutManagerCompat.pushDynamicShortcut(this, shortcut)
    }

    private fun isShortcutPinned(): Boolean {
        if (!ShortcutManagerCompat.isRequestPinShortcutSupported(this)) return false
        return try {
            val pinned = ShortcutManagerCompat.getShortcuts(
                this,
                ShortcutManagerCompat.FLAG_MATCH_PINNED,
            )
            pinned.any { it.id == SHORTCUT_ID }
        } catch (_: Exception) {
            false
        }
    }
}
