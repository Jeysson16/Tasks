import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../offline/offline_service.dart';
import '../../../services/messaging_service.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthLoading extends AuthState {}

class Unauthenticated extends AuthState {}

class Authenticated extends AuthState {
  final User user;
  Authenticated(this.user);
  @override
  List<Object?> get props => [user.id];
}

class AuthCubit extends Cubit<AuthState> with ChangeNotifier {
  AuthCubit() : super(AuthLoading()) {
    final session = Supabase.instance.client.auth.currentSession;
    if (session?.user != null) {
      emit(Authenticated(session!.user));
    } else {
      emit(Unauthenticated());
    }
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;
      if (event == AuthChangeEvent.signedIn && session?.user != null) {
        emit(Authenticated(session!.user));
        MessagingService()
            .requestPermission()
            .then((_) => MessagingService().registerDeviceToken());
        OfflineService().sync();
      } else if (event == AuthChangeEvent.signedOut) {
        emit(Unauthenticated());
      }
      notifyListeners();
    });
  }

  Future<void> signInEmail(String email, String password) async {
    emit(AuthLoading());
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);
    } catch (_) {
      emit(Unauthenticated());
      rethrow;
    }
  }

  Future<void> signUpEmail({
    required String email,
    required String password,
    required String name,
    File? imageFile,
  }) async {
    emit(AuthLoading());
    try {
      String? avatarUrl;
      if (imageFile != null) {
        try {
          final fileExt = imageFile.path.split('.').last;
          final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
          await Supabase.instance.client.storage
              .from('avatars')
              .upload(fileName, imageFile);
          avatarUrl = Supabase.instance.client.storage
              .from('avatars')
              .getPublicUrl(fileName);
        } catch (e) {
          debugPrint('Error uploading avatar: $e');
        }
      }

      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
        },
      );

      if (response.session == null) {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(Unauthenticated());
      rethrow;
    }
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
  }
}
