import 'package:movixapp/core/network/firebase_error_handler.dart';

abstract class ChangePasswordState {}

class ChangePasswordInitial extends ChangePasswordState {}

class ChangePasswordLoading extends ChangePasswordState {}

class ChangePasswordSuccess extends ChangePasswordState {}

class ChangePasswordFailure extends ChangePasswordState {
  final AuthError message;
  ChangePasswordFailure(this.message);
}

class ChangePasswordTyping extends ChangePasswordState {
  ChangePasswordTyping();
}