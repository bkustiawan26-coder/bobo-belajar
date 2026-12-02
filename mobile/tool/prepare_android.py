import os
import pathlib
import re
import shutil
import sys

root = pathlib.Path(__file__).resolve().parent.parent
app_dir = root / "android" / "app"
manifest = app_dir / "src" / "main" / "AndroidManifest.xml"
if not manifest.exists():
    sys.exit("android/ belum ada. Jalankan: flutter create --platforms=android --org id.bobo --project-name bobo_belajar .")

text = manifest.read_text(encoding="utf-8")
text = re.sub(r'\s*<uses-permission android:name="android.permission.INTERNET"\s*/>', "", text)
text = text.replace(' android:usesCleartextTraffic="true"', "")
text = re.sub(r'android:label="[^"]*"', 'android:label="BOBO Belajar"', text, count=1)
extra_queries = '        <intent>\n            <action android:name="android.intent.action.TTS_SERVICE"/>\n        </intent>\n'
if "TTS_SERVICE" not in text:
    if "<queries>" in text:
        text = text.replace("<queries>\n", "<queries>\n" + extra_queries, 1)
    else:
        text = text.replace("</manifest>", "    <queries>\n" + extra_queries + "    </queries>\n</manifest>", 1)
if "android.permission.RECORD_AUDIO" not in text:
    text = re.sub(r"(<manifest[^>]*>)", r'\1\n    <uses-permission android:name="android.permission.RECORD_AUDIO"/>', text, count=1)
manifest.write_text(text, encoding="utf-8")

res_src = root / "tool" / "android-res"
for d in res_src.glob("mipmap-*"):
    target = app_dir / "src" / "main" / "res" / d.name
    target.mkdir(parents=True, exist_ok=True)
    shutil.copy2(d / "ic_launcher.png", target / "ic_launcher.png")

signing_head = (
    "import java.io.FileInputStream\nimport java.util.Properties\n\n"
)
signing_props = (
    'val keystoreProperties = Properties()\n'
    'val keystorePropertiesFile = rootProject.file("key.properties")\n'
    'if (keystorePropertiesFile.exists()) {\n'
    '    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n'
    '}\n\n'
)
signing_config = (
    '    signingConfigs {\n'
    '        create("release") {\n'
    '            if (keystorePropertiesFile.exists()) {\n'
    '                keyAlias = keystoreProperties["keyAlias"] as String\n'
    '                keyPassword = keystoreProperties["keyPassword"] as String\n'
    '                storeFile = file(keystoreProperties["storeFile"] as String)\n'
    '                storePassword = keystoreProperties["storePassword"] as String\n'
    '            }\n'
    '        }\n'
    '    }\n\n'
    '    buildTypes {'
)

kts = app_dir / "build.gradle.kts"
groovy = app_dir / "build.gradle"
if kts.exists():
    g = kts.read_text(encoding="utf-8")
    g = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24", g)
    if "keystoreProperties" not in g:
        g = signing_head + g
        g = g.replace("android {", signing_props + "android {", 1)
        g = g.replace("    buildTypes {", signing_config, 1)
        g = re.sub(
            r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
            'signingConfig = if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")',
            g,
            count=1,
        )
    kts.write_text(g, encoding="utf-8")
elif groovy.exists():
    g = groovy.read_text(encoding="utf-8")
    g = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 24", g)
    groovy.write_text(g, encoding="utf-8")

