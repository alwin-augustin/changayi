import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:changayi/l10n/app_localizations.dart';
import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import '../components/core/app_button.dart';
import '../components/core/app_card.dart';
import '../components/core/app_hand_icon.dart';
import '../components/core/app_icon_button.dart';
import '../components/forms/app_text_field.dart';
import '../components/motion/margin_note.dart';
import '../components/motion/motion_scope.dart';
import '../components/motion/reveal.dart';
import '../components/patterns/book_spread.dart';
import '../components/patterns/hand_underline.dart';
import '../components/patterns/handwritten_text.dart';
import '../components/patterns/reading_sheet.dart';
import '../models/note.dart';
import '../models/observation.dart';
import '../state/app_state.dart';
import '../state/note_draft.dart';
import '../time_index/time_index_mode.dart';
import '../time_index/time_trail_button.dart';
import '../time_index/widgets/time_index_panel.dart';
import '../utils/ml_date.dart';

const int _kNotesInitial = 10;
const int _kNotesSpreadInitial = 20;
const int _kNotesStep = 12;

class NotesScreen extends StatefulWidget {
  final NoteDraftController? draftController;

  const NotesScreen({super.key, this.draftController});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _draftCtrl = TextEditingController();
  Note? _editingNote;
  bool _composing = false;
  bool _focusComposerOnOpen = false;
  bool _indexOpen = false;
  int? _visibleOverride;
  String? _selectedNoteId;

  @override
  void initState() {
    super.initState();
    final draft = widget.draftController;
    if (draft != null && draft.composing) {
      _composing = true;
      _focusComposerOnOpen = false;
      _editingNote = draft.editingNote;
      _draftCtrl.text = draft.text;
      _draftCtrl.selection = TextSelection.collapsed(
        offset: _draftCtrl.text.length,
      );
    }
    _draftCtrl.addListener(_syncDraftText);
  }

  void _syncDraftText() {
    if (_composing) {
      widget.draftController?.updateText(_draftCtrl.text);
    }
  }

  void _revealMore(bool isSpread) {
    final base = _visibleOverride ??
        (isSpread ? _kNotesSpreadInitial : _kNotesInitial);
    setState(() => _visibleOverride = base + _kNotesStep);
  }

  @override
  void dispose() {
    _draftCtrl.removeListener(_syncDraftText);
    _draftCtrl.dispose();
    super.dispose();
  }

  void _open({bool keepIndexInSpread = false}) {
    // One focal point per page: on single-column views the composer replaces
    // the index; in two-pane spreads it sits on the right page.
    _draftCtrl.clear();
    widget.draftController?.startNew();
    setState(() {
      _editingNote = null;
      if (!keepIndexInSpread) _indexOpen = false;
      _focusComposerOnOpen = true;
      _composing = true;
    });
  }

  void _editNote(Note note, {bool keepIndexInSpread = false}) {
    _draftCtrl.text = note.content;
    _draftCtrl.selection = TextSelection.collapsed(
      offset: _draftCtrl.text.length,
    );
    widget.draftController?.startEditing(note);
    setState(() {
      _editingNote = note;
      _selectedNoteId = note.id;
      if (!keepIndexInSpread) _indexOpen = false;
      _focusComposerOnOpen = true;
      _composing = true;
    });
  }

