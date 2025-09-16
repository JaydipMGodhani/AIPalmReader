import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:palmreaderapp/models/all_ad_id_model.dart';
import 'package:palmreaderapp/utils/app_pref.dart';
import 'package:palmreaderapp/utils/pref_key.dart';
import 'package:palmreaderapp/utils/shimmer.dart';
import '../onbaording/onbaording.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  LanguageSelectionScreenState createState() => LanguageSelectionScreenState();
}

class LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String _selectedLang = "en";
  NativeAd? _nativeAds;
  bool _isNativeLoaded = false;

  final List<Map<String, String>> _languages = [
    {"code": "fr", "name": "Français", "flag": "images/ic_flag_france.png"},
    {"code": "en", "name": "English", "flag": "images/ic_flag_usa.png"},
    {
      "code": "hi",
      "name": "हिन्दी (India)",
      "flag": "images/ic_flag_india.png",
    },
    {"code": "es", "name": "Espanol", "flag": "images/ic_flag_esplana.png"},
    {"code": "cn", "name": "Chinese", "flag": "images/ic_flag_china.png"},
    {
      "code": "pt-pt",
      "name": "Português (Portugal)",
      "flag": "images/ic_flag_portugual.png",
    },
    {"code": "jp", "name": "Русский", "flag": "images/ic_flag_pychann.png"},
    {
      "code": "it",
      "name": "Indonesian",
      "flag": "images/ic_flag_indoinace.png",
    },
    {
      "code": "ph",
      "name": "Philippines",
      "flag": "images/ic_flag_piliphine.png",
    },
    {"code": "bn", "name": "বাংলা", "flag": "images/ic_flag_banglandesh.png"},
    {
      "code": "pt",
      "name": "Português (Brazil)",
      "flag": "images/ic_flag_brazill.png",
    },
    {"code": "af", "name": "Afrikaans", "flag": "images/ic_flag_africaa.png"},
    {"code": "de", "name": "Deutsch", "flag": "images/ic_flag_detuch.png"},
    {"code": "ca", "name": "Canada", "flag": "images/ic_flag_canada.png"},
    {"code": "ko", "name": "Korean", "flag": "images/ic_flag_korea.png"},
    {"code": "nl", "name": "Ducth", "flag": "images/ic_flag_dutch.png"},
  ];

  bool isAdActive(){
   AllAdIdsModel alladIds = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );
    return alladIds.isActiveAd; 
  }

  void _loadAd() {
    AllAdIdsModel alladIds = AllAdIdsModel.fromMap(
      'ad_ids',
      Map<String, dynamic>.from(
        jsonDecode(AppPreference().getString(PrefKeys.allAdIds)),
      ),
    );
    if (alladIds.isActiveAd) {
      _nativeAds?.dispose();
      _nativeAds = NativeAd(
        adUnitId: alladIds.nativeAdId,
        factoryId: "listTile",
        request: const AdRequest(),
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            setState(() {
              _isNativeLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                _loadAd();
              }
            });
          },
        ),
      )..load();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Choose Language'),
        actions: [
          if (_isNativeLoaded || !isAdActive())
            IconButton(
              icon: Icon(Icons.check),
              onPressed: () {
                /* ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Selected: $_selectedLang")),
              );*/
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => OnboardingScreen()),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _languages.length,
              itemBuilder: (context, index) {
                final lang = _languages[index];
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: Image.asset(lang["flag"]!, width: 35),
                      title: Text(
                        lang["name"]!,
                        style: TextStyle(fontSize: 16),
                      ),
                      trailing: Radio<String>(
                        value: lang["code"]!,
                        groupValue: _selectedLang,
                        activeColor: Colors.orange,
                        onChanged: (value) {
                          setState(() {
                            _selectedLang = value!;
                          });
                        },
                      ),
                      onTap: () {
                        setState(() {
                          _selectedLang = lang["code"]!;
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          if(isAdActive())
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: 100,
              maxHeight: MediaQuery.of(context).size.height * 0.46,
            ),
            child: Container(
              width: double.infinity,

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: _isNativeLoaded && _nativeAds != null
                  ? AdWidget(ad: _nativeAds!)
                  : shimmerLoader(
                      height: MediaQuery.of(context).size.height * 0.46,
                      width: double.infinity,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
