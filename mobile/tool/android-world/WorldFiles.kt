package id.bobo.bobo_belajar

import android.content.Context
import java.io.File

object WorldFiles {
    private const val ASSET = "world.pck"
    private val lock = Any()

    fun dir(context: Context): File = File(context.filesDir, "world").apply { mkdirs() }

    fun packAvailable(context: Context): Boolean = try {
        context.assets.open(ASSET).use { true }
    } catch (e: Exception) {
        false
    }

    private fun versionCode(context: Context): Long {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        return if (android.os.Build.VERSION.SDK_INT >= 28) info.longVersionCode else @Suppress("DEPRECATION") info.versionCode.toLong()
    }

    fun ensurePack(context: Context): File {
        val target = File(dir(context), "world-${versionCode(context)}.pck")
        val size = try {
            context.assets.openFd(ASSET).use { it.length }
        } catch (e: Exception) {
            -1L
        }
        if (target.exists() && (size <= 0 || target.length() == size)) {
            return target
        }
        dir(context).listFiles()?.filter { it.name.startsWith("world-") && it.name.endsWith(".pck") }?.forEach { it.delete() }
        val tmp = File(dir(context), "world.tmp")
        context.assets.open(ASSET).use { input -> tmp.outputStream().use { input.copyTo(it, 1 shl 16) } }
        if (!tmp.renameTo(target)) {
            throw IllegalStateException("gagal menyiapkan paket dunia")
        }
        return target
    }

    fun writeContext(context: Context, json: String): File {
        val f = File(dir(context), "context.json")
        val tmp = File(dir(context), "context.tmp")
        tmp.writeText(json, Charsets.UTF_8)
        tmp.renameTo(f)
        return f
    }

    fun events(context: Context): File = File(dir(context), "events.jsonl")

    fun appendEvent(context: Context, json: String) {
        synchronized(lock) {
            events(context).appendText(json.replace("\n", " ") + "\n", Charsets.UTF_8)
        }
    }

    fun readEvents(context: Context): List<String> = synchronized(lock) {
        val f = events(context)
        if (!f.exists()) emptyList() else f.readLines(Charsets.UTF_8).filter { it.isNotBlank() }
    }

    fun dropEvents(context: Context, count: Int) {
        synchronized(lock) {
            val f = events(context)
            if (!f.exists()) return
            val lines = f.readLines(Charsets.UTF_8).filter { it.isNotBlank() }
            val rest = lines.drop(count)
            if (rest.isEmpty()) f.delete() else f.writeText(rest.joinToString("\n", postfix = "\n"), Charsets.UTF_8)
        }
    }
}
