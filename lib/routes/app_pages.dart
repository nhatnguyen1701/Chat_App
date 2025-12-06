import 'package:app_chat_real_time/routes/app_routes.dart';
import 'package:get/get.dart';

import '../controller/main_controller.dart';
import '../controller/profile_controller.dart';
import '../views/auth/forgot_password_view.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/change_password_view.dart';
import '../views/main_view.dart';
import '../views/profile_view.dart';
import '../views/splash_view.dart';

class AppPages {
  static const initial = AppRoutes.splash;
  static final routes = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView()),

    GetPage(name: AppRoutes.register, page: () => const RegisterView()),
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
    ),
    // GetPage(name: AppRoutes.home, page: () => const HomeView(),binding: BindingsBuilder(() {
    //   Get.put(HomeController());
    // }),),
    GetPage(
      name: AppRoutes.main,
      page: () => MainView(),
      binding: BindingsBuilder(() {
        Get.put(MainController());
      }),
    ),
    GetPage(
      name: AppRoutes.changePassword,
      page: () => const ChangePasswordView(),
      // binding: BindingsBuilder(() {
      //   Get.put(ChangePasswordController());
      // }),
    ),
    // GetPage(name: AppRoutes.chat, page: () => const ChatView(),binding: BindingsBuilder(() {
    //   Get.put(ChatController());
    // }),),
    // GetPage(name: AppRoutes.friends, page: () => const FriendsView(),binding: BindingsBuilder(() {
    //   Get.put(FriendsController());
    // }),),
    // GetPage(name: AppRoutes.friendRequests, page: () => const FriendRequestsView(),binding: BindingsBuilder(() {
    //   Get.put(FriendRequestsController());
    // }),),
    // GetPage(name: AppRoutes.notification, page: () => const NotificationView(),binding: BindingsBuilder(() {
    //   Get.put(NotificationsController());
    // }),),
    // GetPage(name: AppRoutes.userList, page: () => const UserListView(),binding: BindingsBuilder(() {
    //   Get.put(UserListController());
    // }),),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: BindingsBuilder(() {
        Get.put(ProfileController());
      }),
    ),
  ];
}
