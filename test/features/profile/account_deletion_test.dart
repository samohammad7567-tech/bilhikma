import 'dart:async';

import 'package:bilhikma/core/di/service_locator.dart';
import 'package:bilhikma/core/interceptors/auth_interceptor.dart';
import 'package:bilhikma/core/routing/app_routes.dart';
import 'package:bilhikma/core/services/dio_service.dart';
import 'package:bilhikma/core/services/session_guard.dart';
import 'package:bilhikma/core/utils/cache_util.dart';
import 'package:bilhikma/core/utils/error_mapper.dart';
import 'package:bilhikma/core/widgets/app_toast.dart';
import 'package:bilhikma/features/profile/data/data_source/profile_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const Key profileScreen = ValueKey<String>('profile');
  const Key loginScreen = ValueKey<String>('login');

  testWidgets('an in-flight 401 cannot replace deletion success', (
    WidgetTester tester,
  ) async {
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    getIt.registerSingleton(navigator);
    addTearDown(() => getIt.unregister<GlobalKey<NavigatorState>>());
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await CacheUtil.init();
    await CacheUtil.setString(key: 'token', value: 'student-token');
    await CacheUtil.setString(key: 'refresh_token', value: 'refresh-token');
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        home: const Scaffold(key: profileScreen),
        routes: <String, WidgetBuilder>{
          AppRoutes.login: (_) => const Scaffold(key: loginScreen),
        },
      ),
    );

    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    DioService.dio = dio;
    DioService.updateToken('student-token');
    addTearDown(() {
      DioService.dio = null;
      dio.close();
    });
    final Completer<void> respond = Completer<void>();
    RequestOptions? deletionRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions request, RequestInterceptorHandler handler) async {
          deletionRequest = request;
              await respond.future;
              handler.resolve(
                Response<dynamic>(
                  requestOptions: request,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'status_code': 1,
                    'message': 'Account deleted',
                  },
                ),
              );
            },
      ),
    );
    bool reset = false;
    final Future<void> deletion = SessionGuard.signOutAfterAccountDeletion(
      deleteAccount: const ProfileDataSource().deleteAccount,
      resetProfile: () => reset = true,
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(deletionRequest?.method, 'DELETE');
    expect(deletionRequest?.uri.path, '/api/user/account');
    expect(deletionRequest?.headers['Authorization'], 'Bearer student-token');
    expect(deletionRequest?.data, isNull);
    expect(deletionRequest?.queryParameters, isEmpty);

    // Simulate another authenticated request losing access before the
    // deletion response is delivered to the app.
    final RequestOptions otherRequest = RequestOptions(path: '/user/profile');
    final _ObservedErrorHandler otherHandler = _ObservedErrorHandler();
    AuthInterceptor(dio: dio).onError(
      DioException.badResponse(
        statusCode: 401,
        requestOptions: otherRequest,
        response: Response<dynamic>(
          requestOptions: otherRequest,
          statusCode: 401,
        ),
      ),
      otherHandler,
    );
    // The interceptor rejects asynchronously; attach a handler before pumping.
    unawaited(otherHandler.waitForRejection());
    await tester.pump();
    expect(otherHandler.isCompleted, isTrue);
    expect(find.byKey(profileScreen), findsOneWidget);

    respond.complete();
    await tester.pump(const Duration(milliseconds: 1));
    await deletion;
    await tester.pumpAndSettle();

    expect(reset, isTrue);
    expect(CacheUtil.get(key: 'token'), isNull);
    expect(CacheUtil.get(key: 'refresh_token'), isNull);
    expect(dio.options.headers['Authorization'], 'Bearer ');
    expect(navigator.currentState!.canPop(), isFalse);
    expect(find.byKey(loginScreen), findsOneWidget);
    expect(find.text('Account deleted'), findsOneWidget);
    expect(find.text(ErrorMapper.sessionEndedKey), findsNothing);

    AppToast.hide();
    await tester.pump();
  });
}

class _ObservedErrorHandler extends ErrorInterceptorHandler {
  Future<void> waitForRejection() =>
      future.then<void>((_) {}, onError: (Object _) {});
}
