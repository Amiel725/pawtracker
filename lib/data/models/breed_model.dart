import 'package:equatable/equatable.dart';

class Breed extends Equatable {
  final String name;
  final List<String> subBreeds;
  final String? imageUrl;

  const Breed({
    required this.name,
    required this.subBreeds,
    this.imageUrl,
  });

  String get displayName {
    final n = name.replaceAll('-', ' ');
    return n[0].toUpperCase() + n.substring(1);
  }

  @override
  List<Object?> get props => [name, subBreeds, imageUrl];
}