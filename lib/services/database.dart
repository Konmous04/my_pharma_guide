import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_pharma_guide/models/medicines.dart';

class DatabaseService {
  final String? uid;
  DatabaseService({this.uid});

  // collection reference
  final CollectionReference medCollection = FirebaseFirestore.instance.collection('medicines');
  final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');

  // δημιουργία/ενημέρωση εγγράφου χρήστη
  Future<void> updateUserData(String username, String email) async{
    return await userCollection.doc(uid).set({
      'username': username,
      'email': email,
    }, SetOptions(merge: true));
  }

  // medicines list from snapshot
  List<Medicines> _medListFromSnapshot(QuerySnapshot snapshot){
    return snapshot.docs.map((doc){
      return Medicines(
        id: doc.id,
        name: doc.get('name') ?? '',
        dosage: doc.get('dosage') ?? '',
        activeSubstance: doc.get('activeSubstance') ?? '',
        description: doc.get('description') ?? '',
        imageURL: doc.get('imageURL') ?? ''
      );
    }).toList();
  }

  // get medicines stream
  Stream<List<Medicines>> get medicines {
    return medCollection.snapshots()
      .map(_medListFromSnapshot);
  }

  // save/delete medicines from personal list
  Future<void> saveDeleteMedicine({
    required String medId,
    required String name,
    required String dosage,
    required String activeSubstance,
    required String description,
    required String imageURL,
    required bool isAnon
  }) async{
    if (uid==null || isAnon) return;

    final docRef = userCollection.doc(uid).collection('savedMedicines').doc(medId);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      await docRef.delete();
    } else{
      await docRef.set({
        'name': name,
        'dosage': dosage,
        'imageURL': imageURL,
        'description': description,
        'activeSubstance': activeSubstance,
      });
    }
  }

  //Stream με τα Ids των αποθηκευμένων φαρμάκων του χρήστη
  Stream<List<String>> get savedMedicineIds {
    if (uid==null) return Stream.value([]);

    return userCollection.doc(uid).collection('savedMedicines').snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  //Stream με τα πλήρη στοιχεία Medicines που έχει αποθηκεύσει ο χρήστης
  Stream<List<Medicines>> get savedMedicines {
    return savedMedicineIds.asyncMap((savedIds) async{
      if (savedIds.isEmpty) return <Medicines>[];

      final snapshot = await medCollection.get();
      final allMeds = _medListFromSnapshot(snapshot);
      return allMeds.where((med) => savedIds.contains(med.id)).toList();
    });
  }
}