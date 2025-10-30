class PhotoItem {
  final String id;
  final String path;
  final DateTime timestamp;

  PhotoItem({required this.id, required this.path, required this.timestamp});

  Map<String, dynamic> toJson() {
    return {'id': id, 'path': path, 'timestamp': timestamp.toIso8601String()};
  }

  factory PhotoItem.fromJson(Map<String, dynamic> json) {
    return PhotoItem(
      id: json['id'],
      path: json['path'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
