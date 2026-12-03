import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/ids/id_generator.dart';

typedef _Seed = (
  String name,
  String short,
  String icon,
  String grp,
  int rupees,
);

// Budgets for Family Support, Travel & Gifts and Other are 0 until the user
// supplies them (PRD Q5).
const _seeds = <_Seed>[
  ('Rent / Home EMI', 'Rent', 'home', 'essential', 10000),
  ('Groceries & Daily Needs', 'Groceries', 'shopping-cart', 'essential', 6000),
  ('Bills & Recharges', 'Bills', 'bolt', 'essential', 6000),
  ('Transport & Fuel', 'Transport', 'truck', 'essential', 1000),
  (
    'House Help & Repairs',
    'House help',
    'wrench-screwdriver',
    'essential',
    1000,
  ),
  ('Health & Insurance', 'Health', 'heart', 'essential', 2000),
  ('Loan / EMI', 'Loan', 'building-library', 'essential', 45000),
  ('Family Support', 'Family', 'user-group', 'essential', 0),
  ('Eating Out & Fun', 'Eating out', 'cake', 'lifestyle', 5000),
  ('Shopping & Personal Care', 'Shopping', 'shopping-bag', 'lifestyle', 3000),
  ('Travel, Gifts & Festivals', 'Travel & gifts', 'gift', 'lifestyle', 0),
  ('Other', 'Other', 'ellipsis-horizontal-circle', 'lifestyle', 0),
  ('Savings (SIP / FD / RD)', 'Savings', 'banknotes', 'savings', 8000),
];

/// Inserts the 13 default categories for [householdId] if the table has no
/// rows at all (deleted ones count, so a user's deletions are not undone).
/// All or nothing. Returns whether it seeded.
Future<bool> seedCategories({
  required AppDatabase db,
  required SyncedWriter writer,
  required IdGenerator ids,
  required String householdId,
}) {
  return db.transaction(() async {
    final existing =
        await (db.selectOnly(db.categories)
              ..addColumns([db.categories.id.count()]))
            .map((r) => r.read(db.categories.id.count()))
            .getSingle();
    if ((existing ?? 0) > 0) return false;
    for (var i = 0; i < _seeds.length; i++) {
      final (name, short, icon, grp, rupees) = _seeds[i];
      final id = ids.newId();
      await writer.upsert(
        db.categories,
        CategoriesCompanion.insert(
          id: id,
          householdId: householdId,
          name: name,
          shortName: short,
          icon: icon,
          grp: grp,
          monthlyBudgetPaise: Value(rupees * 100),
          sortOrder: Value(i + 1),
        ),
        id,
      );
    }
    return true;
  });
}
