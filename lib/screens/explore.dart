import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home.dart';

enum SortBy { recommended, rating, distance, price }

extension on SortBy {
  String get label => const {
        SortBy.recommended: 'Recommended',
        SortBy.rating: 'Top rated',
        SortBy.distance: 'Nearest',
        SortBy.price: 'Lowest price',
      }[this]!;
}

List<Provider> sortProviders(Iterable<Provider> list, SortBy by) {
  final l = list.toList();
  switch (by) {
    case SortBy.rating:
      l.sort((a, b) => b.rating.compareTo(a.rating));
    case SortBy.distance:
      l.sort((a, b) => a.km.compareTo(b.km));
    case SortBy.price:
      l.sort((a, b) => a.minPrice.compareTo(b.minPrice));
    case SortBy.recommended:
      l.sort((a, b) => (b.rating * b.reviews).compareTo(a.rating * a.reviews));
  }
  return l;
}

class ExploreFilter {
  SortBy sort = SortBy.recommended;
  bool offersOnly = false;
  bool expressOnly = false;
  double minRating = 0;
}

Future<void> showFilterSheet(BuildContext context,
    {ExploreFilter? filter, VoidCallback? onApply}) {
  final f = filter ?? ExploreFilter();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (context) => StatefulBuilder(
      builder: (context, set) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, 20 + MediaQuery.paddingOf(context).bottom),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                    child: Text('Filter & Sort',
                        style: txt(19, w: FontWeight.w800))),
                TextButton(
                  onPressed: () => set(() {
                    f.sort = SortBy.recommended;
                    f.offersOnly = f.expressOnly = false;
                    f.minRating = 0;
                  }),
                  child: Text('Reset',
                      style: txt(14, w: FontWeight.w600, c: AppColors.red)),
                ),
              ]),
              const SizedBox(height: 14),
              Text('Sort by', style: txt(14, w: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in SortBy.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: f.sort == s,
                    onSelected: (_) => set(() => f.sort = s),
                    showCheckmark: false,
                    labelStyle: txt(13,
                        w: FontWeight.w600,
                        c: f.sort == s ? Colors.white : AppColors.ink),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    shape: const StadiumBorder(
                        side: BorderSide(color: AppColors.line)),
                  ),
              ]),
              const SizedBox(height: 20),
              Text('Minimum rating', style: txt(14, w: FontWeight.w700)),
              Slider(
                value: f.minRating,
                min: 0,
                max: 5,
                divisions: 10,
                label: f.minRating == 0 ? 'Any' : '${f.minRating}+',
                onChanged: (v) => set(() => f.minRating = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: f.offersOnly,
                onChanged: (v) => set(() => f.offersOnly = v),
                title: Text('Only with offers',
                    style: txt(14.5, w: FontWeight.w600)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: f.expressOnly,
                onChanged: (v) => set(() => f.expressOnly = v),
                title: Text('Express delivery',
                    style: txt(14.5, w: FontWeight.w600)),
              ),
              const SizedBox(height: 12),
              PrimaryButton('Apply Filters', onTap: () {
                Navigator.pop(context);
                onApply?.call();
              }),
            ]),
      ),
    ),
  );
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});
  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _f = ExploreFilter();
  String? _cat;

  @override
  Widget build(BuildContext context) {
    var list = providers.where((p) =>
        (_cat == null || p.categories.contains(_cat)) &&
        (!_f.offersOnly || p.discount > 0) &&
        (!_f.expressOnly || p.express) &&
        p.rating >= _f.minRating);
    final items = sortProviders(list, _f.sort);
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(children: [
            Expanded(
                child: Text('Explore',
                    style: txt(26, w: FontWeight.w800, ls: -.5))),
            CircleBtn(PhosphorIconsBold.mapTrifold,
                onTap: () => toast(context, 'Map view is coming soon')),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: SearchBarButton(
            onTap: () => push(context, const SearchPage()),
            onFilter: () => showFilterSheet(context,
                filter: _f, onApply: () => setState(() {})),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: _cat == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _cat = null),
                  labelStyle: txt(13.5,
                      w: FontWeight.w600,
                      c: _cat == null ? Colors.white : AppColors.ink),
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  shape: const StadiumBorder(
                      side: BorderSide(color: AppColors.line)),
                ),
              ),
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: CategoryChip(c,
                      selected: _cat == c.id,
                      onTap: () =>
                          setState(() => _cat = _cat == c.id ? null : c.id)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Row(children: [
            Text('${items.length} laundries',
                style: txt(14, w: FontWeight.w700)),
            const Spacer(),
            const Icon(PhosphorIconsBold.sortAscending,
                size: 16, color: AppColors.body),
            const SizedBox(width: 4),
            Text(_f.sort.label, style: txt(13, c: AppColors.body)),
          ]),
        ),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(
                  icon: PhosphorIconsDuotone.funnel,
                  title: 'No matches',
                  body: 'Try removing a filter or picking another category.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => ProviderTile(items[i]),
                ),
        ),
      ]),
    );
  }
}

