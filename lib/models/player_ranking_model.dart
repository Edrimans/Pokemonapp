class PlayerRanking {
  final int playerId;
  final String playerName;
  final int monstersCaught;

  PlayerRanking({
    required this.playerId,
    required this.playerName,
    required this.monstersCaught,
  });

  factory PlayerRanking.fromJson(Map<String, dynamic> json) {
    return PlayerRanking(
      playerId: int.tryParse(json["player_id"].toString()) ?? 0,
      playerName: json["player_name"]?.toString() ?? "",
      monstersCaught: int.tryParse(json["monsters_caught"].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "player_id": playerId,
      "player_name": playerName,
      "monsters_caught": monstersCaught,
    };
  }
}