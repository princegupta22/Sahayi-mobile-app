import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;
import '../config/supabase_config.dart';
import '../models/worker.dart';

/// A work photo in the listing form: already uploaded (url) or newly picked.
class ListingPhoto {
  final String? url;
  final XFile? file;
  const ListingPhoto.remote(String this.url) : file = null;
  const ListingPhoto.local(XFile this.file) : url = null;
}

class WorkerDirectory extends ChangeNotifier {
  /// Every column except phone, which only worker_phone() hands out.
  static const _columns =
      'id, user_id, name, category_en, category_ml, city, '
      'country, experience_years, about, rating, rating_count, photo_url, work_photo_urls, '
      'is_available, custom_service, phone_public, allow_messages';

  List<Worker> _workers = [];
  Worker? _myListing;
  bool _loading = false;
  Object? _error;

  List<Worker> get workers => List.unmodifiable(_workers);
  Worker? get myListing => _myListing;

  /// The listing of this user, or null if they are not a worker.
  Worker? byUserId(String userId) =>
      _workers.where((w) => w.userId == userId).firstOrNull;
  bool get loading => _loading;
  Object? get error => _error;

  /// Number of listed workers per subcategory (keyed by English name).
  Map<String, int> get countsByCategory {
    final m = <String, int>{};
    for (final w in _workers) {
      m[w.categoryEn] = (m[w.categoryEn] ?? 0) + 1;
    }
    return m;
  }

  /// Worker count per city (case-insensitive), busiest city first.
  Map<String, int> get countsByCity {
    final counts = <String, int>{};
    final names = <String, String>{};
    for (final w in _workers) {
      final city = w.city.trim();
      if (city.isEmpty) continue;
      final key = city.toLowerCase();
      names.putIfAbsent(key, () => city);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final keys = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return {for (final k in keys) names[k]!: counts[k]!};
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final rows = await supabase
          .from('workers')
          .select(_columns)
          .order('created_at', ascending: false);
      _workers = rows.map<Worker>(Worker.fromMap).toList();
      final uid = supabase.auth.currentUser?.id;
      final mine = rows.where((r) => r['user_id'] == uid).firstOrNull;
      // The edit form needs my own number back.
      _myListing = mine == null
          ? null
          : Worker.fromMap({
              ...mine,
              'phone': await supabase.rpc(
                'worker_phone',
                params: {'wid': mine['id']},
              ),
            });
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _workers = [];
    _myListing = null;
    _error = null;
    notifyListeners();
  }

  /// Creates or updates the signed-in user's single listing.
  Future<void> saveListing({
    required String name,
    required String categoryEn,
    required String categoryMl,
    required String city,
    required String country,
    required int experienceYears,
    required String about,
    required String phone,
    String customService = '',
    XFile? newProfilePhoto,
    required List<ListingPhoto> workPhotos,
  }) async {
    final uid = supabase.auth.currentUser!.id;

    var photoUrl = _myListing?.photoUrl;
    if (newProfilePhoto != null) {
      photoUrl = await _upload('avatars', uid, newProfilePhoto);
    }

    final workUrls = <String>[];
    for (final p in workPhotos) {
      workUrls.add(p.url ?? await _upload('work-photos', uid, p.file!));
    }

    final data = {
      'name': name,
      'category_en': categoryEn,
      'category_ml': categoryMl,
      'city': city,
      'country': country,
      'experience_years': experienceYears,
      'about': about,
      'phone': phone,
      'custom_service': customService,
      'photo_url': photoUrl,
      'work_photo_urls': workUrls,
    };

    if (_myListing == null) {
      await supabase.from('workers').insert({...data, 'user_id': uid});
    } else {
      await supabase.from('workers').update(data).eq('user_id', uid);
    }

    // Keep the profile (used by chat) in sync with the listing.
    await supabase
        .from('profiles')
        .update({'name': name, 'avatar_url': photoUrl})
        .eq('id', uid);

    await load();
  }

  /// Shows the signed-in worker as Available or Booked to everyone else.
  Future<void> setAvailable(bool available) async {
    final mine = _myListing;
    if (mine == null) return;
    final rows = await supabase
        .from('workers')
        .update({'is_available': available})
        .eq('id', mine.id)
        .select('is_available');
    // RLS skips rows it won't let you change without raising an error.
    if (rows.isEmpty) throw StateError('availability_not_saved');
    _myListing = mine.copyWith(isAvailable: available);
    _workers = [for (final w in _workers) w.id == mine.id ? _myListing! : w];
    notifyListeners();
  }

  /// Who may see the number ("Only me" / "Public") and whether the worker
  /// accepts new messages. Either can be left null to keep its current value.
  Future<void> setContactPrefs({bool? phonePublic, bool? allowMessages}) async {
    final mine = _myListing;
    if (mine == null) return;
    final rows = await supabase
        .from('workers')
        .update({
          'phone_public': ?phonePublic,
          'allow_messages': ?allowMessages,
        })
        .eq('id', mine.id)
        .select('phone_public, allow_messages');
    if (rows.isEmpty) throw StateError('contact_prefs_not_saved');
    _myListing = mine.copyWith(
      phonePublic: rows.first['phone_public'] as bool,
      allowMessages: rows.first['allow_messages'] as bool,
    );
    _workers = [for (final w in _workers) w.id == mine.id ? _myListing! : w];
    notifyListeners();
  }

  Future<String> _upload(String bucket, String uid, XFile file) async {
    final Uint8List bytes = await file.readAsBytes();
    var ext = file.path.split('.').last.toLowerCase();
    if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(ext)) ext = 'jpg';
    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    final path = '$uid/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await supabase.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: contentType),
        );
    return supabase.storage.from(bucket).getPublicUrl(path);
  }
}
