# Agent Instructions

## Home Assistant

- Use the ha-mcp MCP Server when working with Home Assistant
- When changing the Home Assistant version, update every tracked pin: the `Image=` tag in `quadlet/homeassistant.container` and `config/.HA_VERSION`. Then run `git grep` for the old version to confirm nothing else pins it.
- After every Home Assistant version update, check whether the upstream pool pump fix is in `AlexxIT/SonoffLAN` [#1707](https://github.com/AlexxIT/SonoffLAN/issues/1707) (BASIC-1GSP, UIID 276, frozen power readings). Run `gh issue view 1707 --repo AlexxIT/SonoffLAN`. If the fix is in the installed sonoff version, remove the local `elif uiid == 276` block in `config/custom_components/sonoff/core/ewelink/__init__.py` (`update_local`). If it is not, keep the block, because the local sonoff changes are git-ignored and are overwritten on update.

## Documentation

- When you change behaviour, deployment steps, file layout, versions, or known issues, update the affected docs in the same change. That means `README.md`, this file, and any comment or doc that now describes the old behaviour.
- Documentation-only changes don't need tests or linting.

## Troubleshooting Integrations and Devices

- Before concluding the root cause of a device or integration problem, search the upstream issue trackers with `gh`, including issues. Check the integration's source repo (for example `AlexxIT/SonoffLAN` for `config/custom_components/sonoff`), plus `home-assistant/core` for core integrations.
- Find the source repo from the integration's `manifest.json` (`documentation` and `issue_tracker` fields). Don't assume it lives in `home-assistant/core`.
- Cite the matching upstream issues by number, and state whether each one confirms or contradicts the local evidence.

## Custom Components and Known Issues

Custom components live in `config/custom_components/` and are git-ignored, so local edits are not tracked. Upstream sources are listed from each `manifest.json`.

- `adaptive_lighting` 1.35.1: https://github.com/basnijholt/adaptive-lighting (issues: `basnijholt/adaptive-lighting`). No known local issues.
- `flare` 2.2.0: https://github.com/danrspencer/flare (issues: `danrspencer/flare`). No known local issues.
- `ha_mcp_tools` 9.5.0: https://github.com/homeassistant-ai/ha-mcp (issues: `homeassistant-ai/ha-mcp`). No known local issues.
- `localtuya` 5.2.3: https://github.com/rospogrigio/localtuya (issues: `rospogrigio/localtuya`). `discovery.py:67` calls `data.decode()` on non-UTF-8 UDP broadcasts, which raises `UnicodeDecodeError` during discovery. I confirmed the line in the code and saw the error in the logs, but I haven't run discovery live.
- `pool_controller` 2.14.12: https://github.com/lweberru/pool_controller. The manifest has no `issue_tracker`, so use the repo's issues page. No known local issues.
- `sonoff` 3.13.3 (AlexxIT/SonoffLAN): the BASIC-1GSP pool pump (`switch.basic_1gsp_sonoff_1002c2ac75_1`) is a Matter-over-Wi-Fi device. Its readings reach HA over mDNS (`_ewelink._tcp`, `core/ewelink/local.py`) and freeze unless `sledOnline` is `on`. Upstream fix/discussion: SonoffLAN [#1707](https://github.com/AlexxIT/SonoffLAN/issues/1707). Local workaround in `core/ewelink/__init__.py` (`update_local`): `elif uiid == 276` sets `sledOnline` to `on` for live readings, and the keep-alive ping for 276 sends `sledOnline` instead of `getState`, because the pump times out on `getState` and three timeouts marked it unavailable. Related but not the fix: #1889, #1825, #1820.
- `sonoff_bmt01` 1.1.0 (`Datortarp5/sonoff-bmt01`): BLE thermometer, config entry for `BA:BF:78:04:27:D0`. It fails when BlueZ stops seeing the device ("not in range"). Check the eWeLink phone app and distance before changing code.
- `tuya_local` 2026.11.2: https://github.com/make-all/tuya-local (issues: `make-all/tuya-local`). Logs error 901 at intervals. I haven't traced the cause.
- `tuya_smart_ir_ac` 2026.9.0: https://github.com/EnzoD86/tuya-smart-ir-ac (issues: `EnzoD86/tuya-smart-ir-ac`). No known local issues.
- `config/secrets.yaml` is tracked in git (added in `158f759`). Don't add more secrets to tracked files.