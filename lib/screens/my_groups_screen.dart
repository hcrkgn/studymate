import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/study_group.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/group_service.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/group_card.dart';
import 'group_details_screen.dart';
import 'group_form_screen.dart';

class MyGroupsScreen extends StatefulWidget {
  final AuthService authService;
  final GroupService groupService;

  const MyGroupsScreen({
    super.key,
    required this.authService,
    required this.groupService,
  });

  @override
  State<MyGroupsScreen> createState() => _MyGroupsScreenState();
}

class _MyGroupsScreenState extends State<MyGroupsScreen> {
  int _selectedSegment = 0; // 0 = Joined, 1 = Created by me

  Future<void> _openCreateScreen() async {
    final draft = await Navigator.push<StudyGroup>(
      context,
      MaterialPageRoute(builder: (_) => const GroupFormScreen()),
    );
    if (draft == null || !mounted) return;

    try {
      await widget.groupService.createGroup(draft);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Study group created.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppTheme.errorColor),
        );
      }
    }
  }

  Future<void> _openDetails(StudyGroup group) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupDetailsScreen(
          group: group,
          authService: widget.authService,
          groupService: widget.groupService,
          onUpdated: (_) => setState(() {}),
          onDeleted: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Groups')),
      body: ListenableBuilder(
        listenable: widget.groupService,
        builder: (context, _) {
          final joined = widget.groupService.joinedGroups;
          final created = widget.groupService.createdGroups;
          final items = _selectedSegment == 0 ? joined : created;

          return RefreshIndicator(
            onRefresh: () => widget.groupService.fetchGroups(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                      value: 0,
                      label: Text('Joined (${joined.length})'),
                      icon: const Icon(Icons.group_outlined),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text('Created (${created.length})'),
                      icon: const Icon(Icons.star_outline_rounded),
                    ),
                  ],
                  selected: {_selectedSegment},
                  onSelectionChanged: (selection) {
                    setState(() => _selectedSegment = selection.first);
                  },
                ),
                const SizedBox(height: 20),
                if (items.isEmpty)
                  EmptyStateView(
                    icon: _selectedSegment == 0
                        ? Icons.group_add_outlined
                        : Icons.add_circle_outline_rounded,
                    title: _selectedSegment == 0
                        ? 'No joined groups yet'
                        : 'You have not created a group yet',
                    message: _selectedSegment == 0
                        ? 'Explore study groups and join one that matches your courses.'
                        : 'Start your own study group and invite classmates.',
                    actionLabel: _selectedSegment == 1 ? 'Create Group' : null,
                    onAction: _selectedSegment == 1 ? _openCreateScreen : null,
                  )
                else
                  ...items.map(
                    (group) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GroupCard(
                        group: group,
                        onTap: () => _openDetails(group),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
