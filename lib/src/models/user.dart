class UserModel {
  final int? id;
  final String username;
  final String password; // stored as plain for demo; in production hash this

  UserModel({this.id, required this.username, required this.password});

  Map<String, Object?> toMap() => {
        'id': id,
        'username': username,
        'password': password,
      };

  factory UserModel.fromMap(Map<String, Object?> m) => UserModel(id: m['id'] as int?, username: m['username'] as String, password: m['password'] as String);
}
