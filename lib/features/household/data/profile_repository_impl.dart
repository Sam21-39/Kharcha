import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/features/household/data/profile_dao.dart';
import 'package:kharcha/features/household/data/profile_mapper.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';

/// Drift-backed [ProfileRepository].
class ProfileRepositoryImpl implements ProfileRepository {
  /// Creates the repository.
  new(this._dao, this._ids);

  final ProfileDao _dao;
  final IdGenerator _ids;

  @override
  Future<Profile> ensureProfile() async =>
      profileFromRow(await _dao.getOrCreate(_ids.newId()));

  @override
  Stream<Profile> watch() =>
      _dao.watch().where((r) => r != null).map((r) => profileFromRow(r!));

  @override
  Future<void> save(Profile profile) =>
      _dao.replace(profileToCompanion(profile));
}
