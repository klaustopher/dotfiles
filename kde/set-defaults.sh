#!/bin/sh

set_kwin_shortcut() {
  action=$1 shortcut=$2 qt_keycodes=$3 default=$4 label=$5

  # Fails without a running Plasma session; the config below applies on next login
  gdbus call --session --dest org.kde.kglobalaccel --object-path /kglobalaccel \
    --method org.kde.KGlobalAccel.setForeignShortcut \
    "['kwin', '$action', 'KWin', '$action']" "@ai [$qt_keycodes]" >/dev/null 2>&1

  kwriteconfig6 --file kglobalshortcutsrc --group kwin --key "$action" "$shortcut,$default,$label"
}

# Free Meta+T and Meta+W for the Ghostty keybinds
set_kwin_shortcut "Edit Tiles" "Meta+F12" "0x1100003b" "Meta+T" "Tiling-Editor ein-/ausschalten"
set_kwin_shortcut "Overview" "none" "" "Meta+W" "Übersicht umschalten"

kwriteconfig6 --file kwinrc --group Windows --key ElectricBorderMaximize false
kwriteconfig6 --file kwinrc --group Windows --key ElectricBorderTiling false

portrait_output_ids() {
  # Rotation 2 = 90°, 8 = 270°; the UUID is missing from the JSON output
  kscreen-doctor -o 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' |
    awk '$1 == "Output:" { id = $4 } $1 == "Rotation:" && ($2 == 2 || $2 == 8) { print id }'
}

desktop_id=$(kreadconfig6 --file kwinrc --group Desktops --key Id_1)

if [ -n "$desktop_id" ]; then
  for output_id in $(portrait_output_ids); do
    kwriteconfig6 --file kwinrc --group Tiling --group "$desktop_id" --group "$output_id" \
      --key tiles '{"layoutDirection":"vertical","tiles":[{"height":0.5},{"height":0.5}]}'
  done
fi
