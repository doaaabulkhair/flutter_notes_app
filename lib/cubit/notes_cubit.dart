import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../model/note_model.dart';

part 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit() : super(NotesInitial()) {
    // assume box already open
    _box = Hive.box<NoteModel>('notesBox');
    // watch for changes to update UI automatically
    _sub = _box.watch().listen((event) {
      loadNotes();
    });
  }

  late final Box<NoteModel> _box;
  late final StreamSubscription<BoxEvent> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }

  void loadNotes() {
    final notes = _box.values.toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) return b.pinned ? 1 : -1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    emit(NotesLoaded(List<NoteModel>.from(notes)));
  }

  Future<void> addNote(NoteModel note) async {
    await _box.add(note);
    // loadNotes() called by watcher, but call manually to be immediate
    loadNotes();
  }

  Future<void> updateNote(NoteModel note) async {
    await note.save();
    loadNotes();
  }

  Future<void> deleteNote(NoteModel note) async {
    await note.delete();
    loadNotes();
  }

  Future<void> togglePin(NoteModel note) async {
    note.pinned = !note.pinned;
    note.updatedAt = DateTime.now();
    await note.save();
    loadNotes();
  }
}
