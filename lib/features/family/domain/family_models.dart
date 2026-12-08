enum WorkspaceType { personal, family }

enum FamilyMembershipStatus { invited, active, suspended, removed, left }

enum FamilyRole { owner, administrator, editor, contributor, viewer }

enum FamilyPermission { manageWorkspace, manageMembers, manageWallets, createTransactions, approveExpenses, manageBudgets, viewReports }

class WorkspaceRef {
  const WorkspaceRef({required this.id, required this.type});
  final String id;
  final WorkspaceType type;
}

class FamilyMembership {
  const FamilyMembership({required this.id, required this.workspaceId, required this.userId, required this.role, required this.status, required this.joinedAt});
  final String id, workspaceId, userId;
  final FamilyRole role;
  final FamilyMembershipStatus status;
  final DateTime? joinedAt;
  bool get active => status == FamilyMembershipStatus.active;
}

class FamilyInvitation {
  const FamilyInvitation({required this.id, required this.workspaceId, required this.role, required this.expiresAt, required this.consumed});
  final String id, workspaceId;
  final FamilyRole role;
  final DateTime expiresAt;
  final bool consumed;
  bool validAt(DateTime now) => !consumed && expiresAt.isAfter(now);
}

class FamilyPermissionPolicy {
  const FamilyPermissionPolicy();

  bool allows(FamilyRole role, FamilyPermission permission) {
    if (role == FamilyRole.owner) return true;
    if (role == FamilyRole.administrator) return permission != FamilyPermission.manageWorkspace;
    if (role == FamilyRole.editor) return const {FamilyPermission.createTransactions, FamilyPermission.manageBudgets, FamilyPermission.viewReports}.contains(permission);
    if (role == FamilyRole.contributor) return const {FamilyPermission.createTransactions, FamilyPermission.viewReports}.contains(permission);
    return permission == FamilyPermission.viewReports;
  }
}
