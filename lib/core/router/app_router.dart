import 'package:go_router/go_router.dart';
import '../../providers/app_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/otp_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/customer/cart_screen.dart';
import '../../screens/customer/categories_screen.dart';
import '../../screens/customer/checkout_screen.dart';
import '../../screens/customer/customer_shell.dart';
import '../../screens/customer/home_screen.dart';
import '../../screens/customer/order_success_screen.dart';
import '../../screens/customer/orders_screen.dart';
import '../../screens/customer/product_detail_screen.dart';
import '../../screens/customer/products_screen.dart';
import '../../screens/customer/profile_screen.dart';
import '../../screens/customer/search_screen.dart';
import '../../screens/customer/wishlist_screen.dart';
import '../../widgets/branded_loading_screen.dart';

GoRouter createAppRouter(AppProvider appProvider) {
  return GoRouter(
    initialLocation: '/loading',
    refreshListenable: appProvider,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      // 1. Wait for Firebase Auth initialization
      if (appProvider.authLoading) {
        return loc == '/loading' ? null : '/loading';
      }

      final isAuthRoute = loc == '/login' || loc == '/otp' || loc == '/register';

      // 2. Unauthenticated -> force Login
      if (!appProvider.isAuthenticated) {
        if (isAuthRoute) return null;
        return '/login';
      }

      // 3. Authenticated -> check profile completeness
      final isProfileComplete = appProvider.user?.isComplete ?? false;
      if (!isProfileComplete) {
        return loc == '/register' ? null : '/register';
      }

      // 4. Authenticated & complete profile -> keep out of auth/loading routes
      if (loc == '/loading' || isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (_, __) => const BrandedLoadingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (_, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          final verificationId =
              state.uri.queryParameters['verificationId'] ?? '';
          final resendToken =
              int.tryParse(state.uri.queryParameters['resendToken'] ?? '');
          return OtpScreen(
            phone: phone,
            verificationId: verificationId,
            resendToken: resendToken,
          );
        },
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (_, __, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/categories',
            builder: (_, __) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/wishlist',
            builder: (_, __) => const WishlistScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/products',
        builder: (_, state) => ProductsScreen(
          categoryId: state.uri.queryParameters['categoryId'],
          subcategoryId: state.uri.queryParameters['subcategoryId'],
          title: state.uri.queryParameters['title'],
        ),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (_, state) => ProductDetailScreen(
          productId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/search',
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: '/cart',
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (_, __) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-success',
        builder: (_, state) => OrderSuccessScreen(
          orderId: state.uri.queryParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/orders',
        builder: (_, __) => const OrdersScreen(),
      ),
    ],
  );
}
