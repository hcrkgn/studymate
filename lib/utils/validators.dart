/// Reusable form validators for StudyMate authentication and CRUD forms.
class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (trimmed.length > 60) {
      return 'Name cannot exceed 60 characters.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? groupTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a group name.';
    }
    if (trimmed.length < 3) {
      return 'Group name must be at least 3 characters.';
    }
    if (trimmed.length > 80) {
      return 'Group name cannot exceed 80 characters.';
    }
    return null;
  }

  static String? description(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a description.';
    }
    if (trimmed.length < 10) {
      return 'Description must be at least 10 characters.';
    }
    if (trimmed.length > 600) {
      return 'Description cannot exceed 600 characters.';
    }
    return null;
  }

  static String? schedule(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a study schedule.';
    }
    if (trimmed.length < 4) {
      return 'Example: Monday - 18:00';
    }
    return null;
  }

  static String? maxMembers(String? value, {int minAllowed = 1}) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number < 2 || number > 50) {
      return 'Enter a whole number between 2 and 50.';
    }
    if (number < minAllowed) {
      return 'Cannot be less than current members ($minAllowed).';
    }
    return null;
  }

  static String? noteTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a note or task title.';
    }
    if (trimmed.length < 2) {
      return 'Title must be at least 2 characters.';
    }
    return null;
  }
}
