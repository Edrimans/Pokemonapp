import 'package:flutter/material.dart';
import '../models/monster_model.dart';
import '../services/api_service.dart';
import 'edit_monster_page.dart';

class EditMonstersPage extends StatefulWidget {
  const EditMonstersPage({super.key});

  @override
  State<EditMonstersPage> createState() => _EditMonstersPageState();
}

class _EditMonstersPageState extends State<EditMonstersPage> {
  late Future<List<Monster>> _monstersFuture;

  @override
  void initState() {
    super.initState();
    _loadMonsters();
  }

  void _loadMonsters() {
    _monstersFuture = ApiService.getMonsters();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadMonsters();
    });
  }

  Future<void> _openEdit(Monster monster) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditMonsterPage(monster: monster),
      ),
    );

    if (updated == true) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Monsters"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
            tooltip: "Refresh",
          ),
        ],
      ),
      body: FutureBuilder<List<Monster>>(
        future: _monstersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text("Error: ${snapshot.error}"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }
          final monsters = snapshot.data ?? [];
          if (monsters.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pets, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("No monsters found"),
                  SizedBox(height: 8),
                  Text("Tap + to add a monster"),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: monsters.length,
              itemBuilder: (context, index) {
                final monster = monsters[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: monster.pictureUrl != null &&
                        monster.pictureUrl!.isNotEmpty
                        ? CircleAvatar(
                            backgroundImage: NetworkImage(monster.pictureUrl!),
                          )
                        : const CircleAvatar(
                            child: Icon(Icons.image_not_supported),
                          ),
                    title: Text(
                      monster.monsterName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Type: ${monster.monsterType}"),
                        Text(
                          "Lat: ${monster.spawnLatitude.toStringAsFixed(7)}",
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          "Lng: ${monster.spawnLongitude.toStringAsFixed(7)}",
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          "Radius: ${monster.spawnRadiusMeters.toStringAsFixed(2)} m",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _openEdit(monster),
                      tooltip: "Edit monster",
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}