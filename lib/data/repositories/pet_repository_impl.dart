import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/exceptions/app_exception.dart';
import '../models/pet_model.dart';
import 'pet_repository.dart';

class PetRepositoryImpl implements PetRepository {
  final SharedPreferences _prefs;
  PetRepositoryImpl(this._prefs);

  Future<List<Pet>> _loadPets() async {
    final raw = _prefs.getString(AppConstants.petsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Pet.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _savePets(List<Pet> pets) async {
    await _prefs.setString(
      AppConstants.petsKey,
      jsonEncode(pets.map((p) => p.toJson()).toList()),
    );
  }

  @override
  Future<List<Pet>> getAllPets() => _loadPets();

  @override
  Future<Pet> createPet(Pet pet) async {
    final pets = await _loadPets();
    final newPet = pet.copyWith(
      id: 'pet_${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
    );
    pets.insert(0, newPet);
    await _savePets(pets);
    return newPet;
  }

  @override
  Future<Pet> updatePet(Pet pet) async {
    final pets = await _loadPets();
    final index = pets.indexWhere((p) => p.id == pet.id);
    if (index == -1) throw const NotFoundException(message: 'Pet not found.');
    pets[index] = pet;
    await _savePets(pets);
    return pet;
  }

  @override
  Future<void> deletePet(String id) async {
    final pets = await _loadPets();
    pets.removeWhere((p) => p.id == id);
    await _savePets(pets);
  }

  @override
  Future<Pet> addVetVisit(String petId, VetVisit visit) async {
    final pets = await _loadPets();
    final index = pets.indexWhere((p) => p.id == petId);
    if (index == -1) throw const NotFoundException(message: 'Pet not found.');
    final updatedPet = pets[index].copyWith(
      vetVisits: [...pets[index].vetVisits, visit],
    );
    pets[index] = updatedPet;
    await _savePets(pets);
    return updatedPet;
  }

  @override
  Future<Pet> addFeedingSchedule(String petId, FeedingSchedule schedule) async {
    final pets = await _loadPets();
    final index = pets.indexWhere((p) => p.id == petId);
    if (index == -1) throw const NotFoundException(message: 'Pet not found.');
    final updatedPet = pets[index].copyWith(
      feedingSchedules: [...pets[index].feedingSchedules, schedule],
    );
    pets[index] = updatedPet;
    await _savePets(pets);
    return updatedPet;
  }

  @override
  Future<Pet> deleteFeedingSchedule(String petId, String scheduleId) async {
    final pets = await _loadPets();
    final index = pets.indexWhere((p) => p.id == petId);
    if (index == -1) throw const NotFoundException(message: 'Pet not found.');
    final updatedPet = pets[index].copyWith(
      feedingSchedules: pets[index].feedingSchedules.where((f) => f.id != scheduleId).toList(),
    );
    pets[index] = updatedPet;
    await _savePets(pets);
    return updatedPet;
  }

  @override
  Future<Pet> deleteVetVisit(String petId, String visitId) async {
    final pets = await _loadPets();
    final index = pets.indexWhere((p) => p.id == petId);
    if (index == -1) throw const NotFoundException(message: 'Pet not found.');
    final updatedPet = pets[index].copyWith(
      vetVisits: pets[index].vetVisits.where((v) => v.id != visitId).toList(),
    );
    pets[index] = updatedPet;
    await _savePets(pets);
    return updatedPet;
  }
}