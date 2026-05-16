import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/breed_model.dart';
import '../../../data/repositories/breed_repository_impl.dart';

abstract class BreedsEvent extends Equatable {
  const BreedsEvent();
  @override
  List<Object?> get props => [];
}

class BreedsLoad extends BreedsEvent {
  const BreedsLoad();
}

class BreedsSearch extends BreedsEvent {
  final String query;
  const BreedsSearch(this.query);
  @override
  List<Object?> get props => [query];
}

class BreedLoadImage extends BreedsEvent {
  final String breedName;
  const BreedLoadImage(this.breedName);
  @override
  List<Object?> get props => [breedName];
}

abstract class BreedsState extends Equatable {
  const BreedsState();
  @override
  List<Object?> get props => [];
}

class BreedsInitial extends BreedsState {
  const BreedsInitial();
}

class BreedsLoading extends BreedsState {
  const BreedsLoading();
}

class BreedsLoaded extends BreedsState {
  final List<Breed> breeds;
  final List<Breed> filtered;
  final Map<String, String> breedImages;
  const BreedsLoaded({
    required this.breeds,
    required this.filtered,
    required this.breedImages,
  });
  @override
  List<Object?> get props => [breeds, filtered, breedImages];
  BreedsLoaded copyWith({
    List<Breed>? breeds,
    List<Breed>? filtered,
    Map<String, String>? breedImages,
  }) =>
      BreedsLoaded(
        breeds: breeds ?? this.breeds,
        filtered: filtered ?? this.filtered,
        breedImages: breedImages ?? this.breedImages,
      );
}

class BreedsError extends BreedsState {
  final String message;
  const BreedsError(this.message);
  @override
  List<Object?> get props => [message];
}

class BreedsBloc extends Bloc<BreedsEvent, BreedsState> {
  final BreedRepository _repository;

  BreedsBloc(this._repository) : super(const BreedsInitial()) {
    on<BreedsLoad>(_onLoad);
    on<BreedsSearch>(_onSearch);
    on<BreedLoadImage>(_onLoadImage);
  }

  Future<void> _onLoad(BreedsLoad event, Emitter<BreedsState> emit) async {
    emit(const BreedsLoading());
    try {
      final breeds = await _repository.getAllBreeds();
      emit(BreedsLoaded(breeds: breeds, filtered: breeds, breedImages: const {}));
    } catch (e) {
      emit(BreedsError(e.toString()));
    }
  }

  Future<void> _onSearch(BreedsSearch event, Emitter<BreedsState> emit) async {
    final current = state;
    if (current is! BreedsLoaded) return;
    final q = event.query.toLowerCase().trim();
    final filtered = q.isEmpty
        ? current.breeds
        : current.breeds.where((b) => b.name.toLowerCase().contains(q)).toList();
    emit(current.copyWith(filtered: filtered));
  }

  Future<void> _onLoadImage(BreedLoadImage event, Emitter<BreedsState> emit) async {
    final current = state;
    if (current is! BreedsLoaded) return;
    if (current.breedImages.containsKey(event.breedName)) return;
    try {
      final url = await _repository.getRandomImageForBreed(event.breedName);
      final updated = Map<String, String>.from(current.breedImages);
      updated[event.breedName] = url;
      emit(current.copyWith(breedImages: updated));
    } catch (_) {}
  }
}