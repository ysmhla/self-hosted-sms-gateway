#!/bin/bash
# Install script for Ubuntu VPS

echo "--- VPS SMS Gateway - VPS Setup ---"

# Step 1: Update SSH Config (Allow Port Forwarding)
echo "1. Configuring SSH Gateway Ports..."
sudo sed -i 's/#AllowTcpForwarding yes/AllowTcpForwarding yes/' /etc/ssh/sshd_config
sudo sed -i 's/#GatewayPorts no/GatewayPorts clientspecified/' /etc/ssh/sshd_config
sudo systemctl restart ssh

# Step 2: Configure Web Server Directory (Apache as example)
echo "2. Setting up API directory..."
sudo mkdir -p /var/www/sms-gateway/api
sudo cp api/send.php /var/www/sms-gateway/api/
sudo cp api/config.php.example /var/www/sms-gateway/api/config.php

# Generate a random API Key
NEW_API_KEY=$(openssl rand -hex 16)
sudo sed -i "s/YOUR_API_KEY_HERE/$NEW_API_KEY/" /var/www/sms-gateway/api/config.php

echo ""
echo "--- SETUP COMPLETE ---"
echo "Your API is ready at /var/www/sms-gateway/api/send.php"
echo "Your secure API Key is: $NEW_API_KEY"
echo "Make sure your virtual host is pointing to /var/www/sms-gateway"
echo ""
echo "How to connect your phone:"
echo "1. On phone: sms-start"
echo "2. Add your phone's public key (id_tunnel.pub) to ~/.ssh/authorized_keys on this VPS."
