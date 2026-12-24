import 'package:flutter/material.dart';
import '../models/study_group.dart';
import '../utils/course_helpers.dart';
import '../utils/validators.dart';
import '../widgets/custom_text_field.dart';

/// Create or edit a StudyGroup, returning the validated draft via Navigator.pop.
class GroupFormScreen extends StatefulWidget {
  final StudyGroup? existingGroup;

  const GroupFormScreen({
    super.key,
    this.existingGroup,
  });

  @override
  State<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends State<GroupFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _scheduleController;
  late final TextEditingController _locationController;
  late final TextEditingController _maxMembersController;
  late String _selectedCourse;

  @override
  void initState() {
    super.initState();
    final group = widget.existingGroup;
    _titleController = TextEditingController(text: group?.title ?? '');
    _descriptionController = TextEditingController(text: group?.description ?? '');
    _scheduleController = TextEditingController(text: group?.schedule ?? '');
    _locationController = TextEditingController(text: group?.location ?? 'Online');
    _maxMembersController = TextEditingController(
      text: group?.maxMembers.toString() ?? '5',
    );
    _selectedCourse = group?.course ?? CourseHelpers.courseOptions.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _scheduleController.dispose();
    _locationController.dispose();
    _maxMembersController.dispose();
    super.dispose();
  }

  void _saveGroup() {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.existingGroup;
    final draft = StudyGroup(
      id: existing?.id ?? '',
      title: _titleController.text.trim(),
      course: _selectedCourse,
      description: _descriptionController.text.trim(),
      schedule: _scheduleController.text.trim(),
      location: _locationController.text.trim().isEmpty
          ? 'Online'
          : _locationController.text.trim(),
      maxMembers: int.parse(_maxMembersController.text.trim()),
      memberCount: existing?.memberCount ?? 1,
      ownerId: existing?.ownerId ?? '',
      ownerName: existing?.ownerName ?? '',
      isMember: existing?.isMember ?? true,
      isOwner: existing?.isOwner ?? true,
    );

    Navigator.pop(context, draft);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingGroup != null;
    final minAllowed = widget.existingGroup?.memberCount ?? 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Study Group' : 'Create Study Group'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        label: 'Group Name',
                        hintText: 'e.g. Flutter Beginners',
                        controller: _titleController,
                        prefixIcon: const Icon(Icons.title_rounded),
                        textInputAction: TextInputAction.next,
                        validator: Validators.groupTitle,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Course Category',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCourse,
                        items: CourseHelpers.courseOptions.map((course) {
                          return DropdownMenuItem(
                            value: course,
                            child: Text(course),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedCourse = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Description',
                        hintText: 'Describe topics, goals, and study style...',
                        controller: _descriptionController,
                        maxLines: 3,
                        validator: Validators.description,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Study Schedule',
                        hintText: 'Example: Monday - 18:00',
                        controller: _scheduleController,
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        textInputAction: TextInputAction.next,
                        validator: Validators.schedule,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Location',
                        hintText: 'e.g. Online (Discord) or Library B2',
                        controller: _locationController,
                        prefixIcon: const Icon(Icons.location_on_outlined),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Maximum Members (2 - 50)',
                        hintText: 'Example: 5',
                        controller: _maxMembersController,
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.people_outline_rounded),
                        textInputAction: TextInputAction.done,
                        validator: (val) => Validators.maxMembers(
                          val,
                          minAllowed: minAllowed,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _saveGroup,
                        icon: Icon(isEditing ? Icons.save_outlined : Icons.add_rounded),
                        label: Text(isEditing ? 'Save Changes' : 'Create Group'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
