import 'package:get/get.dart';
import '../bindings/auth_binding.dart';
import '../bindings/list_binding.dart';
import '../middlewares/auth_middleware.dart';
import '../views/database_inspector_view.dart';
import '../views/detail_view.dart';
import '../views/forgot_password_view.dart';
import '../views/home_view.dart';
import '../views/kost_map_view.dart';
import '../views/list_view.dart';
import '../views/login_view.dart';
import '../views/notification_states_view.dart';
import '../views/register_view.dart';
import '../views/role_selection_view.dart';
import '../views/settings_view.dart';
import '../views/splash_view.dart';
import '../views/welcome_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomeView(),
      binding: WelcomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.roleSelection,
      page: () => const RoleSelectionView(),
      binding: RoleSelectionBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.map,
      page: () => const KostMapView(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.list,
      page: () => const ItemListView(),
      binding: ListBinding(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => const DetailView(),
      middlewares: [AuthMiddleware()],
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      middlewares: [AuthMiddleware()],
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationStatesView(),
      middlewares: [AuthMiddleware()],
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.databaseInspector,
      page: () => const DatabaseInspectorView(),
      middlewares: [AuthMiddleware(), AdminMiddleware()],
      transition: Transition.rightToLeft,
    ),
  ];
}
