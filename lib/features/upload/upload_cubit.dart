import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/repositories/storage_repository.dart';

sealed class UploadState {
  const UploadState();
}

final class UploadInitial extends UploadState {
  const UploadInitial();
}

final class UploadInProgress extends UploadState {
  const UploadInProgress();
}

final class UploadSuccess extends UploadState {
  const UploadSuccess(this.url);

  /// Public URL in Supabase Storage.
  final String url;
}

final class UploadFailure extends UploadState {
  const UploadFailure(this.message);
  final String message;
}

/// Picks an image (gallery / camera) and uploads it to cloud storage.
class UploadCubit extends Cubit<UploadState> {
  UploadCubit(
    this._storage, {
    required this.folder,
    required this.ownerId,
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker(),
       super(const UploadInitial());

  final StorageRepository _storage;
  final ImagePicker _picker;
  final StorageFolder folder;
  final String ownerId;

  Future<void> pickAndUpload(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (file == null) return; // user cancelled
    emit(const UploadInProgress());
    try {
      final bytes = await file.readAsBytes();
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      final url = await _storage.uploadImage(
        folder: folder,
        ownerId: ownerId,
        bytes: bytes,
        extension: ext,
      );
      emit(UploadSuccess(url));
    } catch (e) {
      emit(UploadFailure('Upload failed: $e'));
    }
  }

  void reset() => emit(const UploadInitial());
}
