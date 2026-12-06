/// Domain model of the signed-in user (independent from Firebase types).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoURL,
  });

  final String id;
  final String name;
  final String email;
  final String? photoURL;

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  AppUser copyWith({String? name, String? photoURL}) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email,
    photoURL: photoURL ?? this.photoURL,
  );
}
