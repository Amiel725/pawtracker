import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../injection/injection.dart';
import '../../../shared/widgets/breed_card.dart';
import '../../../shared/widgets/error_view.dart';
import '../bloc/breeds_bloc.dart';

class BreedsScreen extends StatefulWidget {
  const BreedsScreen({super.key});
  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BreedsBloc>()..add(const BreedsLoad()),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: AppTheme.background,
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dog Breeds',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                        ),
                        Text(
                          'Explore all dog breeds 🐕',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (q) {
                        setState(() {});
                        context.read<BreedsBloc>().add(BreedsSearch(q));
                      },
                      decoration: InputDecoration(
                        hintText: 'Search breeds...',
                        prefixIcon: const Icon(Icons.search,
                            color: AppTheme.textLight),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear,
                                    color: AppTheme.textLight),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() {});
                                  context
                                      .read<BreedsBloc>()
                                      .add(const BreedsSearch(''));
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BlocBuilder<BreedsBloc, BreedsState>(
                      builder: (context, state) {
                        if (state is BreedsLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                                color: AppTheme.primary),
                          );
                        }
                        if (state is BreedsError) {
                          return ErrorView(
                            message: state.message,
                            onRetry: () => context
                                .read<BreedsBloc>()
                                .add(const BreedsLoad()),
                          );
                        }
                        if (state is BreedsLoaded) {
                          if (state.filtered.isEmpty) {
                            return const Center(
                              child: Text(
                                'No breeds found.',
                                style: TextStyle(
                                    color: AppTheme.textSecondary),
                              ),
                            );
                          }
                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: 0.85,
                            ),
                            itemCount: state.filtered.length,
                            itemBuilder: (ctx, i) {
                              final breed = state.filtered[i];
                              return BreedCard(
                                breed: breed,
                                imageUrl: state.breedImages[breed.name],
                                onLoadImage: () => ctx
                                    .read<BreedsBloc>()
                                    .add(BreedLoadImage(breed.name)),
                              );
                            },
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}