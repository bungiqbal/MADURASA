class User {
  final int id;
  final String username;
  final String email;
  final String name;
  final String profile;
  final String banner;
  final String permit; // 'admin', 'operator', 'user'
  final String status; // 'active', 'inactive'
  final DateTime created;
  final DateTime updated;
  final String? verifyToken;
  final DateTime? tokenExpiry;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.name,
    required this.profile,
    required this.banner,
    required this.permit,
    required this.status,
    required this.created,
    required this.updated,
    this.verifyToken,
    this.tokenExpiry,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id'].toString()) ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      profile: json['profile'] ?? '',
      banner: json['banner'] ?? '',
      permit: json['permit'] ?? 'user',
      status: json['status'] ?? 'active',
      created: DateTime.parse(json['created']),
      updated: DateTime.parse(json['updated']),
      verifyToken: json['verify_token'],
      tokenExpiry: json['token_expiry'] != null 
          ? DateTime.parse(json['token_expiry']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'name': name,
      'profile': profile,
      'banner': banner,
      'permit': permit,
      'status': status,
      'created': created.toIso8601String(),
      'updated': updated.toIso8601String(),
      'verify_token': verifyToken,
      'token_expiry': tokenExpiry?.toIso8601String(),
    };
  }

  bool get isAdmin => permit == 'admin';
  bool get isOperator => permit == 'operator';
  bool get isRegularUser => permit == 'user';
  bool get isActive => status == 'active';
  bool get isVerified => status == 'active';
  bool get isInactive => status == 'inactive';
}