import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/monster_model.dart';
import '../models/player_ranking_model.dart';
import '../models/player_model.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return "http://localhost/haumonsters";
    }
    if (Platform.isAndroid) {
      return "http://10.0.2.2/haumonsters";
    }
    return "http://localhost/haumonsters";
  }

  static Future<Map<String, dynamic>> addMonster({
    required String monsterName,
    required String monsterType,
    required double spawnLatitude,
    required double spawnLongitude,
    required double spawnRadiusMeters,
    String? pictureUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/add_monster.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "monster_name": monsterName,
          "monster_type": monsterType,
          "spawn_latitude": spawnLatitude,
          "spawn_longitude": spawnLongitude,
          "spawn_radius_meters": spawnRadiusMeters,
          "picture_url": pictureUrl ?? "",
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      throw Exception("Failed to add monster: $e");
    }
  }

  static Future<List<Monster>> getMonsters() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_monsters.php"),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["success"] == true) {
        final List list = data["data"] ?? [];
        return list.map((e) => Monster.fromJson(e)).toList();
      } else {
        throw Exception(data["message"] ?? "Failed to load monsters");
      }
    } catch (e) {
      throw Exception("Failed to get monsters: $e");
    }
  }

  static Future<String?> uploadMonsterImage(XFile imageFile) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/upload_monster_image.php"),
      );

      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: imageFile.name.isEmpty ? 'monster_upload.jpg' : imageFile.name,
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }

      final trimmed = response.body.trim();
      if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
        throw Exception("Server did not return JSON");
      }

      final data = jsonDecode(trimmed);

      if (data["success"] == true) {
        return data["image_url"];
      } else {
        throw Exception(data["message"] ?? "Image upload failed");
      }
    } catch (e) {
      throw Exception("Failed to upload image: $e");
    }
  }

  static Future<List<PlayerRanking>> getPlayerRankings() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_player_rankings.php"),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["success"] == true) {
        final List list = data["data"] ?? [];
        return list.map((e) => PlayerRanking.fromJson(e)).toList();
      } else {
        throw Exception(data["message"] ?? "Failed to load rankings");
      }
    } catch (e) {
      throw Exception("Failed to get rankings: $e");
    }
  }

  static Future<Map<String, dynamic>> updateMonster({
    required int monsterId,
    required String monsterName,
    required String monsterType,
    required double spawnLatitude,
    required double spawnLongitude,
    required double spawnRadiusMeters,
    String? pictureUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/update_monster.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "monster_id": monsterId,
          "monster_name": monsterName,
          "monster_type": monsterType,
          "spawn_latitude": spawnLatitude,
          "spawn_longitude": spawnLongitude,
          "spawn_radius_meters": spawnRadiusMeters,
          "picture_url": pictureUrl ?? ""
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Failed to update monster: $e");
    }
  }

  static Future<Map<String, dynamic>> deleteMonster({
    required int monsterId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/delete_monster.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "monster_id": monsterId,
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Failed to delete monster: $e");
    }
  }

  // Player CRUD Methods
  static Future<Map<String, dynamic>> createPlayer({
    required String playerName,
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/create_player.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "player_name": playerName,
          "username": username,
          "password": password,
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Failed to create player: $e");
    }
  }

  static Future<Player?> loginPlayer({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/login_player.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "password": password,
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }

      final data = jsonDecode(response.body);
      if (data["success"] == true && data["data"] != null) {
        return Player.fromJson(data["data"]);
      }
      return null;
    } catch (e) {
      throw Exception("Failed to login player: $e");
    }
  }

  static Future<List<Player>> getPlayers() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_players.php"),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data["success"] == true) {
        final List list = data["data"] ?? [];
        return list.map((e) => Player.fromJson(e)).toList();
      } else {
        throw Exception(data["message"] ?? "Failed to load players");
      }
    } catch (e) {
      throw Exception("Failed to get players: $e");
    }
  }

  static Future<Map<String, dynamic>> updatePlayer({
    required int playerId,
    required String playerName,
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/update_player.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "player_id": playerId,
          "player_name": playerName,
          "username": username,
          "password": password,
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Failed to update player: $e");
    }
  }

  static Future<Map<String, dynamic>> deletePlayer({
    required int playerId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/delete_player.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "player_id": playerId,
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Failed to delete player: $e");
    }
  }

  // Catch Monster Method
  static Future<Map<String, dynamic>> catchMonster({
    required int playerId,
    required int monsterId,
    required int locationId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/catch_monster.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "player_id": playerId,
          "monster_id": monsterId,
          "location_id": locationId,
          "latitude": latitude,
          "longitude": longitude,
        }),
      );

      if (response.body.isEmpty) {
        throw Exception("Server returned empty response");
      }
      return jsonDecode(response.body);
    } catch (e) {
      throw Exception("Failed to catch monster: $e");
    }
  }
}