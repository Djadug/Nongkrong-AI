abstract class Failure {
  final String message;
  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure([String message = 'Server sedang bermasalah.']) : super(message);
}

class CacheFailure extends Failure {
  CacheFailure([String message = 'Data lokal tidak tersedia.']) : super(message);
}
