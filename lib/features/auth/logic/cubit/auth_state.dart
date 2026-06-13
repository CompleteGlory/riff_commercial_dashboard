import '../../data/models/store_manager.dart';

abstract class AuthState { const AuthState(); }

class AuthInitial  extends AuthState { const AuthInitial(); }
class AuthLoading  extends AuthState { const AuthLoading(); }
class AuthSuccess  extends AuthState {
  final StoreManager manager;
  const AuthSuccess(this.manager);
}
class AuthFailure  extends AuthState {
  final String message;
  const AuthFailure(this.message);
}
