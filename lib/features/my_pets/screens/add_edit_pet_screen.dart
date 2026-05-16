import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/pet_model.dart';
import '../bloc/my_pets_bloc.dart';

class AddEditPetScreen extends StatefulWidget {
  final Pet? existingPet;
  const AddEditPetScreen({super.key, this.existingPet});

  @override
  State<AddEditPetScreen> createState() => _AddEditPetScreenState();
}

class _AddEditPetScreenState extends State<AddEditPetScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _breedCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _imageCtrl;
  late TextEditingController _notesCtrl;
  late String _selectedType;
  late String _selectedGender;
  late int _ageYears;
  late int _ageMonths;

  bool get isEditing => widget.existingPet != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPet;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _breedCtrl = TextEditingController(text: p?.breed ?? '');
    _weightCtrl = TextEditingController(text: p?.weightKg.toString() ?? '');
    _imageCtrl = TextEditingController(text: p?.imageUrl ?? '');
    _notesCtrl = TextEditingController(text: p?.notes ?? '');
    _selectedType = p?.type ?? AppConstants.petTypes.first;
    _selectedGender = p?.gender ?? AppConstants.genders.first;
    _ageYears = p?.ageYears ?? 0;
    _ageMonths = p?.ageMonths ?? 1;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _weightCtrl.dispose();
    _imageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final pet = Pet(
      id: widget.existingPet?.id ?? '',
      name: _nameCtrl.text.trim(),
      type: _selectedType,
      breed: _breedCtrl.text.trim(),
      gender: _selectedGender,
      ageYears: _ageYears,
      ageMonths: _ageMonths,
      weightKg: double.tryParse(_weightCtrl.text.trim()) ?? 0,
      imageUrl: _imageCtrl.text.trim().isEmpty ? null : _imageCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      vetVisits: widget.existingPet?.vetVisits ?? [],
      feedingSchedules: widget.existingPet?.feedingSchedules ?? [],
      createdAt: widget.existingPet?.createdAt ?? DateTime.now(),
    );
    if (isEditing) {
      context.read<MyPetsBloc>().add(MyPetsUpdate(pet));
    } else {
      context.read<MyPetsBloc>().add(MyPetsCreate(pet));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Pet' : 'Add New Pet'),
        actions: [
          TextButton(
            onPressed: _submit,
            child: Text(
              isEditing ? 'Update' : 'Save',
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _label('Pet Name *'),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(hintText: 'e.g. Buddy'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            _label('Pet Type'),
            DropdownButtonFormField<String>(
              initialValue: _selectedType,
              decoration: _dropdownDecoration(),
              items: AppConstants.petTypes
                  .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 16),
            _label('Gender'),
            Row(
              children: AppConstants.genders.map((g) {
                final selected = g == _selectedGender;
                final isFirst = g == AppConstants.genders.first;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedGender = g),
                    child: Container(
                      margin: EdgeInsets.only(right: isFirst ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? AppTheme.primary : AppTheme.divider,
                        ),
                      ),
                      child: Text(
                        g,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _label('Breed *'),
            TextFormField(
              controller: _breedCtrl,
              decoration: const InputDecoration(hintText: 'e.g. Golden Retriever'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Breed is required' : null,
            ),
            const SizedBox(height: 16),
            _label('Age'),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Years',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<int>(
                        initialValue: _ageYears,
                        decoration: _dropdownDecoration(),
                        items: List.generate(
                          21,
                          (i) => DropdownMenuItem(value: i, child: Text('$i')),
                        ),
                        onChanged: (v) => setState(() => _ageYears = v ?? 0),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Months',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<int>(
                        initialValue: _ageMonths,
                        decoration: _dropdownDecoration(),
                        items: List.generate(
                          12,
                          (i) => DropdownMenuItem(value: i, child: Text('$i')),
                        ),
                        onChanged: (v) => setState(() => _ageMonths = v ?? 0),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _label('Weight (kg) *'),
            TextFormField(
              controller: _weightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: 'e.g. 5.2'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Weight is required' : null,
            ),
            const SizedBox(height: 16),
            _label('Photo URL (optional)'),
            TextFormField(
              controller: _imageCtrl,
              decoration: const InputDecoration(hintText: 'https://...'),
            ),
            const SizedBox(height: 16),
            _label('Notes (optional)'),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Any special notes about your pet...',
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              child: Text(isEditing ? 'Update Pet' : 'Add Pet'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration() => InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.divider),
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      );
}