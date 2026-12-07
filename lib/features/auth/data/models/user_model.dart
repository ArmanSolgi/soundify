final class UserModel {
  const UserModel({
    this.id,
    this.username,
    this.email,
    this.displayName,
    this.avatarUrl,
  });

  final int? id;
  final String? username;
  final String? email;
  final String? displayName;
  final String? avatarUrl;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      username: json['username'] as String?,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
    };
  }
}
