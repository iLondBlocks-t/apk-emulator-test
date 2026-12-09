#!/bin/bash
# Adds a screen recorder to an X11 XFCE session: SimpleScreenRecorder + a desktop shortcut.
set -u
run_sudo() {
  if [ -n "${SUDO_PASS:-}" ]; then echo "$SUDO_PASS" | sudo -S "$@"; else sudo "$@"; fi
}
run_sudo apt-get update -qq
if ! run_sudo DEBIAN_FRONTEND=noninteractive apt-get install -y simplescreenrecorder; then
  echo "SSR-INSTALL-FAILED"
  exit 1
fi
mkdir -p "$HOME/Desktop"
cat > "$HOME/Desktop/Screen-Recorder.desktop" <<'D'
[Desktop Entry]
Type=Application
Version=1.0
Name=Screen Recorder
Name[ar]=تسجيل الشاشة
Comment=Record the desktop or a window to a video file
Exec=simplescreenrecorder
Icon=simplescreenrecorder
Terminal=false
Categories=AudioVideo;Recorder;
D
chmod +x "$HOME/Desktop/Screen-Recorder.desktop"
if command -v gio >/dev/null 2>&1; then
  gio set "$HOME/Desktop/Screen-Recorder.desktop" metadata::trusted true 2>/dev/null || true
fi
if command -v simplescreenrecorder >/dev/null 2>&1; then
  echo "SSR-OK $(dpkg-query -W -f='${Version}' simplescreenrecorder 2>/dev/null)"
  ls -la "$HOME/Desktop/Screen-Recorder.desktop"
  echo "SCREEN-RECORDER-READY"
else
  echo "SSR-MISSING-BINARY"
  exit 1
fi
