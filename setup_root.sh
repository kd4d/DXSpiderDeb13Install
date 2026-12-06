#!/bin/bash
set -e

echo "=== 1. Updating System & Installing Prerequisites ==="
apt-get update && apt-get install -y ca-certificates curl gnupg lsb-release git telnet

echo "=== 2. Configuring Official Docker Repository ==="
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update
echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin iptables-persistent

echo "=== 3. Cleaning Up Default User & Creating Sysop User ==="
deluser --remove-home debian 2>/dev/null || true

# Create sysop user if it doesn't already exist
if ! id "sysop" &>/dev/null; then
  useradd -m -u 1000 -s /bin/bash sysop
  echo "Please set a password for the sysop user:"
  passwd sysop
fi

# Ensure sudo and docker group memberships are applied unconditionally
usermod -aG sudo sysop
usermod -aG docker sysop

echo "=== 4. Opening host ports ==="
# Live production ports only. Port 7381 is not supported on the current VPS.
# 23/7300/7373 -> user 7300, 3607/8001 -> node 8001, 8080 ttyd.
if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
  ufw allow 23/tcp
  ufw allow 7300/tcp
  ufw allow 7373/tcp
  ufw allow 3607/tcp
  ufw allow 8001/tcp
  ufw allow 8080/tcp
else
  for port in 23 7300 7373 3607 8001 8080; do
    iptables -C INPUT -p tcp --dport "$port" -j ACCEPT 2>/dev/null \
      || iptables -I INPUT -p tcp --dport "$port" -j ACCEPT
    if command -v ip6tables >/dev/null 2>&1; then
      ip6tables -C INPUT -p tcp --dport "$port" -j ACCEPT 2>/dev/null \
        || ip6tables -I INPUT -p tcp --dport "$port" -j ACCEPT
    fi
  done
  iptables-save > /etc/iptables/rules.v4
  if command -v ip6tables-save >/dev/null 2>&1; then
    ip6tables-save > /etc/iptables/rules.v6
  fi
fi

echo ""
echo "========================================================================"
echo " Root setup complete!"
echo " Please log out completely and log back in as 'sysop'"
echo " then execute setup_sysop.sh"
echo "========================================================================"
