class ReadingHistory {
  final String id;
  final String foodId;
  final String title;
  final String description;
  final String cover;
  final int lastStep;
  final int totalSteps;
  final double percentage;
  final String lastRead;

  ReadingHistory({
    required this.id,
    required this.foodId,
    required this.title,
    required this.description,
    required this.cover,
    required this.lastStep,
    required this.totalSteps,
    required this.percentage,
    required this.lastRead,
  });

  factory ReadingHistory.fromJson(Map<String, dynamic> json) {
    return ReadingHistory(
      id: json['id'].toString(),
      foodId: json['food_id'].toString(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      cover: json['cover'] ?? '',
      lastStep: int.tryParse(json['last_step'].toString()) ?? 1,
      totalSteps: int.tryParse(json['total_steps'].toString()) ?? 1,
      percentage: double.tryParse(json['percentage'].toString()) ?? 0.0,
      lastRead: json['last_read'] ?? '',
    );
  }
}