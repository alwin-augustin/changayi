import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../components/core/app_button.dart';
import '../components/core/app_card.dart';
import '../components/core/app_hand_icon.dart';
import '../components/core/app_icon_button.dart';
import '../components/forms/app_text_field.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/motion_scope.dart';
import '../components/motion/reveal.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/reading_sheet.dart';
import '../models/note.dart';
import '../models/observation.dart';
import '../time_index/time_index_mode.dart';
import '../time_index/time_trail_button.dart';
import '../time_index/widgets/time_index_panel.dart';
import '../utils/ml_date.dart';
import '../state/app_state.dart';

const int _kNotesInitial = 10;
const int _kNotesStep = 12;

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _draftCtrl = TextEditingController();
  Note? _editingNote;
  bool _composing = false;
  bool _indexOpen = false;
  int _visibleCount = _kNotesInitial;

  void _revealMore() {
    setState(() => _visibleCount += _kNotesStep);
  }

  @override
  void dispose() {
    _draftCtrl.dispose();
    super.dispose();
  }

  void _open() {
    // One focal point per page: the composer replaces the index.
    _draftCtrl.clear();
    setState(() {
      _editingNote = null;
      _indexOpen = false;
      _composing = true;
    });
  }

  void _editNote(Note note) {
    _draftCtrl.text = note.content;
    _draftCtrl.selection = TextSelection.collapsed(
      offset: _draftCtrl.text.length,
    );
    setState(() {
      _editingNote = note;
      _indexOpen = false;
      _composing = true;
    });
  }

  void _cancel() {
    _draftCtrl.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _editingNote = null;
      _composing = false;
    });
  }

  void _keep() {
    final raw = _draftCtrl.text.trim();
    if (raw.isEmpty) {
      _cancel();
      return;
    }

    final appState = AppStateProvider.read(context);
    final editing = _editingNote;
    final now = DateTime.now();

    if (editing != null) {
      final l = AppLocalizations.of(context)!;
      appState.updateNote(
        Note(
          id: editing.id,
          observationId: editing.observationId,
          content: raw,
          createdAt: editing.createdAt,
          updatedAt: now,
        ),
      );
      _draftCtrl.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        _editingNote = null;
        _composing = false;
      });
      showMarginNote(context, text: l.noteUpdatedNote);
      return;
    }

    appState.addNote(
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
    final appState = AppStateProvider.read(context);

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
    final appState = AppStateProvider.read(context);
    final linkedObservation = note.observationId == null
        ? null
        : appState.observationById(note.observationId!);
    showReadingSheet(
      context: context,
      onEdit: () => _editNote(note),
      onDelete: () => _deleteNote(note),
      child: _NoteSheetContent(
        note: note,
        linkedObservation: linkedObservation,
      ),
    );
  }

  void _toggleTimeIndex() {
    setState(() => _indexOpen = !_indexOpen);
    if (_indexOpen) {
      AppStateProvider.read(context).analytics.timeIndexOpened(screen: 'notes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;
    final appState = AppStateProvider.of(context);
    final notes = appState.notes;
    final timeIndex = appState.notesTimeIndex;
    final isTablet = MediaQuery.sizeOf(context).width >= 600.0;
    final editingLinkedObs = _editingNote?.observationId == null
        ? null
        : appState.observationById(_editingNote!.observationId!);

    // Primary listing: newest notes first across months, paginated.
    final shownCount = math.min(_visibleCount, notes.length);
    final visibleNotes = notes.take(shownCount).toList();
    final hasMore = shownCount < notes.length;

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
              child: Semantics(
                container: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l.notesTitle.replaceAll('.', ''),
                        style: AppTypography.title.copyWith(
                          color: theme.text,
                          fontSize: isTablet ? 32.0 : 24.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5.0),
                    HandUnderline(
                      width: isTablet ? 116.0 : 104.0,
                      strokeWidth: 1.8,
                      color: theme.accent.withValues(alpha: 0.72),
                    ),
                    const SizedBox(height: 10.0),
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
            ),
            if (!_composing) ...[
              TimeTrailButton(
                isOpen: _indexOpen,
                mode: TimeIndexMode.notes,
                openLabel: l.timeTrailNotesLabel,
                closeLabel: l.timeTrailCloseLabel,
                onPressed: notes.isEmpty ? null : _toggleTimeIndex,
              ),
              const SizedBox(width: 2.0),
              Semantics(
                button: true,
                label: l.actionAddNote,
                child: AppIconButton(
                  handIcon: AppHandIconData.plus,
                  size: isTablet ? AppIconButtonSize.lg : AppIconButtonSize.md,
                  variant: AppIconButtonVariant.ghost,
                  onPressed: _open,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: isTablet ? 28.0 : 22.0),

        // The Time Index unfolds in place — the list settles down beneath it
        // rather than a page replacing a page.
        AnimatedSize(
          duration: context.motion(AppMotion.reading),
          curve: AppMotion.standard,
          alignment: Alignment.topCenter,
          child: _indexOpen && timeIndex.isNotEmpty
              ? TimeIndexPanel(
                  years: timeIndex,
                  mode: TimeIndexMode.notes,
                  previewFor: (id) {
                    for (final note in notes) {
                      if (note.id == id) return note.content;
                    }
                    return null;
                  },
                  onDaySelected: (day) {
                    final id = day.entryIds.first;
                    for (final note in notes) {
                      if (note.id == id) {
                        _openNote(note);
                        return;
                      }
                    }
                  },
                  onClose: () => setState(() => _indexOpen = false),
                )
              : const SizedBox(width: double.infinity),
        ),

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
                        if (editingLinkedObs != null) ...[
                          Text(
                            l.linkedObservationLabel,
                            style: AppTypography.caption.copyWith(
                              color: theme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            editingLinkedObs.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body.copyWith(
                              color: theme.textSecondary,
                              fontSize: 14.0,
                            ),
                          ),
                          const SizedBox(height: 12.0),
                          Container(height: 1.0, color: theme.hairline),
                          const SizedBox(height: 10.0),
                        ],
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
        else if (!_indexOpen && !isTablet)
          ...visibleNotes.map(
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
        else if (!_indexOpen)
          for (int i = 0; i < visibleNotes.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 18.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Dismissible(
                      key: ValueKey(visibleNotes[i].id),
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
                      onDismissed: (_) => _deleteNote(visibleNotes[i]),
                      child: _NoteCard(
                        note: visibleNotes[i],
                        onTap: () => _openNote(visibleNotes[i]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18.0),
                  Expanded(
                    child: (i + 1 < visibleNotes.length)
                        ? Dismissible(
                            key: ValueKey(visibleNotes[i + 1].id),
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
                            onDismissed: (_) => _deleteNote(visibleNotes[i + 1]),
                            child: _NoteCard(
                              note: visibleNotes[i + 1],
                              onTap: () => _openNote(visibleNotes[i + 1]),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),

        if (!_indexOpen && !_composing && hasMore)
          Semantics(
            button: true,
            label: l.timeIndexShowMore,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _revealMore,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9.0),
                child: Center(
                  child: Text(
                    l.timeIndexShowMore,
                    style: AppTypography.hand(
                      fontSize: 15.0,
                      height: 1.3,
                    ).copyWith(color: theme.textMuted),
                  ),
                ),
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
    final theme = Theme.of(context).app;
    final linkedObservation = note.observationId == null
        ? null
        : AppStateProvider.of(context).observationById(note.observationId!);

    return AppCard(
      variant: AppCardVariant.raised,
      padding: const EdgeInsets.all(20.0),
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (linkedObservation != null) ...[
              Container(
                padding: const EdgeInsets.only(left: 10.0),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: theme.accent.withValues(alpha: 0.45),
                      width: 2.0,
                    ),
                  ),
                ),
                child: Text(
                  linkedObservation.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: theme.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
            ],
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
              style: AppTypography.caption.copyWith(color: theme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteSheetContent extends StatelessWidget {
  final Note note;
  final Observation? linkedObservation;
  const _NoteSheetContent({
    required this.note,
    this.linkedObservation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final l = AppLocalizations.of(context)!;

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
        const SizedBox(height: 20.0),
        Text(
          formatMlDate(note.createdAt),
          style: AppTypography.caption.copyWith(color: theme.textMuted),
        ),
        if (linkedObservation != null) ...[
          const SizedBox(height: 22.0),
          Container(height: 1.0, color: theme.hairline),
          const SizedBox(height: 16.0),
          Text(
            l.linkedObservationLabel,
            style: AppTypography.caption.copyWith(color: theme.textMuted),
          ),
          const SizedBox(height: 8.0),
          Text(
            linkedObservation!.content,
            style: AppTypography.hand(
              fontSize: 16.0,
              height: 1.55,
            ).copyWith(color: theme.textSecondary),
          ),
        ],
      ],
    );
  }
}
