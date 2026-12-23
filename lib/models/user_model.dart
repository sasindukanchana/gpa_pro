class UserModel {
  final String uid;
  final String name;
  final String email;
  final String university;
  final String degree;
  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.university,
    required this.degree,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      name: map['name'],
      email: map['email'],
      university: map['university'],
      degree: map['degree'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'university': university,
      'degree': degree,
    };
  }
}
