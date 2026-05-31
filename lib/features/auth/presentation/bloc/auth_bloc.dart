import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>(_handleAuthRequest);
    on<RegisterRequested>(_handleAuthRequest);
  }

  Future<void> _handleAuthRequest(AuthEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(milliseconds: 800));
    final email = event is LoginRequested ? event.email : (event as RegisterRequested).email;
    final password = event is LoginRequested ? event.password : (event as RegisterRequested).password;

    if (email.contains('@') && password.length >= 6) {
      emit(AuthSuccess());
    } else {
      emit(const AuthFailure(message: 'Masukkan email dan password yang valid.'));
    }
  }
}
