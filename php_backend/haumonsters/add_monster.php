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

$monster_name = trim((string)($data['monster_name'] ?? ''));
$monster_type = trim((string)($data['monster_type'] ?? ''));
$spawn_latitude = $data['spawn_latitude'] ?? null;
$spawn_longitude = $data['spawn_longitude'] ?? null;
$spawn_radius_meters = $data['spawn_radius_meters'] ?? null;
$picture_url = trim((string)($data['picture_url'] ?? ''));

if ($monster_name === '' || $monster_type === '' || $spawn_latitude === null || $spawn_longitude === null || $spawn_radius_meters === null) {
    echo json_encode(['success' => false, 'message' => 'Missing required fields']);
    exit;
}

try {
    $sql = 'INSERT INTO monsterstbl (monster_name, monster_type, spawn_latitude, spawn_longitude, spawn_radius_meters, picture_url) VALUES (:monster_name, :monster_type, :spawn_latitude, :spawn_longitude, :spawn_radius_meters, :picture_url)';

    $stmt = $conn->prepare($sql);
    $stmt->execute([
        ':monster_name' => $monster_name,
        ':monster_type' => $monster_type,
        ':spawn_latitude' => $spawn_latitude,
        ':spawn_longitude' => $spawn_longitude,
        ':spawn_radius_meters' => $spawn_radius_meters,
        ':picture_url' => $picture_url,
    ]);

    echo json_encode([
        'success' => true,
        'message' => 'Monster added successfully',
        'monster_id' => (int)$conn->lastInsertId(),
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database error: ' . $e->getMessage()]);
}
?>
