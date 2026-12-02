package id.bobo.bobo_belajar

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        const val OLD_PACKAGE = "id.bobo.bobo_belajar"
        const val ACTION_EXPORT = "id.bobo.action.EXPORT_DATA"
    }

    private val requestWorld = 4104
    private val requestMigrate = 4105
    private var pending: MethodChannel.Result? = null
    private var pendingMigrate: MethodChannel.Result? = null
    private val io = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.bobo/world").setMethodCallHandler { call, result ->
            when (call.method) {
                "available" -> result.success(WorldFiles.packAvailable(this))
                "open" -> openWorld(call.argument<String>("context") ?: "{}", result)
                "events" -> io.execute {
                    val lines = WorldFiles.readEvents(this)
                    runOnUiThread { result.success(lines) }
                }
                "clear" -> io.execute {
                    WorldFiles.dropEvents(this, call.argument<Int>("count") ?: 0)
                    runOnUiThread { result.success(true) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.bobo/migrate").setMethodCallHandler { call, result ->
            when (call.method) {
                "installed" -> result.success(oldAppInstalled())
                "request" -> requestOldData(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun oldAppInstalled(): Boolean = try {
        packageManager.getPackageInfo(OLD_PACKAGE, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun requestOldData(result: MethodChannel.Result) {
        if (pendingMigrate != null) {
            result.error("busy", "Pemindahan data sedang berjalan.", null)
            return
        }
        if (!oldAppInstalled()) {
            result.error("not_installed", "BOBO Belajar tidak terpasang.", null)
            return
        }
        val intent = Intent(ACTION_EXPORT).setPackage(OLD_PACKAGE)
        if (intent.resolveActivity(packageManager) == null) {
            result.error("old_version", "BOBO Belajar perlu diperbarui.", null)
            return
        }
        pendingMigrate = result
        try {
            startActivityForResult(intent, requestMigrate)
        } catch (e: ActivityNotFoundException) {
            pendingMigrate = null
            result.error("old_version", "BOBO Belajar perlu diperbarui.", null)
        }
    }

    private fun openWorld(context: String, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "Dunia 3D sedang dibuka.", null)
            return
        }
        pending = result
        io.execute {
            try {
                val pack = WorldFiles.ensurePack(this)
                val ctx = WorldFiles.writeContext(this, context)
                runOnUiThread {
                    val intent = Intent(this, WorldActivity::class.java)
                    intent.putExtra(WorldActivity.EXTRA_PACK, pack.absolutePath)
                    intent.putExtra(WorldActivity.EXTRA_CONTEXT, ctx.absolutePath)
                    intent.putExtra("command_line_params", arrayOf("--main-pack", pack.absolutePath))
                    startActivityForResult(intent, requestWorld)
                }
            } catch (e: Exception) {
                runOnUiThread {
                    pending?.error("open_failed", "Dunia 3D tidak bisa dibuka: ${e.message}", null)
                    pending = null
                }
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == requestMigrate) {
            val r = pendingMigrate
            pendingMigrate = null
            val uri = data?.data
            if (resultCode != RESULT_OK || uri == null) {
                r?.success(null)
                return
            }
            io.execute {
                try {
                    val text = contentResolver.openInputStream(uri)?.use { it.readBytes().toString(Charsets.UTF_8) }
                    runOnUiThread { r?.success(text) }
                } catch (e: Exception) {
                    runOnUiThread { r?.error("read_failed", e.message, null) }
                }
            }
            return
        }
        if (requestCode == requestWorld) {
            pending?.success(mapOf("summary" to (data?.getStringExtra(WorldActivity.EXTRA_SUMMARY) ?: ""), "ok" to (resultCode == RESULT_OK)))
            pending = null
        }
    }

    @Suppress("unused")
    private fun worldDir(): File = WorldFiles.dir(this)
}
