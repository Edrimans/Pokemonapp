import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:torch_light/torch_light.dart';
import '../services/api_service.dart';
import '../models/monster_model.dart';
import 'dart:async';

class CatchMonsterPage extends StatefulWidget {
  const CatchMonsterPage({super.key});

  @override
  State<CatchMonsterPage> createState() => _CatchMonsterPageState();
}

class _CatchMonsterPageState extends State<CatchMonsterPage> {
  List<Monster> monsters = [];
  bool isScanning = false;
  String scanStatus = "Ready to scan";
  double? currentLatitude;
  double? currentLongitude;
  Monster? detectedMonster;
  int playerId = 1; // In a real app, this would come from login
  int locationId = 1; // Default location ID

  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _torchTimer;

  @override
  void initState() {
    super.initState();
    _loadMonsters();
  }

  @override
  void dispose() {
    _torchTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadMonsters() async {
    try {
      final loadedMonsters = await ApiService.getMonsters();
      setState(() {
        monsters = loadedMonsters;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error loading monsters: $e")),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          scanStatus = "Location services disabled";
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            scanStatus = "Location permission denied";
          });
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        currentLatitude = position.latitude;
        currentLongitude = position.longitude;
      });
    } catch (e) {
      setState(() {
        scanStatus = "Error getting location: $e";
      });
    }
  }

  Future<void> _playAlarmSound() async {
    try {
      await _audioPlayer.play(
        AssetSource('sounds/monster_alarm.wav'),
      );
    } catch (e) {
      debugPrint("Error playing alarm: $e");
    }
  }

  Future<void> _flashTorch() async {
    try {
      await TorchLight.enableTorch();
      
      _torchTimer = Timer(const Duration(seconds: 5), () async {
        await TorchLight.disableTorch();
      });
    } catch (e) {
      debugPrint("Error flashing torch: $e");
    }
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double p = 0.017453292519943295; // Math.PI / 180
    final double a = 0.5 -
        Math.cos((lat2 - lat1) * p) / 2 +
        Math.cos(lat1 * p) *
            Math.cos(lat2 * p) *
            (1 - Math.cos((lon2 - lon1) * p)) /
            2;
    return 12742 * Math.asin(Math.sqrt(a)) * 1000; // 2 * R; R = 6371 km, converting to meters
  }

  Future<void> _scanForMonsters() async {
    if (monsters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No monsters registered")),
      );
      return;
    }

    setState(() {
      isScanning = true;
      scanStatus = "Scanning for monsters...";
      detectedMonster = null;
    });

    await _getCurrentLocation();

    if (currentLatitude == null || currentLongitude == null) {
      setState(() {
        isScanning = false;
        scanStatus = "Could not get location";
      });
      return;
    }

    await Future.delayed(const Duration(seconds: 2));

    // Check if any monsters are within range
    for (final monster in monsters) {
      final distance = _calculateDistance(
        currentLatitude!,
        currentLongitude!,
        monster.spawnLatitude,
        monster.spawnLongitude,
      );

      if (distance <= monster.spawnRadiusMeters) {
        setState(() {
          detectedMonster = monster;
          scanStatus = "Monster detected: ${monster.monsterName}!";
          isScanning = false;
        });

        // Play alarm and flash torch
        await _playAlarmSound();
        await _flashTorch();

        return;
      }
    }

    setState(() {
      isScanning = false;
      scanStatus = "No monsters nearby. Keep exploring!";
    });
  }

  Future<void> _catchDetectedMonster() async {
    if (detectedMonster == null || currentLatitude == null || currentLongitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No monster detected or location unavailable")),
      );
      return;
    }

    try {
      final result = await ApiService.catchMonster(
        playerId: playerId,
        monsterId: detectedMonster!.monsterId,
        locationId: locationId,
        latitude: currentLatitude!,
        longitude: currentLongitude!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Monster caught!")),
        );

        setState(() {
          detectedMonster = null;
          scanStatus = "Ready to scan";
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error catching monster: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Catch Monsters"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Location Display
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Your Location",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: "Your Latitude",
                        hintText: currentLatitude?.toStringAsFixed(6) ?? "Not available",
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: "Your Longitude",
                        hintText: currentLongitude?.toStringAsFixed(6) ?? "Not available",
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Scan Button
            ElevatedButton.icon(
              onPressed: isScanning ? null : _scanForMonsters,
              icon: const Icon(Icons.radar),
              label: const Text("Detect Monsters"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),

            // Status Display
            Card(
              color: detectedMonster != null
                  ? Colors.green.shade100
                  : Colors.blue.shade100,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (isScanning)
                      const CircularProgressIndicator()
                    else if (detectedMonster != null)
                      Icon(
                        Icons.catching_pokemon,
                        size: 48,
                        color: Colors.green.shade700,
                      )
                    else
                      Icon(
                        Icons.radar,
                        size: 48,
                        color: Colors.blue.shade700,
                      ),
                    const SizedBox(height: 12),
                    Text(
                      scanStatus,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Detected Monster Details
            if (detectedMonster != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Monster Detected",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (detectedMonster!.pictureUrl != null &&
                          detectedMonster!.pictureUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            detectedMonster!.pictureUrl!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 200,
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        "Name: ${detectedMonster!.monsterName}",
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Type: ${detectedMonster!.monsterType}",
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Spawn Radius: ${detectedMonster!.spawnRadiusMeters.toStringAsFixed(2)} m",
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Distance: ${_calculateDistance(
                          currentLatitude!,
                          currentLongitude!,
                          detectedMonster!.spawnLatitude,
                          detectedMonster!.spawnLongitude,
                        ).toStringAsFixed(2)} m",
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _catchDetectedMonster,
                icon: const Icon(Icons.catching_pokemon),
                label: const Text("Catch Monster"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Math helper for distance calculation
class Math {
  static double cos(double x) {
    return _cos(x);
  }

  static double asin(double x) {
    return _asin(x);
  }

  static double sqrt(double x) {
    if (x < 0) return 0;
    if (x == 0) return 0;
    double result = x / 2;
    while ((result * result - x).abs() > 1e-10) {
      result = (result + x / result) / 2;
    }
    return result;
  }

  static double _cos(double x) {
    // Taylor series for cos
    x = x % (2 * 3.14159265359);
    double result = 1.0;
    double numerator = 1.0;
    double denominator = 1.0;
    for (int i = 1; i <= 10; i++) {
      numerator *= -x * x;
      denominator *= (2 * i - 1) * (2 * i);
      result += numerator / denominator;
    }
    return result;
  }

  static double _asin(double x) {
    if (x > 1) x = 1;
    if (x < -1) x = -1;
    double result = x;
    double power = x;
    for (int i = 1; i < 50; i++) {
      power *= x * x * (2 * i - 1) / (2 * i);
      result += power / (2 * i + 1);
    }
    return result;
  }
}