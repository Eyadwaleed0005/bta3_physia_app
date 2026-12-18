import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/grade_model.dart';
import 'grades_remote_data_source.dart';

class FirebaseGradesRemoteDataSource implements GradesRemoteDataSource {
  const FirebaseGradesRemoteDataSource({required FirebaseFirestore firestore})
    : _firestore = firestore;

  final FirebaseFirestore _firestore;

  static const _displayOrderField = 'displayOrder';

  CollectionReference<Map<String, dynamic>> get _grades =>
      _firestore.collection(FirestoreCollections.grades);

  @override
  Future<List<GradeModel>> getGrades() async {
    final snapshot = await _grades.get();
    return _mapGrades(snapshot);
  }

  @override
  Stream<List<GradeModel>> streamGrades() {
    return _grades.snapshots().map(_mapGrades);
  }

  List<GradeModel> _mapGrades(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final availableGrades = snapshot.docs.where((document) {
      final data = document.data();
      final isDeleting = data[FirestoreFields.isDeleting];
      final isActive = data[FirestoreFields.isActive];

      return isDeleting != true &&
          (isActive == true ||
              (!data.containsKey(FirestoreFields.isActive) &&
                  isDeleting == false));
    }).toList();

    availableGrades.sort((first, second) {
      final firstOrder = first.data()[_displayOrderField];
      final secondOrder = second.data()[_displayOrderField];

      if (firstOrder is int && secondOrder is int) {
        final order = firstOrder.compareTo(secondOrder);
        if (order != 0) return order;
      } else if (firstOrder is int || secondOrder is int) {
        return firstOrder is int ? -1 : 1;
      }

      return first.id.compareTo(second.id);
    });

    return availableGrades.map((document) {
      return GradeModel.fromMap(documentId: document.id, map: document.data());
    }).toList();
  }
}
