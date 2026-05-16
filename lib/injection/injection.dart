import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/network/dio_client.dart';
import '../data/repositories/breed_repository_impl.dart';
import '../data/repositories/pet_repository.dart';
import '../data/repositories/pet_repository_impl.dart';
import '../features/breeds/bloc/breeds_bloc.dart';
import '../features/my_pets/bloc/my_pets_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<Dio>(DioClient.createDio());
  sl.registerSingleton<BreedRepository>(BreedRepositoryImpl(sl<Dio>()));
  sl.registerSingleton<PetRepository>(PetRepositoryImpl(sl<SharedPreferences>()));
  sl.registerFactory<BreedsBloc>(() => BreedsBloc(sl<BreedRepository>()));
  sl.registerFactory<MyPetsBloc>(() => MyPetsBloc(sl<PetRepository>()));
}