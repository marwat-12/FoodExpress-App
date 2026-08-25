import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../product_model.dart';

class DBManager {
  DBManager._();
  static final DBManager instance = DBManager._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  String get currentUserId => _auth.currentUser?.uid ?? '';

  // ══════════════════════════════════════════════
  // AUTH — EMAIL/PASSWORD
  // ══════════════════════════════════════════════

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _db.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': name,
        'email': email,
        'phone': phone,
        'location': '',
        'imagePath': '',
        'isAdmin': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception('This email is already registered. Please login.');
      } else if (e.code == 'weak-password') {
        throw Exception('Password is too weak. Use at least 6 characters.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Please enter a valid email address.');
      } else {
        throw Exception(e.message ?? 'Signup failed. Try again.');
      }
    }
  }

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      DocumentSnapshot doc =
      await _db.collection('users').doc(cred.user!.uid).get();
      if (doc.exists) return doc.data() as Map<String, dynamic>;
      return {
        'uid': cred.user!.uid,
        'email': email,
        'name': email.split('@')[0],
        'phone': '',
        'location': '',
        'imagePath': '',
        'isAdmin': email == 'admin@foodexpress.com',
      };
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        throw Exception('No account found with this email. Please sign up.');
      } else if (e.code == 'wrong-password') {
        throw Exception('Wrong password. Please try again.');
      } else if (e.code == 'too-many-requests') {
        throw Exception('Too many failed attempts. Try again later.');
      } else {
        throw Exception(e.message ?? 'Login failed. Try again.');
      }
    }
  }

  // ══════════════════════════════════════════════
  // AUTH — GOOGLE SIGN IN
  // ══════════════════════════════════════════════

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw Exception('cancelled');

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential cred = await _auth.signInWithCredential(credential);
      User user = cred.user!;

      return await _saveAndReturnUser(user);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Google Sign In failed.');
    } catch (e) {
      if (e.toString().contains('cancelled')) throw Exception('cancelled');
      throw Exception('Google Sign In failed: ${e.toString()}');
    }
  }

  // ══════════════════════════════════════════════
  // AUTH — APPLE SIGN IN
  // ══════════════════════════════════════════════

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Map<String, dynamic>> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final OAuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );

      UserCredential cred = await _auth.signInWithCredential(credential);
      User user = cred.user!;

      // Apple pehli baar hi name deta hai — baad mein null aata hai
      String displayName = '';
      if (appleCredential.givenName != null ||
          appleCredential.familyName != null) {
        displayName =
            '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'
                .trim();
      }

      // Agar naam mila toh Firebase profile update karo
      if (displayName.isNotEmpty) {
        await user.updateDisplayName(displayName);
        await user.reload();
        user = _auth.currentUser!;
      }

      return await _saveAndReturnUser(user, overrideName: displayName);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw Exception('cancelled');
      }
      throw Exception('Apple Sign In failed: ${e.message}');
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Apple Sign In failed.');
    } catch (e) {
      if (e.toString().contains('cancelled')) throw Exception('cancelled');
      throw Exception('Apple Sign In failed: ${e.toString()}');
    }
  }

  // ── Helper: user save karo aur return karo ────────────────
  Future<Map<String, dynamic>> _saveAndReturnUser(
      User user, {
        String overrideName = '',
      }) async {
    DocumentSnapshot doc =
    await _db.collection('users').doc(user.uid).get();

    if (!doc.exists) {
      String name = overrideName.isNotEmpty
          ? overrideName
          : (user.displayName ?? '');
      await _db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': user.email ?? '',
        'phone': user.phoneNumber ?? '',
        'location': '',
        'imagePath': user.photoURL ?? '',
        'isAdmin': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else if (overrideName.isNotEmpty) {
      // Apple naam update karo agar pehle empty tha
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      if ((data['name'] ?? '').toString().isEmpty) {
        await _db
            .collection('users')
            .doc(user.uid)
            .update({'name': overrideName});
      }
    }

    DocumentSnapshot updatedDoc =
    await _db.collection('users').doc(user.uid).get();
    return updatedDoc.data() as Map<String, dynamic>;
  }

  // ══════════════════════════════════════════════
  // AUTH — OTHERS
  // ══════════════════════════════════════════════

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-email') {
        throw Exception('Please enter a valid email address.');
      } else if (e.code == 'too-many-requests') {
        throw Exception('Too many requests. Try again later.');
      }
      // user-not-found pe silent pass — security best practice
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    if (currentUserId.isEmpty) return;
    await _db.collection('users').doc(currentUserId).update(data);
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    if (currentUserId.isEmpty) return null;
    DocumentSnapshot doc =
    await _db.collection('users').doc(currentUserId).get();
    if (doc.exists) return doc.data() as Map<String, dynamic>;
    return null;
  }

  // ══════════════════════════════════════════════
  // PRODUCTS
  // ══════════════════════════════════════════════

  Future<String> addProduct(ProductModel product) async {
    DocumentReference ref =
    await _db.collection('products').add(product.toMap());
    return ref.id;
  }

  Stream<List<ProductModel>> getProductsStream() {
    return _db.collection('products').snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<void> updateProduct(String id, ProductModel product) async {
    await _db.collection('products').doc(id).update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }

  // ══════════════════════════════════════════════
  // ORDERS
  // ══════════════════════════════════════════════

  Future<String> placeOrder(Map<String, dynamic> orderData) async {
    orderData['createdAt'] = FieldValue.serverTimestamp();
    DocumentReference ref = await _db.collection('orders').add(orderData);
    return ref.id;
  }

  Stream<List<Map<String, dynamic>>> getAllOrdersStream() {
    return _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
        s.docs.map((d) => {'firestoreId': d.id, ...d.data()}).toList());
  }

  Stream<List<Map<String, dynamic>>> getUserOrdersStream(String email) {
    return _db
        .collection('orders')
        .where('email', isEqualTo: email)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
        s.docs.map((d) => {'firestoreId': d.id, ...d.data()}).toList());
  }

  Future<void> updateOrderStatus(
      String firestoreId, String newStatus) async {
    await _db
        .collection('orders')
        .doc(firestoreId)
        .update({'status': newStatus});
  }

  // ══════════════════════════════════════════════
  // ADMIN PAYMENT METHODS
  // ══════════════════════════════════════════════

  Future<String> addAdminPaymentMethod(
      Map<String, dynamic> method) async {
    DocumentReference ref =
    await _db.collection('admin_payment_methods').add(method);
    return ref.id;
  }

  Stream<List<Map<String, dynamic>>> getAdminPaymentMethodsStream() {
    return _db.collection('admin_payment_methods').snapshots().map((s) =>
        s.docs.map((d) => {'firestoreId': d.id, ...d.data()}).toList());
  }

  Future<void> updateAdminPaymentMethod(
      String id, Map<String, dynamic> data) async {
    await _db.collection('admin_payment_methods').doc(id).update(data);
  }

  Future<void> deleteAdminPaymentMethod(String id) async {
    await _db.collection('admin_payment_methods').doc(id).delete();
  }

  // ══════════════════════════════════════════════
  // SUPPORT TICKETS
  // ══════════════════════════════════════════════

  Future<String> createSupportTicket(
      Map<String, dynamic> ticket) async {
    ticket['createdAt'] = FieldValue.serverTimestamp();
    DocumentReference ref =
    await _db.collection('support_tickets').add(ticket);
    return ref.id;
  }

  Stream<List<Map<String, dynamic>>> getSupportTicketsStream() {
    return _db
        .collection('support_tickets')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
        s.docs.map((d) => {'firestoreId': d.id, ...d.data()}).toList());
  }

  Future<void> updateTicket(String id, Map<String, dynamic> data) async {
    await _db.collection('support_tickets').doc(id).update(data);
  }

  // ══════════════════════════════════════════════
  // NOTIFICATIONS
  // ══════════════════════════════════════════════

  Future<void> sendNotification(Map<String, dynamic> notif) async {
    notif['time'] = FieldValue.serverTimestamp();
    notif['isRead'] = false;
    await _db.collection('notifications').add(notif);
  }

  Stream<List<Map<String, dynamic>>> getNotificationsStream() {
    return _db
        .collection('notifications')
        .orderBy('time', descending: true)
        .snapshots()
        .map((s) =>
        s.docs.map((d) => {'firestoreId': d.id, ...d.data()}).toList());
  }
}