# DXSpiderDeb13Install

Docker-based installation scripts and configuration templates for running [DXSpider](https://github.com/EA3CV/dxspider) on a **Debian 13** VPS.

This repository packages a two-phase host setup (`root` then `sysop`) that installs Docker, builds a DXSpider container from the upstream `mojo` branch, and exposes cluster telnet and a web console.

## What This Repo Provides

| File | Purpose |
|------|---------|
| `setup_root.sh` | Run once as `root` — installs Docker and creates the `sysop` user |
| `setup_sysop.sh` | Run as `sysop` — stages config, builds image, starts container |
| `Dockerfile` | Container image: Debian Bookworm, DXSpider, ttyd web console |
| `docker-compose.yml` | Service definition and volume mounts |
| `DXVars.pm` | Station variables (callsign, location, listeners) — **customize before deploy** |
| `Listeners.pm` | Optional listener overrides |
| `issue` / `motd` | Login banner and message of the day |
| `Docs/InstallationGuide.md` | Full step-by-step installation instructions |
| `Docs/Upgrade.md` | Upgrade port map: production ports plus DXWeb Admin 7381 |

## Quick Start

1. **Customize** the four config files (`Dockerfile`, `DXVars.pm`, and optionally `docker-compose.yml` / `Listeners.pm`) — replace all `????` placeholders (see [Installation Guide](Docs/InstallationGuide.md)).
2. **Upload** all six deploy files to `/tmp` on your VPS: `setup_root.sh`, `setup_sysop.sh`, `Dockerfile`, `docker-compose.yml`, `DXVars.pm`, `Listeners.pm`.
3. **As root:** `chmod +x /tmp/*.sh && /tmp/setup_root.sh`
4. **Log out**, then **log in as `sysop`** and run `/tmp/setup_sysop.sh`.
5. **Verify:** `docker ps` publishes user ports **23**, **7300**, and **7373** (to container 7300), node ports **3607** and **8001** (to container 8001), and web terminal **8080**. The live system does not support **7381**. That port is upgrade-only. See [Docs/Upgrade.md](Docs/Upgrade.md).

Detailed instructions, SFTP examples, skimmer/RBN setup, and troubleshooting are in **[Docs/InstallationGuide.md](Docs/InstallationGuide.md)**.

## Services and Ports

| Port | Service |
|------|---------|
| 23 | Standard telnet. Host 23 is forwarded to container 7300 |
| 7300 | DXSpider user telnet (cluster login) |
| 7373 | Alternate user telnet. Host 7373 is forwarded to container 7300 |
| 3607 | Incoming node port. Host 3607 is forwarded to container 8001 |
| 8001 | DXSpider node port (cluster interconnect) |
| 8080 | Web terminal (ttyd + Perl console) |

Adjust port mappings in `docker-compose.yml` if your environment requires different external ports.

## Configuration Notes

Before upload, edit these files in the repo (full field list in [Installation Guide](Docs/InstallationGuide.md)):

| File | Required changes |
|------|------------------|
| **`Dockerfile`** | Replace `sysop:????????` (web password) and `console.pl ?????` (console callsign) |
| **`DXVars.pm`** | Replace all `$mycall`, `$myname`, `$myalias`, `$mylatitude`, `$mylongitude`, `$mylocator`, `$myqth`, `$myemail` placeholders (`????`) |
| **`docker-compose.yml`** | Optional: uncomment or change external port mappings |
| **`Listeners.pm`** | Optional: adjust listener addresses/ports; keep in sync with `DXVars.pm` `@listen` |
| **`setup_root.sh`** / **`setup_sysop.sh`** | No changes needed |

- **`issue` / `motd`** — Not uploaded in Step 1; customize locally, then copy to `~/dxspider-prod/local_data/` after deploy (see installation guide).
- **Runtime data** — `local/`, `local_data/`, `connect/`, and `local_cmd/` are created on the server and mounted into the container; they are excluded from git via `.gitignore`.

## Server Directory Layout

After installation on the VPS:

```text
~/dxspider-prod/
├── Dockerfile
├── docker-compose.yml
├── local/           ← DXVars.pm, Listeners.pm
├── local_data/      ← dxusers.db, issue, motd
├── connect/         ← skimmer/node connection scripts
└── local_cmd/
```

## Useful DXSpider Commands

After logging in (telnet or web console):

```text
help apropos          # find commands by keyword
sh/dx                 # show DX spots
sh/user               # list connected users
set/skimmer           # enable skimmer/RBN spots
unset/skimmer         # disable skimmer spots
links                 # show active node connections
```

See `motd` in this repo for more examples, and the [DXSpider User Manual](https://wiki.dxcluster.org/wiki/DXSpider_User_Manual) for full documentation.

## Requirements

- Debian 13 VPS (tested on `6.12.x+deb13-amd64`)
- Root access for initial setup
- Outbound internet (Docker install, git clone of EA3CV/dxspider)

## License and Upstream

DXSpider itself is maintained upstream at [EA3CV/dxspider](https://github.com/EA3CV/dxspider). Configuration templates such as `DXVars.pm` retain their original copyright notices from the DXSpider project.

Install and deployment scripts in this repository are provided as-is for amateur radio sysops deploying a personal DX cluster node.
