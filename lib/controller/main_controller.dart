import 'package:app_chat_real_time/controller/profile_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  final RxInt _currentIndex = 0.obs;
  final PageController pageController = PageController();
  int get currentIndex => _currentIndex.value;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // init all request collec
    // Get.lazyPut(()=> HomeController());
    // Get.lazyPut(()=> FriendsController());
    // Get.lazyPut(()=> UsersListController());
    Get.lazyPut(() => ProfileController());
  }

  @override
  void onClose() {
    // TODO: implement onClose
    pageController.dispose();
    super.onClose();
  }

  void changeTabIndex(int index) {
    _currentIndex.value = index;
    pageController.animateToPage(
      index,
      duration: Duration(microseconds: 300),
      curve: Curves.ease,
    );
  }

  void onPageChange(int index) {
    _currentIndex.value = index;
  }

  int getUnreadCount() {
    try {
      // final homeController = Get.find<HomeController>();
      // return homeController.getUnreadNotificationsCount();
      return 7;
    } catch (e) {
      return 0;
    }
  }
}
