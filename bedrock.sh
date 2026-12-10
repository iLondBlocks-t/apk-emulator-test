#!/bin/bash
# Minecraft Bedrock launcher (the Android build, run on Linux) for the RDP user.
# Installs flatpak and io.mrarm.mcpelauncher, then leaves ~/bedrock.sh to start it.
set -x
SUDOPASS="${SUDOPASS:-$(cat /tmp/rdp_pass 2>/dev/null)}"
if ! command -v flatpak >/dev/null; then
  echo "$SUDOPASS" | sudo -S DEBIAN_FRONTEND=noninteractive apt-get install -y -qq flatpak || true
fi
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
flatpak install -y --user flathub io.mrarm.mcpelauncher || { echo BEDROCK-INSTALL-FAILED; exit 0; }
cat > "$HOME/bedrock.sh" <<'SH'
#!/bin/bash
export DISPLAY=${DISPLAY:-:10}
export XAUTHORITY=${XAUTHORITY:-$HOME/.Xauthority}
exec flatpak run io.mrarm.mcpelauncher
SH
chmod +x "$HOME/bedrock.sh"
echo BEDROCK-READY $(flatpak list --app --columns=application,version 2>/dev/null | head -1)
