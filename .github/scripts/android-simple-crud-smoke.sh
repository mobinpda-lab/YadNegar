#!/usr/bin/env bash
set -euo pipefail

package="com.mobinpda.lab.yadnegar.simple"
activity="com.mobinpda.lab.yadnegar.MainActivity"
evidence="build/android-smoke-evidence"
mkdir -p "$evidence"

dump_ui() {
  # The API 35 emulator can briefly show a system ANR dialog for Quickstep
  # while the launcher is transitioning. This is not an app ANR. Wait for
  # the launcher to recover, but never dismiss an ANR dialog owned by YadNegar.
  for attempt in 1 2 3; do
    adb shell uiautomator dump /sdcard/yadnegar-window.xml >/dev/null 2>&1
    adb shell cat /sdcard/yadnegar-window.xml | tr -d '\r' > "$evidence/simple-window.xml"
    if ! grep -Fq 'text="Quickstep isn\x27t responding"' "$evidence/simple-window.xml"; then
      break
    fi
    python3 - "$evidence/simple-window.xml" <<'PY'
import sys, re, xml.etree.ElementTree as ET
root=ET.parse(sys.argv[1]).getroot()
for node in root.iter("node"):
    if node.attrib.get("resource-id") == "android:id/aerr_wait":
        nums=list(map(int,re.findall(r"\d+",node.attrib.get("bounds",""))))
        if len(nums)==4:
            print((nums[0]+nums[2])//2, (nums[1]+nums[3])//2)
            raise SystemExit(0)
raise SystemExit("Quickstep ANR dialog has no Wait control")
PY
    read -r x y < <(python3 - "$evidence/simple-window.xml" <<'PY'
import sys, re, xml.etree.ElementTree as ET
root=ET.parse(sys.argv[1]).getroot()
for node in root.iter("node"):
    if node.attrib.get("resource-id") == "android:id/aerr_wait":
        nums=list(map(int,re.findall(r"\d+",node.attrib.get("bounds",""))))
        if len(nums)==4:
            print((nums[0]+nums[2])//2, (nums[1]+nums[3])//2)
            raise SystemExit(0)
raise SystemExit("Quickstep ANR dialog has no Wait control")
PY
)
    adb shell input tap "$x" "$y"
    sleep 5
  done
  if grep -Fq 'text="Quickstep isn\x27t responding"' "$evidence/simple-window.xml"; then
    echo "Android emulator launcher (Quickstep) remained unresponsive; YadNegar UI smoke cannot proceed." >&2
    exit 1
  fi
}

tap_text() {
  local wanted="$1"
  dump_ui
  python3 - "$evidence/simple-window.xml" "$wanted" <<'PY' > "$evidence/tap-bounds.txt"
import sys, xml.etree.ElementTree as ET
root=ET.parse(sys.argv[1]).getroot()
wanted=sys.argv[2]
nodes=list(root.iter("node"))
# Prefer exact labels so a dialog title such as "حذف کار" is not
# mistaken for the actual "حذف" confirmation button.
exact=[node for node in nodes if node.attrib.get("text","")==wanted or node.attrib.get("content-desc","")==wanted]
matches=exact or [node for node in nodes if wanted in node.attrib.get("text","") or wanted in node.attrib.get("content-desc","")]
for node in matches:
        target=node
        # Prefer the nearest clickable ancestor.
        parent_map={child:parent for parent in root.iter() for child in parent}
        while target is not None and target.attrib.get("clickable") != "true":
            target=parent_map.get(target)
        target=target or node
        bounds=target.attrib.get("bounds","")
        if bounds:
            import re
            nums=list(map(int,re.findall(r"\d+",bounds)))
            x=(nums[0]+nums[2])//2
            y=(nums[1]+nums[3])//2
            nav=[n for n in root.iter("node") if n.attrib.get("resource-id")=="android:id/navigationBarBackground"]
            if nav:
                nav_nums=list(map(int,re.findall(r"\d+",nav[0].attrib.get("bounds",""))))
                if y >= nav_nums[1]:
                    raise SystemExit(f"Tap target {wanted!r} overlaps Android navigation area: y={y}, top={nav_nums[1]}")
            print(x, y)
            raise SystemExit(0)
raise SystemExit("UI text not found: "+wanted)
PY
  read -r x y < "$evidence/tap-bounds.txt"
  adb shell input tap "$x" "$y"
  sleep 1
}

tap_edit_field() {
  dump_ui
  python3 - "$evidence/simple-window.xml" <<'PY' > "$evidence/edit-bounds.txt"
import sys, xml.etree.ElementTree as ET, re
root=ET.parse(sys.argv[1]).getroot()
for node in root.iter("node"):
    if node.attrib.get("class","").endswith("EditText"):
        nums=list(map(int,re.findall(r"\d+",node.attrib.get("bounds",""))))
        print((nums[0]+nums[2])//2, (nums[1]+nums[3])//2)
        raise SystemExit(0)
raise SystemExit("EditText not found")
PY
  read -r x y < "$evidence/edit-bounds.txt"
  adb shell input tap "$x" "$y"
  sleep 1
}

type_ascii() {
  adb shell input text "$1"
  sleep 1
}

hide_keyboard() {
  adb shell input keyevent 4
  sleep 1
}

assert_text() {
  local wanted="$1"
  dump_ui
  grep -Fq "$wanted" "$evidence/simple-window.xml" || {
    echo "Expected visible UI text not found: $wanted" >&2
    cat "$evidence/simple-window.xml" >&2
    exit 1
  }
}

assert_store() {
  adb shell "run-as $package cat files/simple_events.json" > "$evidence/simple-events.json"
  python3 - "$evidence/simple-events.json" "$1" "$2" <<'PY'
import json,sys
data=json.load(open(sys.argv[1],encoding="utf-8"))
assert data.get("schemaVersion")==1, data
events=data.get("events",[])
assert len(events)==int(sys.argv[2]), (len(events),sys.argv[2],data)
if events:
    assert len(events[0].get("entries",[]))==int(sys.argv[3]), data
PY
}

# Create a real Event through the Simple app UI.
tap_text "کار جدید"
assert_text "کار جدید"
tap_edit_field
type_ascii "Smoke%sevent"
hide_keyboard
tap_text "ذخیره"
sleep 2
assert_text "Smoke event"

# Open that Event and create two Entries through the actual editor.
tap_text "Smoke event"
assert_text "ثبت پیگیری"
tap_text "ثبت پیگیری"
assert_text "پیگیری جدید"
tap_edit_field
type_ascii "First%sfollowup"
assert_text "First followup"
hide_keyboard
tap_text "ذخیره"
sleep 2
assert_text "First followup"

tap_text "ثبت پیگیری"
tap_edit_field
type_ascii "Second%sfollowup"
assert_text "Second followup"
hide_keyboard
tap_text "ذخیره"
sleep 2
assert_text "Second followup"
assert_store 1 2

# Prove the records survive a real Android process stop and cold relaunch.
adb shell am force-stop "$package"
adb shell am start -W -n "$package/$activity" | tee "$evidence/simple-relaunch.txt"
sleep 5
assert_text "Smoke event"
assert_store 1 2

# Exercise Event rename through its overflow menu.
sleep 2
tap_text "گزینه‌ها"
tap_text "ویرایش"
assert_text "ویرایش کار"
tap_edit_field
adb shell input keyevent 123
for _ in $(seq 1 20); do adb shell input keyevent 67; done
type_ascii "Renamed%sevent"
hide_keyboard
tap_text "ذخیره"
sleep 2
assert_text "Renamed event"
assert_store 1 2

# Delete the disposable test Event through the UI and verify the store is empty.
tap_text "گزینه‌ها"
tap_text "حذف"
tap_text "حذف"
sleep 2
assert_store 0 0

printf 'simple_ui_create=passed\nsimple_ui_entries=passed\nsimple_process_relaunch=passed\nsimple_data_persisted=passed\nsimple_event_rename=passed\nsimple_event_delete=passed\n' | tee "$evidence/SIMPLE_CRUD_RESULT.txt"
