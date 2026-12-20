package com.example.dsh_hermes_unified

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

class EngineManagerPlugin : MethodChannel.MethodCallHandler {
    private lateinit var context: Context

    private val allowedScripts = setOf(
        "bootstrap.sh",
        "install-hermes.sh",
        "install-bridge.sh",
        "start-dsh.sh",
        "stop-dsh.sh",
        "start-hermes.sh",
        "stop-hermes.sh",
        "health.sh",
    )

    fun register(engine: FlutterEngine, applicationContext: Context) {
        context = applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "appHome" -> result.success(context.filesDir.absolutePath)
            "readToken" -> result.success(readToken())
            "health" -> runScript("health.sh", emptyList(), result)
            "runScript" -> {
                val script = call.argument<String>("script") ?: ""
                val args = call.argument<List<String>>("args") ?: emptyList()
                if (script !in allowedScripts) {
                    result.success(mapOf("ok" to false, "exitCode" to 2, "output" to "script_not_allowed"))
                    return
                }
                runScript(script, args, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun readToken(): String {
        return runCatching {
            File(context.filesDir, "bridge/token.txt").readText().trim()
        }.getOrDefault("")
    }

    private fun runScript(script: String, args: List<String>, result: MethodChannel.Result) {
        val runtimeDir = File(context.filesDir, "runtime")
        val executable = File(runtimeDir, script)
        if (!executable.isFile) {
            result.success(mapOf("ok" to false, "exitCode" to 3, "output" to "script_missing: $script"))
            return
        }

        val builder = ProcessBuilder(listOf("sh", executable.absolutePath) + args)
        builder.directory(runtimeDir)
        builder.redirectErrorStream(true)

        val process = builder.start()
        val output = process.inputStream.bufferedReader().use { it.readText() }
        val code = process.waitFor()
        result.success(
            mapOf(
                "ok" to (code == 0),
                "exitCode" to code,
                "output" to output.takeLast(20_000),
            ),
        )
    }

    companion object {
        private const val CHANNEL = "dsh_hermes_unified/engine"
    }
}
