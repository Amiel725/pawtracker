import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/pet_model.dart';
import '../../../data/repositories/pet_repository.dart';

// Events
abstract class MyPetsEvent extends Equatable {
  const MyPetsEvent();
  @override
  List<Object?> get props => [];
}

class MyPetsLoad extends MyPetsEvent {}

class MyPetsCreate extends MyPetsEvent {
  final Pet pet;
  const MyPetsCreate(this.pet);
  @override
  List<Object?> get props => [pet];
}

class MyPetsUpdate extends MyPetsEvent {
  final Pet pet;
  const MyPetsUpdate(this.pet);
  @override
  List<Object?> get props => [pet];
}

class MyPetsDelete extends MyPetsEvent {
  final String id;
  const MyPetsDelete(this.id);
  @override
  List<Object?> get props => [id];
}

class MyPetsAddVetVisit extends MyPetsEvent {
  final String petId;
  final VetVisit visit;
  const MyPetsAddVetVisit({required this.petId, required this.visit});
  @override
  List<Object?> get props => [petId, visit];
}

class MyPetsDeleteVetVisit extends MyPetsEvent {
  final String petId;
  final String visitId;
  const MyPetsDeleteVetVisit({required this.petId, required this.visitId});
  @override
  List<Object?> get props => [petId, visitId];
}

class MyPetsAddFeeding extends MyPetsEvent {
  final String petId;
  final FeedingSchedule schedule;
  const MyPetsAddFeeding({required this.petId, required this.schedule});
  @override
  List<Object?> get props => [petId, schedule];
}

class MyPetsDeleteFeeding extends MyPetsEvent {
  final String petId;
  final String scheduleId;
  const MyPetsDeleteFeeding({required this.petId, required this.scheduleId});
  @override
  List<Object?> get props => [petId, scheduleId];
}

// States
abstract class MyPetsState extends Equatable {
  const MyPetsState();
  @override
  List<Object?> get props => [];
}

class MyPetsInitial extends MyPetsState {}
class MyPetsLoading extends MyPetsState {}

class MyPetsLoaded extends MyPetsState {
  final List<Pet> pets;
  const MyPetsLoaded(this.pets);
  @override
  List<Object?> get props => [pets];
}

class MyPetsActionSuccess extends MyPetsState {
  final String message;
  final List<Pet> pets;
  const MyPetsActionSuccess({required this.message, required this.pets});
  @override
  List<Object?> get props => [message, pets];
}

class MyPetsError extends MyPetsState {
  final String message;
  const MyPetsError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class MyPetsBloc extends Bloc<MyPetsEvent, MyPetsState> {
  final PetRepository _repository;

  MyPetsBloc(this._repository) : super(MyPetsInitial()) {
    on<MyPetsLoad>(_onLoad);
    on<MyPetsCreate>(_onCreate);
    on<MyPetsUpdate>(_onUpdate);
    on<MyPetsDelete>(_onDelete);
    on<MyPetsAddVetVisit>(_onAddVetVisit);
    on<MyPetsDeleteVetVisit>(_onDeleteVetVisit);
    on<MyPetsAddFeeding>(_onAddFeeding);
    on<MyPetsDeleteFeeding>(_onDeleteFeeding);
  }

  Future<void> _onLoad(MyPetsLoad e, Emitter<MyPetsState> emit) async {
    emit(MyPetsLoading());
    try { emit(MyPetsLoaded(await _repository.getAllPets())); }
    catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onCreate(MyPetsCreate e, Emitter<MyPetsState> emit) async {
    emit(MyPetsLoading());
    try {
      await _repository.createPet(e.pet);
      emit(MyPetsActionSuccess(message: '🐾 Pet added!', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onUpdate(MyPetsUpdate e, Emitter<MyPetsState> emit) async {
    emit(MyPetsLoading());
    try {
      await _repository.updatePet(e.pet);
      emit(MyPetsActionSuccess(message: '✅ Pet updated!', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onDelete(MyPetsDelete e, Emitter<MyPetsState> emit) async {
    emit(MyPetsLoading());
    try {
      await _repository.deletePet(e.id);
      emit(MyPetsActionSuccess(message: '🗑️ Pet removed!', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onAddVetVisit(MyPetsAddVetVisit e, Emitter<MyPetsState> emit) async {
    try {
      await _repository.addVetVisit(e.petId, e.visit);
      emit(MyPetsActionSuccess(message: '💉 Vet visit added!', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onDeleteVetVisit(MyPetsDeleteVetVisit e, Emitter<MyPetsState> emit) async {
    try {
      await _repository.deleteVetVisit(e.petId, e.visitId);
      emit(MyPetsActionSuccess(message: 'Vet visit removed.', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onAddFeeding(MyPetsAddFeeding e, Emitter<MyPetsState> emit) async {
    try {
      await _repository.addFeedingSchedule(e.petId, e.schedule);
      emit(MyPetsActionSuccess(message: '🍖 Feeding added!', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }

  Future<void> _onDeleteFeeding(MyPetsDeleteFeeding e, Emitter<MyPetsState> emit) async {
    try {
      await _repository.deleteFeedingSchedule(e.petId, e.scheduleId);
      emit(MyPetsActionSuccess(message: 'Feeding removed.', pets: await _repository.getAllPets()));
    } catch (e) { emit(MyPetsError(e.toString())); }
  }
}