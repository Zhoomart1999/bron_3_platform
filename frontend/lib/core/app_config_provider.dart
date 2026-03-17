import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { ru, en, uz, kg, kz, ar }

enum AppCurrency { rub, usd, kzt, kgs, uzs, aed }

class AppConfigProvider extends ChangeNotifier {
  late SharedPreferences _prefs;
  
  AppLanguage _language = AppLanguage.ru;
  AppCurrency _currency = AppCurrency.kgs;
  String? _businessType;

  AppLanguage get language => _language;
  AppCurrency get currency => _currency;
  String? get businessType => _businessType;

  Locale get locale {
    switch (_language) {
      case AppLanguage.ru: return const Locale('ru', 'RU');
      case AppLanguage.en: return const Locale('en', 'US');
      case AppLanguage.uz: return const Locale('uz', 'UZ');
      case AppLanguage.kg: return const Locale('ky', 'KG');
      case AppLanguage.kz: return const Locale('kk', 'KZ');
      case AppLanguage.ar: return const Locale('ar', 'SA');
    }
  }

  bool get isRtl => _language == AppLanguage.ar;

  String get currencySymbol {
    switch (_currency) {
      case AppCurrency.rub: return '₽';
      case AppCurrency.usd: return '\$';
      case AppCurrency.kzt: return '₸';
      case AppCurrency.kgs: return 'сом';
      case AppCurrency.uzs: return 'сум';
      case AppCurrency.aed: return 'AED';
    }
  }

  String get languageName {
    switch (_language) {
      case AppLanguage.ru: return 'Русский';
      case AppLanguage.en: return 'English';
      case AppLanguage.uz: return 'Oʻzbek';
      case AppLanguage.kg: return 'Кыргызча';
      case AppLanguage.kz: return 'Қазақша';
      case AppLanguage.ar: return 'العربية';
    }
  }

  String get currencyName {
    switch (_currency) {
      case AppCurrency.rub: return 'RUB';
      case AppCurrency.usd: return 'USD';
      case AppCurrency.kzt: return 'KZT';
      case AppCurrency.kgs: return 'KGS';
      case AppCurrency.uzs: return 'UZS';
      case AppCurrency.aed: return 'AED';
    }
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    final savedLang = _prefs.getString('app_language');
    if (savedLang != null) {
      _language = AppLanguage.values.firstWhere((e) => e.name == savedLang, orElse: () => AppLanguage.ru);
    }

    final savedCurr = _prefs.getString('app_currency');
    if (savedCurr != null) {
      _currency = AppCurrency.values.firstWhere((e) => e.name == savedCurr, orElse: () => AppCurrency.kgs);
    }

    _businessType = _prefs.getString('business_type');
    
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    await _prefs.setString('app_language', lang.name);
    notifyListeners();
  }

  Future<void> setCurrency(AppCurrency curr) async {
    _currency = curr;
    await _prefs.setString('app_currency', curr.name);
    notifyListeners();
  }
}
