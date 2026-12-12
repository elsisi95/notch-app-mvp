#!/bin/bash
# Builds the app with Address Sanitizer and Thread Sanitizer, runs the stress mode under each,
# and runs the core tests under Thread Sanitizer. Writes sanitizers.md; fails on any report.
set -u
OUT="$1"; mkdir -p "$OUT"
REPORT="$OUT/sanitizers.md"
STATUS=0
echo "# Sanitizer runs" > "$REPORT"; echo "" >> "$REPORT"

run_stress() { # name binary
  local name=$1 bin=$2 log="$OUT/stress-$1.log"
  "$bin" -UITest -SimulateNotch -UITestStress > "$log" 2>&1 &
  local pid=$!
  for i in $(seq 1 90); do grep -q LINTEL_STRESS_DONE "$log" && break; kill -0 $pid 2>/dev/null || break; sleep 1; done
  local done="no"; grep -q LINTEL_STRESS_DONE "$log" && done="yes"
  sleep 2
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
  local reports; reports=$(grep -cE "ERROR: AddressSanitizer|WARNING: ThreadSanitizer|runtime error:" "$log")
  echo "- $name stress: finished=$done, sanitizer reports=$reports" >> "$REPORT"
  if [ "$done" != "yes" ] || [ "$reports" != "0" ]; then
    STATUS=1
    grep -A12 -E "ERROR: AddressSanitizer|WARNING: ThreadSanitizer|runtime error:" "$log" | head -60 >> "$REPORT"
  fi
}

for SAN in address thread; do
  FLAG=$([ $SAN = address ] && echo "-enableAddressSanitizer YES" || echo "-enableThreadSanitizer YES")
  DD="build/san-$SAN"
  if xcodebuild build -project Lintel.xcodeproj -scheme Lintel -configuration Debug $FLAG \
       -derivedDataPath "$DD" > "$OUT/build-$SAN.log" 2>&1; then
    run_stress "$SAN" "$DD/Build/Products/Debug/Lintel.app/Contents/MacOS/Lintel"
  else
    echo "- $SAN build failed (see build-$SAN.log)" >> "$REPORT"; tail -30 "$OUT/build-$SAN.log"; STATUS=1
  fi
done

if (cd Packages/NotchCore && swift test --sanitize=thread > "../../$OUT/core-tsan.log" 2>&1); then
  echo "- Core tests under Thread Sanitizer: passed" >> "$REPORT"
else
  echo "- Core tests under Thread Sanitizer: FAILED (see core-tsan.log)" >> "$REPORT"; STATUS=1
fi
cat "$REPORT"
exit $STATUS
