import 'package:celest_auth/celest_auth.dart';
import 'package:celest_auth/src/auth_impl.dart';
import 'package:celest_cloud/celest_cloud.dart';
// ignore: implementation_imports
import 'package:celest_cloud/src/cloud/authentication/authentication.dart';
// ignore: implementation_imports
import 'package:celest_cloud/src/cloud/authentication/authentication_protocol.dart';
// ignore: implementation_imports
import 'package:celest_cloud/src/cloud/users/users.dart';
// ignore: implementation_imports
import 'package:celest_cloud/src/cloud/users/users_protocol.dart';
// ignore: implementation_imports
import 'package:celest_core/src/base/celest_base.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:native_storage/native_storage.dart';
import 'package:test/test.dart';

class MockCelestBase extends Mock implements CelestBase {}

class MockCelestCloud extends Mock implements CelestCloud {}

class MockNativeStorage extends Mock implements NativeStorage {}

class MockNativeSecureStorage extends Mock implements NativeSecureStorage {}

class MockIsolatedNativeStorage extends Mock implements IsolatedNativeStorage {}

class MockAuthenticationProtocol extends Mock
    implements AuthenticationProtocol {}

class MockUsersProtocol extends Mock implements UsersProtocol {}

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockCelestBase mockCelestBase;
  late MockCelestCloud mockCelestCloud;
  late MockNativeStorage mockNativeStorage;
  late MockNativeStorage mockScopedStorage;
  late MockNativeSecureStorage mockSecureStorage;
  late MockIsolatedNativeStorage mockIsolatedStorage;
  late MockAuthenticationProtocol mockAuthenticationProtocol;
  late MockUsersProtocol mockUsersProtocol;
  late AuthImpl auth;

  setUp(() {
    mockCelestBase = MockCelestBase();
    mockCelestCloud = MockCelestCloud();
    mockNativeStorage = MockNativeStorage();
    mockScopedStorage = MockNativeStorage();
    mockSecureStorage = MockNativeSecureStorage();
    mockIsolatedStorage = MockIsolatedNativeStorage();
    mockAuthenticationProtocol = MockAuthenticationProtocol();
    mockUsersProtocol = MockUsersProtocol();

    // Setup Storage
    when(() => mockCelestBase.nativeStorage).thenReturn(mockNativeStorage);
    when(() => mockNativeStorage.scoped(any())).thenReturn(mockScopedStorage);
    when(() => mockScopedStorage.secure).thenReturn(mockSecureStorage);
    when(() => mockSecureStorage.isolated).thenReturn(mockIsolatedStorage);

    // Setup Cloud
    // We need to return real Authentication and Users instances backed by mock protocols
    final authentication = Authentication(protocol: mockAuthenticationProtocol);
    final users = Users(protocol: mockUsersProtocol);

    when(() => mockCelestCloud.authentication).thenReturn(authentication);
    when(() => mockCelestCloud.users).thenReturn(users);

    // Setup HttpClient
    when(() => mockCelestBase.httpClient).thenReturn(MockHttpClient());
    when(
      () => mockCelestBase.baseUri,
    ).thenReturn(Uri.parse('http://localhost:8080'));

    auth = AuthImpl(mockCelestBase, cloud: mockCelestCloud);
  });

  test('init returns Unauthenticated when no session exists', () async {
    // Setup localStorage to return null for 'userId'
    when(() => mockScopedStorage.read('userId')).thenReturn(null);
    when(() => mockScopedStorage.read('pendingSessionId')).thenReturn(null);
    when(() => mockScopedStorage.delete(any())).thenAnswer((_) => null);
    when(() => mockIsolatedStorage.delete(any())).thenAnswer((_) async => null);

    final AuthState state = await auth.init();

    expect(state, isA<Unauthenticated>());
  });
}
