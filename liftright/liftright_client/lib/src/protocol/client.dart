/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:liftright_client/src/protocol/calibration_profile.dart'
    as _i56y1bvr;
import 'package:liftright_client/src/protocol/created_with_code.dart'
    as _iuio88o3;
import 'package:liftright_client/src/protocol/data_export.dart' as _i9ar67bc;
import 'package:liftright_client/src/protocol/lift_session.dart' as _ixvababj;
import 'package:liftright_client/src/protocol/sensor_pair.dart' as _i427g3xn;
import 'package:liftright_client/src/protocol/share_grant.dart' as _izwxegp0;
import 'package:liftright_client/src/protocol/team_aggregate.dart' as _iw4cfocf;
import 'package:liftright_client/src/protocol/team_profile.dart' as _ib0w883c;
import 'package:liftright_client/src/protocol/user_settings.dart' as _ixy0572v;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Consent, retention, export, delete-all, sensors and calibrations (S-04, B-06).
/// {@category Endpoint}
class EndpointAccount extends _isc.EndpointRef {
  EndpointAccount(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'account';

  _ida.Future<_ixy0572v.UserSettings> settings() =>
      caller.callServerEndpoint<_ixy0572v.UserSettings>(
        'account',
        'settings',
        {},
      );

  /// Opt in/out of team aggregates and research. Consent is version-stamped.
  _ida.Future<_ixy0572v.UserSettings> setConsent({
    required bool aggregates,
    required bool research,
  }) => caller.callServerEndpoint<_ixy0572v.UserSettings>(
    'account',
    'setConsent',
    {
      'aggregates': aggregates,
      'research': research,
    },
  );

  _ida.Future<_ixy0572v.UserSettings> setRetentionDays(int days) =>
      caller.callServerEndpoint<_ixy0572v.UserSettings>(
        'account',
        'setRetentionDays',
        {'days': days},
      );

  _ida.Future<_i9ar67bc.DataExport> exportAll() =>
      caller.callServerEndpoint<_i9ar67bc.DataExport>(
        'account',
        'exportAll',
        {},
      );

  /// Deletes every row this user owns, immediately. Returns rows deleted.
  _ida.Future<int> deleteAllMyData() => caller.callServerEndpoint<int>(
    'account',
    'deleteAllMyData',
    {},
  );

  _ida.Future<_i427g3xn.SensorPair> registerSensorPair(
    _i427g3xn.SensorPair p,
  ) => caller.callServerEndpoint<_i427g3xn.SensorPair>(
    'account',
    'registerSensorPair',
    {'p': p},
  );

  /// Idempotent on clientId, like session upload.
  _ida.Future<_i56y1bvr.CalibrationProfile> uploadCalibration(
    _i56y1bvr.CalibrationProfile c,
  ) => caller.callServerEndpoint<_i56y1bvr.CalibrationProfile>(
    'account',
    'uploadCalibration',
    {'c': c},
  );
}

/// Session summaries (B-02, B-03). Every query is scoped to the caller.
/// {@category Endpoint}
class EndpointLiftSession extends _isc.EndpointRef {
  EndpointLiftSession(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'liftSession';

  /// Idempotent upload keyed by [LiftSession.clientId]. Re-uploading the same
  /// clientId returns the stored row unchanged. A clientId owned by another
  /// user is rejected without revealing its contents.
  _ida.Future<_ixvababj.LiftSession> upload(_ixvababj.LiftSession s) =>
      caller.callServerEndpoint<_ixvababj.LiftSession>(
        'liftSession',
        'upload',
        {'s': s},
      );

  _ida.Future<List<_ixvababj.LiftSession>> list({
    int? limit,
    int? offset,
  }) => caller.callServerEndpoint<List<_ixvababj.LiftSession>>(
    'liftSession',
    'list',
    {
      'limit': limit,
      'offset': offset,
    },
  );

  _ida.Future<_ixvababj.LiftSession?> get(_isc.UuidValue clientId) =>
      caller.callServerEndpoint<_ixvababj.LiftSession?>(
        'liftSession',
        'get',
        {'clientId': clientId},
      );

  _ida.Future<bool> delete(_isc.UuidValue clientId) =>
      caller.callServerEndpoint<bool>(
        'liftSession',
        'delete',
        {'clientId': clientId},
      );
}

/// Worker-controlled sharing with a coach or physio (B-04).
/// The worker creates a grant and gets a one-time code to hand over in person.
/// The grantee redeems it. The worker can revoke at any time; grants expire.
/// {@category Endpoint}
class EndpointShare extends _isc.EndpointRef {
  EndpointShare(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'share';

  _ida.Future<_iuio88o3.CreatedWithCode> create({
    required String scope,
    int? days,
  }) => caller.callServerEndpoint<_iuio88o3.CreatedWithCode>(
    'share',
    'create',
    {
      'scope': scope,
      'days': days,
    },
  );

  _ida.Future<_izwxegp0.ShareGrant> redeem(String code) =>
      caller.callServerEndpoint<_izwxegp0.ShareGrant>(
        'share',
        'redeem',
        {'code': code},
      );

  _ida.Future<_izwxegp0.ShareGrant> revoke(int grantId) =>
      caller.callServerEndpoint<_izwxegp0.ShareGrant>(
        'share',
        'revoke',
        {'grantId': grantId},
      );

  _ida.Future<List<_izwxegp0.ShareGrant>> myGrants() =>
      caller.callServerEndpoint<List<_izwxegp0.ShareGrant>>(
        'share',
        'myGrants',
        {},
      );

  _ida.Future<List<_izwxegp0.ShareGrant>> sharedWithMe() =>
      caller.callServerEndpoint<List<_izwxegp0.ShareGrant>>(
        'share',
        'sharedWithMe',
        {},
      );

  /// Sessions visible through an active grant. Scope "summary" strips reps.
  _ida.Future<List<_ixvababj.LiftSession>> sessionsFor(
    int grantId, {
    int? limit,
  }) => caller.callServerEndpoint<List<_ixvababj.LiftSession>>(
    'share',
    'sessionsFor',
    {
      'grantId': grantId,
      'limit': limit,
    },
  );
}

/// Teams and k-anonymous aggregates (B-05) and threshold profiles (B-07).
/// The admin never receives per-person rows.
/// {@category Endpoint}
class EndpointTeam extends _isc.EndpointRef {
  EndpointTeam(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'team';

  _ida.Future<_iuio88o3.CreatedWithCode> create(String name) =>
      caller.callServerEndpoint<_iuio88o3.CreatedWithCode>(
        'team',
        'create',
        {'name': name},
      );

  _ida.Future<_ib0w883c.TeamProfile> join(String code) =>
      caller.callServerEndpoint<_ib0w883c.TeamProfile>(
        'team',
        'join',
        {'code': code},
      );

  _ida.Future<void> leave() => caller.callServerEndpoint<void>(
    'team',
    'leave',
    {},
  );

  _ida.Future<_ib0w883c.TeamProfile?> myTeamProfile() =>
      caller.callServerEndpoint<_ib0w883c.TeamProfile?>(
        'team',
        'myTeamProfile',
        {},
      );

  /// Admin publishes recommended thresholds. Workers see them and must accept
  /// in the app; nothing changes on a device automatically.
  _ida.Future<_ib0w883c.TeamProfile> publishProfile(
    int teamId, {
    double? flexion,
    double? twist,
    double? lateral,
    double? speed,
  }) => caller.callServerEndpoint<_ib0w883c.TeamProfile>(
    'team',
    'publishProfile',
    {
      'teamId': teamId,
      'flexion': flexion,
      'twist': twist,
      'lateral': lateral,
      'speed': speed,
    },
  );

  _ida.Future<_iw4cfocf.TeamAggregate> aggregate(
    int teamId, {
    int? windowDays,
  }) => caller.callServerEndpoint<_iw4cfocf.TeamAggregate>(
    'team',
    'aggregate',
    {
      'teamId': teamId,
      'windowDays': windowDays,
    },
  );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointAccount account = EndpointAccount(this);

  late final EndpointLiftSession liftSession = EndpointLiftSession(this);

  late final EndpointShare share = EndpointShare(this);

  late final EndpointTeam team = EndpointTeam(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'account': account,
    'liftSession': liftSession,
    'share': share,
    'team': team,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
