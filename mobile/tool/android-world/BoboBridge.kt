package id.bobo.bobo_belajar

import android.app.Activity
import android.content.Intent
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import java.io.File

class BoboBridge(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName(): String = "BoboBridge"

    @UsedByGodot
    fun context(): String {
        val act = activity ?: return "{}"
        val path = act.intent?.getStringExtra(WorldActivity.EXTRA_CONTEXT) ?: File(WorldFiles.dir(act), "context.json").absolutePath
        return try {
            File(path).readText(Charsets.UTF_8)
        } catch (e: Exception) {
            "{}"
        }
    }

    @UsedByGodot
    fun event(json: String) {
        val act = activity ?: return
        WorldFiles.appendEvent(act, json)
    }

    @UsedByGodot
    fun finish(json: String) {
        val act = activity ?: return
        act.runOnUiThread {
            act.setResult(Activity.RESULT_OK, Intent().putExtra(WorldActivity.EXTRA_SUMMARY, json))
            act.finish()
        }
    }
}
