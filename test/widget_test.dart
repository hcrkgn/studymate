import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate/main.dart';
import 'package:studymate/models/user_model.dart';
import 'package:studymate/services/auth_service.dart';
import 'package:studymate/services/token_storage.dart';
import 'package:studymate/utils/validators.dart';

class _InMemoryTokenStorage extends TokenStorage {
  String? _token;
  UserModel? _user;

  @override
  Future<void> saveSession({required String token, required UserModel user}) async {
    _token = token;
    _user = user;
  }

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<UserModel?> readUser() async => _user;

  @override
  Future<void> saveUser(UserModel user) async {
    _user = user;
  }

  @override
  Future<void> clearSession() async {
    _token = null;
    _user = null;
  }
}

void main() {
  group('Validators', () {
    test('email rejects invalid addresses and accepts valid ones', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('student@uni.edu'), isNull);
    });

    test('password requires at least 6 characters', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('maxMembers enforces bounds and minAllowed', () {
      expect(Validators.maxMembers('1'), isNotNull);
      expect(Validators.maxMembers('51'), isNotNull);
      expect(Validators.maxMembers('3', minAllowed: 4), isNotNull);
      expect(Validators.maxMembers('5', minAllowed: 4), isNull);
    });
  });

  testWidgets('Unauthenticated user sees StudyMate Login screen', (tester) async {
    final authService = AuthService(tokenStorage: _InMemoryTokenStorage());

    await tester.pumpWidget(StudyMateApp(authService: authService));
    await tester.pumpAndSettle();

    expect(find.text('StudyMate'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign In'), findsOneWidget);
  });
}
