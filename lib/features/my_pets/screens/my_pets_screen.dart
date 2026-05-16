import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../injection/injection.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/pet_card.dart';
import '../bloc/my_pets_bloc.dart';
import 'add_edit_pet_screen.dart';
import '../../pet_detail/screens/pet_detail_screen.dart';
import '../../../data/models/pet_model.dart';

class MyPetsScreen extends StatelessWidget {
  const MyPetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MyPetsBloc>()..add(MyPetsLoad()),
      child: const _MyPetsView(),
    );
  }
}

class _MyPetsView extends StatelessWidget {
  const _MyPetsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('My Pets', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                Text('Track and care for your furry friends 🐾', style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
            Expanded(
              child: BlocConsumer<MyPetsBloc, MyPetsState>(
                listener: (context, state) {
                  if (state is MyPetsActionSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message), backgroundColor: AppTheme.success),
                    );
                  }
                  if (state is MyPetsError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message), backgroundColor: AppTheme.error),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is MyPetsLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
                  }
                  if (state is MyPetsError) {
                    return ErrorView(message: state.message, onRetry: () => context.read<MyPetsBloc>().add(MyPetsLoad()));
                  }

                  List<Pet> pets = [];
                  if (state is MyPetsLoaded) pets = state.pets;
                  if (state is MyPetsActionSuccess) pets = state.pets;

                  if (pets.isEmpty) {
                    return EmptyState(
                      icon: Icons.pets,
                      title: 'No pets yet',
                      subtitle: 'Add your first pet by tapping the button below!',
                      actionLabel: 'Add Pet',
                      onAction: () => _openAdd(context),
                    );
                  }

                  return RefreshIndicator(
                    color: AppTheme.primary,
                    onRefresh: () async => context.read<MyPetsBloc>().add(MyPetsLoad()),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 0.72,
                      ),
                      itemCount: pets.length,
                      itemBuilder: (ctx, i) {
                        final pet = pets[i];
                        return PetCard(
                          pet: pet,
                          onTap: () => _openDetail(ctx, pet),
                          onDelete: () => _confirmDelete(ctx, pet),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton.extended(
          onPressed: () => _openAdd(context),
          backgroundColor: AppTheme.primary,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('Add Pet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  void _openAdd(BuildContext context) {
    final bloc = context.read<MyPetsBloc>();
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: bloc, child: const AddEditPetScreen()),
    ));
  }

  void _openDetail(BuildContext context, Pet pet) {
    final bloc = context.read<MyPetsBloc>();
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: bloc, child: PetDetailScreen(pet: pet)),
    ));
  }

  void _confirmDelete(BuildContext context, Pet pet) {
    final bloc = context.read<MyPetsBloc>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Pet'),
        content: Text('Are you sure you want to remove ${pet.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () { Navigator.pop(context); bloc.add(MyPetsDelete(pet.id)); },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}