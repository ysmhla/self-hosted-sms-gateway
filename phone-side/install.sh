#!/bin/bash
# Install script for Termux (Android)

echo "--- VPS SMS Gateway - Phone Setup ---"

# Step 1: Update Termux and install dependencies
echo "1. Installing Python, Flask, and OpenSSH..."
pkg update -y
pkg upgrade -y
pkg install -y python openssh termux-api
pip install flask

# Step 2: Ensure ~/.ssh exists and instructions for user
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Step 3: Create shortcuts for starting/stopping the service
mkdir -p ~/bin
cat << 'EOF' > ~/bin/sms-start
#!/bin/bash
# Prompt for VPS info if not already set (one-time config)
if [ ! -f ~/.vps_sms_config ]; then
    echo "First time setup: Enter your VPS info"
    read -p "VPS IP: " vps_ip
    read -p "SSH Key Path (e.g. ~/.ssh/id_ed25519): " vps_key
    read -p "SSH Username (e.g. ubuntu): " vps_user
    echo "export VPS_IP=$vps_ip" > ~/.vps_sms_config
    echo "export VPS_KEY=$vps_key" >> ~/.vps_sms_config
    echo "export VPS_USER=$vps_user" >> ~/.vps_sms_config
fi

source ~/.vps_sms_config

echo "Starting SMS Service..."
# Use the directory where the script is located
python "$(dirname "$0")/../sms_server.py" > sms.log 2>&1 &
echo "Connecting SSH Tunnel to $VPS_IP..."
ssh -R 127.0.0.1:8080:127.0.0.1:8080 -i "$VPS_KEY" "$VPS_USER@$VPS_IP"
EOF

cat << 'EOF' > ~/bin/sms-stop
#!/bin/bash
pkill -f "sms_server.py"
pkill -f "ssh -R 127.0.0.1:8080"
echo "SMS Gateway Service Stopped."
EOF

chmod +x ~/bin/sms-start ~/bin/sms-stop

# Add ~/bin to PATH if not already present
grep -qxF 'export PATH=$PATH:~/bin' ~/.bashrc || echo 'export PATH=$PATH:~/bin' >> ~/.bashrc
export PATH=$PATH:~/bin

echo ""
echo "--- SETUP COMPLETE ---"
echo "To use the service:"
echo "1. Run 'sms-start' from any folder."
echo "2. When done, press Ctrl+C to exit the tunnel, then run 'sms-stop'."
echo ""
echo "Don't forget to add your phone's public key to the VPS!"
echo "Your public key is:"
cat ~/.ssh/id_ed25519.pub 2>/dev/null || echo "Key not found. Run 'ssh-keygen' first."
