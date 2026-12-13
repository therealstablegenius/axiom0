# Blueback Radio — AXIOM0 local AutoDJ (initial integration)

Copyright Howard Rice Media. This service is separate from the municipal pilot. It sends a single persistent MP3 encoder to an authorized Icecast source endpoint, reads locally approved recordings, and uses AXIOM0's signed event store in a **separate** state directory. Ollama selects from a bounded catalog; if unavailable or invalid, rule-based rotation continues. No cloud LLM is used.

## Prerequisites and installation

- A continuously powered Linux host (Pi 5 or studio PC), reliable network, Python 3.11+, FFmpeg with libmp3lame and Icecast protocol support, ffprobe, eSpeak NG (install Debian package espeak-ng), and an existing Icecast server/source mount. Install Ollama on the host and pull `llama3.2:3b` or set BLUEBACK_MODEL. Keep its API loopback-only.
- Use an account dedicated to the station, with media read access and private state write access. Only put music, IDs and recordings approved for continuous streaming in the media folders. Do not assume online availability grants broadcast rights.
- From the AXIOM0 repository root: `python3 -m venv .venv` and `.venv/bin/pip install -e .` (install OS dependencies as needed).
- Create directories `blueback_media/kc`, `blueback_media/rotation`, `blueback_media/shows`, and `blueback_media/ids`. Add actual licensed recordings. Every program track receives a local spoken intro including the station identifier; when recorded IDs exist, one is also played immediately before the track. No media is bundled.
- Set BLUEBACK_MEDIA and BLUEBACK_STATE to absolute paths; keep state outside the media tree. Set BLUEBACK_ICECAST_URL privately to the authorized source URL, for example `icecast://source:PERCENT_ENCODED_PASSWORD@127.0.0.1:8000/live.mp3`. Do not commit it or expose it in browser clients. FFmpeg source credentials can be visible to privileged local process inspection; restrict the machine and use local Icecast or an appropriately secured transport. Use the public **listener** URL separately.
- Set BLUEBACK_OLLAMA=http://127.0.0.1:11434 and BLUEBACK_MODEL=llama3.2:3b if using defaults.
- Start from the repository root: `.venv/bin/python integrations/blueback_radio/streamer.py`. Check BLUEBACK_STATE/status.json, listen to the public mount, and verify the AXIOM0 ledger using the station-specific data directory.
- For unattended operation, install the example systemd unit after adjusting paths and creating its service account. Enable using `sudo systemctl enable --now blueback-radio`. Keep environment file permissions 0600 and avoid printing it in logs.

## Website connection

Use the real HTTPS Icecast listener mount (not the source URL) for the existing Blueback Radio audio player. Use a correctly configured TLS reverse proxy or existing supported streaming distribution service; preserve video/OBS and station admin functionality. Cloudflare Workers can serve control APIs and metadata, but do not run the persistent Python/Ollama/FFmpeg processes. Do not proxy an indefinitely open stream until the chosen delivery configuration has been tested. Configure the stream origin separately from the website.

## Initial acceptance checks (not performed by this commit)

1. Start with licensed files and confirm real MP3 playback from another network.
2. Verify continuous transitions, station IDs, KC selection, and AXIOM0 event verification.
3. Stop Ollama: playback must continue using rules. Stop/restart the Icecast origin: the source must reconnect.
4. Restart the host: the systemd service should restart automatically. Verify status freshness and the public audio endpoint; a process status alone is not evidence of audible output.
5. Test mobile Safari/Android and the existing station player, then cut over with the existing deployment available for rollback.

## Scope and limitations

This initial source commit is not a running deployment or a tested production release. No source endpoint, license-cleared audio, host access, or Cloudflare credentials are bundled. No real listener checks have been performed. The service currently uses directory-based rotation, not a wall-clock programming scheduler; admin remote controls, OBS live override, R2 synchronization, genre time blocks, and external watchdog/alerting still need integration. When no media is available it sends silence and marks its status degraded; that is not a functioning music broadcast. The local status file is not a public health endpoint. For a production build, harden process timeouts, credential isolation, monitoring, media validation, and failover, and run sustained end-to-end tests.

## Per-track AI announcements

Ollama selects an announcement style using real track metadata; a bounded set of templates prevents the model from inventing credits. The text-to-speech engine is offline eSpeak NG, not Ollama itself. Set BLUEBACK_VOICE (default en-us). BLUEBACK_TTS can point to a compatible eSpeak NG executable. The next intro is prepared during the current track. Every intro ends with “Blueback Radio, Kansas City, Missouri. Broadcasting twenty-four seven.” A recorded ID from the ids directory follows when available. If Ollama is unavailable, a local template still generates the introduction. If TTS fails, the station continues playing music and logs the failure; a recorded ID plays when available. Missing artist tags are not fabricated. Ensure metadata is reviewed for on-air suitability. Check intro order and audio levels on actual hardware. This code change is not a verified live deployment.
