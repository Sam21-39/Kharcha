// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: tool/icons.txt. Run: fvm dart run tool/gen_icons.dart
enum KIcons {
  adjustmentsHorizontal('adjustments-horizontal'),
  arrowDownTray('arrow-down-tray'),
  arrowPath('arrow-path'),
  arrowPathRoundedSquare('arrow-path-rounded-square'),
  arrowUpTray('arrow-up-tray'),
  arrowsRightLeft('arrows-right-left'),
  backspace('backspace'),
  banknotes('banknotes'),
  bell('bell'),
  bolt('bolt'),
  buildingLibrary('building-library'),
  cake('cake'),
  calendar('calendar'),
  chartPie('chart-pie'),
  check('check'),
  checkCircle('check-circle'),
  chevronDown('chevron-down'),
  chevronLeft('chevron-left'),
  chevronRight('chevron-right'),
  cog6Tooth('cog-6-tooth'),
  devicePhoneMobile('device-phone-mobile'),
  documentText('document-text'),
  ellipsisHorizontalCircle('ellipsis-horizontal-circle'),
  exclamationCircle('exclamation-circle'),
  exclamationTriangle('exclamation-triangle'),
  fingerPrint('finger-print'),
  gift('gift'),
  heart('heart'),
  home('home'),
  listBullet('list-bullet'),
  lockClosed('lock-closed'),
  magnifyingGlass('magnifying-glass'),
  plus('plus'),
  qrCode('qr-code'),
  shoppingBag('shopping-bag'),
  shoppingCart('shopping-cart'),
  sparkles('sparkles'),
  squaresPlus('squares-plus'),
  tableCells('table-cells'),
  trash('trash'),
  truck('truck'),
  userGroup('user-group'),
  wallet('wallet'),
  wrenchScrewdriver('wrench-screwdriver'),
  xMark('x-mark');

  const KIcons(this.file);

  final String file;

  String get asset => 'assets/icons/heroicons/$file.svg';

  /// Maps a stored icon name to an enum value; unknown names fall back to
  /// `ellipsis-horizontal-circle`.
  static KIcons byName(String name) => values.firstWhere(
    (i) => i.file == name,
    orElse: () => ellipsisHorizontalCircle,
  );
}
