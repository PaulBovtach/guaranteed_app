import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/app_user.dart';

import 'package:image_picker/image_picker.dart';

import '../../../core/repositories/auth_repository.dart';
import '../../../core/repositories/storage_repository.dart';
import '../../../core/repositories/user_repository.dart';

enum ProfileStatus { initial, loading, ready, saving, failure }

class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.message,
  });

  final ProfileStatus status;
  final AppUser? user;

  /// One-shot message for a SnackBar (success or error).
  final String? message;

  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    String? message,
  }) => ProfileState(
    status: status ?? this.status,
    user: user ?? this.user,
    message: message,
  );
}

/// Loads and edits the user profile (name, photo).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._repository, {
    AppUser? initialUser,
    this._storage,
    this._users,
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker(),
       super(ProfileState(user: initialUser));

  final AuthRepository _repository;
  final StorageRepository? _storage;
  final UserRepository? _users;
  final ImagePicker _picker;

  /// Picks a photo, uploads it to Supabase Storage (`avatars/{uid}/...`)
  /// and saves the public URL in Firebase Auth and users/{uid}.
  Future<void> uploadPhoto(ImageSource source) async {
    final user = state.user;
    final storage = _storage;
    if (user == null || storage == null) return;
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (file == null) return;
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      final url = await storage.uploadImage(
        folder: StorageFolder.avatars,
        ownerId: user.id,
        bytes: await file.readAsBytes(),
        extension: ext,
      );
      await updatePhoto(url);
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          message: 'Failed to upload photo: $e',
        ),
      );
    }
  }

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final user = _repository.currentUser ?? state.user;
    if (user == null) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          message: 'User not found',
        ),
      );
      return;
    }
    emit(state.copyWith(status: ProfileStatus.ready, user: user));
  }

  Future<void> updateName(String name) async {
    final user = state.user;
    if (user == null || name.trim() == user.name) return;
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await _repository.updateDisplayName(name);
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: user.copyWith(name: name.trim()),
          message: 'Name updated successfully!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          message: 'Failed to update name: $e',
        ),
      );
    }
  }

  Future<void> updatePhoto(String url) async {
    final user = state.user;
    if (user == null) return;
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await _repository.updatePhotoURL(url);
      await _users?.updatePhotoUrl(user.id, url);
      emit(
        state.copyWith(
          status: ProfileStatus.ready,
          user: user.copyWith(photoURL: url),
          message: 'Profile photo updated!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          message: 'Failed to update photo: $e',
        ),
      );
    }
  }
}
