<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once 'hauconnect.php';

try {
    $sql = 'SELECT p.player_id, p.player_name, COUNT(mc.catch_id) AS monsters_caught
            FROM playerstbl p
            LEFT JOIN monster_catchestbl mc ON p.player_id = mc.player_id
            GROUP BY p.player_id, p.player_name
            ORDER BY monsters_caught DESC, p.player_name ASC
            LIMIT 10';

    $stmt = $conn->prepare($sql);
    $stmt->execute();

    echo json_encode([
        'success' => true,
        'data' => $stmt->fetchAll(),
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Failed to fetch rankings',
        'error' => $e->getMessage(),
    ]);
}
?>