class CategoryPage extends StatelessWidget {
  const CategoryPage(this.c, {super.key});
  final Category c;
  @override
  Widget build(BuildContext context) {
    final list = providers.where((p) => p.categories.contains(c.id)).toList();
    return Scaffold(
      appBar: AppBar(leading: const BackBtn(), title: Text(c.name)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: c.color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Icon(c.icon, color: c.color, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                  '${list.length} laundries offer ${c.name.toLowerCase()} near you',
                  style: txt(15, w: FontWeight.w600, h: 1.4)),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        for (final p in list)
          Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProviderTile(p)),
      ]),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _c = TextEditingController();
  final _recent = [
    'Dry clean suit',
    'Wash & fold',
    'Signature Laundry',
    'Sneakers'
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _c.text.trim().toLowerCase();
    final results = q.isEmpty
        ? <Provider>[]
        : providers
            .where((p) =>
                p.name.toLowerCase().contains(q) ||
                p.address.toLowerCase().contains(q) ||
                p.services.any((s) => s.name.toLowerCase().contains(q)) ||
                p.categories
                    .any((c) => categoryById(c).name.toLowerCase().contains(q)))
            .toList();
    return Scaffold(
      appBar: AppBar(
        leading: const BackBtn(),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _c,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            style: txt(15),
            decoration: InputDecoration(
              hintText: 'Search laundry, service…',
              prefixIcon:
                  const Icon(PhosphorIconsBold.magnifyingGlass, size: 20),
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(PhosphorIconsFill.xCircle,
                          size: 20, color: AppColors.faint),
                      onPressed: () => setState(_c.clear)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
      body: q.isEmpty
          ? ListView(padding: const EdgeInsets.all(20), children: [
              Row(children: [
                Expanded(
                    child: Text('Recent searches',
                        style: txt(16, w: FontWeight.w700))),
                TextButton(
                    onPressed: () => setState(_recent.clear),
                    child: Text('Clear',
                        style:
                            txt(13, w: FontWeight.w600, c: AppColors.primary))),
              ]),
              for (final r in _recent)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(PhosphorIconsBold.clockCounterClockwise,
                      size: 20, color: AppColors.faint),
                  title: Text(r, style: txt(14.5)),
                  trailing: const Icon(PhosphorIconsBold.arrowUpLeft,
                      size: 16, color: AppColors.faint),
                  onTap: () => setState(() => _c.text = r.split(' ').first),
                ),
              const SizedBox(height: 16),
              Text('Popular services', style: txt(16, w: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final c in categories)
                  CategoryChip(c,
                      onTap: () => setState(() => _c.text = c.name)),
              ]),
            ])
          : results.isEmpty
              ? EmptyState(
                  icon: PhosphorIconsDuotone.magnifyingGlass,
                  title: 'Nothing found',
                  body: 'No laundry or service matches “${_c.text}”.')
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => ProviderTile(results[i]),
                ),
    );
  }
}
