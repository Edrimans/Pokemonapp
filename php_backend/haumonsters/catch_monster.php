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
$monster_id = $data['monster_id'] ?? null;
$location_id = $data['location_id'] ?? null;
$latitude = $data['latitude'] ?? null;
$longitude = $data['longitude'] ?? null;

if (!$player_id || !$monster_id || $latitude === null || $longitude === null) {
    echo json_encode(['success' => false, 'message' => 'Missing required fields']);
    exit;
}

try {
    $conn->beginTransaction();

    $playerCheck = $conn->prepare('SELECT player_id FROM playerstbl WHERE player_id = :player_id LIMIT 1');
    $playerCheck->execute([':player_id' => $player_id]);
    if (!$playerCheck->fetch()) {
        throw new Exception('Player not found');
    }

    $monsterCheck = $conn->prepare('SELECT monster_id FROM monsterstbl WHERE monster_id = :monster_id LIMIT 1');
    $monsterCheck->execute([':monster_id' => $monster_id]);
    if (!$monsterCheck->fetch()) {
        throw new Exception('Monster not found');
    }

    $resolved_location_id = null;
    if ($location_id) {
        $locationCheck = $conn->prepare('SELECT location_id FROM locationstbl WHERE location_id = :location_id LIMIT 1');
        $locationCheck->execute([':location_id' => $location_id]);
        $existingLocation = $locationCheck->fetch();

        if ($existingLocation) {
            $resolved_location_id = (int)$existingLocation['location_id'];
        }
    }

    if (!$resolved_location_id) {
        $createLocation = $conn->prepare('INSERT INTO locationstbl (location_name) VALUES (:location_name)');
        $createLocation->execute([':location_name' => 'Auto GPS Location']);
        $resolved_location_id = (int)$conn->lastInsertId();
    }

    $insertCatch = $conn->prepare('INSERT INTO monster_catchestbl (player_id, monster_id, location_id, latitude, longitude) VALUES (:player_id, :monster_id, :location_id, :latitude, :longitude)');
    $insertCatch->execute([
        ':player_id' => $player_id,
        ':monster_id' => $monster_id,
        ':location_id' => $resolved_location_id,
        ':latitude' => $latitude,
        ':longitude' => $longitude,
    ]);

    $conn->commit();

    echo json_encode([
        'success' => true,
        'message' => 'Monster caught successfully',
        'catch_id' => (int)$conn->lastInsertId(),
        'location_id' => $resolved_location_id,
    ]);
} catch (Exception $e) {
    if ($conn->inTransaction()) {
        $conn->rollBack();
    }

    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Failed to catch monster',
        'error' => $e->getMessage(),
    ]);
}
?>
