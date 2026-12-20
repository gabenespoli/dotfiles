#!/usr/bin/env bash
# ==============================================================================
# Jellyfin External Access Setup - Option 2 (Router IP Whitelist + Caddy HTTPS)
#
# HOW TO USE: Do NOT run this entire script at once.
# Replace DOMAIN with your actual .asuscomm.com address, then copy and run
# each section line by line so you can verify every step.
# ==============================================================================

# ------------------------------------------------------------------------------
# 0. SET YOUR DOMAIN VARIABLE
# ------------------------------------------------------------------------------
HOSTNAME="<your hostname>"
export DOMAIN="$HOSTNAME.asuscomm.com"       # Replace with your ASUS DDNS hostname
echo "Using domain: $DOMAIN"


# ------------------------------------------------------------------------------
# 1. VERIFY STATIC LAN IP & DDNS
#    Do these in the ASUS RT-BE50 GUI first:
#      - LAN -> DHCP Server -> Manual Assignment -> bind Xubuntu MAC to static IP
#      - WAN -> DDNS -> Enable -> register yourname.asuscomm.com
# ------------------------------------------------------------------------------
# Confirm this Xubuntu server holds the static LAN IP assigned on the router
ip -4 a

# Confirm your DDNS hostname resolves to your current public Telus IP
dig +short "$DOMAIN"


# ------------------------------------------------------------------------------
# 2. CONFIGURE & RESTART JELLYFIN
#    In Jellyfin Web Dashboard -> Networking:
#      - Known Proxies: add 127.0.0.1 and ::1
#      - Allow remote connections to this server: CHECKED
#      - Click Save
# ------------------------------------------------------------------------------
sudo systemctl restart jellyfin

# Verify Jellyfin is active and running
sudo systemctl status jellyfin --no-pager


# ------------------------------------------------------------------------------
# 3. INSTALL CADDY (Official Caddy repository for Xubuntu 24.04)
# ------------------------------------------------------------------------------
# Install prerequisite tools for adding an external HTTPS apt repo
sudo apt update && sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl

# Download and register Caddy's GPG signing key
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg

# Add Caddy's stable apt repository
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list

# Update package index and install Caddy
sudo apt update && sudo apt install -y caddy

# Verify Caddy installed successfully
caddy version


# ------------------------------------------------------------------------------
# 4. CONFIGURE CADDYFILE (HTTPS reverse proxy -> local Jellyfin port 8096)
# ------------------------------------------------------------------------------
# Back up the default Caddyfile
sudo cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.bak

# Write your Caddy config using the $DOMAIN variable from Step 0
sudo tee /etc/caddy/Caddyfile > /dev/null <<EOF
${DOMAIN} {
    encode zstd gzip
    reverse_proxy 127.0.0.1:8096
}
EOF

# Confirm the domain rendered properly (no blank line)
cat /etc/caddy/Caddyfile

# Validate syntax before reloading
sudo caddy validate --config /etc/caddy/Caddyfile

# Reload Caddy to apply the config
sudo systemctl reload caddy

# Confirm Caddy is running (TLS certificate issuance happens after Step 5)
sudo systemctl status caddy --no-pager


# ------------------------------------------------------------------------------
# 5. ROUTER PORT FORWARDING
#    Go to WAN -> Virtual Server / Port Forwarding (ON):
#
#    Rule(s) for remote users (one rule per allowed IP):
#      - Service Name: Jellyfin - User 1
#      - Protocol:     TCP
#      - External/Internal Port: 443
#      - Internal IP:  Your Xubuntu server's static LAN IP
#      - Source IP:    <Remote User's Public IP>
#
#    Temporary rule for Let's Encrypt SSL certificate issuance:
#      - Service Name: Caddy HTTP
#      - Protocol:     TCP
#      - External/Internal Port: 80
#      - Internal IP:  Your Xubuntu server's static LAN IP
#      - Source IP:    (leave BLANK temporarily so Let's Encrypt can reach Caddy)
# ------------------------------------------------------------------------------
# Watch Caddy obtain your Let's Encrypt TLS certificate
# Look for: "certificate obtained successfully"
sudo journalctl -u caddy -n 50 --no-pager

# Confirm Caddy is listening on 80/443 and Jellyfin on 8096
sudo ss -tlnp | grep -E ':(80|443|8096)\b'
