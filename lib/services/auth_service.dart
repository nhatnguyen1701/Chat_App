import 'package:app_chat_real_time/models/user_model.dart';
import 'package:app_chat_real_time/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  User? get currentUser => _auth.currentUser;
  String? get userId => _auth.currentUser?.uid;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Future<UserModel?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential resuft = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = resuft.user;
      if (user != null) {
        await _firestoreService.updateUserOnlineStatus(user.uid, true);
        return await _firestoreService.getUserById(user.uid);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Future<UserModel?> registerWithEmailAndPassword(
  //   String email,
  //   String password,
  //   String displayName,
  // ) async {
  //   try {
  //     UserCredential result = await _auth.createUserWithEmailAndPassword(
  //       email: email,
  //       password: password,
  //     );
  //     User? user = result.user;
  //     if (user != null) {
  //       await user.updateDisplayName(displayName);
  //       final usermodel = UserModel(
  //         id: user.uid,
  //         email: user.email ?? '',
  //         displayName: displayName,
  //         photoURL: '',
  //         isOnline: true,
  //         createAt: DateTime.now(),
  //         lastSeen: DateTime.now(),
  //       );
  //
  //       await _firestoreService.createUser(usermodel);
  //       return usermodel;
  //     }
  //     return null;
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  Future<UserModel?> registerWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        await user.updateDisplayName(displayName);

        final usermodel = UserModel(
          id: user.uid,
          email: user.email ?? '',
          displayName: displayName,
          photoURL: '',
          isOnline: true,
          createAt: DateTime.now(),
          lastSeen: DateTime.now(),
        );

        await _firestoreService.createUser(usermodel);
        return usermodel;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      // ✅ BẮT LỖI TRÙNG EMAIL Ở ĐÂY
      if (e.code == 'email-already-in-use') {
        throw 'Email này đã được đăng ký rồi';
      }
      if (e.code == 'invalid-email') {
        throw 'Email không hợp lệ';
      }
      if (e.code == 'weak-password') {
        throw 'Mật khẩu quá yếu (>= 6 ký tự)';
      }

      throw e.message ?? 'Đăng ký thất bại';
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Failed to send password reset email: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    try {
      if (currentUser != null) {
        await _firestoreService.updateUserOnlineStatus(currentUser!.uid, false);
      }
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to Sign Out: ${e.toString()}');
    }
  }

  Future<void> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (currentUser != null) {
        await _firestoreService.deleteUser(user!.uid);
        await user.delete();
      }
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to Delete Account:  ${e.toString()}');
    }
  }
}
