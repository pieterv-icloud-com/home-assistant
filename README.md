# Home Assistant

Configuration and deployment for a Home Assistant instance that runs as a Podman Quadlet container on a Linux host and is exposed over Tailscale Funnel.

## Repository layout

| Path | Purpose |
| --- | --- |
| `up.sh` | Installs the Quadlet and macvlan shim, then starts Home Assistant. |
| `down.sh` | Stops Home Assistant and disables its Tailscale Funnel. |
| `quadlet/` | Podman Quadlet units for the container and its network. |
| `host/` | systemd unit for the macvlan shim that lets the host reach the container. |
| `config/` | Home Assistant configuration. Custom components such as `sonoff_bmt01` live here on disk but are git-ignored. |
| `AGENTS.md` | Instructions for AI coding agents working in this repo. |

## Running it

```bash
./up.sh     # sync units to /etc, start the shim, then start homeassistant.service
./down.sh   # stop the stack
```

Home Assistant listens on port 80 at `192.168.0.250`, and `up.sh` points Tailscale Funnel at that port. Override it with `HA_PORT` if needed. Since Home Assistant 2026.8 the web server port is set in the UI at Settings > System > Network > Web server, not in `configuration.yaml`. HA reverts a port change after 5 minutes unless you confirm it, so confirm it before the timer runs out. The YAML `http.server_port` value is migrated to `config/.storage/http` and no longer controls the port.

`up.sh` copies the Quadlet files into `/etc/containers/systemd/`. The generator runs before `/home` is mounted at boot, so the Quadlet must be a real file there, not a symlink into the repo. After changing anything under `quadlet/`, run `up.sh` again.

Useful checks:

```bash
systemctl status homeassistant.service
journalctl -xeu homeassistant.service
```

If the unit hits its start limit, run `systemctl reset-failed homeassistant.service` before retrying.

## Storage

Backups live on an NFS share mounted at `/var/mnt/truenas` (`/mnt` links to `/var/mnt`). The share directories are lowercase, for example `home-assistant`. Paths are case-sensitive, so a mismatch such as `Home-assistant` stops the container from starting.

## Upgrading Home Assistant

Update every tracked pin together:

1. The `Image=` tag in `quadlet/homeassistant.container`.
2. `config/.HA_VERSION`.

Then run `git grep <old-version>` to confirm nothing else pins the old version.

## Custom components and devices

- **BMT01 BBQ thermometer** (`config/custom_components/sonoff_bmt01`). This is a BLE device, so the host's Bluetooth adapter or a Bluetooth proxy must be able to hear it. HA logs `not in range of any connectable adapter or proxy` when it can't.
- **BASIC-1GSP pool pump** (`sonoff` integration). This is a Matter-over-Wi-Fi device. The [SonoffLAN](https://github.com/AlexxIT/SonoffLAN) integration can't get real-time power data from it over the local protocol, so power readings only update when the eWeLink cloud refreshes them. See [AlexxIT/SonoffLAN#1889](https://github.com/AlexxIT/SonoffLAN/issues/1889) and [AlexxIT/SonoffLAN#1820](https://github.com/AlexxIT/SonoffLAN/issues/1820).

## Troubleshooting

Before deciding what's causing a device or integration problem, check the upstream issue trackers, including closed issues:

- For custom integrations, find the source repo in the integration's `manifest.json` (`documentation` and `issue_tracker`). For example, `config/custom_components/sonoff` points to `AlexxIT/SonoffLAN`.
- For core integrations, check [home-assistant/core](https://github.com/home-assistant/core/issues).

Search with `gh`, for example `gh search issues -R AlexxIT/SonoffLAN "<device model>"`.

## Contributing

Use the existing scripts and tooling. Keep changes focused, and update this README when you change how the stack is run or deployed.

Keep credentials out of git and out of issues. The `.storage/` directory is git-ignored. `config/secrets.yaml` is currently tracked in git and should be moved out of the repo.
