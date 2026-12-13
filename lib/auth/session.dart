import '../core/api_client.dart';

class Profile {
  final String name, email, id;
  final String? bio;

  Profile.fromJson(Json json)
    : id = json['id'] as String,
      name = json['name'] as String,
      email = json['email'] as String,
      bio = json['bio'] as String?;
}

// Chỉ lưu vé đăng nhập và hạn sử dụng. Hồ sơ luôn lấy lại từ /users/me.
class Credentials {
  final String token;
  final DateTime expiresAt;

  Credentials.fromJson(Json json)
    : token = json['accessToken'] as String,
      expiresAt = DateTime.parse(json['expiresAt'] as String);

  Json toJson() => {
    'accessToken': token,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
  };
}

class Session {
  const Session(this.credentials, this.user);

  final Credentials credentials;
  final Profile user;
}
