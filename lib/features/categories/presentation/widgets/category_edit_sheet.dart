import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_button.dart';
import 'package:kharcha/core/design/widgets/k_form_list.dart';
import 'package:kharcha/core/design/widgets/k_form_row.dart';
import 'package:kharcha/core/design/widgets/k_glass_pill.dart';
import 'package:kharcha/core/design/widgets/k_nav_bar.dart';
import 'package:kharcha/core/design/widgets/k_segmented_control.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/core/toast/toast_cubit.dart';
import 'package:kharcha/features/categories/domain/category.dart';
import 'package:kharcha/features/categories/domain/category_group.dart';
import 'package:kharcha/features/categories/presentation/cubit/categories_cubit.dart';

/// Group names as the UI says them.
const Map<CategoryGroup, String> kGroupTitles = {
  CategoryGroup.essential: 'Needs',
  CategoryGroup.lifestyle: 'Wants',
  CategoryGroup.savings: 'Savings',
};

const double _ring = 1.5;
const double _hairline = 0.5;

// The category glyphs of the design README.
const List<KIcons> _icons = [
  KIcons.home,
  KIcons.shoppingCart,
  KIcons.bolt,
  KIcons.truck,
  KIcons.wrenchScrewdriver,
  KIcons.heart,
  KIcons.buildingLibrary,
  KIcons.userGroup,
  KIcons.cake,
  KIcons.shoppingBag,
  KIcons.gift,
  KIcons.banknotes,
  KIcons.wallet,
  KIcons.ellipsisHorizontalCircle,
];

/// Opens the editor over the current screen: a new category, or [category].
Future<void> showCategoryEditor(
  BuildContext context, {
  required CategoriesCubit cubit,
  Category? category,
}) {
  return showCupertinoSheet<void>(
    context: context,
    scrollableBuilder: (context, controller) => CategoryEditSheet(
      cubit: cubit,
      category: category,
      controller: controller,
    ),
  );
}

/// Name, chip label, icon and (for a new one) group; plus Archive or Restore
/// for an existing category.
class CategoryEditSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({required this.cubit, super.key, this.category, this.controller});

  /// Writes the change.
  final CategoriesCubit cubit;

  /// The category being edited; null adds one.
  final Category? category;

  /// Scroll controller from the sheet, so a downward drag can dismiss it.
  final ScrollController? controller;

  @override
  State<CategoryEditSheet> createState() => _CategoryEditSheetState();
}

class _CategoryEditSheetState extends State<CategoryEditSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.category?.name,
  );
  late final TextEditingController _short = TextEditingController(
    text: widget.category?.shortName,
  );
  late String _icon =
      widget.category?.icon ?? KIcons.ellipsisHorizontalCircle.file;
  late CategoryGroup _group = widget.category?.group ?? CategoryGroup.essential;
  String? _error;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _short.dispose();
    super.dispose();
  }

  // One write at a time: a second tap while the first is in flight must not
  // add the category twice.
  Future<void> _run(Future<String?> Function() write) async {
    if (_saving) return;
    _saving = true;
    String? error;
    try {
      error = await write();
    } on Object {
      getIt<ToastCubit>().show(
        Toast(
          message: 'Couldn’t save the category. Try again.',
          kind: ToastKind.failed,
        ),
      );
      _saving = false;
      return;
    }
    _saving = false;
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = error);
    }
  }

  Future<void> _save() {
    final c = widget.category;
    return _run(
      () => c == null
          ? widget.cubit.add(
              name: _name.text,
              shortName: _short.text,
              icon: _icon,
              group: _group,
            )
          : widget.cubit.edit(
              c,
              name: _name.text,
              shortName: _short.text,
              icon: _icon,
            ),
    );
  }

  Widget _field(TextEditingController c, String placeholder, int max) =>
      CupertinoTextField(
        controller: c,
        placeholder: placeholder,
        maxLength: max,
        textCapitalization: TextCapitalization.words,
        textAlign: TextAlign.right,
        decoration: null,
        padding: EdgeInsets.zero,
        style: KText.body.copyWith(color: KColors.ink.resolveFrom(context)),
        placeholderStyle: KText.body.copyWith(
          color: KColors.ink3.resolveFrom(context),
        ),
        onChanged: (_) => setState(() => _error = null),
      );

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    return CupertinoPageScaffold(
      backgroundColor: KColors.bg.resolveFrom(context),
      child: ListView(
        controller: widget.controller,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + KSpace.s6,
        ),
        children: [
          KNavBar(
            large: false,
            title: c == null ? 'New category' : 'Edit category',
            leading: KGlassPill(
              label: 'Cancel',
              onPressed: () => Navigator.of(context).pop(),
            ),
            trailing: KGlassPill(
              label: 'Save',
              tinted: true,
              onPressed: () => unawaited(_save()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KFormList(
                  header: 'Names',
                  footer:
                      _error ??
                      'The chip label is the short name on '
                          'the add sheet.',
                  children: [
                    KFormRow(
                      label: 'Name',
                      trailing: _field(_name, 'Groceries & Daily Needs', 40),
                    ),
                    KFormRow(
                      label: 'Chip label',
                      trailing: _field(_short, 'Groceries', 14),
                    ),
                  ],
                ),
                if (c == null) ...[
                  const SizedBox(height: KSpace.s4),
                  KSegmentedControl<CategoryGroup>(
                    segments: kGroupTitles,
                    value: _group,
                    onChanged: (g) => setState(() => _group = g),
                  ),
                ],
                const SizedBox(height: KSpace.s4),
                Wrap(
                  spacing: KSpace.s2,
                  runSpacing: KSpace.s2,
                  children: [
                    for (final i in _icons)
                      _IconChoice(
                        icon: i,
                        selected: i.file == _icon,
                        onTap: () => setState(() => _icon = i.file),
                      ),
                  ],
                ),
                if (c != null) ...[
                  const SizedBox(height: KSpace.s6),
                  KButton(
                    label: c.archived ? 'Restore category' : 'Archive category',
                    variant: c.archived
                        ? KButtonVariant.secondary
                        : KButtonVariant.destructive,
                    onPressed: () => unawaited(
                      _run(
                        () =>
                            widget.cubit.setArchived(c, archived: !c.archived),
                      ),
                    ),
                  ),
                  if (!c.archived)
                    Padding(
                      padding: const EdgeInsets.only(top: KSpace.s2),
                      child: Text(
                        'Archived categories leave the add sheet and Home. '
                        'Their past entries keep the name.',
                        style: KText.footnote.copyWith(
                          color: KColors.ink2.resolveFrom(context),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const new({required this.icon, required this.selected, required this.onTap});

  final KIcons icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: icon.file.replaceAll('-', ' '),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: KSize.tap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (selected ? KColors.accentSoft : KColors.surface)
                  .resolveFrom(context),
              border: Border.all(
                color: (selected ? KColors.accent : KColors.separator)
                    .resolveFrom(context),
                width: selected ? _ring : _hairline,
              ),
            ),
            child: Center(
              child: KIcon(
                icon,
                color: selected ? KColors.accent : KColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
