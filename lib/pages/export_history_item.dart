import 'dart:convert';

class ExportHistoryItem {
  final String fileName;
  final String path;
  final int createdAt;

  ExportHistoryItem({
    required this.fileName,
    required this.path,
    required this.createdAt,
  });

  factory ExportHistoryItem.fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    return ExportHistoryItem(
      fileName: map['fileName'] as String,
      path: map['path'] as String,
      createdAt: map['createdAt'] as int,
    );
  }

  String toJson() {
    return jsonEncode({
      'fileName': fileName,
      'path': path,
      'createdAt': createdAt,
    });
  }
}

