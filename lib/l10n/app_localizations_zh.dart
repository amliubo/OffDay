// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get days => '天';

  @override
  String get hours => '时';

  @override
  String get minutes => '分';

  @override
  String get seconds => '秒';

  @override
  String get countdownPrefixOngoing => '剩余 ';

  @override
  String get countdownPrefixUpcoming => '还有 ';

  @override
  String get countdownPrefixPast => '已过 ';

  @override
  String get past => '已过';

  @override
  String get about => '关于';

  @override
  String get userAgreement => '用户协议';

  @override
  String get privacyPolicy => '隐私政策';
}
