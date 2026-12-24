import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/study_group.dart';
import '../models/study_note.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/group_service.dart';
import '../utils/course_helpers.dart';
import '../utils/validators.dart';
import '../widgets/note_tile.dart';
import 'group_form_screen.dart';

class GroupDetailsScreen extends StatefulWidget {
  final StudyGroup group;
  final AuthService authService;
  final GroupService groupService;
  final ValueChanged<StudyGroup> onUpdated;
  final VoidCallback onDeleted;

  const GroupDetailsScreen({
    super.key,
    required this.group,
    required this.authService,
    required this.groupService,
    required this.onUpdated,
    required this.onDeleted,
  });

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  late StudyGroup _group;
  bool _isMutating = false;

  List<StudyNote> _notes = [];
  bool _isLoadingNotes = true;
  String? _notesError;

  @override
  void initState() {
    super.initState();
    _group = widget.group;
    _loadNotes();
  }

  bool get _canManageGroup {
    final user = widget.authService.currentUser;
    return _group.isOwner || (user?.isAdmin ?? false);
  }

  bool get _canEditNotes {
    final user = widget.authService.currentUser;
    return _group.isMember || _group.isOwner || (user?.isAdmin ?? false);
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoadingNotes = true;
      _notesError = null;
    });
    try {
      final fetched = await widget.groupService.fetchNotes(_group.id);
      if (mounted) {
        setState(() => _notes = fetched);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _notesError = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingNotes = false);
      }
    }
  }

  Future<void> _toggleJoin() async {
    setState(() => _isMutating = true);
    try {
      final updated = await widget.groupService.toggleJoin(_group.id);
      if (!mounted) return;
      setState(() => _group = updated);
      widget.onUpdated(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.isMember
                ? 'You joined ${_group.title}.'
                : 'You left ${_group.title}.',
          ),
        ),
      );
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _editGroup() async {
    final draft = await Navigator.push<StudyGroup>(
      context,
      MaterialPageRoute(
        builder: (_) => GroupFormScreen(existingGroup: _group),
      ),
    );
    if (draft == null || !mounted) return;

    setState(() => _isMutating = true);
    try {
      final updated = await widget.groupService.updateGroup(_group.id, draft);
      if (!mounted) return;
      setState(() => _group = updated);
      widget.onUpdated(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group updated successfully.')),
      );
    } on ApiException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _confirmDeleteGroup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Study Group'),
        content: Text(
          'Are you sure you want to delete "${_group.title}"? '
          'All group study notes will also be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.errorColor),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await widget.groupService.deleteGroup(_group.id);
      if (!mounted) return;
      widget.onDeleted();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Study group deleted.')),
      );
    } on ApiException catch (e) {
      _showError(e.message);
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _openAddNoteDialog() async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Study Note / Task'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Solve Chapter 4 exercises',
                ),
                validator: Validators.noteTitle,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: contentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Details (optional)',
                  hintText: 'Extra links, page numbers, or reminders',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (created == true && mounted) {
      try {
        final note = await widget.groupService.createNote(
          groupId: _group.id,
          title: titleCtrl.text,
          content: contentCtrl.text,
        );
        if (mounted) {
          setState(() => _notes = [note, ..._notes]);
        }
      } on ApiException catch (e) {
        _showError(e.message);
      }
    }

    titleCtrl.dispose();
    contentCtrl.dispose();
  }

  Future<void> _toggleNote(StudyNote note) async {
    try {
      final updated = await widget.groupService.toggleNoteCompleted(
        groupId: _group.id,
        note: note,
      );
      if (mounted) {
        setState(() {
          _notes = _notes.map((n) => n.id == updated.id ? updated : n).toList();
        });
      }
    } on ApiException catch (e) {
      _showError(e.message);
    }
  }

  Future<void> _deleteNote(StudyNote note) async {
    try {
      await widget.groupService.deleteNote(
        groupId: _group.id,
        noteId: note.id,
      );
      if (mounted) {
        setState(() {
          _notes = _notes.where((n) => n.id != note.id).toList();
        });
      }
    } on ApiException catch (e) {
      _showError(e.message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.errorColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = CourseHelpers.colorFor(_group.course);
    final currentUser = widget.authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Details'),
        actions: [
          if (_canManageGroup) ...[
            IconButton(
              tooltip: 'Edit group',
              onPressed: _isMutating ? null : _editGroup,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete group',
              onPressed: _isMutating ? null : _confirmDeleteGroup,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                CourseHelpers.iconFor(_group.course),
                                color: accent,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _group.title,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_group.course} • Created by ${_group.ownerName}',
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _group.description,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Divider(height: 28),
                        _InfoRow(
                          icon: Icons.calendar_month_outlined,
                          label: 'Study Schedule',
                          value: _group.schedule,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          label: 'Location',
                          value: _group.location,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.people_outline_rounded,
                          label: 'Members',
                          value: '${_group.memberCount} / ${_group.maxMembers} students',
                        ),
                        const SizedBox(height: 18),
                        if (_group.isOwner)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'You own this group. You can edit or delete it using the buttons above.',
                                    style: TextStyle(
                                      color: AppTheme.primaryColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: (_isMutating || (!_group.isMember && _group.isFull))
                                  ? null
                                  : _toggleJoin,
                              style: _group.isMember
                                  ? FilledButton.styleFrom(
                                      backgroundColor: AppTheme.errorColor,
                                    )
                                  : null,
                              icon: _isMutating
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      _group.isMember
                                          ? Icons.logout_rounded
                                          : Icons.group_add_rounded,
                                    ),
                              label: Text(
                                _group.isMember
                                    ? 'Leave Group'
                                    : _group.isFull
                                        ? 'Group Full'
                                        : 'Join Group',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_group.members.isNotEmpty) ...[
                  const Text(
                    'Group Members',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _group.members.map((member) {
                      final isHost = member.id == _group.ownerId;
                      return Chip(
                        avatar: CircleAvatar(
                          backgroundColor: isHost
                              ? AppTheme.primaryColor
                              : AppTheme.primarySoft,
                          child: Text(
                            member.name.isNotEmpty ? member.name[0].toUpperCase() : 'S',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isHost ? Colors.white : AppTheme.primaryColor,
                            ),
                          ),
                        ),
                        label: Text(isHost ? '${member.name} (Owner)' : member.name),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Study Notes & Tasks',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (_canEditNotes)
                      TextButton.icon(
                        onPressed: _openAddNoteDialog,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Note'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_isLoadingNotes)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_notesError != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _notesError!,
                              style: const TextStyle(color: AppTheme.errorColor),
                            ),
                          ),
                          TextButton(
                            onPressed: _loadNotes,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (_notes.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        _canEditNotes
                            ? 'No study notes yet. Add the first task or resource!'
                            : 'Join this group to collaborate on shared study notes.',
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  )
                else
                  ..._notes.map(
                    (note) {
                      final canDelete = note.authorId == currentUser?.id ||
                          _group.isOwner ||
                          (currentUser?.isAdmin ?? false);
                      return NoteTile(
                        note: note,
                        canToggle: _canEditNotes,
                        canDelete: canDelete,
                        onToggle: () => _toggleNote(note),
                        onDelete: () => _deleteNote(note),
                      );
                    },
                  ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