world_pck = pathlib.Path(os.environ.get("WORLD_PCK", root / "tool" / "world.pck"))
if world_pck.exists():
    text = manifest.read_text(encoding="utf-8")
    text = re.sub(r'android:label="[^"]*"', 'android:label="BOBO Belajar 3D"', text, count=1)
    if "WorldActivity" not in text:
        activity = (
            '        <activity\n'
            '            android:name=".WorldActivity"\n'
            '            android:process=":world"\n'
            '            android:exported="' + ("true" if os.environ.get("WORLD_EXPORTED") == "1" else "false") + '"\n'
            '            android:screenOrientation="sensorLandscape"\n'
            '            android:launchMode="singleTask"\n'
            '            android:excludeFromRecents="true"\n'
            '            android:resizeableActivity="false"\n'
            '            android:configChanges="orientation|keyboardHidden|screenSize|smallestScreenSize|density|keyboard|navigation|screenLayout|uiMode"\n'
            '            android:theme="@android:style/Theme.Black.NoTitleBar.Fullscreen" />\n'
            '        <meta-data android:name="org.godotengine.plugin.v2.BoboBridge" android:value="id.bobo.bobo_belajar.BoboBridge" />\n'
        )
        text = text.replace("    </application>", activity + "    </application>", 1)
    if 'android:name="id.bobo.bobo_belajar"/>' not in text:
        old_app = '        <package android:name="id.bobo.bobo_belajar"/>\n'
        if "<queries>" in text:
            text = text.replace("<queries>\n", "<queries>\n" + old_app, 1)
        else:
            text = text.replace("</manifest>", "    <queries>\n" + old_app + "    </queries>\n</manifest>", 1)
    if "glEsVersion" not in text:
        text = re.sub(r"(<manifest[^>]*>)", r'\1\n    <uses-feature android:glEsVersion="0x00030000" android:required="true"/>', text, count=1)
    manifest.write_text(text, encoding="utf-8")
    kotlin_dir = app_dir / "src" / "main" / "kotlin" / "id" / "bobo" / "bobo_belajar"
    kotlin_dir.mkdir(parents=True, exist_ok=True)
    for kt in (root / "tool" / "android-world").glob("*.kt"):
        shutil.copy2(kt, kotlin_dir / kt.name)
    shutil.copy2(root / "tool" / "android-world" / "proguard-rules.pro", app_dir / "proguard-rules.pro")
    assets = app_dir / "src" / "main" / "assets"
    assets.mkdir(parents=True, exist_ok=True)
    shutil.copy2(world_pck, assets / "world.pck")
    if kts.exists():
        g = kts.read_text(encoding="utf-8")
        g = g.replace('applicationId = "id.bobo.bobo_belajar"', 'applicationId = "id.bobo.bobo_belajar3d"')
        aar = os.environ.get("GODOT_AAR", "")
        if aar and pathlib.Path(aar).exists() and "godot-lib.aar" not in g:
            libs = app_dir / "libs"
            libs.mkdir(parents=True, exist_ok=True)
            shutil.copy2(aar, libs / "godot-lib.aar")
            deps = ['    implementation(files("libs/godot-lib.aar"))']
            deps_file = os.environ.get("GODOT_AAR_DEPS", "")
            if deps_file and pathlib.Path(deps_file).exists():
                for line in pathlib.Path(deps_file).read_text(encoding="utf-8").splitlines():
                    if line.strip():
                        deps.append('    implementation("' + line.strip() + '")')
            g = g.rstrip() + "\n\ndependencies {\n" + "\n".join(deps) + "\n}\n"
            print(f"godot-lib ramping dipakai: {aar}")
        elif "org.godotengine:godot" not in g and "godot-lib.aar" not in g:
            g = g.rstrip() + '\n\ndependencies {\n    implementation("org.godotengine:godot:' + os.environ.get("GODOT_LIB", "4.4.1.stable") + '")\n}\n'
        if "useLegacyPackaging" not in g:
            g = g.replace("android {", 'android {\n    packaging {\n        jniLibs {\n            useLegacyPackaging = true\n        }\n    }\n', 1)
        if "noCompress" not in g:
            g = g.replace("android {", 'android {\n    androidResources {\n        noCompress += listOf("pck")\n    }\n', 1)
        if "proguard-rules.pro" not in g:
            g = g.replace("        release {", '        release {\n            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")', 1)
        kts.write_text(g, encoding="utf-8")
    print(f"Dunia 3D dipasang: {world_pck} ({world_pck.stat().st_size} byte), app id id.bobo.bobo_belajar3d")

signed = (root / "android" / "key.properties").exists()
print(f"Android disiapkan (mode lokal, tanpa izin internet), signing {'rilis' if signed else 'debug'}.")
