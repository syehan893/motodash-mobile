/// NestJS API contract paths (relative to [Env.apiBaseUrl] = `/api/v1`).
///
/// Queue/jobs align with Nest PR #2 handoff. Mobile falls back to mocks when
/// the API is unreachable.
abstract final class ApiEndpoints {
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  static const String branches = '/branches';
  static String branch(String id) => '/branches/$id';
  static String branchServices(String branchId) =>
      '/branches/$branchId/services';

  static const String services = '/services';

  /// Walk-in create under branch.
  static String branchJobs(String branchId) => '/branches/$branchId/jobs';

  /// Active queue for branch.
  static String branchQueue(String branchId) => '/branches/$branchId/queue';
  static String branchQueueReorder(String branchId) =>
      '/branches/$branchId/queue/reorder';
  static String branchQueueCallNext(String branchId) =>
      '/branches/$branchId/queue/call-next';

  static String job(String id) => '/jobs/$id';
  static String jobServices(String id) => '/jobs/$id/services';
  static String jobStatus(String id) => '/jobs/$id/status';
  static const String jobsMyToday = '/jobs/my-today';
  static String jobMembership(String jobId) => '/jobs/$jobId/membership';

  /// Membership packages (owner).
  static const String membershipPackages = '/membership-packages';
  static String membershipPackage(String id) => '/membership-packages/$id';

  /// Issued memberships.
  static const String memberships = '/memberships';
  static String membership(String id) => '/memberships/$id';
  static String membershipCancel(String id) => '/memberships/$id/cancel';
  static String branchMemberships(String branchId) =>
      '/branches/$branchId/memberships';
  static String branchMembershipLookup(String branchId) =>
      '/branches/$branchId/memberships/lookup';

  /// Socket.IO namespace on API host (not under `/api/v1`).
  static const String realtimeNamespace = '/realtime';
}
