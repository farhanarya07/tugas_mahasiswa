import 'dart:convert';

// Helper function untuk mengubah List<Note> menjadi String JSON
String noteListToJson(List<Note> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

// Helper function untuk mengubah String JSON menjadi List<Note>
List<Note> noteListFromJson(String str) =>
    List<Note>.from(json.decode(str).map((x) => Note.fromJson(x)));

class Note {
  String id;
  String title;
  String content;
  DateTime createdAt;
  String category;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.category,
  });

  // Konversi dari objek Note ke Map (untuk JSON)
  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "content": content,
    "createdAt": createdAt.toIso8601String(), // Simpan sebagai string ISO
    "category": category,
  };

  // Konversi dari Map (JSON) ke objek Note
  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json["id"],
    title: json["title"],
    content: json["content"],
    createdAt: DateTime.parse(json["createdAt"]), // Parse kembali ke DateTime
    category: json["category"],
  );
}
