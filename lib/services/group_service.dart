import 'package:flutter/foundation.dart';
import '../models/study_group.dart';
import '../models/study_note.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Holds StudyGroup state and executes CRUD REST API calls.
class GroupService extends ChangeNotifier {
  final ApiClient _apiClient;

  List<StudyGroup> _groups = [];
  bool _isLoading = false;
  String? _errorMessage;

  GroupService(this._apiClient);

  List<StudyGroup> get groups => List.unmodifiable(_groups);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<StudyGroup> get joinedGroups =>
      _groups.where((g) => g.isMember).toList();

  List<StudyGroup> get createdGroups =>
      _groups.where((g) => g.isOwner).toList();

  void clear() {
    _groups = [];
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Fetches all groups from MongoDB via GET /api/groups.
  Future<void> fetchGroups({String? course, String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (course != null && course != 'All') {
        params['course'] = course;
      }
      if (search != null && search.trim().isNotEmpty) {
        params['search'] = search.trim();
      }

      final data = await _apiClient.get('/groups', queryParams: params);
      final list = (data['groups'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(StudyGroup.fromJson)
          .toList();

      _groups = list;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Failed to load study groups.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Creates a new study group (POST /api/groups).
  Future<StudyGroup> createGroup(StudyGroup draft) async {
    final data = await _apiClient.post('/groups', body: draft.toPayload());
    final created = StudyGroup.fromJson(data['group'] as Map<String, dynamic>);
    _groups = [created, ..._groups];
    notifyListeners();
    return created;
  }

  /// Updates an existing group (PUT /api/groups/:id). Owner or admin only.
  Future<StudyGroup> updateGroup(String id, StudyGroup draft) async {
    final data = await _apiClient.put('/groups/$id', body: draft.toPayload());
    final updated = StudyGroup.fromJson(data['group'] as Map<String, dynamic>);
    _replaceGroup(updated);
    return updated;
  }

  /// Deletes a study group (DELETE /api/groups/:id). Owner or admin only.
  Future<void> deleteGroup(String id) async {
    await _apiClient.delete('/groups/$id');
    _groups = _groups.where((g) => g.id != id).toList();
    notifyListeners();
  }

  /// Joins or leaves a group (POST /api/groups/:id/toggle-join).
  Future<StudyGroup> toggleJoin(String id) async {
    final data = await _apiClient.post('/groups/$id/toggle-join');
    final updated = StudyGroup.fromJson(data['group'] as Map<String, dynamic>);
    _replaceGroup(updated);
    return updated;
  }

  /// Fetches fresh details for a single group (GET /api/groups/:id).
  Future<StudyGroup> fetchGroupById(String id) async {
    final data = await _apiClient.get('/groups/$id');
    final updated = StudyGroup.fromJson(data['group'] as Map<String, dynamic>);
    _replaceGroup(updated);
    return updated;
  }

  // ---------------- STUDY NOTES / TASKS ----------------

  Future<List<StudyNote>> fetchNotes(String groupId) async {
    final data = await _apiClient.get('/groups/$groupId/notes');
    return (data['notes'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(StudyNote.fromJson)
        .toList();
  }

  Future<StudyNote> createNote({
    required String groupId,
    required String title,
    required String content,
  }) async {
    final data = await _apiClient.post(
      '/groups/$groupId/notes',
      body: {
        'title': title.trim(),
        'content': content.trim(),
      },
    );
    return StudyNote.fromJson(data['note'] as Map<String, dynamic>);
  }

  Future<StudyNote> toggleNoteCompleted({
    required String groupId,
    required StudyNote note,
  }) async {
    final data = await _apiClient.patch(
      '/groups/$groupId/notes/${note.id}',
      body: {'isCompleted': !note.isCompleted},
    );
    return StudyNote.fromJson(data['note'] as Map<String, dynamic>);
  }

  Future<void> deleteNote({
    required String groupId,
    required String noteId,
  }) async {
    await _apiClient.delete('/groups/$groupId/notes/$noteId');
  }

  void _replaceGroup(StudyGroup updated) {
    final index = _groups.indexWhere((g) => g.id == updated.id);
    if (index >= 0) {
      final copy = [..._groups];
      copy[index] = updated;
      _groups = copy;
    } else {
      _groups = [updated, ..._groups];
    }
    notifyListeners();
  }
}
