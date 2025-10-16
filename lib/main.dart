import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// Core
import 'core/routes.dart';

// ViewModels
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/users/viewmodel/users_viewmodels.dart';
import 'features/contracts/viewmodel/contracts_viewmodels.dart';
import 'features/chat/viewmodel/chat_viewmodel.dart';

// Views
import 'features/auth/view/auth_gate.dart';
import 'features/auth/view/login_page.dart';
import 'features/auth/view/register_page.dart';
import 'features/auth/view/splash_page.dart';
import 'features/auth/view/role_router.dart';
import 'features/map/view/map_page.dart';
import 'features/search/view/search_page.dart';
import 'features/chat/view/chat_page.dart';
import 'features/users/view/worker_home_page.dart';
import 'features/users/view/worker_profile_page.dart';
import 'features/users/view/client_profile_page.dart';
import 'features/users/view/client_home_page.dart';
import 'features/contracts/view/contracts_list_page.dart';
import 'features/contracts/view/contract_detail_page.dart';
import 'features/contracts/view/client_contracts_history_page.dart';
import 'features/contracts/view/worker_contracts_history_page.dart';
import 'features/contracts/view/worker_contracts_page.dart';
import 'features/contracts/view/work_list_page.dart';
import 'features/ratings/view/rating_page.dart';

// Notificaciones locales
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> setupPushNotifications() async {
  const AndroidInitializationSettings initAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings =
      InitializationSettings(android: initAndroid);
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  await FirebaseMessaging.instance.requestPermission();

  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'fcmToken': fcmToken,
      });
    }
  }

  FirebaseMessaging.onMessage.listen((message) {
    final notif = message.notification;
    if (notif != null) {
      flutterLocalNotificationsPlugin.show(
        notif.hashCode,
        notif.title,
        notif.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'chat_channel',
            'Chat Notifications',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    }
  });

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await setupPushNotifications();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => UsersViewModel()),
        ChangeNotifierProvider(create: (_) => ClientContractsViewModel()),
        ChangeNotifierProvider(create: (_) => WorkerContractsViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chambitax',
      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case Routes.clientHome:
            return MaterialPageRoute(builder: (_) => const ClientHomePage());
          case Routes.workerHome:
            return MaterialPageRoute(builder: (_) => const WorkerHomePage());
          case Routes.register:
            return MaterialPageRoute(builder: (_) => const RegisterPage());
          case Routes.map:
            return MaterialPageRoute(builder: (_) => const MapPage());
          case Routes.search:
            final args = settings.arguments as Map<String, dynamic>?;
            final category = args?['category'] ?? '';
            return MaterialPageRoute(
              builder: (_) => SearchPage(category: category),
            );
          case Routes.workerProfile:
            final args = settings.arguments as Map<String, dynamic>?;
            final id = args?['workerId'] as String?;
            if (id == null || id.isEmpty) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('Error: Falta workerId')),
                ),
              );
            }
            return MaterialPageRoute(builder: (_) => WorkerProfilePage(workerId: id));
          case Routes.clientProfile:
            final args = settings.arguments as Map<String, dynamic>?;
            final id = args?['clientId'] as String?;
            if (id == null || id.isEmpty) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('Error: Falta clientId')),
                ),
              );
            }
            return MaterialPageRoute(builder: (_) => ClientProfilePage(clientId: id));
          case Routes.chat:
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => ChatPage(
                peerId: args?['peerId'] ?? '',
                peerName: args?['peerName'] ?? 'Chat',
              ),
            );
          case Routes.contractDetail:
            final args = settings.arguments as Map<String, dynamic>?;
            final id = args?['contractId'] as String?;
            if (id == null || id.isEmpty) {
              return MaterialPageRoute(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('Error: Falta contractId')),
                ),
              );
            }
            return MaterialPageRoute(builder: (_) => ContractDetailPage(contractId: id));
          case Routes.contractsAdmin:
            return MaterialPageRoute(builder: (_) => const ContractsListPage());
          case Routes.clientContracts:
            return MaterialPageRoute(builder: (_) => const ClientContractsHistoryPage());
          case Routes.workerContractsHistory:
            return MaterialPageRoute(builder: (_) => const WorkerContractsHistoryPage());
          case Routes.workerActiveContracts:
            return MaterialPageRoute(builder: (_) => const WorkerContractsPage());
          case Routes.workList:
            return MaterialPageRoute(builder: (_) => const WorkListPage());
          case Routes.rating:
            final args = settings.arguments as Map<String, dynamic>?;
            final id = args?['userId'] ?? '';
            return MaterialPageRoute(builder: (_) => RatingPage(userId: id));
          default:
            return MaterialPageRoute(builder: (_) => const AuthGate());
        }
      },
    );
  }
}
