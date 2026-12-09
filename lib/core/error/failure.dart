enum FailureKind { network, notFound, storage, unexpected }

sealed class Failure implements Exception {
  const Failure({required this.kind, this.debugMessage});
  final FailureKind kind;
  final String? debugMessage;

  @override
  String toString() {
    final detail = debugMessage == null ? '' : ': $debugMessage';
    return '$runtimeType$detail';
  }
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.debugMessage}) : super(kind: FailureKind.network);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.debugMessage})
    : super(kind: FailureKind.notFound);
}

final class StorageFailure extends Failure {
  const StorageFailure({super.debugMessage}) : super(kind: FailureKind.storage);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.debugMessage})
    : super(kind: FailureKind.unexpected);
}
