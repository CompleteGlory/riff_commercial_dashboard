import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/networks/dio_factory.dart';
import '../../data/models/store_manager.dart';
import '../../data/repos/auth_repo.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo;
  AuthCubit(this._repo) : super(const AuthInitial());

  Future<void> logIn(String email, String password) async {
    emit(const AuthLoading());
    try {
      final r = await _repo.logIn(email: email, password: password);
      await _persist(r.accessToken, r.storeManager);
      emit(AuthSuccess(r.storeManager));
    } catch (e) { emit(AuthFailure(_msg(e))); }
  }

  Future<void> signUp(String email, String password, String storeName) async {
    emit(const AuthLoading());
    try {
      final r = await _repo.signUp(email: email, password: password, storeName: storeName);
      await _persist(r.accessToken, r.storeManager);
      emit(AuthSuccess(r.storeManager));
    } catch (e) { emit(AuthFailure(_msg(e))); }
  }

  Future<void> _persist(String token, StoreManager manager) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('commercial_token', token);
    await prefs.setString('commercial_store_name', manager.storeName);
    DioFactory.setToken(token);
  }

  String _msg(Object e) => e.toString().replaceFirst('Exception: ', '');
}
