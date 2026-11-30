import 'package:cloud_firestore/cloud_firestore.dart';

class ExaminationRecord {
  const ExaminationRecord({
    required this.id,
    required this.farmerUid,
    required this.farmerName,
    required this.farmerRegion,
    required this.labelId,
    required this.displayName,
    required this.confidence,
    required this.status,
    required this.inferenceTimeMs,
    this.createdAt,
  });

  final String id;
  final String farmerUid;
  final String farmerName;
  final String farmerRegion;
  final String labelId;
  final String displayName;
  final double confidence;
  final String status;
  final int inferenceTimeMs;
  final DateTime? createdAt;

  factory ExaminationRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final timestamp = data['createdAt'];
    return ExaminationRecord(
      id: document.id,
      farmerUid: data['farmerUid'] as String? ?? '',
      farmerName: data['farmerName'] as String? ?? 'Petani',
      farmerRegion: data['farmerRegion'] as String? ?? '',
      labelId: data['labelId'] as String? ?? 'uncertain',
      displayName: data['displayName'] as String? ?? 'Hasil belum diketahui',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0,
      status: data['status'] as String? ?? 'uncertain',
      inferenceTimeMs: data['inferenceTimeMs'] as int? ?? 0,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}
