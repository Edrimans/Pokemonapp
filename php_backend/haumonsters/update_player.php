<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'Only POST method is allowed']);
    exit;
}

require_once 'hauconnect.php';

$data = json_decode(file_get_contents('php://input'), true);
if (!is_array($data)) {
    echo json_encode(['success' => false, 'message' => 'Invalid JSON payload']);
    exit;
}

$player_id = $data['player_id'] ?? null;
$player_name = trim((string)($data['player_name'] ?? ''));
$username = trim((string)($data['username'] ?? ''));
$password = trim((string)($data['password'] ?? ''));

if (!$player_id || $player_name === '' || $username === '' || $password === '') {
    echo json_encode(['success' => false, 'message' => 'Missing required fields']);
    exit;
}

try {
    $checkStmt = $conn->prepare('SELECT player_id FROM playerstbl WHERE username = :username AND player_id <> :player_id');
    $checkStmt->execute([
        ':username' => $username,
        ':player_id' => $player_id,
    ]);

    if ($checkStmt->fetch()) {
        echo json_encode(['success' => false, 'message' => 'Username already in use']);
        exit;
    }

    $hashedPassword = password_hash($password, PASSWORD_DEFAULT);

    $stmt = $conn->prepare('UPDATE playerstbl SET player_name = :player_name, username = :username, password = :password WHERE player_id = :player_id');
    $stmt->execute([
        ':player_name' => $player_name,
        ':username' => $username,
        ':password' => $hashedPassword,
        ':player_id' => $player_id,
    ]);

    echo json_encode([
        'success' => true,
        'message' => 'Player updated successfully',
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
}
?>
