import 'package:bilhikma/features/profile/data/models/profile_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const Map<String, dynamic> legacy = <String, dynamic>{
    'id': 17,
    'full_name': 'Test Student',
    'institution': 'Test Institute',
    'academic_level': 'Year Two',
    'path': <Map<String, dynamic>>[
      <String, dynamic>{'id': 1, 'name': 'Year Two'},
      <String, dynamic>{'id': 2, 'name': 'Semester One'},
    ],
    'phone_number': '+000000000',
    'email': 'student@example.test',
    'student_no': 'TEST-17',
    'avatar': 'https://example.test/avatar.png',
    'can_capture_screen': true,
  };

  test('legacy profile fields and aliases remain readable', () {
    final ProfileModel profile = ProfileModel.fromJson(legacy);

    expect(profile.id, '17');
    expect(profile.name, 'Test Student');
    expect(profile.institution, 'Test Institute');
    expect(profile.academicPath, 'Year Two');
    expect(profile.educationalPath, <String>['Year Two', 'Semester One']);
    expect(profile.phone, '+000000000');
    expect(profile.email, 'student@example.test');
    expect(profile.studentNo, 'TEST-17');
    expect(profile.avatarUrl, 'https://example.test/avatar.png');
    expect(profile.canCaptureScreen, isTrue);
  });

  test('additive response fields cannot change legacy values', () {
    // Compatibility probe, not a claim about the unverified nested contract.
    final ProfileModel profile = ProfileModel.fromJson(<String, dynamic>{
      ...legacy,
      'enrollment': <String, dynamic>{'id': 42},
      'enrollments': <Map<String, dynamic>>[
        <String, dynamic>{'id': 42},
        <String, dynamic>{'id': 21},
      ],
      'future_optional_field': <String, dynamic>{'value': 'probe'},
    });
    final ProfileModel original = ProfileModel.fromJson(legacy);

    expect(profile.toJson(), original.toJson());
    expect(profile.email, original.email);
    expect(profile.studentNo, original.studentNo);
    expect(profile.canCaptureScreen, original.canCaptureScreen);
  });

  test('missing optional data remains empty instead of literal null', () {
    final ProfileModel profile = ProfileModel.fromJson(<String, dynamic>{
      'full_name': 'Test Student',
      'phone': null,
      'path': null,
      'avatar_url': null,
      'enrollment': null,
      'enrollments': <Object>[],
    });

    expect(profile.phone, isEmpty);
    expect(profile.email, isEmpty);
    expect(profile.educationalPath, isEmpty);
    expect(profile.avatarUrl, isNull);
    expect(profile.canCaptureScreen, isFalse);
  });

  test('legacy academic path remains the fallback for an empty path', () {
    final ProfileModel profile = ProfileModel.fromJson(<String, dynamic>{
      'academic_path': '  Year Three  ',
      'path': <Map<String, dynamic>>[
        <String, dynamic>{'name': '  '},
      ],
    });

    expect(profile.educationalPath, <String>['Year Three']);
    expect(profile.copyWith(name: 'Updated').academicPath, '  Year Three  ');
  });
}
