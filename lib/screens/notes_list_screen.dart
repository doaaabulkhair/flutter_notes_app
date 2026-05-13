import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons, DismissDirection, Divider;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/notes_cubit.dart';
import '../model/note_model.dart';

import 'notes_editor_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final _searchController = TextEditingController();

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) return 'Today';
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<NotesCubit>(context);
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Notes'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                await Navigator.of(context).push(
                  CupertinoPageRoute(builder: (_) => const NoteEditorScreen()),
                );
                cubit.loadNotes();
              },
              child: const Icon(CupertinoIcons.square_pencil),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CupertinoSearchTextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  BlocBuilder<NotesCubit, NotesState>(
                    builder: (context, state) {
                      if (state is NotesLoaded) {
                        final filtered = state.notes.where((n) {
                          final q = _searchController.text.trim().toLowerCase();
                          if (q.isEmpty) return true;
                          return n.title.toLowerCase().contains(q) ||
                              n.content.toLowerCase().contains(q);
                        }).toList();
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            '${filtered.length} ${filtered.length == 1 ? 'note' : 'notes'}',
                            style: const TextStyle(
                              color: CupertinoColors.systemGrey,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
          BlocBuilder<NotesCubit, NotesState>(
            builder: (context, state) {
              if (state is NotesLoaded) {
                final q = _searchController.text.trim().toLowerCase();
                final filtered = state.notes.where((n) {
                  if (q.isEmpty) return true;
                  return n.title.toLowerCase().contains(q) ||
                      n.content.toLowerCase().contains(q);
                }).toList();

                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Center(
                        child: Text(q.isEmpty ? 'No Notes Yet' : 'No Results',
                            style: const TextStyle(color: CupertinoColors.systemGrey)),
                      ),
                    ),
                  );
                }

                return SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final note = filtered[index];
                    return Dismissible(
                      key: ValueKey(note.key),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        color: const Color(0xFFFF3B30),
                        child: const Icon(CupertinoIcons.delete_simple, color: CupertinoColors.white),
                      ),
                      onDismissed: (_) => cubit.deleteNote(note),
                      child: CupertinoContextMenu(
                        actions: [
                          CupertinoContextMenuAction(
                            child: Text(note.pinned ? 'Unpin' : 'Pin'),
                            onPressed: () {
                              Navigator.pop(context);
                              cubit.togglePin(note);
                            },
                          ),
                          CupertinoContextMenuAction(
                            isDestructiveAction: true,
                            child: const Text('Delete'),
                            onPressed: () {
                              Navigator.pop(context);
                              cubit.deleteNote(note);
                            },
                          ),
                        ],
                        child: CupertinoButton(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          onPressed: () async {
                            await Navigator.of(context).push(
                              CupertinoPageRoute(builder: (_) => NoteEditorScreen(note: note)),
                            );
                            cubit.loadNotes();
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (note.title.trim().isNotEmpty)
                                      Text(
                                        note.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: CupertinoColors.label,
                                        ),
                                      ),
                                    if (note.title.trim().isNotEmpty) const SizedBox(height: 4),
                                    Text(
                                      note.content.trim().isEmpty ? '(No additional text)' : note.content.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: CupertinoColors.systemGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(_formatDate(note.updatedAt),
                                      style: const TextStyle(fontSize: 13, color: CupertinoColors.systemGrey2)),
                                  const SizedBox(height: 6),
                                  const Icon(CupertinoIcons.chevron_right, size: 16, color: CupertinoColors.systemGrey2),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }
              // loading state
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(child: CupertinoActivityIndicator()),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
