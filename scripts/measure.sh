#!/bin/bash
# Measures idle CPU and memory of the built app, then stresses it and checks for leaks.
# Usage: scripts/measure.sh path/to/Lintel.app output-dir
set -u
APP="$1"; OUT="$2"; mkdir -p "$OUT"
BIN="$APP/Contents/MacOS/Lintel"
REPORT="$OUT/measurements.md"

cpu_seconds() { ps -o time= -p "$1" | awk -F'[:.]' '{ if (NF==4) print $1*3600+$2*60+$3+$4/100; else print $1*60+$2+$3/100 }'; }
rss_mb() { ps -o rss= -p "$1" | awk '{ printf "%.1f", $1/1024 }'; }

echo "# Measurements" > "$REPORT"
echo "" >> "$REPORT"
echo "Runner: $(sw_vers -productVersion), $(sysctl -n machdep.cpu.brand_string)" >> "$REPORT"

# 1. Idle, normal mode (real settings, media observers on, nothing playing)
"$BIN" > "$OUT/idle.log" 2>&1 &
PID=$!
sleep 15
START=$(cpu_seconds $PID); RSS_START=$(rss_mb $PID)
sleep 60
END=$(cpu_seconds $PID); RSS_END=$(rss_mb $PID)
IDLE_CPU=$(echo "$START $END" | awk '{ printf "%.3f", ($2-$1)/60*100 }')
echo "- Idle CPU over 60 s: ${IDLE_CPU}% (CPU time ${START}s -> ${END}s)" >> "$REPORT"
echo "- Idle memory: ${RSS_START} MB -> ${RSS_END} MB" >> "$REPORT"
kill $PID; wait $PID 2>/dev/null

# 2. Stress: 300 open/close cycles plus shelf fill/clear, then leaks
"$BIN" -UITest -SimulateNotch -UITestStress > "$OUT/stress.log" 2>&1 &
PID=$!
sleep 3
RSS_BEFORE=$(rss_mb $PID)
for i in $(seq 1 60); do grep -q LINTEL_STRESS_DONE "$OUT/stress.log" && break; sleep 1; done
grep -q LINTEL_STRESS_DONE "$OUT/stress.log" && STRESS="finished" || STRESS="did not finish in 60 s"
sleep 3
RSS_AFTER=$(rss_mb $PID)
echo "- Stress (300 panel toggles, 30 shelf fills): ${STRESS}; memory ${RSS_BEFORE} MB -> ${RSS_AFTER} MB" >> "$REPORT"
leaks $PID > "$OUT/leaks.txt" 2>&1
LEAKS_STATUS=$?
LEAK_LINE=$(grep -E "leaks? for [0-9]+ total" "$OUT/leaks.txt" | head -1)
echo "- leaks: ${LEAK_LINE:-could not run (exit $LEAKS_STATUS), see leaks.txt}" >> "$REPORT"
STRESS_CPU=$(ps -o %cpu= -p $PID | tr -d ' ')
kill $PID; wait $PID 2>/dev/null
if kill -0 $PID 2>/dev/null; then echo "- App did not quit on SIGTERM" >> "$REPORT"; fi
grep -iE "crash|fatal|exception" "$OUT/stress.log" "$OUT/idle.log" | head -5 >> "$REPORT" || true

cat "$REPORT"
# Fail the step if idle CPU is above 0.5%
awk -v c="$IDLE_CPU" 'BEGIN { exit (c > 0.5) }'
