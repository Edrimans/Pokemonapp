import 'package:flutter/material.dart';
import '../models/player_ranking_model.dart';
import '../services/api_service.dart';

class DisplayRankingsPage extends StatefulWidget {
  const DisplayRankingsPage({super.key});

  @override
  State<DisplayRankingsPage> createState() => _DisplayRankingsPageState();
}

class _DisplayRankingsPageState extends State<DisplayRankingsPage> {
  late Future<List<PlayerRanking>> _rankingsFuture;

  @override
  void initState() {
    super.initState();
    _rankingsFuture = _fetchTopRankings();
  }

  Future<List<PlayerRanking>> _fetchTopRankings() async {
    try {
      final rankings = await ApiService.getPlayerRankings();
      // Sort by monsters caught in descending order and take top 10
      rankings.sort((a, b) => b.monstersCaught.compareTo(a.monstersCaught));
      return rankings.take(10).toList();
    } catch (e) {
      throw Exception("Failed to load rankings: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Top Monster Hunters"),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<PlayerRanking>>(
        future: _rankingsFuture,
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
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text("Error: ${snapshot.error}"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _rankingsFuture = _fetchTopRankings();
                      });
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.leaderboard, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "No rankings available",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text("Start catching monsters to appear on the leaderboard!"),
                ],
              ),
            );
          }

          final rankings = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Card
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.leaderboard, size: 40),
                        const SizedBox(height: 8),
                        Text(
                          "Top 10 Monster Hunters",
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Showing the players with the most captured monsters",
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Rankings List
                Expanded(
                  child: ListView.separated(
                    itemCount: rankings.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final ranking = rankings[index];
                      final position = index + 1;

                      return _RankingTile(
                        position: position,
                        ranking: ranking,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _rankingsFuture = _fetchTopRankings();
          });
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  final int position;
  final PlayerRanking ranking;

  const _RankingTile({
    required this.position,
    required this.ranking,
  });

  Color _getMedalColor() {
    switch (position) {
      case 1:
        return Colors.amber; // Gold
      case 2:
        return Colors.grey[400]!; // Silver
      case 3:
        return Colors.orange[400]!; // Bronze
      default:
        return Colors.transparent;
    }
  }

  IconData _getMedalIcon() {
    switch (position) {
      case 1:
        return Icons.emoji_events;
      case 2:
        return Icons.emoji_events;
      case 3:
        return Icons.emoji_events;
      default:
        return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: position <= 3 ? 4 : 2,
      color: position <= 3 ? _getMedalColor().withValues(alpha: 0.1) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Position Badge
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _getMedalColor(),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  _getMedalIcon(),
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Player Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ranking.playerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "ID: ${ranking.playerId}",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            // Monsters Caught
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "${ranking.monstersCaught}",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const Text(
                  "Caught",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}