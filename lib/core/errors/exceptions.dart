import 'package:equatable/equatable.dart';

// Base Exception Class
abstract class Failure extends Equatable {
  final String message;
  final String? code;
  
  const Failure(this.message, {this.code});
  
  @override
  List<Object?> get props => [message, code];
}

// Server Failures
class ServerFailure extends Failure {
  const ServerFailure(String message, {String? code}) : super(message, code: code);
}

// Network Failures
class NetworkFailure extends Failure {
  const NetworkFailure(String message, {String? code}) : super(message, code: code);
}

// Authentication Failures
class AuthenticationFailure extends Failure {
  const AuthenticationFailure(String message, {String? code}) : super(message, code: code);
}

// Validation Failures
class ValidationFailure extends Failure {
  const ValidationFailure(String message, {String? code}) : super(message, code: code);
}

// Cache Failures
class CacheFailure extends Failure {
  const CacheFailure(String message, {String? code}) : super(message, code: code);
}

// License Failures
class LicenseFailure extends Failure {
  const LicenseFailure(String message, {String? code}) : super(message, code: code);
}

// Permission Failures
class PermissionFailure extends Failure {
  const PermissionFailure(String message, {String? code}) : super(message, code: code);
}

// Device Binding Failures
class DeviceBindingFailure extends Failure {
  const DeviceBindingFailure(String message, {String? code}) : super(message, code: code);
}

// Unknown Failures
class UnknownFailure extends Failure {
  const UnknownFailure(String message, {String? code}) : super(message, code: code);
}
