package com.lumo.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.content.Context
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.lumo.app/native"
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "check_thermal_status" -> {
                    result.success(getThermalStatus())
                }
                "get_battery_optimization_status" -> {
                    result.success(isBatteryOptimizationIgnored())
                }
                "get_device_performance_class" -> {
                    result.success(getDevicePerformanceClass())
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getThermalStatus(): String {
        return try {
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            when (powerManager.currentThermalStatus) {
                PowerManager.THERMAL_STATUS_NONE -> "NONE"
                PowerManager.THERMAL_STATUS_LIGHT -> "LIGHT"
                PowerManager.THERMAL_STATUS_MODERATE -> "MODERATE"
                PowerManager.THERMAL_STATUS_SEVERE -> "SEVERE"
                PowerManager.THERMAL_STATUS_CRITICAL -> "CRITICAL"
                PowerManager.THERMAL_STATUS_EMERGENCY -> "EMERGENCY"
                PowerManager.THERMAL_STATUS_SHUTDOWN -> "SHUTDOWN"
                else -> "UNKNOWN"
            }
        } catch (e: Exception) {
            "NORMAL"
        }
    }

    private fun isBatteryOptimizationIgnored(): Boolean {
        return try {
            val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
            powerManager.isIgnoringBatteryOptimizations(packageName)
        } catch (e: Exception) {
            false
        }
    }

    private fun getDevicePerformanceClass(): String {
        val runtime = Runtime.getRuntime()
        val maxMemory = runtime.maxMemory() / (1024 * 1024) // MB
        val processors = runtime.availableProcessors()

        return when {
            maxMemory >= 512 && processors >= 8 -> "HIGH"
            maxMemory >= 256 && processors >= 4 -> "MEDIUM"
            else -> "LOW"
        }
    }
}
