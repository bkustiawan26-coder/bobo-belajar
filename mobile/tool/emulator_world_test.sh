#!/bin/bash
set -u
PKG=id.bobo.bobo_belajar3d
OUT=emu
mkdir -p $OUT
APK=build/app/outputs/flutter-apk/app-debug.apk
adb install -r -g "$APK" || exit 1
adb push ../world/build/emu-context.json /data/local/tmp/ctx.json
adb shell "cat /data/local/tmp/ctx.json | run-as $PKG sh -c 'mkdir -p files/world && cat > files/world/context.json'"
adb shell "run-as $PKG ls -la files/world" | tee $OUT/files.txt
adb logcat -c
adb shell am start -W -n $PKG/id.bobo.bobo_belajar.MainActivity | tee $OUT/start_main.txt
sleep 25
adb exec-out screencap -p > $OUT/emu_01_aplikasi.png
adb shell am force-stop $PKG
START=$(date +%s)
adb shell am start -W -n $PKG/id.bobo.bobo_belajar.WorldActivity | tee $OUT/start_world.txt
END=$(date +%s)
echo "launch_seconds=$((END-START))" | tee $OUT/metrics.txt
for i in $(seq -w 1 20); do
  sleep 4
  adb exec-out screencap -p > $OUT/emu_world_$i.png
done
DONE=0
for i in $(seq 1 40); do
  adb shell "run-as $PKG cat files/world/events.jsonl" > $OUT/events.jsonl 2>/dev/null
  if grep -q '"stage":"done"' $OUT/events.jsonl; then DONE=1; break; fi
  sleep 10
done
sleep 8
adb exec-out screencap -p > $OUT/emu_99_selesai.png
adb shell "run-as $PKG cat files/world/events.jsonl" > $OUT/events.jsonl 2>/dev/null
adb shell dumpsys meminfo $PKG:world > $OUT/meminfo_world.txt 2>&1
adb shell "pidof $PKG:world" > $OUT/pid_world_after.txt 2>&1
adb logcat -d > $OUT/logcat.txt
grep -iE "godot|BoboBridge|FATAL|AndroidRuntime" $OUT/logcat.txt | tail -200 > $OUT/logcat_godot.txt
ANSWERS=$(grep -c '"type":"answer"' $OUT/events.jsonl || true)
SESSION=$(grep -c '"type":"session_start"' $OUT/events.jsonl || true)
COMPLETED=$(grep -c '"type":"lesson_completed"' $OUT/events.jsonl || true)
FATAL=$(grep -c "FATAL EXCEPTION" $OUT/logcat.txt || true)
echo "autotest_done=$DONE answers=$ANSWERS session_start=$SESSION lesson_completed=$COMPLETED fatal=$FATAL" | tee -a $OUT/metrics.txt
grep -E '"stage":"(start|outdoor|classroom|lesson|done)"' $OUT/events.jsonl >> $OUT/metrics.txt
adb shell dumpsys gfxinfo $PKG > $OUT/gfxinfo.txt 2>&1
adb shell getprop ro.build.version.sdk >> $OUT/metrics.txt
adb shell wm size >> $OUT/metrics.txt
grep -m1 "OpenGL API" $OUT/logcat.txt >> $OUT/metrics.txt
echo "shader_link_errors=$(grep -c 'Program linking failed' $OUT/logcat.txt)" >> $OUT/metrics.txt
[ "$DONE" = "1" ] && [ "$SESSION" -ge 1 ] && [ "$ANSWERS" -ge 5 ] && [ "$FATAL" = "0" ]
