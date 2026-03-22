<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once 'hauconnect.php';

try {
    $sql = 'SELECT monster_id, monster_name, monster_type, spawn_latitude, spawn_longitude, spawn_radius_meters, picture_url FROM monsterstbl ORDER BY monster_id DESC';
    $stmt = $conn->prepare($sql);
    $stmt->execute();
    $monsters = $stmt->fetchAll();

    echo json_encode([
        'success' => true,
        'data' => $monsters,
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Failed to fetch monsters',
        'error' => $e->getMessage(),
    ]);
}
?>
