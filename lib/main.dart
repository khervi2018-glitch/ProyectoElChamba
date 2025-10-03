import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Features - ViewModels
import 'features/auth/view/auth_gate.dart';
import 'features/auth/viewmodel/auth_viewmodel.dart';
import 'features/users/viewmodel/users_viewmodels.dart';
import 'features/contracts/viewmodel/contracts_viewmodels.dart';
import 'features/chat/viewmodel/chat_viewmodel.dart';

// Páginas
import 'pages/client_home_page.dart';
import 'pages/worker_home_page.dart';
import 'pages/search_page.dart';
import 'pages/worker_profile_page.dart';
import 'pages/chat_page.dart';
import 'pages/splash_page.dart'; 
import 'pages/rating_page.dart';
import 'pages/client_contracts_history_page.dart';
import 'pages/worker_contracts_history_page.dart';
import 'pages/contract_detail_page.dart';
import 'pages/contracts_list_page.dart';
import 'pages/worker_contracts_page.dart';
import 'pages/map_page.dart';
import 'pages/register_page.dart';

// Notificaciones locales
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> setupPushNotifications() async {
  // Inicialización local
  const AndroidInitializationSettings initAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings =
      InitializationSettings(android: initAndroid);
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // Permisos
  await FirebaseMessaging.instance.requestPermission();

  // Guardar token en Firestore
  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'fcmToken': fcmToken,
      });
    }
  }

  // Foreground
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

  // Background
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
        ChangeNotifierProvider(create: (_) => ChatViewModel())
        //ChangeNotifierProvider(create: (_) => register()),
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
      title: 'App Tesis',
      debugShowCheckedModeBanner: false,
      //home: const AuthGate(), // 👈 aquí empieza el flujo (redirige por rol)
      home: const SplashPage(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/client_home':
            return MaterialPageRoute(builder: (_) => const ClientHomePage());
          case '/worker_home':
            return MaterialPageRoute(builder: (_) => const WorkerHomePage());
          case '/register':
      return MaterialPageRoute(builder: (_) => const RegisterPage());
          case '/map':
            return MaterialPageRoute(builder: (_) => const MapPage());
          case '/search':
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
                builder: (_) => SearchPage(category: args?['category']));
          //case '/workerProfile':
            //final args = settings.arguments as Map<String, dynamic>?;
            //return MaterialPageRoute(
                //builder: (_) => WorkerProfilePage(worker: args?['worker']));
          
          //case '/workerProfile':
           // final args = settings.arguments as Map<String, dynamic>?;
           // return MaterialPageRoute(
            //  builder: (_) => WorkerProfilePage(
              //  worker: args?['worker'],
              //  workerId: args?['workerId'],
             // ),
           // );
          case '/workerProfile':
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => WorkerProfilePage(workerId: args?['workerId']),
            );

          case '/chat':
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
                builder: (_) =>
                    ChatPage(peerId: args?['peerId'], peerName: args?['peerName']));
          case '/rating':
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
                builder: (_) => RatingPage(workerId: args?['workerId']));
          case '/clientContracts':
            return MaterialPageRoute(builder: (_) => const ClientContractsPage());
          case '/workerContracts':
            return MaterialPageRoute(
                builder: (_) => const WorkerContractsHistoryPage());
          //case '/contract_detail':
            //final args = settings.arguments as Map<String, dynamic>?;
            //return MaterialPageRoute(
                //builder: (_) =>
                    //ContractDetailPage(contractId: args?['contractId']));
          case '/contractDetail':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ContractDetailPage(contractId: args['contractId']),
            );
          case '/contracts':
            return MaterialPageRoute(builder: (_) => const ContractsListPage());
          case '/worker_contracts':
            return MaterialPageRoute(builder: (_) => const WorkerContractsPage());
          default:
            return MaterialPageRoute(builder: (_) => const AuthGate());
        }
      },
    );
  }
}
