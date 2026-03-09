# Self Hosted SMS Gateway (Android Phone + Server) with API Support

---
**Author:** Ram Yash
---

🚀 **Send SMS/OTP directly from your VPS using your Android phone as a secure gateway.**

This project allows you to trigger SMS messages from any server-side application (PHP, Python, Node, etc.) by tunneling requests securely to an Android phone running Termux.

---

## 🏗️ Architecture

1.  **Android Phone**: Runs a Flask server inside Termux. It listens for local requests on port 8080 and uses `termux-sms-send` to send messages.
2.  **VPS**: Hosts a secure PHP API. It receives requests from your apps, validates an API key, and forwards them to its local port 8080.
3.  **SSH Tunnel**: A reverse SSH tunnel connects port 8080 on the VPS to port 8080 on the phone.

---

## 📱 1. Android (Phone) Setup

### **Prerequisites**
1.  Install **Termux** (from F-Droid) and **Termux:API** (from F-Droid).
2.  Open Android Settings > Apps > Termux:API > Permissions > **SMS (Allow)**.

### **Installation**
Clone and run the setup script:
```bash
git clone https://github.com/yourusername/vps-sms-gateway.git
cd vps-sms-gateway/phone-side
bash install.sh
```

### **Usage**
*   **Start**: Type `sms-start`. The first time, it will ask for your VPS IP and SSH key location.
*   **Stop**: Press `Ctrl+C` to exit the tunnel, then type `sms-stop` to kill the Flask server.

---

## ☁️ 2. VPS (Server) Setup

### **Installation**
Clone and run the setup script:
```bash
git clone https://github.com/yourusername/vps-sms-gateway.git
cd vps-sms-gateway/vps-side
bash install.sh
```

*   The script will automatically configure your `sshd_config` to allow port forwarding.
*   A secure API key will be generated for you during setup.

### **API Endpoint**
`https://yourdomain.com/sms-gateway/api/send.php`

### **Sending a Message (Example)**
```bash
curl -X POST -H "X-API-KEY: YOUR_GENERATED_KEY" \
     -d "number=+91XXXXXXXXXX" \
     -d "message=Your OTP is 123456" \
     https://yourdomain.com/sms-gateway/api/send.php
```

---

## 🔒 Security

*   **Encrypted**: All data between the VPS and your phone is sent via a secure SSH tunnel.
*   **Authorized**: The API is protected with a unique `X-API-KEY`.
*   **Private**: No ports are opened on your phone's public IP. The connection is outbound-only.

---

## 🛠️ Troubleshooting

1.  **Permission Denied (SSH)**: Ensure you've added your phone's `id_tunnel.pub` to the VPS `~/.ssh/authorized_keys`.
2.  **Connection Refused**: Ensure the Python server is running on the phone (check with `ps aux | grep python`).
3.  **SMS Not Sending**: Ensure the screen is awake or Termux has "Allow background activity" enabled in Android settings.

---

## 📜 License
MIT License. Feel free to use and modify for your own projects!
