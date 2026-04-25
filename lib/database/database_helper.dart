import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseHelper {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Register User (Customer) ──
  Future<String?> registerUser(
    Map<String, dynamic> userData,
    String password,
  ) async {
    try {
      // 1. Create user in Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: userData['email'],
            password: password,
          );

      // 2. Save additional data to Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'full_name': userData['full_name'],
        'email': userData['email'],
        'phone': userData['phone'],
        'role': userData['role'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // ── Register Provider (Business) ──
  Future<String?> registerProvider(
    Map<String, dynamic> providerData,
    String password,
  ) async {
    try {
      // 1. Create user in Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: providerData['email'],
            password: password,
          );

      // 2. Save Business Info to Firestore
      await _firestore
          .collection('providers')
          .doc(userCredential.user!.uid)
          .set({
            'uid': userCredential.user!.uid,
            'shop_name': providerData['shop_name'],
            'owner_name': providerData['owner_name'],
            'email': providerData['email'],
            'phone': providerData['phone'],
            'address': providerData['address'],
            'description': providerData['description'],
            'role': 'provider',
            'createdAt': FieldValue.serverTimestamp(),
          });

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // ── Login User ──
  Future<String?> loginUser(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // ── Sign Out ──
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
