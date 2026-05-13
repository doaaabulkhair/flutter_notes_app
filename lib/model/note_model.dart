import 'package:hive/hive.dart';

part 'note_model.g.dart';

@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String content;

  @HiveField(2)
  DateTime updatedAt;

  @HiveField(3)
  bool pinned;

  NoteModel({
    this.title = '',
    this.content = '',
    DateTime? updatedAt,
    this.pinned = false,
  }) : updatedAt = updatedAt ?? DateTime.now();
}
