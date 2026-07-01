/// Human-readable failure surfaced to the UI. Repositories catch low-level
/// exceptions and translate them into one of these with a pt-BR message.
sealed class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Falha na autenticação.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão. Tente novamente.']);
}

class DataFailure extends Failure {
  const DataFailure([super.message = 'Não foi possível carregar os dados.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Algo deu errado. Tente novamente.']);
}
