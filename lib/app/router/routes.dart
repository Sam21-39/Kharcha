/// Route paths. Widgets use these constants, never string literals.
abstract final class Routes {
  /// Bare root; redirects to [home].
  static const root = '/';

  /// Home tab.
  static const home = '/home';

  /// Budgets, pushed from Home.
  static const budgets = '/home/budgets';

  /// Budget editor sheet.
  static const budgetsEdit = '/home/budgets/edit';

  /// Settle up, pushed from Home.
  static const settleUp = '/home/settle-up';

  /// Activity tab.
  static const activity = '/activity';

  /// Insights tab.
  static const insights = '/insights';

  /// Settings tab.
  static const settings = '/settings';

  /// Welcome, the first onboarding step.
  static const onboarding = '/onboarding';

  /// Onboarding: the two names.
  static const onboardingHousehold = '/onboarding/household';

  /// Onboarding: monthly budgets.
  static const onboardingBudgets = '/onboarding/budgets';

  /// Onboarding: Face ID and reminder toggles.
  static const onboardingPermissions = '/onboarding/permissions';

  /// The two names, from Settings.
  static const household = '/settings/household';

  /// Budgets, pushed from Settings.
  static const settingsBudgets = '/settings/budgets';

  /// Recurring rules, from Settings.
  static const settingsRecurring = '/settings/recurring';

  /// Category management, from Settings.
  static const categories = '/settings/categories';

  /// Sync diagnostics, from Settings.
  static const diagnostics = '/settings/diagnostics';

  /// Add sheet.
  static const add = '/add';

  /// Add sheet for income.
  static const addIncome = '/add?mode=income';

  /// Add sheet with Repeat every month already on.
  static const addRecurring = '/add?repeat=1';

  /// Recurring rule editor sheet, route pattern.
  static const recurringEditPattern = '/recurring/:id';

  /// Recurring rule editor sheet for rule [id].
  static String recurringEdit(String id) => '/recurring/$id';

  /// Entry editor sheet, route pattern.
  static const entryPattern = '/entry/:id';

  /// Entry editor sheet for entry [id].
  static String entry(String id) => '/entry/$id';
}
