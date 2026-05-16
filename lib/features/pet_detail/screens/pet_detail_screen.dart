import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/pet_model.dart';
import '../../../features/my_pets/bloc/my_pets_bloc.dart';
import '../../../features/my_pets/screens/add_edit_pet_screen.dart';

class PetDetailScreen extends StatelessWidget {
  final Pet pet;
  const PetDetailScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyPetsBloc, MyPetsState>(
      builder: (context, state) {
        Pet current = pet;
        if (state is MyPetsLoaded) {
          current = state.pets.firstWhere((p) => p.id == pet.id, orElse: () => pet);
        }
        if (state is MyPetsActionSuccess) {
          current = state.pets.firstWhere((p) => p.id == pet.id, orElse: () => pet);
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: Text(current.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppTheme.primary),
                onPressed: () {
                  final bloc = context.read<MyPetsBloc>();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: bloc,
                        child: AddEditPetScreen(existingPet: current),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Pet hero card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: current.imageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                current.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.pets,
                                    size: 40,
                                    color: AppTheme.primary),
                              ),
                            )
                          : const Icon(Icons.pets,
                              size: 40, color: AppTheme.primary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(current.name,
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary)),
                          Text('${current.type} · ${current.breed}',
                              style: const TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 13)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: [
                              _chip(Icons.cake_outlined, current.ageDisplay),
                              _chip(Icons.monitor_weight_outlined,
                                  '${current.weightKg} kg'),
                              _chip(Icons.female_outlined, current.gender),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (current.notes != null && current.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.note_outlined,
                          color: AppTheme.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(current.notes!,
                            style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 13,
                                height: 1.5)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Feeding Schedules
              _sectionHeader('🍖 Feeding Schedule',
                  onAdd: () => _addFeeding(context, current)),
              const SizedBox(height: 10),
              if (current.feedingSchedules.isEmpty)
                _emptyTile('No feeding schedules yet. Tap + to add one.')
              else
                ...current.feedingSchedules
                    .map((f) => _feedingTile(context, current, f)),

              const SizedBox(height: 24),

              // Vet Visits
              _sectionHeader('💉 Vet Visits',
                  onAdd: () => _addVetVisit(context, current)),
              const SizedBox(height: 10),
              if (current.vetVisits.isEmpty)
                _emptyTile('No vet visits recorded yet. Tap + to add one.')
              else
                ...current.vetVisits
                    .map((v) => _vetTile(context, current, v)),

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(String title, {required VoidCallback onAdd}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary)),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8)),
              child:
                  const Icon(Icons.add, color: Colors.white, size: 18),
            ),
          ),
        ],
      );

  Widget _emptyTile(String msg) => Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Text(msg,
            style:
                const TextStyle(color: AppTheme.textLight, fontSize: 13)),
      );

  Widget _feedingTile(
          BuildContext context, Pet pet, FeedingSchedule f) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8)
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.restaurant_outlined,
                  color: AppTheme.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.foodType,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary)),
                  Text('${f.time} · ${f.amount}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => context.read<MyPetsBloc>().add(
                  MyPetsDeleteFeeding(
                      petId: pet.id, scheduleId: f.id)),
              child: const Icon(Icons.delete_outline,
                  color: AppTheme.error, size: 20),
            ),
          ],
        ),
      );

  Widget _vetTile(BuildContext context, Pet pet, VetVisit v) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8)
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.local_hospital_outlined,
                  color: AppTheme.success, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.reason,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary)),
                  Text(
                      '${v.date.day}/${v.date.month}/${v.date.year}'
                      '${v.vetName != null ? ' · Dr. ${v.vetName}' : ''}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                  if (v.notes != null && v.notes!.isNotEmpty)
                    Text(v.notes!,
                        style: const TextStyle(
                            color: AppTheme.textLight, fontSize: 11)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => context.read<MyPetsBloc>().add(
                  MyPetsDeleteVetVisit(
                      petId: pet.id, visitId: v.id)),
              child: const Icon(Icons.delete_outline,
                  color: AppTheme.error, size: 20),
            ),
          ],
        ),
      );

  Widget _chip(IconData icon, String label) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppTheme.primary),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );

  void _addFeeding(BuildContext context, Pet pet) {
    final foodCtrl = TextEditingController();
    final timeCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Feeding Schedule',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            TextField(
                controller: foodCtrl,
                decoration: const InputDecoration(
                    labelText: 'Food Type',
                    hintText: 'e.g. Dry kibble')),
            const SizedBox(height: 12),
            TextField(
                controller: timeCtrl,
                decoration: const InputDecoration(
                    labelText: 'Time', hintText: 'e.g. 8:00 AM')),
            const SizedBox(height: 12),
            TextField(
                controller: amountCtrl,
                decoration: const InputDecoration(
                    labelText: 'Amount', hintText: 'e.g. 1 cup')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (foodCtrl.text.trim().isEmpty) return;
                  context.read<MyPetsBloc>().add(MyPetsAddFeeding(
                        petId: pet.id,
                        schedule: FeedingSchedule(
                          id: 'f_${DateTime.now().millisecondsSinceEpoch}',
                          foodType: foodCtrl.text.trim(),
                          time: timeCtrl.text.trim(),
                          amount: amountCtrl.text.trim(),
                        ),
                      ));
                  Navigator.pop(ctx);
                },
                child: const Text('Add Schedule'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addVetVisit(BuildContext context, Pet pet) {
    final reasonCtrl = TextEditingController();
    final vetCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Vet Visit',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Reason *',
                      hintText: 'e.g. Annual checkup')),
              const SizedBox(height: 12),
              TextField(
                  controller: vetCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Vet Name (optional)')),
              const SizedBox(height: 12),
              TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Notes (optional)')),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setModalState(() => selectedDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppTheme.primary, size: 18),
                      const SizedBox(width: 10),
                      Text(
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                          style: const TextStyle(
                              color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (reasonCtrl.text.trim().isEmpty) return;
                    context.read<MyPetsBloc>().add(MyPetsAddVetVisit(
                          petId: pet.id,
                          visit: VetVisit(
                            id: 'v_${DateTime.now().millisecondsSinceEpoch}',
                            reason: reasonCtrl.text.trim(),
                            date: selectedDate,
                            vetName: vetCtrl.text.trim().isEmpty
                                ? null
                                : vetCtrl.text.trim(),
                            notes: notesCtrl.text.trim().isEmpty
                                ? null
                                : notesCtrl.text.trim(),
                          ),
                        ));
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add Vet Visit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}