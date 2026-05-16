import '../models/pet_model.dart';

abstract class PetRepository {
  Future<List<Pet>> getAllPets();
  Future<Pet> createPet(Pet pet);
  Future<Pet> updatePet(Pet pet);
  Future<void> deletePet(String id);
  Future<Pet> addVetVisit(String petId, VetVisit visit);
  Future<Pet> addFeedingSchedule(String petId, FeedingSchedule schedule);
  Future<Pet> deleteFeedingSchedule(String petId, String scheduleId);
  Future<Pet> deleteVetVisit(String petId, String visitId);
}