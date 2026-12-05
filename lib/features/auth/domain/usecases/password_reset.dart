import 'package:three_bhai/core/usecase/usecase.dart';
import 'package:three_bhai/features/auth/domain/repositories/auth_repository.dart';

class SendPasswordResetEmail implements UseCase<void, String> {
  const SendPasswordResetEmail(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(String email) =>
      _repository.sendPasswordResetEmail(email: email);
}

class UpdatePassword implements UseCase<void, String> {
  const UpdatePassword(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(String password) =>
      _repository.updatePassword(password: password);
}
