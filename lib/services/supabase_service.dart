import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  static SupabaseClient? _client;

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  // Initialize Supabase
  static Future<void> initialize() async {
    if (_client != null) return;

    const supabaseUrl = String.fromEnvironment('SUPABASE_URL') ??
        'postgresql://postgres:[YOUR-PASSWORD]@db.ckxskiqzxtsfludlqqbd.supabase.co:5432/postgres';
    const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY') ??
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNreHNraXF6eHRzZmx1ZGxxcWJkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc1OTUxMTEsImV4cCI6MjA3MzE3MTExMX0.hivvLYmP4FLCRfs4FmdEKZUxHCcRmaFgw3qkmdILA3U';

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      debug: kDebugMode,
    );

    _client = Supabase.instance.client;
  }

  // Get Supabase client
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call SupabaseService.initialize() first.');
    }
    return _client!;
  }

  // Get current user
  static User? get currentUser => client.auth.currentUser;

  // Get current session
  static Session? get currentSession => client.auth.currentSession;

  // Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;

  // Sign out
  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // Listen to auth state changes
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  // Database operations
  static Future<List<Map<String, dynamic>>> select({
    required String table,
    String? columns,
    Map<String, dynamic>? match,
    Map<String, dynamic>? not,
    Map<String, dynamic>? range,
    String? order,
    bool? ascending,
    int? limit,
    int? offset,
  }) async {
    dynamic query = client.from(table).select(columns ?? '*');

    if (match != null) {
      for (var entry in match.entries) {
        query = query.eq(entry.key, entry.value);
      }
    }

    if (not != null) {
      for (var entry in not.entries) {
        query = query.neq(entry.key, entry.value);
      }
    }

    if (range != null) {
      query = query.range(range['from'], range['to']);
    }

    if (order != null) {
      query = query.order(order, ascending: ascending ?? true);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    if (offset != null) {
      query = query.range(offset, offset + (limit ?? 1000) - 1);
    }

    final response = await query;
    return response;
  }

  static Future<PostgrestResponse> insert({
    required String table,
    required Map<String, dynamic> data,
    bool upsert = false,
  }) async {
    var query = client.from(table);

    if (upsert) {
      return await query.upsert(data);
    } else {
      return await query.insert(data);
    }
  }

  static Future<PostgrestResponse> update({
    required String table,
    required Map<String, dynamic> data,
    Map<String, dynamic>? match,
  }) async {
    var query = client.from(table).update(data);

    if (match != null) {
      for (var entry in match.entries) {
        query = query.eq(entry.key, entry.value);
      }
    }

    return await query;
  }

  static Future<PostgrestResponse> delete({
    required String table,
    Map<String, dynamic>? match,
  }) async {
    var query = client.from(table).delete();

    if (match != null) {
      for (var entry in match.entries) {
        query = query.eq(entry.key, entry.value);
      }
    }

    return await query;
  }

  // File storage operations
  static Future<String> uploadFile({
    required String bucket,
    required String path,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final response = await client.storage.from(bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: true,
      ),
    );
    return response;
  }

  static Future<Uint8List> downloadFile({
    required String bucket,
    required String path,
  }) async {
    final response = await client.storage.from(bucket).download(path);
    return response;
  }

  static Future<void> deleteFile({
    required String bucket,
    required String path,
  }) async {
    await client.storage.from(bucket).remove([path]);
  }

  // Utility methods
  static String getPublicUrl({
    required String bucket,
    required String path,
  }) {
    return client.storage.from(bucket).getPublicUrl(path);
  }
}

