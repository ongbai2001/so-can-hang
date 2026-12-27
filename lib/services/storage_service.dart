import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/weighing_ticket.dart';

class StorageService {
  StorageService([this._prefs]);

  static const String _ticketsKey = 'so_can_hang_tickets_v1';
  static const String _settingsKey = 'so_can_hang_settings_v1';
  static const String _seededKey = 'so_can_hang_seeded_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<bool> hasSeededInitialData() async {
    final prefs = await _instance();
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> markSeededInitialData() async {
    final prefs = await _instance();
    await prefs.setBool(_seededKey, true);
  }

  Future<List<WeighingTicket>> loadTickets() async {
    final prefs = await _instance();
    final raw = prefs.getString(_ticketsKey);
    if (raw == null || raw.trim().isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(WeighingTicket.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTickets(List<WeighingTicket> tickets) async {
    final prefs = await _instance();
    final encoded = jsonEncode(tickets.map((t) => t.toJson()).toList());
    await prefs.setString(_ticketsKey, encoded);
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _instance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.trim().isEmpty) {
      return const AppSettings();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const AppSettings();
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  String encodeBackup({
    required List<WeighingTicket> tickets,
    required AppSettings settings,
  }) {
    return const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'tickets': tickets.map((t) => t.toJson()).toList(),
    });
  }

  ({List<WeighingTicket> tickets, AppSettings? settings}) decodeBackup(
    String rawJson,
  ) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Định dạng sao lưu không hợp lệ.');
    }
    final rawTickets = decoded['tickets'];
    if (rawTickets is! List) {
      throw const FormatException('Thiếu danh sách phiếu cân trong bản sao lưu.');
    }
    final tickets = rawTickets
        .whereType<Map<String, dynamic>>()
        .map(WeighingTicket.fromJson)
        .toList();
    final rawSettings = decoded['settings'];
    final settings = rawSettings is Map<String, dynamic>
        ? AppSettings.fromJson(rawSettings)
        : null;
    return (tickets: tickets, settings: settings);
  }
}
