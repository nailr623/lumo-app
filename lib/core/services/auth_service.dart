class LumoUser {
  final String id;
  final String email;
  final String username;
  final String? fullName;
  final String? bio;
  final String? avatarUrl;

  LumoUser({
    required this.id,
    required this.email,
    required this.username,
    this.fullName,
    this.bio,
    this.avatarUrl,
  });
}

class UserSession {
  final String? token;
  final LumoUser? user;
  final bool isAuthenticated;

  UserSession({this.token, this.user, this.isAuthenticated = false});

  factory UserSession.empty() => UserSession();
}

abstract class IAuthService {
  Future<UserSession> login(String email, String password);
  Future<UserSession> register({
    required String email,
    required String password,
    required String username,
    String? fullName,
  });
  Future<void> logout();
  Future<UserSession> getCurrentSession();
  Future<void> resetPassword(String email);
  Future<bool> updateProfile({String? username, String? fullName, String? bio});
}
