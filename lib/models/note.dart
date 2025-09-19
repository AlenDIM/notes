class Note {
  int? id;
  String title;
  String content;
  DateTime createdDate;
  DateTime? modifiedDate;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdDate,
    this.modifiedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'created_date': createdDate.toIso8601String(),
      'modified_date': modifiedDate?.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdDate: DateTime.parse(map['created_date']),
      modifiedDate: map['modified_date'] != null
          ? DateTime.parse(map['modified_date'])
          : null,
    );
  }

  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdDate,
    DateTime? modifiedDate,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdDate: createdDate ?? this.createdDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
    );
  }
}
