from flask import Flask, request, jsonify
import subprocess
import os

app = Flask(__name__)

def send_sms(number, message):
    try:
        # Run termux-sms-send command
        process = subprocess.Popen(
            ['termux-sms-send', '-n', number, message],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE
        )
        stdout, stderr = process.communicate()
        
        if process.returncode == 0:
            return True, "SMS sent successfully."
        else:
            return False, f"Error: {stderr.decode()}"
    except Exception as e:
        return False, str(e)

@app.route('/health', methods=['GET'])
def health():
    return jsonify({"status": "alive"})

@app.route('/send_sms', methods=['POST'])
def handle_send_sms():
    # Support both JSON and Form data
    if request.is_json:
        data = request.get_json()
    else:
        data = request.form

    number = data.get('number')
    message = data.get('message')

    if not number or not message:
        return jsonify({"error": "Missing number or message"}), 400

    success, result = send_sms(number, message)
    
    if success:
        return jsonify({"status": "sent", "output": result})
    else:
        return jsonify({"status": "failed", "error": result}), 500

if __name__ == '__main__':
    # Listen on localhost (port 8080) - we'll tunnel this to the VPS
    app.run(host='127.0.0.1', port=8080)
