class UserModel {
  final int? id;
  final String name;
  final String role; // manager / worker

  UserModel({
    this.id,
    required this.name,
    required this.role,
  });

  bool get isManager => role == 'manager';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      role: map['role'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'role': role,
    };
  }

  UserModel copyWith({int? id, String? name, String? role}) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }
}
