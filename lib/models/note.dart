class Note {
  final int? id;
  final String title;
  final String description;
  final String subject;
  final DateTime createdAt;

  Note({
    this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      subject: map['subject'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Note copyWith({
    int? id,
    String? title,
    String? description,
    String? subject,
    DateTime? createdAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
