import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/account_profile.dart';
import '../models/detection_result.dart';
import '../models/examination_record.dart';

class ExaminationService {
  ExaminationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> saveFarmerExamination({
    required AccountProfile farmer,
    required DetectionResult result,
  }) async {
    if (farmer.role != AccountRole.petani ||
        farmer.status != AccountStatus.active ||
        result.labelId == null ||
        result.displayName == null ||
        result.confidence == null ||
        result.status == DetectionStatus.error) {
      return;
    }

    final document = _firestore.collection('examinations').doc();
    await document.set({
      'farmerUid': farmer.uid,
      'farmerName': farmer.name,
      'farmerRegion': farmer.region,
      'labelId': result.labelId,
      'displayName': result.displayName,
      'confidence': result.confidence,
      'status': result.status.name,
      'inferenceTimeMs': result.inferenceTimeMs,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ExaminationRecord>> watchAllForActiveExperts() {
    return _firestore
        .collection('examinations')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ExaminationRecord.fromDocument)
              .toList(growable: false),
        );
  }
}
