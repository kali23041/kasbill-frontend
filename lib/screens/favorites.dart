import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: AppState.instance,
          builder: (context, _) {
            final favs =
                providers.where((p) => AppState.instance.isFav(p.id)).toList();
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                    child: Text('Favorites',
                        style: txt(26, w: FontWeight.w800, ls: -.5)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('${favs.length} saved laundries',
                        style: txt(13.5, c: AppColors.body)),
                  ),
                  Expanded(
                    child: favs.isEmpty
                        ? EmptyState(
                            icon: PhosphorIconsDuotone.heart,
                            title: 'No favorites yet',
                            body:
                                'Tap the heart on any laundry to save it here for quick booking.',
                            action: 'Explore Laundries',
                            onAction: () => Shell.tab.value = 1,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                            itemCount: favs.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 16),
                            itemBuilder: (_, i) =>
                                ProviderCard(favs[i], width: null),
                          ),
                  ),
                ]);
          },
        ),
      );
}
