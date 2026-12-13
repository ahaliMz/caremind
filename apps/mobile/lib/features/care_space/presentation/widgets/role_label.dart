import '../../../../core/l10n/l10n.dart';
import '../../../auth/domain/app_user.dart';

String roleLabel(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.elderly => l10n.roleElderly,
  UserRole.caregiver => l10n.roleCaregiver,
  UserRole.doctor => l10n.roleDoctor,
  UserRole.admin => l10n.roleAdmin,
  UserRole.unknown => l10n.roleMember,
};
