import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Folders inside the `media` bucket (allowed by Storage Policies).
enum StorageFolder { receipts, avatars }

/// Contract for the cloud file storage.
abstract interface class StorageRepository {
  /// Uploads [bytes] and returns a public URL of the file.
  Future<String> uploadImage({
    required StorageFolder folder,
    required String ownerId,
    required Uint8List bytes,
    required String extension,
  });

  /// Deletes a file by its public URL (no-op for foreign URLs).
  Future<void> deleteByUrl(String url);
}

/// Supabase Storage implementation (public bucket `media`).
class SupabaseStorageRepository implements StorageRepository {
  SupabaseStorageRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  StorageFileApi get _bucket => _client.storage.from(SupabaseConfig.bucket);

  static String _contentType(String ext) => switch (ext.toLowerCase()) {
    'png' => 'image/png',
    'heic' => 'image/heic',
    'webp' => 'image/webp',
    _ => 'image/jpeg',
  };

  @override
  Future<String> uploadImage({
    required StorageFolder folder,
    required String ownerId,
    required Uint8List bytes,
    required String extension,
  }) async {
    // e.g. receipts/<firebaseUid>/1732870000000.jpg
    final path =
        '${folder.name}/$ownerId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await _bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: _contentType(extension)),
    );
    return _bucket.getPublicUrl(path);
  }

  @override
  Future<void> deleteByUrl(String url) async {
    final marker = '/object/public/${SupabaseConfig.bucket}/';
    final index = url.indexOf(marker);
    if (index == -1) return;
    await _bucket.remove([url.substring(index + marker.length)]);
  }
}
