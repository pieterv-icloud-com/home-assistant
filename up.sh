#!/usr/bin/env bash
# Start the Home Assistant stack and expose it over Tailscale Funnel.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UNIT_NAME="${UNIT_NAME:-homeassistant.service}"
QUADLET_SRC="quadlet/homeassistant.container"
QUADLET_DST="/etc/containers/systemd/homeassistant.container"
NETWORK_SRC="quadlet/homeassistant.network"
NETWORK_DST="/etc/containers/systemd/homeassistant.network"
SHIM_SRC="host/homeassistant-macvlan-shim.service"
SHIM_DST="/etc/systemd/system/homeassistant-macvlan-shim.service"
SHIM_UNIT="homeassistant-macvlan-shim.service"
HA_IP="${HA_IP:-192.168.0.250}"
HA_PORT="${HA_PORT:-8123}"
CONTAINER_NAME="${CONTAINER_NAME:-homeassistant}"
WAIT_SECONDS="${WAIT_SECONDS:-60}"

log() { printf '==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

command -v podman >/dev/null 2>&1 || die "podman is not installed"
command -v tailscale >/dev/null 2>&1 || die "tailscale is not installed"
sudo -v

cd "$SCRIPT_DIR"

# Quadlet must be a real file under /etc: the generator runs before /home is mounted at boot, so a symlink into the repo is missed.
log "Syncing Quadlet to '$QUADLET_DST'"
sudo rm -f "$QUADLET_DST"
sudo install -m 0644 "$QUADLET_SRC" "$QUADLET_DST"
sudo rm -f "$NETWORK_DST"
sudo install -m 0644 "$NETWORK_SRC" "$NETWORK_DST"
sudo install -m 0644 "$SHIM_SRC" "$SHIM_DST"
sudo systemctl daemon-reload

log "Starting host macvlan shim '$SHIM_UNIT'"
sudo systemctl enable --now "$SHIM_UNIT"

log "Starting '$UNIT_NAME' (Quadlet)"
sudo systemctl start "$UNIT_NAME"

log "Waiting for container '$CONTAINER_NAME' to be running"
for ((i = 0; i < WAIT_SECONDS; i++)); do
    running="$(sudo podman inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null || true)"
    [[ "$running" == "true" ]] && break
    sleep 1
done
[[ "${running:-}" == "true" ]] || die "container '$CONTAINER_NAME' did not start within ${WAIT_SECONDS}s"

log "Enabling Tailscale Funnel to http://$HA_IP:$HA_PORT"
sudo tailscale funnel --bg "http://$HA_IP:$HA_PORT"

log "Done"
