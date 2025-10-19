class Contact {
  final int? id;
  final int userId;
  final String name;
  final String phone;
  final String? email;

  Contact(
      {this.id,
      required this.userId,
      required this.name,
      required this.phone,
      this.email});

  Contact copyWith(
      {int? id, int? userId, String? name, String? phone, String? email}) {
    return Contact(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'phone': phone,
      'email': email,
    };
  }

  static Contact fromMap(Map<String, Object?> map) {
    return Contact(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
    );
  }
}

class UserAccount {
  final int? id;
  final String username;
  final String passwordHash;

  UserAccount({this.id, required this.username, required this.passwordHash});

  Map<String, Object?> toMap() => {
        'id': id,
        'username': username,
        'password_hash': passwordHash,
      };

  static UserAccount fromMap(Map<String, Object?> map) => UserAccount(
        id: map['id'] as int?,
        username: map['username'] as String,
        passwordHash: map['password_hash'] as String,
      );
}
