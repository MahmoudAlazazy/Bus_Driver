// One-off probe: confirms a real code through the app's own datasource.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:busdriver/core/network/api_client.dart';
import 'package:busdriver/features/auth/data/datasources/auth_api_remote_datasource.dart';

const _baseUrl = 'https://wasalni-api-65v8.onrender.com/api/v1';
const _email = String.fromEnvironment('VERIFY_EMAIL');
const _code = String.fromEnvironment('VERIFY_CODE');

void main() {
  test('a real emailed code verifies through the app datasource', () async {
    SharedPreferences.setMockInitialValues({});
    final api = ApiClient(baseUrl: _baseUrl);
    final auth = AuthApiRemoteDataSource(api);
    final user = await auth.verifyEmail(email: _email, code: _code);
    expect(user.email, _email);
    expect(api.isSignedIn, isTrue);
    final me = await auth.currentUser();
    expect(me.email, _email);
    expect(me.role, 'driver');
  });
}
