enum UserRole {
  owner,
  washer;

  static UserRole fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'OWNER':
        return UserRole.owner;
      case 'WASHER':
        return UserRole.washer;
      default:
        throw FormatException('Unknown role: $value');
    }
  }

  String get apiValue => switch (this) {
        UserRole.owner => 'OWNER',
        UserRole.washer => 'WASHER',
      };

  String get label => switch (this) {
        UserRole.owner => 'Owner',
        UserRole.washer => 'Washer',
      };
}
