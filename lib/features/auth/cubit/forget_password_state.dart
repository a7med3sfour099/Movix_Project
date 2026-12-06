import 'package:movixapp/core/network/firebase_error_handler.dart';

abstract class ForgetPasswordState {}

class ForgetPasswordInitial extends ForgetPasswordState {}

class ForgetPasswordLoading extends ForgetPasswordState {}

class ForgetPasswordSuccess extends ForgetPasswordState {}

class ForgetPasswordFailure extends ForgetPasswordState {
  final AuthError message;

  ForgetPasswordFailure(this.message);
}

/// Reset password

class ResetPasswordLoading extends ForgetPasswordState {}

class ResetPasswordSuccess extends ForgetPasswordState {}

class ResetPasswordFailure extends ForgetPasswordState {
  final AuthError message;

  ResetPasswordFailure(this.message);
}

class ResetPasswordTyping extends ForgetPasswordState {
  ResetPasswordTyping();
}