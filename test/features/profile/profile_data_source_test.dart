import 'dart:convert';

import 'package:bilhikma/core/constants/cache_keys.dart';
import 'package:bilhikma/core/services/dio_service.dart';
import 'package:bilhikma/core/utils/cache_util.dart';
import 'package:bilhikma/features/profile/data/data_source/profile_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Dio dio;
  late List<RequestOptions> requests;
  const ProfileDataSource source = ProfileDataSource();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await CacheUtil.init();
  });

  setUp(() async {
    await CacheUtil.setString(
      key: CacheKeys.cachedUserKey,
      value: jsonEncode(<String, dynamic>{
        'id': 17,
        'full_name': 'Cached Student',
        'email': 'cached@example.test',
        'active_enrollment_id': 42,
        'enrollments': <Map<String, dynamic>>[
          <String, dynamic>{'id': 42, 'is_current': true},
        ],
      }),
    );
    requests = <RequestOptions>[];
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    DioService.dio = dio;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions request, RequestInterceptorHandler handler) {
          requests.add(request);
          handler.resolve(
            Response<dynamic>(
              requestOptions: request,
              statusCode: 200,
              data: <String, dynamic>{
                'status_code': 1,
                'data': <String, dynamic>{
                  'id': 17,
                  'full_name': 'Server Student',
                  'email': 'server@example.test',
                  'institution': 'Test Institute',
                  'enrollment': null,
                  'enrollments': <Object>[],
                  'future_optional_field': 'not for the login cache',
                },
              },
            ),
          );
        },
      ),
    );
  });

  tearDown(() async {
    DioService.dio = null;
    dio.close();
    await CacheUtil.remove(key: CacheKeys.cachedUserKey);
  });

  test(
    'expanded envelope loads without replacing login enrollment context',
    () async {
      final profile = await source.fetchProfile();

      expect(requests.single.method, 'GET');
      expect(requests.single.uri.path, '/api/user/profile');
      expect(profile.name, 'Server Student');
      expect(profile.institution, 'Test Institute');
      final cached =
          jsonDecode(CacheUtil.get(key: CacheKeys.cachedUserKey) as String)
              as Map<String, dynamic>;
      expect(cached['full_name'], 'Server Student');
      expect(cached['email'], 'server@example.test');
      expect(cached['active_enrollment_id'], 42);
      expect((cached['enrollments'] as List).single['id'], 42);
      expect(cached.containsKey('future_optional_field'), isFalse);
      expect(cached.containsKey('enrollment'), isFalse);
    },
  );

  test('profile edits send only the existing writable allowlist', () async {
    await source.fetchProfile();
    await source.updateProfile(fullName: 'Edited Student', email: '');

    final RequestOptions patch = requests.last;
    expect(patch.method, 'PATCH');
    expect(patch.uri.path, '/api/user/profile');
    expect(patch.data, <String, dynamic>{
      'full_name': 'Edited Student',
      'email': '',
    });
    expect(patch.queryParameters, isEmpty);
  });
}
