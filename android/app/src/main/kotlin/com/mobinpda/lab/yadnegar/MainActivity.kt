package com.mobinpda.lab.yadnegar

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    private val channelName = "com.mobinpda.lab.yadnegar/widget"
    private val systemTimeChangesChannelName = "com.mobinpda.lab.yadnegar/system_time_changes"
    private var channel: MethodChannel? = null
    private var systemTimeChangeEventSink: EventChannel.EventSink? = null
    private var systemTimeChangeReceiver: BroadcastReceiver? = null
    private var pendingTaskId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "writeProjection" -> {
                        val projection = call.arguments as? Map<*, *>
                        if (projection == null) {
                            result.error("invalid_projection", "Widget projection is missing.", null)
                            return@setMethodCallHandler
                        }
                        writeProjection(projection)
                        YadNegarWidgetProvider.updateAll(this@MainActivity)
                        result.success(null)
                    }
                    "takePendingTask" -> {
                        result.success(pendingTaskId)
                        pendingTaskId = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, systemTimeChangesChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    systemTimeChangeEventSink = events
                    registerSystemTimeChangeReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    unregisterSystemTimeChangeReceiver()
                    systemTimeChangeEventSink = null
                }
            })
        channel?.invokeMethod("refreshProjection", null)
        deliverWidgetIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        registerSystemTimeChangeReceiver()
    }

    override fun onPause() {
        unregisterSystemTimeChangeReceiver()
        super.onPause()
    }

    override fun onDestroy() {
        unregisterSystemTimeChangeReceiver()
        super.onDestroy()
    }

    private fun registerSystemTimeChangeReceiver() {
        if (systemTimeChangeEventSink == null || systemTimeChangeReceiver != null) return

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                val action = intent?.action ?: return
                if (action == Intent.ACTION_TIME_CHANGED ||
                    action == Intent.ACTION_DATE_CHANGED ||
                    action == Intent.ACTION_TIMEZONE_CHANGED) {
                    systemTimeChangeEventSink?.success(action)
                }
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_DATE_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
        }

        try {
            // These are system broadcasts. Export only this receiver and require
            // the platform-only SET_TIME permission from the sender.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(
                    receiver,
                    filter,
                    "android.permission.SET_TIME",
                    null,
                    Context.RECEIVER_EXPORTED,
                )
            } else {
                @Suppress("DEPRECATION")
                registerReceiver(receiver, filter, "android.permission.SET_TIME", null)
            }
            systemTimeChangeReceiver = receiver
        } catch (error: RuntimeException) {
            systemTimeChangeEventSink?.error(
                "system_time_receiver_registration_failed",
                error.message,
                null,
            )
        }
    }

    private fun unregisterSystemTimeChangeReceiver() {
        val receiver = systemTimeChangeReceiver ?: return
        try {
            unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
            // The receiver may already have been detached with the Activity.
        } finally {
            systemTimeChangeReceiver = null
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        deliverWidgetIntent(intent)
    }

    private fun writeProjection(projection: Map<*, *>) {
        val json = JSONObject()
        json.put("items", JSONArray(projection["items"] as? List<*> ?: emptyList<Any>()))
        json.put("projects", JSONArray(projection["projects"] as? List<*> ?: emptyList<Any>()))
        json.put("categories", JSONArray(projection["categories"] as? List<*> ?: emptyList<Any>()))
        json.put("tags", JSONArray(projection["tags"] as? List<*> ?: emptyList<Any>()))
        getSharedPreferences(PROJECTION_PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(PROJECTION_JSON, json.toString())
            .apply()
    }

    private fun deliverWidgetIntent(intent: Intent?) {
        val taskId = intent?.getStringExtra(EXTRA_WIDGET_TASK_ID)?.trim().orEmpty()
        if (taskId.isNotEmpty()) {
            pendingTaskId = taskId
            channel?.invokeMethod("openTask", taskId)
        }
    }

    companion object {
        const val EXTRA_WIDGET_TASK_ID = "yadnegar_widget_task_id"
        const val PROJECTION_PREFS = "yadnegar_widget_projection"
        const val PROJECTION_JSON = "projection_json"
    }
}
