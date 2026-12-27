import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/weighing_ticket.dart';
import '../models/weight_entry.dart';
import '../services/sample_data.dart';
import '../services/storage_service.dart';

class LedgerController extends ChangeNotifier {
  LedgerController({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  List<WeighingTicket> _tickets = [];
  AppSettings _settings = const AppSettings();
  bool _isLoading = true;
  int _idCounter = 0;

  List<WeighingTicket> get tickets => List.unmodifiable(_tickets);
  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  Future<void> initialize({bool seedSampleIfFirstRun = true}) async {
    _isLoading = true;
    notifyListeners();

    _settings = await _storage.loadSettings();
    final loaded = await _storage.loadTickets();
    final alreadySeeded = await _storage.hasSeededInitialData();

    if (loaded.isEmpty && !alreadySeeded && seedSampleIfFirstRun) {
      _tickets = SampleDataGenerator.generate();
      _sortTickets();
      await _storage.saveTickets(_tickets);
      await _storage.markSeededInitialData();
    } else {
      _tickets = loaded;
      _sortTickets();
    }

    _isLoading = false;
    notifyListeners();
  }

  WeighingTicket? getById(String id) {
    for (final ticket in _tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  Future<WeighingTicket> createTicket({
    String customerName = 'Khách lẻ',
    String customerPhone = '',
    String? itemName,
    int unitPrice = 0,
    TareMode? tareMode,
    double? tarePerBag,
    double fixedTare = 0.0,
    double impurityPercent = 0.0,
    String note = '',
  }) async {
    final now = DateTime.now();
    final ticket = WeighingTicket(
      id: _nextId('tk'),
      code: _generateCode(now),
      customerName: customerName.trim().isEmpty
          ? 'Khách lẻ'
          : customerName.trim(),
      customerPhone: customerPhone.trim(),
      itemName: (itemName ?? '').trim().isEmpty
          ? (_settings.quickItems.isNotEmpty
                ? _settings.quickItems.first
                : 'Hàng hóa')
          : itemName!.trim(),
      unitPrice: unitPrice,
      tareMode: tareMode ?? _settings.defaultTareMode,
      tarePerBag: tarePerBag ?? _settings.defaultTarePerBag,
      fixedTare: fixedTare,
      impurityPercent: impurityPercent,
      note: note.trim(),
      status: TicketStatus.draft,
      createdAt: now,
      updatedAt: now,
    );

    _tickets.insert(0, ticket);
    _sortTickets();
    notifyListeners();
    await _storage.saveTickets(_tickets);
    return ticket;
  }

  Future<void> updateTicket(WeighingTicket updated) async {
    final stamped = updated.copyWith(updatedAt: DateTime.now());
    final index = _tickets.indexWhere((t) => t.id == updated.id);
    if (index == -1) {
      _tickets.insert(0, stamped);
    } else {
      _tickets[index] = stamped;
    }
    _sortTickets();
    notifyListeners();
    await _storage.saveTickets(_tickets);
  }

  Future<void> deleteTicket(String ticketId) async {
    _tickets.removeWhere((t) => t.id == ticketId);
    notifyListeners();
    await _storage.saveTickets(_tickets);
  }

  Future<WeighingTicket?> duplicateTicket(String ticketId) async {
    final original = getById(ticketId);
    if (original == null) return null;
    final now = DateTime.now();
    final copy = original.copyWith(
      id: _nextId('tk'),
      code: _generateCode(now),
      entries: const [],
      depositAmount: 0,
      status: TicketStatus.draft,
      createdAt: now,
      updatedAt: now,
    );
    _tickets.insert(0, copy);
    _sortTickets();
    notifyListeners();
    await _storage.saveTickets(_tickets);
    return copy;
  }

  Future<WeighingTicket?> addWeightEntry(
    String ticketId, {
    required double grossWeight,
    double tareWeight = 0.0,
    int bagCount = 1,
    String note = '',
  }) async {
    final ticket = getById(ticketId);
    if (ticket == null) return null;

    final entry = WeightEntry(
      id: _nextId('we'),
      grossWeight: grossWeight,
      tareWeight: tareWeight,
      bagCount: bagCount < 1 ? 1 : bagCount,
      note: note,
      recordedAt: DateTime.now(),
    );

    final updated = ticket.copyWith(
      entries: [...ticket.entries, entry],
      updatedAt: DateTime.now(),
    );
    await updateTicket(updated);
    return updated;
  }

  Future<WeighingTicket?> updateWeightEntry(
    String ticketId,
    WeightEntry updatedEntry,
  ) async {
    final ticket = getById(ticketId);
    if (ticket == null) return null;
    final nextEntries = ticket.entries
        .map((e) => e.id == updatedEntry.id ? updatedEntry : e)
        .toList();
    final updated = ticket.copyWith(
      entries: nextEntries,
      updatedAt: DateTime.now(),
    );
    await updateTicket(updated);
    return updated;
  }

  Future<WeighingTicket?> removeWeightEntry(
    String ticketId,
    String entryId,
  ) async {
    final ticket = getById(ticketId);
    if (ticket == null) return null;
    final nextEntries = ticket.entries.where((e) => e.id != entryId).toList();
    final updated = ticket.copyWith(
      entries: nextEntries,
      updatedAt: DateTime.now(),
    );
    await updateTicket(updated);
    return updated;
  }

  Future<WeighingTicket?> undoLastEntry(String ticketId) async {
    final ticket = getById(ticketId);
    if (ticket == null || ticket.entries.isEmpty) return ticket;
    final nextEntries = List<WeightEntry>.from(ticket.entries)..removeLast();
    final updated = ticket.copyWith(
      entries: nextEntries,
      updatedAt: DateTime.now(),
    );
    await updateTicket(updated);
    return updated;
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> loadSampleData() async {
    final samples = SampleDataGenerator.generate();
    final existingIds = _tickets.map((t) => t.id).toSet();
    for (final sample in samples) {
      if (!existingIds.contains(sample.id)) {
        _tickets.add(sample);
      }
    }
    _sortTickets();
    notifyListeners();
    await _storage.saveTickets(_tickets);
  }

  Future<void> clearAllTickets() async {
    _tickets = [];
    notifyListeners();
    await _storage.saveTickets(_tickets);
  }

  String exportBackupJson() {
    return _storage.encodeBackup(tickets: _tickets, settings: _settings);
  }

  Future<int> importBackupJson(String rawJson) async {
    final parsed = _storage.decodeBackup(rawJson);
    _tickets = parsed.tickets;
    _sortTickets();
    if (parsed.settings != null) {
      _settings = parsed.settings!;
      await _storage.saveSettings(_settings);
    }
    notifyListeners();
    await _storage.saveTickets(_tickets);
    return _tickets.length;
  }

  String _nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  String _generateCode(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = (dt.year % 100).toString().padLeft(2, '0');
    final prefix = 'PC-$d$m$y-';
    final todayCount = _tickets
        .where((t) => t.code.startsWith(prefix))
        .length;
    return '$prefix${(todayCount + 1).toString().padLeft(3, '0')}';
  }

  void _sortTickets() {
    _tickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
