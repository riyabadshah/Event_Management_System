/// Account roles supported by EventFlex.
///
/// Staff members (waiters, decorators, helpers, photographers, etc.) do not
/// have accounts or logins; they are managed internally by the Service Owner.
enum UserRole {
  organizer('organizer'),
  serviceOwner('service_owner');

  const UserRole(this.apiValue);
  final String apiValue;
}
