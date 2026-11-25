import 'package:flutter/material.dart';
import 'package:my_pharma_guide/models/medicines.dart';
import 'package:my_pharma_guide/models/my_user.dart';
import 'package:my_pharma_guide/shared/med_tile.dart';
import 'package:my_pharma_guide/services/database.dart';
import 'package:my_pharma_guide/shared/loading.dart';
import 'package:provider/provider.dart';

class Saved extends StatefulWidget {
  const Saved({super.key});

  @override
  State<Saved> createState() => _SavedState();
}

class _SavedState extends State<Saved> {
  String? _currentUid;
  Stream<List<Medicines>>? _savedMedsStream;

  @override
  void didChangeDependencies(){
    super.didChangeDependencies();
    final user = Provider.of<MyUser?>(context);
    final newUid = (user==null || user.isAnonymous) ? null : user.uid;

    if (newUid != _currentUid) {
      _currentUid = newUid;
      _savedMedsStream = newUid!=null ? DatabaseService(uid: newUid).savedMedicines : null;
    }
  }


  @override
  Widget build(BuildContext context) {

    final user = Provider.of<MyUser?>(context);
    final bool isAnon = user?.isAnonymous ?? true;

    if (isAnon || _currentUid==null || _savedMedsStream==null){
      return const Center(
        child: Text('Πρέπει να συνδεθείτε για να αποθηκεύσετε φάρμακα.'),
      );
    }

    return StreamBuilder<List<Medicines>>(
      stream: _savedMedsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState==ConnectionState.waiting && !snapshot.hasData) {
          return const Loading();
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text('Κάτι πήγε στραβα.'),
          );
        }

        final savedMeds = snapshot.data ?? [];

        if (savedMeds.isEmpty) {
          return const Center(
            child: Text('Δεν υπάρχουν αποθηκευμένα φάρμακα.'),
          );
        }

        return ListView.builder(
          itemCount: savedMeds.length,
          itemBuilder: (context, index) {
            return MedTile(med: savedMeds[index], key: ValueKey(savedMeds[index].id),);
          }
        );
      }
    );
  }
}
