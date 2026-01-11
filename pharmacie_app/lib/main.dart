import 'package:flutter/material.dart';
import 'package:pharmacie_app/providers/orders_provider.dart';
import 'package:pharmacie_app/screens/order_tracking_screen.dart';
import 'package:pharmacie_app/screens/search_screen.dart';
import 'package:provider/provider.dart';

import 'providers/analytics_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/orders_provider.dart' as orders;
import 'providers/payment_provider.dart';
import 'providers/pharmacy_provider.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_details_screen.dart';
import 'screens/pharmacy_dashboard.dart';
import 'screens/pharmacy_list_screen.dart';
import 'screens/notification_center_screen.dart';

void main() {
  runApp(const PharmacieApp());
}

class PharmacieApp extends StatelessWidget {
  const PharmacieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => InMemoryAuthProvider()),
        ChangeNotifierProvider(create: (_) => CatalogProvider()..bootstrap()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => orders.OrderProvider()),
        ChangeNotifierProvider(create: (_) => PharmacyProvider()..bootstrap()),
        // dans MultiProvider
        ChangeNotifierProvider(create: (_) => AuthProvider()), 
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => PharmacyProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: MaterialApp(
        title: 'Pharmacie en ligne',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const HomeScreen(),
          '/profile': (_) => const ProfileScreen(),
          '/cart': (_) => const CartScreen(),
          '/orders': (_) => const OrdersScreen(),
          '/order-details': (_) => const OrderDetailsScreen(),
          '/pharmacy-dashboard': (_) => const PharmacyDashboard(),
          '/order-tracking': (_) => const OrderTrackingScreen(),
          '/search': (_) => const SearchScreen(),
          '/pharmacy-list': (_) => const PharmacyListScreen(),
          '/payment': (_) => const Placeholder(), // on passe via MaterialPageRoute avec args pour PaymentScreen
          '/dashboard': (_) => const PharmacyDashboard(),
          '/notifications': (_) => const NotificationCenterScreen(),
          '/checkout': (_) => const Placeholder(), // pareil: utiliser OrderCheckoutScreen avec args
        },
      ),
    );
  }
}
