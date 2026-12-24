import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/study_group.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/group_service.dart';
import '../widgets/category_chips.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_state_view.dart';
import '../widgets/group_card.dart';
import 'group_details_screen.dart';
import 'group_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final AuthService authService;
  final GroupService groupService;

  const HomeScreen({
    super.key,
    required this.authService,
    required this.groupService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StudyGroup> _filterGroups(List<StudyGroup> groups) {
    final query = _searchController.text.trim().toLowerCase();
    return groups.where((group) {
      final matchesCategory =
          _selectedCategory == 'All' || group.course == _selectedCategory;
      final matchesSearch = query.isEmpty ||
          group.title.toLowerCase().contains(query) ||
          group.course.toLowerCase().contains(query) ||
          group.description.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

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
          const SnackBar(content: Text('Study group created successfully.')),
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
          // Explicit callbacks keep state synchronized across screens
          onUpdated: (_) => setState(() {}),
          onDeleted: () => setState(() {}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.authService.currentUser?.name.split(' ').first ?? 'Student';

    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyMate'),
        actions: [
          IconButton(
            tooltip: 'Refresh groups',
            onPressed: () => widget.groupService.fetchGroups(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateScreen,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Group'),
      ),
      body: ListenableBuilder(
        listenable: widget.groupService,
        builder: (context, _) {
          final isLoading = widget.groupService.isLoading;
          final error = widget.groupService.errorMessage;
          final allGroups = widget.groupService.groups;
          final filtered = _filterGroups(allGroups);

          return RefreshIndicator(
            onRefresh: () => widget.groupService.fetchGroups(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth;
                final crossAxisCount = maxWidth >= 1100
                    ? 3
                    : maxWidth >= 680
                        ? 2
                        : 1;

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hi, $userName',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Find Your Study Partner',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Learn together, achieve more.',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Search study groups or courses...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                        },
                                        icon: const Icon(Icons.close_rounded),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Categories',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            CategoryChips(
                              selectedCategory: _selectedCategory,
                              onSelected: (cat) {
                                setState(() => _selectedCategory = cat);
                              },
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Available Study Groups',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${filtered.length} groups',
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    if (isLoading && allGroups.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (error != null && allGroups.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ErrorStateView(
                          message: error,
                          onRetry: () => widget.groupService.fetchGroups(),
                        ),
                      )
                    else if (filtered.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'No matching study groups',
                          message: allGroups.isEmpty
                              ? 'Be the first student to create a study group!'
                              : 'Try another keyword or switch category filter.',
                          actionLabel: allGroups.isEmpty ? 'Create Group' : null,
                          onAction: allGroups.isEmpty ? _openCreateScreen : null,
                        ),
                      )
                    else if (crossAxisCount == 1)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                        sliver: SliverList.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final group = filtered[index];
                            return GroupCard(
                              group: group,
                              onTap: () => _openDetails(group),
                            );
                          },
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                        sliver: SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 202,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final group = filtered[index];
                              return GroupCard(
                                group: group,
                                onTap: () => _openDetails(group),
                              );
                            },
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
