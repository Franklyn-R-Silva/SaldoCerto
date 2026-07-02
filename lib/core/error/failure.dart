/// Stable identifier for a failure, decoupled from any language. The UI resolves
/// it to a localized string via `localizeError` (see `error_mapper.dart`); the
/// pt-BR [Failure.message] is kept only as a log/fallback and for `raw`.
enum FailureCode {
  authGeneric,
  authGoogle,
  authGoogleToken,
  authInvalidLogin,
  authAlreadyRegistered,
  authWeakPassword,
  authEmailNotConfirmed,
  authSessionExpired,
  network,
  dataGeneric,
  dataDuplicate,
  dataMissingField,
  dataForeignKey,
  dataPermission,
  dataNotFound,
  dataSessionExpired,
  unknown,

  /// The message carries an untranslatable raw string (e.g. a passthrough from
  /// the backend); display [Failure.message] verbatim.
  raw,
}

/// Human-readable failure surfaced to the UI. Repositories catch low-level
/// exceptions and translate them into one of these. [message] is a pt-BR
/// fallback; prefer resolving [code] with `localizeError` at display time.
sealed class Failure implements Exception {
  const Failure(this.message, this.code);
  final String message;
  final FailureCode code;

  @override
  String toString() => message;
}

class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'Falha na autenticação.',
    super.code = FailureCode.authGeneric,
  ]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Sem conexão. Tente novamente.',
    super.code = FailureCode.network,
  ]);
}

class DataFailure extends Failure {
  const DataFailure([
    super.message = 'Não foi possível carregar os dados.',
    super.code = FailureCode.dataGeneric,
  ]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Algo deu errado. Tente novamente.',
    super.code = FailureCode.unknown,
  ]);
}
