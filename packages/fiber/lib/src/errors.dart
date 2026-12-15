import 'package:fiber_native/fiber_native.dart' show FiberFfiStatus;

sealed class FiberException implements Exception {
  const FiberException(this.message);
  final String message;
}

/// Throw when a call into the native library returned a non-OK status.
final class FiberNativeException extends FiberException {
  const FiberNativeException(this.status, String message) : super(message);
  final FiberFfiStatus status;

  @override
  String toString() => 'FiberNativeException(${status.name}): $message';
}

/// Thrown when a call isn't allowed in the node's current state.
final class FiberStateException extends FiberException {
  const FiberStateException(super.message);

  @override
  String toString() => 'FiberStateException: $message';
}
