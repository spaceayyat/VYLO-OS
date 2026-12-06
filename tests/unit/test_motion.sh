#!/usr/bin/env bash
# Motion rules: every window passes the reduce-motion setting to its Theme, the
# Theme zeroes every duration when it is on, and animations take their time
# from the Theme (looping or fixed-length ones must be switched off by it).
cd "$(dirname "$0")/../.." || exit 1
pass=0; fail=0
ok() { echo "  PASS  $1"; pass=$((pass+1)); }
no() { echo "  FAIL  $1"; fail=$((fail+1)); }

theme=shared/theme/Theme.qml
for token in fast slide medium slow rise; do
    if grep -Eq "readonly property int ${token}: reducedMotion \? 0" "$theme"; then ok "Theme.$token is 0 when motion is reduced"; else no "Theme.$token ignores reduced motion"; fi
done
if grep -Eq "readonly property real pressed: reducedMotion \? 1" "$theme"; then ok "pressed controls do not shrink when motion is reduced"; else no "Theme.pressed ignores reduced motion"; fi

while IFS= read -r f; do
    if grep -q "reducedMotion: Sys.prefs.reducedMotion === true" "$f"; then ok "$f passes reducedMotion"; else no "$f does not pass reducedMotion"; fi
done < <(grep -l "Theme {" desktop/*/*.qml)

# A fixed duration is only allowed on an animation that is switched off by reduced motion.
for f in desktop/*/*.qml shared/ui/*.qml; do
    bad=$(grep -nE "duration: [0-9]+" "$f" | grep -vE "reducedMotion" )
    if [ -z "$bad" ]; then ok "$f has no unguarded fixed durations"; continue; fi
    # allow when the enclosing animation has a running/guard line within 3 lines before
    unguarded=""
    while IFS= read -r line; do
        n=${line%%:*}
        if ! sed -n "$((n>4?n-4:1)),${n}p" "$f" | grep -q "reducedMotion\|th.reducedMotion"; then unguarded="$unguarded $n"; fi
    done <<< "$bad"
    if [ -z "$unguarded" ]; then ok "$f fixed durations are guarded"; else no "$f has fixed durations at lines:$unguarded"; fi
done
echo "[vylo] Result: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
