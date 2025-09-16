import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:palmreaderapp/models/all_ad_id_model.dart';
import 'package:palmreaderapp/provider/provider.dart';
import 'package:palmreaderapp/utils/app_pref.dart';
import 'package:palmreaderapp/utils/pref_key.dart';
import 'package:palmreaderapp/views/splashscreen/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:provider/provider.dart';

Future<void> main() async {
  // Initialize environment variables before running the app
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await AppPreference.init();
  await MobileAds.instance.initialize();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  await getAdId();
  await dotenv.load(fileName: '.env');

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => PalmScanProvider())],
      child: const MyApp(),
    ),
  );
}

Future<void> getAdId() async {
  try {
    DocumentSnapshot value = await FirebaseFirestore.instance
        .collection('all_ads_id')
        .doc('ads_config')
        .get();
    if (value.exists) {
      AllAdIdsModel adIdsModel = AllAdIdsModel.fromMap(value.id, value.data() as Map<String, dynamic>);
      AppPreference().setString(PrefKeys.allAdIds, jsonEncode(adIdsModel.toMap()));
    } else {
      log('No ad IDs found in Firestore');
    }
  } catch (e) {
    log('Error fetching ad IDs: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Palm Scanner',
      theme: ThemeData(),
      builder: (context, child) {
        return SafeArea(top: false, child: child!);
      },
      home: SplashScreen(),
    );
  }
}
