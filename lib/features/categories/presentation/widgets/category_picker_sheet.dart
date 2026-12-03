import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_chip.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_search_field.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';

const Map<CategoryGroup, String> _groupTitles = {
  CategoryGroup.essential: 'Needs',
  CategoryGroup.lifestyle: 'Wants',
  CategoryGroup.savings: 'Savings',
};

/// Opens the full category list as a sheet over the current screen. Returns
/// the chosen category, or null if dismissed.
Future<Category?> showCategoryPicker(
  BuildContext context, {
  required CategoriesRepository repository,
  String? selectedId,
}) {
  return showCupertinoSheet<Category>(
    context: context,
    scrollableBuilder: (context, controller) => CategoryPickerSheet(
      repository: repository,
      selectedId: selectedId,
      controller: controller,
    ),
  );
}

/// Every category in Needs, Wants and Savings, with a search box that filters
/// across the three groups. Pops the chosen [Category].
// ponytail: the "Edit" link to /settings/categories lands with that page
// (M1-T17).
class CategoryPickerSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({
    required this.repository,
    super.key,
    this.selectedId,
    this.controller,
  });

  /// Source of the categories.
  final CategoriesRepository repository;

  /// Category shown as chosen.
  final String? selectedId;

  /// Scroll controller from the sheet, so a downward drag can dismiss it.
  final ScrollController? controller;

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> {
  var _query = '';

  // One stream for the sheet's life; a new one per build would flash empty.
  late final Stream<List<Category>> _categories = widget.repository.watchAll();

  bool _matches(Category c) {
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        c.name.toLowerCase().contains(q) ||
        c.shortName.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: KColors.surface.resolveFrom(context),
      child: StreamBuilder<List<Category>>(
        stream: _categories,
        builder: (context, snapshot) {
          final cats = (snapshot.data ?? const <Category>[])
              .where((c) => !c.archived && _matches(c))
              .toList();
          return ListView(
            controller: widget.controller,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              KNavBar(
                large: false,
                title: 'Category',
                leading: KGlassPill(
                  icon: KIcons.chevronLeft,
                  label: 'Back',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KSpace.s4,
                  KSpace.s2,
                  KSpace.s4,
                  KSpace.s2,
                ),
                child: KSearchField(
                  semanticLabel: 'Search categories',
                  onChanged: (q) => setState(() => _query = q),
                ),
              ),
              if (cats.isEmpty && snapshot.hasData)
                Padding(
                  padding: const EdgeInsets.all(KSpace.s4),
                  child: Text(
                    'No category matches “${_query.trim()}”.',
                    style: KText.subhead.copyWith(
                      color: KColors.ink2.resolveFrom(context),
                    ),
                  ),
                ),
              for (final group in CategoryGroup.values)
                if (cats.any((c) => c.group == group))
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KSpace.s4,
                      vertical: KSpace.s2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            _groupTitles[group]!,
                            style: KText.headline.copyWith(
                              color: KColors.ink.resolveFrom(context),
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: KSpace.s2,
                          runSpacing: KSpace.s2,
                          children: [
                            for (final c in cats.where((c) => c.group == group))
                              KChip(
                                label: c.shortName,
                                icon: KIcons.byName(c.icon),
                                selected: c.id == widget.selectedId,
                                onTap: () => Navigator.of(context).pop(c),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