  void _cancel() {
    _draftCtrl.clear();
    widget.draftController?.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _editingNote = null;
      _focusComposerOnOpen = false;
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
      widget.draftController?.clear();
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _selectedNoteId = editing.id;
        _editingNote = null;
        _focusComposerOnOpen = false;
        _composing = false;
      });
      showMarginNote(context, text: l.noteUpdatedNote);
      return;
    }

    final newId = now.microsecondsSinceEpoch.toString();
    appState.addNote(
      Note(
        id: newId,
        content: raw,
        createdAt: now,
        updatedAt: now,
      ),
    );

    _draftCtrl.clear();
    widget.draftController?.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _selectedNoteId = newId;
      _focusComposerOnOpen = false;
      _composing = false;
    });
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

  void _selectNoteInSpread(Note note) {
    if (_composing && _draftCtrl.text.trim().isEmpty) {
      _draftCtrl.clear();
      widget.draftController?.clear();
    }
    setState(() {
      _selectedNoteId = note.id;
      if (_draftCtrl.text.trim().isEmpty) {
        _editingNote = null;
        _composing = false;
      }
    });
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
    final bottomChrome = AppLayout.bottomChromePadding(context);
    final editingLinkedObs = _editingNote?.observationId == null
        ? null
        : appState.observationById(_editingNote!.observationId!);

    Widget buildHeader({
      required bool wideStyle,
      required bool showActions,
      required bool isSpread,
    }) {
      return Row(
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
                        fontSize: wideStyle ? 30.0 : 24.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5.0),
                  HandUnderline(
                    width: wideStyle ? 116.0 : 104.0,
                    strokeWidth: 1.8,
                    color: theme.accentInk.withValues(alpha: 0.72),
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    l.notesSubtitle,
                    style: AppTypography.label.copyWith(
                      color: theme.textMuted,
                      fontSize: wideStyle ? 16.0 : 15.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showActions) ...[
            TimeTrailButton(
              isOpen: _indexOpen,
              mode: TimeIndexMode.notes,
              openLabel: l.timeTrailNotesLabel,
              closeLabel: l.timeTrailCloseLabel,
              onPressed: notes.isEmpty ? null : _toggleTimeIndex,
            ),
            const SizedBox(width: 2.0),
            AppIconButton(
              handIcon: AppHandIconData.plus,
              size: wideStyle ? AppIconButtonSize.lg : AppIconButtonSize.md,
              variant: AppIconButtonVariant.ghost,
              semanticLabel: l.actionAddNote,
              onPressed: () => _open(keepIndexInSpread: isSpread),
            ),
          ],
        ],
      );
    }

    Widget buildComposerCard({int maxLines = 5, bool autofocus = false}) {
      return CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _cancel,
          const SingleActivator(LogicalKeyboardKey.enter, control: true): _keep,
        },
        child: Reveal(
          child: AppCard(
            variant: AppCardVariant.raised,
            padding: const EdgeInsets.all(20.0),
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
                    maxLines: autofocus ? 4 : 2,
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
                  semanticLabel: l.actionAddNote,
                  autofocus: autofocus,
                  maxLines: maxLines,
                ),
                const SizedBox(height: 16.0),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10.0,
                    runSpacing: 8.0,
                    children: [
                      AppButton(
                        label: l.actionCancel,
                        variant: AppButtonVariant.ghost,
                        size: AppButtonSize.sm,
                        onPressed: _cancel,
                      ),
                      AppButton(
                        label: l.actionSave,
                        variant: AppButtonVariant.ink,
                        size: AppButtonSize.sm,
                        onPressed: _keep,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildShowMore(bool isSpread) {
      return Center(
        child: AppButton(
          label: l.timeIndexShowMore,
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.md,
          onPressed: () => _revealMore(isSpread),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final paneWidth = constraints.maxWidth;
        final isSpread = AppLayout.useBookSpread(context, paneWidth);
        final wideStyle = paneWidth >= 500.0;
        final cap = _visibleOverride ??
            (isSpread ? _kNotesSpreadInitial : _kNotesInitial);
        final shownCount = math.min(cap, notes.length);
        final visibleNotes = notes.take(shownCount).toList();
        final hasMore = shownCount < notes.length;

        if (!isSpread) {
          final hPad = AppLayout.horizontalGutter(paneWidth);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.centeredPageMaxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  hPad,
                  wideStyle ? 18.0 : 8.0,
                  hPad,
                  36.0 + bottomChrome,
                ),
                children: [
                  buildHeader(
                    wideStyle: wideStyle,
                    showActions: !_composing,
                    isSpread: false,
                  ),
                  SizedBox(height: wideStyle ? 26.0 : 22.0),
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
                  if (_composing)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18.0),
                      child: buildComposerCard(autofocus: wideStyle),
                    ),
                  if (notes.isEmpty && !_composing)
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
                          style:
                              AppTypography.body.copyWith(color: theme.textMuted),
                        ),
                      ),
                    )
                  else if (!_indexOpen)
                    for (final note in visibleNotes)
                      Padding(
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
                              color: theme.accentInk,
                              rough: 1.1,
                              seed: 57,
                            ),
                          ),
                          onDismissed: (_) => _deleteNote(note),
                          child: _NoteCard(
                            note: note,
                            onTap: () => _openNote(note),
                          ),
                        ),
                      ),
                  if (!_indexOpen && !_composing && hasMore)
                    buildShowMore(false),
                ],
              ),
            ),
          );
        }

        // Expanded tablet two-pane Book Spread: pre-select newest note.
        final Note? selectedNote = notes.isEmpty
            ? null
            : (notes.where((n) => n.id == _selectedNoteId).firstOrNull ??
                notes.first);

        final indexPane = ListView(
          padding: EdgeInsets.fromLTRB(
            36.0,
            18.0,
            24.0,
            36.0 + bottomChrome,
          ),
          children: [
            buildHeader(
              wideStyle: true,
              showActions: true,
              isSpread: true,
            ),
            const SizedBox(height: 24.0),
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
                            _selectNoteInSpread(note);
                            return;
                          }
                        }
                      },
                      onClose: () => setState(() => _indexOpen = false),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            if (!_indexOpen)
              for (final note in visibleNotes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14.0),
                  child: _NoteCard(
                    note: note,
                    selected: !_composing && selectedNote?.id == note.id,
                    onTap: () => _selectNoteInSpread(note),
                  ),
                ),
            if (!_indexOpen && hasMore) buildShowMore(true),
          ],
        );

        final Widget detailPane;
        final Object detailKey;
        if (_composing) {
          detailKey = _editingNote == null
              ? 'notes-compose-new'
              : 'notes-compose-${_editingNote!.id}';
          detailPane = buildComposerCard(
            maxLines: 10,
            autofocus: _focusComposerOnOpen,
          );
        } else if (selectedNote != null) {
          detailKey = selectedNote.id;
          final linkedObservation = selectedNote.observationId == null
              ? null
              : appState.observationById(selectedNote.observationId!);
          detailPane = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: l.actionEdit,
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.sm,
                    onPressed: () =>
                        _editNote(selectedNote, keepIndexInSpread: true),
                  ),
                  const SizedBox(width: 4.0),
                  AppIconButton(
                    handIcon: AppHandIconData.trash,
                    size: AppIconButtonSize.sm,
                    variant: AppIconButtonVariant.ghost,
                    semanticLabel: l.actionDelete,
                    onPressed: () => _deleteNote(selectedNote),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              _NoteSheetContent(
                note: selectedNote,
                linkedObservation: linkedObservation,
                textFontSize: 24.0,
              ),
            ],
          );
        } else {
          detailKey = 'notes-empty';
          detailPane = Reveal(
            shift: 0,
            duration: AppMotion.slow,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 64.0,
                horizontal: 20.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.notesEmptyState,
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(color: theme.textMuted),
                  ),
                  const SizedBox(height: 24.0),
                  AppButton(
                    label: l.actionAddNote,
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.md,
                    onPressed: () => _open(keepIndexInSpread: true),
                  ),
                ],
              ),
            ),
          );
        }

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.keyN, control: true): () {
              if (!_composing) _open(keepIndexInSpread: true);
            },
          },
          child: BookSpread(
            paneWidth: paneWidth,
            indexPane: indexPane,
            detailPane: detailPane,
            detailKey: detailKey,
          ),
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback? onTap;
  final bool selected;

  const _NoteCard({
    required this.note,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final linkedObservation = note.observationId == null
        ? null
        : AppStateProvider.of(context).observationById(note.observationId!);

    return AppCard(
      variant: selected ? AppCardVariant.clay : AppCardVariant.raised,
      padding: const EdgeInsets.all(20.0),
      onTap: onTap,
      selected: selected,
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
  final double textFontSize;

  const _NoteSheetContent({
    required this.note,
    this.linkedObservation,
    this.textFontSize = 22.0,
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
              fontSize: textFontSize,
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
