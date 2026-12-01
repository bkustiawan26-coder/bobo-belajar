package id.bobo.bobo_belajar

import android.os.Bundle
import android.os.Process
import org.godotengine.godot.GodotActivity

class WorldActivity : GodotActivity() {
    companion object {
        const val EXTRA_PACK = "bobo_pack"
        const val EXTRA_CONTEXT = "bobo_context"
        const val EXTRA_SUMMARY = "bobo_summary"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        val pack = intent.getStringExtra(EXTRA_PACK) ?: WorldFiles.ensurePack(this).absolutePath
        if (intent.getStringArrayExtra("command_line_params") == null) {
            intent.putExtra("command_line_params", arrayOf("--main-pack", pack))
        }
        super.onCreate(savedInstanceState)
    }

    override fun onDestroy() {
        val finishing = isFinishing
        super.onDestroy()
        if (finishing) {
            Process.killProcess(Process.myPid())
        }
    }
}
