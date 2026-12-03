/// Route paths. Widgets use these constants, never string literals.
abstract final class Routes {
  /// Bare root; redirects to [home].
  static const root = '/';

  /// Home tab.
  static const home = '/home';

  /// Activity tab.
  static const activity = '/activity';

  /// Insights tab.
  static const insights = '/insights';

  /// Settings tab.
  static const settings = '/settings';

  /// Add sheet.
  static const add = '/add';

  /// Add sheet for income.
  static const addIncome = '/add?mode=income';

  /// Entry editor sheet, route pattern.
  static const entryPattern = '/entry/:id';

  /// Entry editor sheet for entry [id].
  static String entry(String id) => '/entry/$id';
}
