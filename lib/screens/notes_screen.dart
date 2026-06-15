import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../state/app_state.dart';
import '../components/core/aliya_icon.dart';
import '../theme/tokens.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (_titleCtrl.text.trim().isEmpty && _bodyCtrl.text.trim().isEmpty) return;

    final appState = AppStateProvider.of(context);
    appState.addNote(Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      content: _bodyCtrl.text.trim(),
      date: DateTime.now(),
    ));

    _titleCtrl.clear();
    _bodyCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<AliyaThemeExtension>()!;
    final appState = AppStateProvider.of(context);
    final notes = appState.notes;

    return Scaffold(
      backgroundColor: theme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: theme.bg,
            floating: true,
            title: Text("കുറിപ്പുകൾ", style: TextStyle(color: theme.text, fontFamily: 'Manjari', fontWeight: FontWeight.bold)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: theme.text.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _titleCtrl,
                      style: TextStyle(color: theme.text, fontWeight: FontWeight.bold, fontSize: 18),
                      decoration: InputDecoration(
                        hintText: "തലക്കെട്ട് (Title)",
                        hintStyle: TextStyle(color: theme.text.withValues(alpha: 0.4)),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                    Divider(color: theme.text.withValues(alpha: 0.1)),
                    TextField(
                      controller: _bodyCtrl,
                      style: TextStyle(color: theme.text),
                      maxLines: 4,
                      minLines: 2,
                      decoration: InputDecoration(
                        hintText: "കുറിപ്പ് എഴുതുക... (Write note...)",
                        hintStyle: TextStyle(color: theme.text.withValues(alpha: 0.4)),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _saveNote,
                      icon: const AliyaIcon(AliyaIconData.pencil, size: 18),
                      label: const Text("സൂക്ഷിക്കുക"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.accent,
                        foregroundColor: theme.surface,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          if (notes.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  "കുറിപ്പുകൾ ഒന്നുമില്ല",
                  style: TextStyle(color: theme.text.withValues(alpha: 0.5), fontFamily: 'Manjari'),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final note = notes[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: theme.text.withValues(alpha: 0.05)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (note.title.isNotEmpty) ...[
                            Text(note.title, style: TextStyle(color: theme.text, fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(height: 8),
                          ],
                          if (note.content.isNotEmpty)
                            Text(note.content, style: TextStyle(color: theme.text, fontSize: 15, height: 1.4)),
                          const SizedBox(height: 12),
                          Text(
                            DateFormat('MMM d, y • h:mm a').format(note.date),
                            style: TextStyle(color: theme.text.withValues(alpha: 0.4), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: notes.length,
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }
}
