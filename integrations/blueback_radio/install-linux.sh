#!/usr/bin/env bash
set -euo pipefail
# Run on the intended always-on Debian/Linux host after cloning AXIOM0 to /opt/axiom0.
[[ "$(id -u)" == 0 ]] || { echo "Run with sudo."; exit 1; }
root=/opt/axiom0
src="$root/integrations/blueback_radio"
[[ -f "$src/streamer.py" && -f "$src/blueback-radio.service" ]] || { echo "Clone or update AXIOM0 in /opt/axiom0 first."; exit 1; }
for cmd in python3 ffmpeg ffprobe espeak-ng systemctl runuser; do
  command -v "$cmd" >/dev/null || { echo "Install $cmd first."; exit 1; }
done
getent group blueback >/dev/null || groupadd --system blueback
id blueback >/dev/null 2>&1 || useradd --system --gid blueback --home-dir /var/lib/blueback-radio --shell /usr/sbin/nologin blueback
install -d -m 0750 -o root -g blueback /etc/blueback-radio
install -d -m 0750 -o root -g blueback /srv/blueback-radio/media
for dir in kc rotation shows ids; do
  if [[ ! -d "/srv/blueback-radio/media/$dir" ]]; then
    install -d -m 0750 -o root -g blueback "/srv/blueback-radio/media/$dir"
  fi
done
envfile=/etc/blueback-radio/streamer.env
if [[ ! -e "$envfile" ]]; then
  umask 077
  cat > "$envfile" <<'ENV'
BLUEBACK_MEDIA=/srv/blueback-radio/media
BLUEBACK_STATE=/var/lib/blueback-radio
BLUEBACK_OLLAMA=http://127.0.0.1:11434
BLUEBACK_MODEL=llama3.2:3b
# Set the real, authorized Icecast source URL privately (not the listener URL).
BLUEBACK_ICECAST_URL=
ENV
fi
chown root:root "$envfile"
chmod 0600 "$envfile"
if ! grep -Eq '^BLUEBACK_ICECAST_URL="?icecast://' "$envfile"; then
  echo "Configure the authorized source URL in $envfile, then rerun this installer."
  exit 2
fi
if ! runuser -u blueback -- find /srv/blueback-radio/media/kc /srv/blueback-radio/media/rotation /srv/blueback-radio/media/shows -type f -readable \( -iname '*.mp3' -o -iname '*.wav' -o -iname '*.flac' -o -iname '*.ogg' -o -iname '*.m4a' -o -iname '*.aac' -o -iname '*.opus' \) -print -quit | grep -q .; then
  echo "Add broadcast-approved media readable by the blueback account before activation."
  exit 2
fi
python3 -m venv "$root/.venv"
"$root/.venv/bin/python" -m pip install "$root"
"$root/.venv/bin/python" -c 'import ast, pathlib; ast.parse(pathlib.Path("/opt/axiom0/integrations/blueback_radio/streamer.py").read_text())'
runuser -u blueback -- "$root/.venv/bin/python" -c 'from axiom0.core import Axiom0'
install -m 0644 "$src/blueback-radio.service" /etc/systemd/system/blueback-radio.service
systemctl daemon-reload
systemctl enable blueback-radio.service
systemctl restart blueback-radio.service
systemctl is-active --quiet blueback-radio.service
echo "Service started; verify fresh status.json and real audio on the public listener URL before cutover."
