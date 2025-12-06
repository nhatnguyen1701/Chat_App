import 'package:app_chat_real_time/controller/auth_controller.dart';
import 'package:app_chat_real_time/models/user_model.dart';
import 'package:app_chat_real_time/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final FirestoreService _fireStoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController displayNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final RxBool _isLoading = false.obs;
  final RxBool _isEditing = false.obs;

  final RxString _error = ''.obs;
  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);

  bool get isLoading => _isLoading.value;

  bool get isEditing => _isEditing.value;

  String get error => _error.value;

  UserModel? get currentUser => _currentUser.value;
  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  @override
  void onClose() {
    displayNameController.dispose();
    emailController.dispose();
    super.onClose();
  }

  void _loadUserData() {
    final currentUserId = _authController.user?.uid;
    if (currentUserId != null) {
      _currentUser.bindStream(_fireStoreService.getUserStream(currentUserId));
      ever(_currentUser, (UserModel? user) {
        if (user != null) {
          displayNameController.text = user.displayName;
          emailController.text = user.email;
        }
      });
    }
  }

  void toggleEditing() {
    _isEditing.value = !_isEditing.value;
    if (!_isEditing.value) {
      final user = _currentUser.value;
      if (user != null) {
        displayNameController.text = user.displayName;
        emailController.text = user.email;
      }
    }
  }

  Future<void> updateProfile() async {
    try {
      _isLoading.value = true;
      _error.value = '';
      final user = _currentUser.value!;
      if (user == null) {
        return;
      }
      final updatedUser = user.copyWith(
        displayName: displayNameController.text.trim(),
      );
      await _fireStoreService.updateUser(updatedUser);
      _isEditing.value = false;
      Get.snackbar("Success", "Profile Updated Successfully");
    } catch (e) {
      _error.value = e.toString();
      print(e.toString());
      Get.snackbar("Error", "Failed To Update Profile");
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _authController.signOut();
      // Get.snackbar("Success", "Signed Out Successfully");
    } catch (e) {
      Get.snackbar("Error", "Failed To Sign Out");
    }
  }

  // Future<void> deleteAccount() async {
  //   try {
  //     final result = await Get.dialog<bool>(
  //       AlertDialog(
  //         title: Text("Delete Account"),
  //         content: Text(
  //           "Are you sure you want to delete your account? This action cannot be undone.",
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Get.back(result: false),
  //             child: Text("Cancel"),
  //           ),
  //           TextButton(
  //             onPressed: () => Get.back(result: true),
  //             style: TextButton.styleFrom(backgroundColor: Colors.redAccent),
  //             child: Text("Delete", style: TextStyle(color: Colors.white)),
  //           ),
  //         ],
  //       ),
  //     );
  //     if (result != true) {
  //       _isLoading.value = false;
  //       await _authController.deleteAccount();
  //       Get.snackbar("Success", "Account Deleted Successfully");
  //     }
  //   } catch (e) {
  //     Get.snackbar("Error", "Failed To Delete Account");
  //   } finally {
  //     _isLoading.value = false;
  //   }
  // }
  Future<void> deleteAccount() async {
    try {
      final result = await Get.dialog<bool>(
        AlertDialog(
          title: const Text("Delete Account"),
          content: const Text(
            "Are you sure you want to delete your account? This action cannot be undone.",
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text(
                "Delete",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );

      // Nếu cancel hoặc đóng dialog thì cút ra luôn
      if (result != true) return;

      _isLoading.value = true;
      await _authController.deleteAccount();
      Get.snackbar("Success", "Account Deleted Successfully");
    } catch (e) {
      Get.snackbar("Error", "Failed To Delete Account");
    } finally {
      _isLoading.value = false;
    }
  }

  String getJointedData() {
    final user = _currentUser.value;
    if (user == null) {
      return '';
    }
    final data = user.createAt;

    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return 'Joined ${months[data.month - 1]} ${data.year}';
  }

  void clearError() {
    _error.value = '';
  }
}
