import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:kharcha/features/categories/presentation/cubit/categories_state.dart';
import 'package:kharcha/features/categories/presentation/widgets/category_edit_sheet.dart';

// Left inset of dividers: row padding, the glyph circle and its gap.
const double _divider = 60;

/// `/settings/categories`: categories by group; tap one to rename it, change
/// its icon or archive it. Undesigned (C11), built from the shared lists.
class CategoriesPage extends StatelessWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoriesCubit>()..start(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, s) {
        final cubit = context.read<CategoriesCubit>();
        Widget row(Category c) => KFormRow(
          leading: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: KColors.surface2.resolveFrom(context),
            ),
            child: SizedBox.square(
              dimension: KSize.badge + KSpace.s1,
              child: Center(
                child: KIcon(KIcons.byName(c.icon), size: KSpace.s4),
              ),
            ),
          ),
          label: c.shortName,
          value: c.archived ? 'Archived' : c.name,
          chevron: true,
          onTap: () =>
              unawaited(showCategoryEditor(context, cubit: cubit, category: c)),
        );
        final live = s.categories.where((c) => !c.archived);
        final archived = s.categories.where((c) => c.archived).toList();
        return CupertinoPageScaffold(
          backgroundColor: KColors.bg.resolveFrom(context),
          child: ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + KSpace.s6,
            ),
            children: [
              KNavBar(
                large: false,
                title: 'Categories',
                leading: KGlassPill(
                  icon: KIcons.chevronLeft,
                  label: 'Settings',
                  onPressed: () => context.pop(),
                ),
                trailing: KGlassButton(
                  icon: KIcons.plus,
                  semanticLabel: 'Add category',
                  onPressed: () =>
                      unawaited(showCategoryEditor(context, cubit: cubit)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final g in CategoryGroup.values)
                      if (live.any((c) => c.group == g))
                        KFormList(
                          header: kGroupTitles[g],
                          dividerInset: _divider,
                          children: [
                            for (final c in live.where((c) => c.group == g))
                              row(c),
                          ],
                        ),
                    if (archived.isNotEmpty)
                      KFormList(
                        header: 'Archived',
                        dividerInset: _divider,
                        children: [for (final c in archived) row(c)],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
