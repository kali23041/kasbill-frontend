import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/store.dart';
import '../theme.dart';
import 'cart.dart';
import 'explore.dart';
import 'favorites.dart';
import 'home.dart';
import 'profile.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  static final tab = ValueNotifier<int>(0);
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _items = [
    (PhosphorIconsRegular.house, PhosphorIconsFill.house, 'Home'),
    (PhosphorIconsRegular.compass, PhosphorIconsFill.compass, 'Explore'),
    (PhosphorIconsRegular.heart, PhosphorIconsFill.heart, 'Favorites'),
    (PhosphorIconsRegular.basket, PhosphorIconsFill.basket, 'Cart'),
    (PhosphorIconsRegular.user, PhosphorIconsFill.user, 'Profile'),
  ];
  static const _pages = [
    HomePage(),
    ExplorePage(),
    FavoritesPage(),
    CartPage(),
    ProfilePage()
  ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: Shell.tab,
        builder: (context, i, _) => PopScope(
          canPop: i == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Shell.tab.value = 0;
          },
          child: Scaffold(
            body: IndexedStack(index: i, children: _pages),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 66,
                  child: ListenableBuilder(
                    listenable: AppState.instance,
                    builder: (context, _) => Row(children: [
                      for (var k = 0; k < _items.length; k++)
                        Expanded(
                            child: _NavItem(
                                _items[k], k == i, () => Shell.tab.value = k,
                                badge:
                                    k == 3 ? AppState.instance.cartCount : 0)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.item, this.on, this.onTap, {this.badge = 0});
  final (IconData, IconData, String) item;
  final bool on;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final c = on ? AppColors.primary : AppColors.faint;
    return InkResponse(
      onTap: onTap,
      radius: 36,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: on ? 22 : 0,
          height: 3,
          margin: const EdgeInsets.only(bottom: 7),
          decoration: BoxDecoration(
              color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
        ),
        Badge(
          isLabelVisible: badge > 0,
          label: Text('$badge'),
          backgroundColor: AppColors.red,
          child: Icon(on ? item.$2 : item.$1, size: 24, color: c),
        ),
        const SizedBox(height: 4),
        Text(item.$3,
            style: txt(11, w: on ? FontWeight.w700 : FontWeight.w500, c: c)),
      ]),
    );
  }
}
