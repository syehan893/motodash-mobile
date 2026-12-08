/// NestJS API contract paths (relative to [Env.apiBaseUrl]).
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
}
