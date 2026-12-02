package id.bobo.bobo_belajar

import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        const val ACTION_EXPORT = "id.bobo.action.EXPORT_DATA"
        const val TARGET_PACKAGE = "id.bobo.bobo_belajar3d"
    }

    private var exportCaller: String? = null
    private val io = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        val wantsExport = intent?.action == ACTION_EXPORT
        val caller = callingPackage
        if (wantsExport && caller == TARGET_PACKAGE) {
            exportCaller = caller
        }
        super.onCreate(savedInstanceState)
        if (wantsExport && exportCaller == null) {
            setResult(RESULT_CANCELED)
            finish()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.bobo/export").setMethodCallHandler { call, result ->
            when (call.method) {
                "pending" -> {
                    val caller = exportCaller
                    if (caller == null) {
                        result.success(null)
                    } else {
                        result.success(mapOf("caller" to caller, "trusted" to sameSignature(caller)))
                    }
                }
                "deliver" -> deliver(call.argument<String>("json") ?: "", result)
                "cancel" -> {
                    exportCaller = null
                    setResult(RESULT_CANCELED)
                    result.success(true)
                    finish()
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun sameSignature(caller: String): Boolean = try {
        packageManager.checkSignatures(packageName, caller) == PackageManager.SIGNATURE_MATCH
    } catch (e: Exception) {
        false
    }

    private fun deliver(json: String, result: MethodChannel.Result) {
        val caller = exportCaller
        if (caller == null || json.isEmpty()) {
            result.success(false)
            return
        }
        io.execute {
            try {
                val dir = File(cacheDir, "export")
                dir.mkdirs()
                val file = File(dir, "bobo-belajar-data.json")
                file.writeText(json, Charsets.UTF_8)
                val uri = FileProvider.getUriForFile(this, "$packageName.export", file)
                runOnUiThread {
                    grantUriPermission(caller, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    val data = Intent().setDataAndType(uri, "application/json").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    exportCaller = null
                    setResult(RESULT_OK, data)
                    result.success(true)
                    finish()
                }
            } catch (e: Exception) {
                runOnUiThread { result.error("export_failed", e.message, null) }
            }
        }
    }
}
