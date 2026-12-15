import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum SyncStatus { synced, pending, failed }

class QueuedOperation {
  QueuedOperation({
    required this.operationId,
    required this.entityType,
    required this.payload,
    this.status = SyncStatus.pending,
  });

  final String operationId;
  final String entityType;
  final Map<String, dynamic> payload;
  SyncStatus status;

  Map<String, dynamic> toJson() => {
        'operation_id': operationId,
        'entity_type': entityType,
        'payload': payload,
      };
}

class SyncService extends ChangeNotifier {
  SyncService({this.baseUrl = 'http://localhost:8000'});

  final String baseUrl;
  final List<QueuedOperation> _queue = [];
  DateTime? _lastSyncedAt;
  String? _spreadsheetId;
  bool _isSyncing = false;

  List<QueuedOperation> get queue => List.unmodifiable(_queue);
  int get pendingCount =>
      _queue.where((op) => op.status == SyncStatus.pending).length;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get spreadsheetId => _spreadsheetId;
  bool get isSyncing => _isSyncing;

  SyncStatus get overallStatus {
    if (_queue.any((op) => op.status == SyncStatus.failed)) {
      return SyncStatus.failed;
    }
    if (pendingCount > 0) return SyncStatus.pending;
    return SyncStatus.synced;
  }

  void setSpreadsheetId(String id) {
    _spreadsheetId = id;
    notifyListeners();
  }

  void enqueue({
    required String entityType,
    required Map<String, dynamic> payload,
  }) {
    final opId =
        '${entityType}_${DateTime.now().microsecondsSinceEpoch}_${_queue.length}';
    _queue.add(
      QueuedOperation(
        operationId: opId,
        entityType: entityType,
        payload: payload,
      ),
    );
    notifyListeners();
  }

  Future<void> syncNow() async {
    if (_isSyncing || _spreadsheetId == null) return;
    final pending =
        _queue.where((op) => op.status != SyncStatus.synced).toList();
    if (pending.isEmpty) return;

    _isSyncing = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/sync/push'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'spreadsheet_id': _spreadsheetId,
          'operations': pending.map((e) => e.toJson()).toList(),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final syncedIds = Set<String>.from(data['synced_ids'] ?? []);
        final skippedIds = Set<String>.from(data['skipped_duplicates'] ?? []);
        for (final op in pending) {
          if (syncedIds.contains(op.operationId) ||
              skippedIds.contains(op.operationId)) {
            op.status = SyncStatus.synced;
          }
        }
        _lastSyncedAt = DateTime.now();
      } else {
        for (final op in pending) {
          op.status = SyncStatus.failed;
        }
      }
    } catch (_) {
      for (final op in pending) {
        op.status = SyncStatus.failed;
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
