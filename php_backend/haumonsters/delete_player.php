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
$player_id = $data['player_id'] ?? null;

if (!$player_id) {
    echo json_encode(['success' => false, 'message' => 'player_id is required']);
    exit;
}

try {
    $stmt = $conn->prepare('DELETE FROM playerstbl WHERE player_id = :player_id');
    $stmt->execute([':player_id' => $player_id]);

    echo json_encode([
        'success' => true,
        'message' => 'Player deleted successfully',
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
}
?>
