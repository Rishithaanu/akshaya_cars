class AppUser {
  final String? uid;
  final String? name;
  final String? email;

  AppUser({this.uid, this.name, this.email});

  factory AppUser.fromMap(Map<String, dynamic> m) {
    return AppUser(
      uid: m['uid']?.toString(),
      name: m['name']?.toString(),
      email: m['email']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
  };
}
