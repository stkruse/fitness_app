import 'package:meta/meta.dart';

/// The signed-in user as the app sees it, independent of the auth backend.
@immutable
final class AppUser {
  const new({required this.id, required this.email});

  final String id;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);

  @override
  String toString() => 'AppUser($id)';
}
