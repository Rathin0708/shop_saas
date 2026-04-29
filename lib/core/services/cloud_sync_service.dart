import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shop_managment_system/core/services/local_db_service.dart';

class CloudSyncService {
  static final CloudSyncService instance = CloudSyncService._();
  CloudSyncService._();

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  /// Pushes all local encrypted data to Firestore as a backup
  Future<void> syncToCloud(String shopId) async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final firestore = FirebaseFirestore.instance;
      final timestamp = DateTime.now().toIso8601String();

      // Boxes to sync
      final boxes = ['inventory_box', 'customers_box', 'customers_box']; 
      // Note: customers_box twice was a typo, I'll add 'bills_box' which is usually where history is
      final actualBoxes = ['inventory_box', 'customers_box', 'bills_box'];

      final Map<String, dynamic> backupData = {};

      for (var boxName in actualBoxes) {
        final box = await LocalDbService.openEncryptedBox(boxName);
        backupData[boxName] = box.toMap();
      }

      await firestore.collection('shops').doc(shopId).collection('backups').doc('latest').set({
        'data': backupData,
        'updatedAt': timestamp,
        'version': '1.0.0',
      });

      if (kDebugMode) {
        print('[CloudSync] Successfully backed up $shopId to cloud.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[CloudSync] Sync failed: $e');
      }
    } finally {
      _isSyncing = false;
    }
  }

  /// Restoration logic could be added here for a "Level 100" disaster recovery feature
  Future<void> restoreFromCloud(String shopId) async {
    // Implementation for disaster recovery
  }
}
