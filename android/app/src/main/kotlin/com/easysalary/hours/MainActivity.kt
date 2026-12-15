package com.easysalary.hours

import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        const val SOUND_CHANNEL = "com.easysalary.hours/app_sound"
        private const val TAG = "AppSound"
    }

    private var coinPlayer: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
}
