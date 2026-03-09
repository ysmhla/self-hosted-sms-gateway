<?php
header('Content-Type: application/json');
require_once 'config.php';

// Support both header and POST for API key
$headers = getallheaders();
$api_key = isset($headers['X-API-KEY']) ? $headers['X-API-KEY'] : ($_POST['api_key'] ?? '');

if ($api_key !== SMS_API_KEY) {
    http_response_code(401);
    die(json_encode(['status' => 'error', 'message' => 'Unauthorized. Invalid API Key.']));
}

$number = $_POST['number'] ?? '';
$message = $_POST['message'] ?? '';

if (!$number || !$message) {
    http_response_code(400);
    die(json_encode(['status' => 'error', 'message' => 'Missing phone number or message.']));
}

// Forward to local tunnel
$ch = curl_init(TUNNEL_URL);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
    'number' => $number,
    'message' => $message
]));

$response = curl_exec($ch);
$err = curl_error($ch);
curl_close($ch);

if ($err) {
    http_response_code(502);
    die(json_encode(['status' => 'error', 'message' => 'Tunnel Connection Error: ' . $err]));
}

$decoded = json_decode($response, true);
echo json_encode([
    'status' => 'success',
    'gateway_response' => $decoded ?? $response
]);
?>
