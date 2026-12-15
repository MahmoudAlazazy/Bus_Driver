import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  });
  /// Confirms the code the server emailed and keeps the session it returns.
  Future<UserModel> verifyEmail({required String email, required String code});

  /// Asks for a fresh verification code.
  Future<void> resendCode(String email);

  Future<void> logout();
  Future<UserModel> currentUser();

  /// Updates the fields the driver can change on their own account.
  Future<UserModel> updateProfile({String? fullName, String? phone});

  /// Sends one document to the server and returns the URL it can be read from.
  /// The document images already on file for this driver, keyed by the API's
  /// own field names.
  Future<Map<String, String?>> applicationDocuments();

  /// Replaces whichever documents are sent, leaving the rest on file.
  Future<void> updateApplicationDocuments(Map<String, String> documents);

  Future<String> uploadDocument({
    required String filename,
    required String mimeType,
    required List<int> bytes,
  });

  /// Submits the driver's documents for review.
  Future<void> submitApplication({
    required String nationalIdFront,
    required String nationalIdBack,
    required String licenseFront,
    required String licenseBack,
    required String photo,
  });
}
