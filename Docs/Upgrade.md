# Upgrade port map

Checked against the running systems, not the draft notes in this repository.

Before the build 940 image is built, replace `WEB_PASS='????????'` in `entrypoint.sh` with the web-console password. That value is also the container Unix password for `sysop`. The cutover steps are in DXSpider-Docker `build-940/docs/DEPLOY_BUILD940_VPS.md`: §1b and §3b for the password, host Caddy, and the hPanel port list, §6a to confirm `admin.pl` and `https://w3lpl.net/`, and §7c to set the `W3LPL-9` DXSpider password after 940 is up. Do not commit the real password.

## Production VPS (running now)

`docker ps` on the production node publishes these ports on IPv4 and IPv6. Port 7381 is not published.

| Host port | Container port | Purpose |
|-----------|----------------|---------|
| 23 | 7300 | Standard telnet for users |
| 7300 | 7300 | DXSpider user telnet |
| 7373 | 7300 | Alternate user telnet |
| 3607 | 8001 | Incoming node (ARCluster) |
| 8001 | 8001 | Node-to-node |
| 8080 | 8080 | Web terminal (ttyd) |

The live compose file matches that map: `23:7300`, `7300:7300`, `7373:7300`, `3607:8001`, `8001:8001`, `8080:8080`, with IPv6 enabled.

## Upgrade sandbox (checked 2026-12-06)

The sandbox serves DXWeb Admin on `127.0.0.1:7381` inside the container, with a relay on `17381`. Port 7381 is not published. Caddy publishes `127.0.0.1:443`, and `https://dxadmin.localhost/` loaded the Admin UI. That certificate is a local CA, not Let’s Encrypt. The cutover steps, including host Caddy and the hPanel port list, are in the DXSpider-Docker repository: `build-940/docs/DEPLOY_BUILD940_VPS.md`.

## Upgrade container

The upgrade keeps every production publish. It does not publish 7381. It adds `127.0.0.1:17381:17381` for the Admin relay. Host Caddy on the VPS listens on 80 and 443 and proxies `https://w3lpl.net/` to that relay.

| Host port | Container port | Purpose |
|-----------|----------------|---------|
| 23 | 7300 | Standard telnet for users |
| 7300 | 7300 | DXSpider user telnet |
| 7373 | 7300 | Alternate user telnet |
| 3607 | 8001 | Incoming node |
| 8001 | 8001 | Node-to-node |
| 8080 | 8080 | Web terminal (ttyd), still plain HTTP |
| 127.0.0.1:17381 | 17381 | Admin relay for Caddy. Not a public port |

The files in this repository match the **live production** port map. They do not publish 7381, 17381, 80, or 443. Do not add those to this repository’s compose file.

hPanel must allow TCP 22, 23, 7300, 7373, 3607, 8001, 8080, 80, and 443. It must not allow 7380, 7381, or 17381. Do not drop 23, 7373, or 3607. The DXWeb server on port 7380 is not published.

After deploy, `docker ps` on the VPS should show the six production publishes plus `127.0.0.1:17381->17381/tcp`, and not `0.0.0.0:7381`.

## Bad-list downloads

Upstream (`cmd/Commands_en.hlp`) asks each node to choose its own download minute so every node does not fetch at the same time:

> choose a random minute between 15 and 40

The sample line uses minute **24**. Do not use 24. Do not give two downloads the same minute. The help text also says not to assume a download has finished before a later `load/bad*` job.

This node's lists download once a day in the 06:00 UTC hour, one minute each: **16, 18, 23, 26, 29, 30, 31, 37, 39, 40**. The loads run together at **06:50 UTC**, after the 06:40 download. The lines are in `spider/local_cmd/crontab` (see DEPLOY §1a). The live VPS crontab is unchanged until the upgrade is applied.
