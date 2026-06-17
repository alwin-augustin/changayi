import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:aliya/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/aliya_button.dart';
import '../components/core/aliya_card.dart';
import '../components/core/aliya_icon.dart';
import '../components/core/aliya_icon_button.dart';
import '../components/forms/aliya_text_field.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/reading_sheet.dart';
import '../models/note.dart';
import '../state/app_state.dart';
import '../utils/text.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _draftCtrl = TextEditingController();
  bool _composing = false;

  @override
  void dispose() {
    _draftCtrl.dispose();
    super.dispose();
  }

  void _open() => setState(() => _composing = true);

  void _cancel() {
    _draftCtrl.clear();
    FocusScope.of(context).unfocus();
    setState(() => _composing = false);
  }

  void _keep() {
    final raw = _draftCtrl.text.trim();
    if (raw.isEmpty) {
      _cancel();
      return;
    }

    final now = DateTime.now();
    AppStateProvider.of(context).addNote(
      Note(
        id: now.millisecondsSinceEpoch.toString(),
        content: raw,
        createdAt: now,
        updatedAt: now,
      ),
    );

    _draftCtrl.clear();
    FocusScope.of(context).unfocus();
    setState(() => _composing = false);
  }

  void _deleteNote(Note note) {
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);
    final messenger = ScaffoldMessenger.of(context);

    appState.removeNote(note.id);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.noteRemovedSnack),
        action: SnackBarAction(
          label: l.actionUndo,
          onPressed: () => appState.addNote(note),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _openNote(Note note) {
    showReadingSheet(
      context: context,
      onDelete: () => _deleteNote(note),
      child: _NoteSheetContent(note: note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final l = AppLocalizations.of(context)!;
    final notes = AppStateProvider.of(context).notes;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AliyaSpacing.gutter,
        8.0,
        AliyaSpacing.gutter,
        28.0,
      ),
      children: [
        // Editorial header: title + small-caps subtitle, plus add button.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.notesTitle.replaceAll('.', ''),
                    style: AliyaTypography.title.copyWith(color: theme.text),
                  ),
                  const SizedBox(height: 3.0),
                  HandUnderline(width: 120.0, color: theme.text),
                  const SizedBox(height: 8.0),
                  Text(
                    l.notesSubtitle,
                    style: AliyaTypography.label
                        .copyWith(color: theme.textMuted),
                  ),
                ],
              ),
            ),
            if (!_composing)
              AliyaIconButton(
                icon: AliyaIconData.plus,
                size: AliyaIconButtonSize.md,
                onPressed: _open,
              ),
          ],
        ),
        const SizedBox(height: 22.0),

        // Composer — only when invited. Paper-style text field, calm CTAs.
        AnimatedSize(
          duration: AliyaMotion.dur,
          curve: AliyaMotion.easeOut,
          alignment: Alignment.topCenter,
          child: _composing
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 18.0),
                  child: AliyaCard(
                    variant: AliyaCardVariant.raised,
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AliyaTextField(
                          controller: _draftCtrl,
                          variant: AliyaTextFieldVariant.paper,
                          hintText: l.notesComposeHint,
                          maxLines: 5,
                        ),
                        const SizedBox(height: 14.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AliyaButton(
                              label: l.actionCancel,
                              variant: AliyaButtonVariant.ghost,
                              size: AliyaButtonSize.sm,
                              onPressed: _cancel,
                            ),
                            const SizedBox(width: 10.0),
                            AliyaButton(
                              label: l.actionSave,
                              variant: AliyaButtonVariant.ink,
                              size: AliyaButtonSize.sm,
                              onPressed: _keep,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox(height: 0),
        ),

        if (notes.isEmpty && !_composing)
          Padding(
            padding: const EdgeInsets.symmetric(
                vertical: 48.0, horizontal: 20.0),
            child: Text(
              l.notesEmptyState,
              textAlign: TextAlign.center,
              style: AliyaTypography.body.copyWith(
                color: theme.textMuted,
                height: 1.7,
              ),
            ),
          )
        else
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 14.0),
              child: Dismissible(
                key: ValueKey(note.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24.0),
                  decoration: BoxDecoration(
                    color: theme.accentWash,
                    borderRadius: BorderRadius.circular(AliyaRadius.lg),
                  ),
                  child: AliyaIcon(
                    AliyaIconData.trash,
                    size: 20,
                    color: theme.accent,
                  ),
                ),
                onDismissed: (_) => _deleteNote(note),
                child: _NoteCard(note: note, onTap: () => _openNote(note)),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback? onTap;
  const _NoteCard({required this.note, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;
    final firstLine = note.content.split('\n').first.trim();
    final preview = truncateGraphemes(firstLine, 28);

    return AliyaCard(
      variant: AliyaCardVariant.raised,
      padding: const EdgeInsets.all(20.0),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preview.isNotEmpty) ...[
            Text(
              preview,
              style: AliyaTypography.bodyLg.copyWith(
                color: theme.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8.0),
          ],
          if (note.content.isNotEmpty)
            HandwrittenText(
              text: note.content,
              seed: note.id,
              rotate: false,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AliyaTypography.handBody.copyWith(
                color: theme.textSecondary,
                fontSize: 20.0,
                height: 1.52,
              ),
            ),
          const SizedBox(height: 14.0),
          Row(
            children: [
              AliyaIcon(
                AliyaIconData.pencil,
                size: 14.0,
                color: theme.textMuted,
              ),
              const SizedBox(width: 8.0),
              Text(
                DateFormat('MMM d, y').format(note.date),
                style: AliyaTypography.caption.copyWith(color: theme.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteSheetContent extends StatelessWidget {
  final Note note;
  const _NoteSheetContent({required this.note});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).aliya;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24.0,
          height: 2.0,
          decoration: BoxDecoration(
            color: theme.accentSoft,
            borderRadius: BorderRadius.circular(1.0),
          ),
        ),
        const SizedBox(height: 18.0),
        if (note.content.isNotEmpty)
          HandwrittenText(
            text: note.content,
            seed: note.id,
            style: AliyaTypography.handBody.copyWith(
              color: theme.text,
              fontSize: 22.0,
              height: 1.6,
            ),
          ),
        const SizedBox(height: 24.0),
        Row(
          children: [
            AliyaIcon(
              AliyaIconData.pencil,
              size: 14.0,
              color: theme.textMuted,
            ),
            const SizedBox(width: 8.0),
            Text(
              DateFormat('MMM d, y • h:mm a').format(note.date),
              style: AliyaTypography.caption.copyWith(color: theme.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
