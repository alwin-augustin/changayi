import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/app_button.dart';
import '../components/core/app_card.dart';
import '../components/core/app_hand_icon.dart';
import '../components/core/app_icon_button.dart';
import '../components/forms/app_text_field.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/reveal.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/reading_sheet.dart';
import '../models/note.dart';
import '../utils/ml_date.dart';
import '../state/app_state.dart';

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
        id: now.microsecondsSinceEpoch.toString(),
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

    final originalIndex =
        appState.notes.indexWhere((item) => item.id == note.id);
    appState.removeNote(note.id);
    showMarginNote(
      context,
      text: l.noteRemovedSnack,
      actionLabel: l.actionUndo,
      onAction: () => appState.restoreNote(
        note,
        at: originalIndex < 0 ? 0 : originalIndex,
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
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final notes = AppStateProvider.of(context).notes;
    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 48.0 : AppSpacing.gutter,
        isTablet ? 18.0 : 8.0,
        isTablet ? 48.0 : AppSpacing.gutter,
        36.0,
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
                    style: AppTypography.title.copyWith(
                      color: theme.text,
                      fontSize: isTablet ? 36.0 : 28.0,
                    ),
                  ),
                  const SizedBox(height: 3.0),
                  HandUnderline(
                    width: isTablet ? 136.0 : 120.0,
                    color: theme.text,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    l.notesSubtitle,
                    style: AppTypography.label.copyWith(
                      color: theme.textMuted,
                      fontSize: isTablet ? 16.0 : 15.0,
                    ),
                  ),
                ],
              ),
            ),
            if (!_composing)
              AppIconButton(
                handIcon: AppHandIconData.plus,
                size: isTablet ? AppIconButtonSize.lg : AppIconButtonSize.md,
                variant: AppIconButtonVariant.ghost,
                onPressed: _open,
              ),
          ],
        ),
        SizedBox(height: isTablet ? 28.0 : 22.0),

        // Composer — only when invited. One animation per interaction:
        // the card arrives with a single Reveal; the space it needs opens
        // as a clean cut.
        if (_composing)
          Padding(
            padding: const EdgeInsets.only(bottom: 18.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? 720.0 : double.infinity,
                ),
                child: Reveal(
                  child: AppCard(
                    variant: AppCardVariant.raised,
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _draftCtrl,
                          variant: AppTextFieldVariant.paper,
                          hintText: l.notesComposeHint,
                          maxLines: 5,
                        ),
                        const SizedBox(height: 14.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AppButton(
                              label: l.actionCancel,
                              variant: AppButtonVariant.ghost,
                              size: AppButtonSize.sm,
                              onPressed: _cancel,
                            ),
                            const SizedBox(width: 10.0),
                            AppButton(
                              label: l.actionSave,
                              variant: AppButtonVariant.ink,
                              size: AppButtonSize.sm,
                              onPressed: _keep,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        if (notes.isEmpty && !_composing)
          // Empty states fade in slowly with no movement — never "Ta-da!".
          Reveal(
            shift: 0,
            duration: AppMotion.slow,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 48.0,
                horizontal: 20.0,
              ),
              child: Text(
                l.notesEmptyState,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: theme.textMuted),
              ),
            ),
          )
        else if (!isTablet)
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
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: AppHandIcon(
                    AppHandIconData.trash,
                    size: 20,
                    color: theme.accent,
                    rough: 1.1,
                    seed: 57,
                  ),
                ),
                onDismissed: (_) => _deleteNote(note),
                child: _NoteCard(note: note, onTap: () => _openNote(note)),
              ),
            ),
          )
        else
          for (int i = 0; i < notes.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Dismissible(
                      key: ValueKey(notes[i].id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24.0),
                        decoration: BoxDecoration(
                          color: theme.accentWash,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: AppHandIcon(
                          AppHandIconData.trash,
                          size: 20,
                          color: theme.accent,
                          rough: 1.1,
                          seed: 57,
                        ),
                      ),
                      onDismissed: (_) => _deleteNote(notes[i]),
                      child: _NoteCard(
                        note: notes[i],
                        onTap: () => _openNote(notes[i]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18.0),
                  Expanded(
                    child: (i + 1 < notes.length)
                        ? Dismissible(
                            key: ValueKey(notes[i + 1].id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24.0),
                              decoration: BoxDecoration(
                                color: theme.accentWash,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                              ),
                              child: AppHandIcon(
                                AppHandIconData.trash,
                                size: 20,
                                color: theme.accent,
                                rough: 1.1,
                                seed: 57,
                              ),
                            ),
                            onDismissed: (_) => _deleteNote(notes[i + 1]),
                            child: _NoteCard(
                              note: notes[i + 1],
                              onTap: () => _openNote(notes[i + 1]),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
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
    final theme = Theme.of(context).app;

    return AppCard(
      variant: AppCardVariant.raised,
      padding: const EdgeInsets.all(20.0),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note.content.isNotEmpty)
            HandwrittenText(
              text: note.content,
              seed: note.id,
              rotate: false,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.hand(
                fontSize: 16.0,
                height: 1.5,
              ).copyWith(color: theme.text),
            ),
          const SizedBox(height: 12.0),
          Text(
            formatMlDate(note.createdAt),
            style: AppTypography.caption.copyWith(color: theme.textFaint),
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
    final theme = Theme.of(context).app;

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
            style: AppTypography.hand(
              fontSize: 22.0,
              height: 1.6,
            ).copyWith(color: theme.text),
          ),
      ],
    );
  }
}
