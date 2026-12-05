import 'package:flutter/widgets.dart';

/// Clearspace strings: English, Arabic, French.
class L10n {
  final Locale locale;
  const L10n(this.locale);

  static const supported = [Locale('en'), Locale('ar'), Locale('fr')];

  static L10n of(BuildContext context) =>
      Localizations.of<L10n>(context, L10n) ?? const L10n(Locale('en'));

  String get code => supported.any((l) => l.languageCode == locale.languageCode)
      ? locale.languageCode
      : 'en';

  String t(String key, [Map<String, String>? args]) {
    var s = _strings[key]?[code] ?? _strings[key]?['en'] ?? key;
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    }
    return s;
  }

  static LocalizationsDelegate<L10n> get delegate => const _L10nDelegate();
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();
  @override
  bool isSupported(Locale l) => ['en', 'ar', 'fr'].contains(l.languageCode);
  @override
  Future<L10n> load(Locale l) async => L10n(l);
  @override
  bool shouldReload(_L10nDelegate old) => false;
}

const Map<String, Map<String, String>> _strings = {
  'appName': {'en': 'Clearspace', 'ar': 'كلير سبيس', 'fr': 'Clearspace'},

  'tabHome': {'en': 'Storage', 'ar': 'التخزين', 'fr': 'Stockage'},
  'tabReview': {'en': 'Review', 'ar': 'المراجعة', 'fr': 'Révision'},
  'tabHistory': {'en': 'History', 'ar': 'السجل', 'fr': 'Historique'},
  'tabSettings': {'en': 'Settings', 'ar': 'الإعدادات', 'fr': 'Réglages'},

  // Onboarding
  'obTitle1': {'en': 'See what fills your phone', 'ar': 'اعرف ما يملأ هاتفك', 'fr': 'Voyez ce qui remplit votre téléphone'},
  'obBody1': {'en': 'A clear view of your storage: photos, videos, screenshots, downloads — with honest numbers, never scare tactics.', 'ar': 'رؤية واضحة لتخزينك: صور وفيديوهات ولقطات شاشة وتنزيلات — بأرقام صادقة دون تخويف.', 'fr': 'Une vue claire de votre stockage : photos, vidéos, captures, téléchargements — des chiffres honnêtes, sans alarmisme.'},
  'obTitle2': {'en': 'Find real duplicates', 'ar': 'اعثر على التكرارات الحقيقية', 'fr': 'Trouvez les vrais doublons'},
  'obBody2': {'en': 'Exact duplicates are found by content hash. Similar photos are grouped separately, so you always know which is which.', 'ar': 'التكرارات المطابقة تُكتشف ببصمة المحتوى، والصور المتشابهة تُجمّع على حدة، فتعرف دائمًا الفرق.', 'fr': 'Les doublons exacts sont détectés par empreinte de contenu. Les photos similaires sont groupées à part.'},
  'obTitle3': {'en': 'You choose. Always.', 'ar': 'أنت تختار. دائمًا.', 'fr': 'Vous choisissez. Toujours.'},
  'obBody3': {'en': 'Clearspace never deletes anything by itself. You review every item, and Android asks you to confirm each deletion.', 'ar': 'كلير سبيس لا يحذف أي شيء من تلقاء نفسه. تراجع كل عنصر، وأندرويد يطلب تأكيدك لكل حذف.', 'fr': 'Clearspace ne supprime jamais rien seul. Vous révisez chaque élément et Android confirme chaque suppression.'},
  'getStarted': {'en': 'Get started', 'ar': 'ابدأ', 'fr': 'Commencer'},
  'skip': {'en': 'Skip', 'ar': 'تخطي', 'fr': 'Passer'},
  'next': {'en': 'Next', 'ar': 'التالي', 'fr': 'Suivant'},

  // Permission
  'needPermission': {'en': 'Photo and video access needed', 'ar': 'نحتاج إذن الوصول للصور والفيديو', 'fr': 'Accès aux photos et vidéos requis'},
  'needPermissionBody': {'en': 'Clearspace reads your media library to find duplicates and large files. Everything is analyzed on your phone; nothing leaves it.', 'ar': 'يقرأ كلير سبيس مكتبة الوسائط ليجد التكرارات والملفات الكبيرة. كل التحليل على هاتفك، ولا شيء يغادره.', 'fr': 'Clearspace lit votre médiathèque pour trouver doublons et gros fichiers. Tout est analysé sur le téléphone.'},
  'grantAccess': {'en': 'Grant access', 'ar': 'منح الوصول', 'fr': 'Autoriser'},
  'openSettings': {'en': 'Open system settings', 'ar': 'فتح إعدادات النظام', 'fr': 'Ouvrir les réglages'},

  // Dashboard
  'used': {'en': 'used', 'ar': 'مستخدم', 'fr': 'utilisés'},
  'free': {'en': 'free', 'ar': 'متاح', 'fr': 'libres'},
  'photos': {'en': 'Photos', 'ar': 'الصور', 'fr': 'Photos'},
  'videos': {'en': 'Videos', 'ar': 'الفيديوهات', 'fr': 'Vidéos'},
  'screenshots': {'en': 'Screenshots', 'ar': 'لقطات الشاشة', 'fr': 'Captures'},
  'downloads': {'en': 'Old downloads', 'ar': 'تنزيلات قديمة', 'fr': 'Anciens téléch.'},
  'duplicates': {'en': 'Exact duplicates', 'ar': 'تكرارات مطابقة', 'fr': 'Doublons exacts'},
  'similar': {'en': 'Similar photos', 'ar': 'صور متشابهة', 'fr': 'Photos similaires'},
  'largeFiles': {'en': 'Large files', 'ar': 'ملفات كبيرة', 'fr': 'Gros fichiers'},
  'canClear': {'en': 'can be cleared', 'ar': 'يمكن تحريرها', 'fr': 'libérables'},
  'scanNow': {'en': 'Scan now', 'ar': 'افحص الآن', 'fr': 'Analyser'},
  'scanning': {'en': 'Scanning...', 'ar': 'جارٍ الفحص...', 'fr': 'Analyse...'},
  'stageList': {'en': 'Reading media library', 'ar': 'قراءة مكتبة الوسائط', 'fr': 'Lecture de la médiathèque'},
  'stageHash': {'en': 'Hashing possible duplicates', 'ar': 'بصم التكرارات المحتملة', 'fr': 'Empreintes des doublons'},
  'stagePhash': {'en': 'Comparing photos', 'ar': 'مقارنة الصور', 'fr': 'Comparaison des photos'},
  'lastScan': {'en': 'Last scan', 'ar': 'آخر فحص', 'fr': 'Dernière analyse'},
  'neverScanned': {'en': 'Not scanned yet', 'ar': 'لم يُفحص بعد', 'fr': 'Pas encore analysé'},
  'calmNote': {'en': 'Numbers are estimates from your media library. Nothing here is a warning — it is simply what is on your phone.', 'ar': 'الأرقام تقديرات من مكتبة الوسائط. لا يوجد هنا أي تحذير — إنها فقط ما هو على هاتفك.', 'fr': 'Chiffres estimés depuis votre médiathèque. Rien ici n\'est une alerte — juste ce qui est sur votre téléphone.'},

  // Review pages
  'items': {'en': 'items', 'ar': 'عناصر', 'fr': 'éléments'},
  'selectAll': {'en': 'All', 'ar': 'الكل', 'fr': 'Tout'},
  'selectNone': {'en': 'None', 'ar': 'لا شيء', 'fr': 'Aucun'},
  'keepNewest': {'en': 'Keep newest', 'ar': 'احتفظ بالأحدث', 'fr': 'Garder le plus récent'},
  'selected': {'en': 'selected', 'ar': 'محدد', 'fr': 'sélectionnés'},
  'deleteSelected': {'en': 'Delete selected', 'ar': 'حذف المحدد', 'fr': 'Supprimer la sélection'},
  'deleteConfirmTitle': {'en': 'Review before delete', 'ar': 'مراجعة قبل الحذف', 'fr': 'Réviser avant suppression'},
  'deleteConfirmBody': {'en': 'Android will now ask you to confirm. Deleted items may not be recoverable on every device. Clearspace never deletes without this step.', 'ar': 'سيطلب أندرويد تأكيدك الآن. قد لا تكون العناصر المحذوفة قابلة للاسترجاع على كل الأجهزة. كلير سبيس لا يحذف أبدًا دون هذه الخطوة.', 'fr': 'Android va vous demander confirmation. Les éléments supprimés peuvent être irrécupérables. Clearspace ne supprime jamais sans cette étape.'},
  'continueDelete': {'en': 'Continue', 'ar': 'متابعة', 'fr': 'Continuer'},
  'cancel': {'en': 'Cancel', 'ar': 'إلغاء', 'fr': 'Annuler'},
  'deleted': {'en': 'Deleted', 'ar': 'تم الحذف', 'fr': 'Supprimé'},
  'freed': {'en': 'freed', 'ar': 'تم تحريرها', 'fr': 'libérés'},
  'exactGroup': {'en': 'Exact copies (same content)', 'ar': 'نسخ مطابقة (نفس المحتوى)', 'fr': 'Copies exactes (même contenu)'},
  'similarGroup': {'en': 'Similar (look alike, not identical)', 'ar': 'متشابهة (تبدو متشابهة، غير متطابقة)', 'fr': 'Similaires (se ressemblent)'},
  'keep': {'en': 'Keep', 'ar': 'احتفظ', 'fr': 'Garder'},
  'restoreNote': {'en': 'On many devices, deleted photos sit in the system gallery trash for ~30 days.', 'ar': 'على كثير من الأجهزة، تبقى الصور المحذوفة في سلة مهملات معرض النظام نحو 30 يومًا.', 'fr': 'Sur beaucoup d\'appareils, les photos supprimées restent ~30 jours dans la corbeille de la galerie.'},
  'emptyCategory': {'en': 'Nothing found here', 'ar': 'لا شيء هنا', 'fr': 'Rien trouvé'},
  'oldDownloadHint': {'en': 'Files in Downloads older than 6 months', 'ar': 'ملفات في التنزيلات أقدم من 6 أشهر', 'fr': 'Téléchargements de plus de 6 mois'},

  // History
  'noHistory': {'en': 'No scans or cleanups yet.', 'ar': 'لا عمليات فحص أو تنظيف بعد.', 'fr': 'Aucune analyse ni nettoyage.'},
  'scanEntry': {'en': 'Scan', 'ar': 'فحص', 'fr': 'Analyse'},
  'cleanupEntry': {'en': 'Cleanup', 'ar': 'تنظيف', 'fr': 'Nettoyage'},

  // Settings
  'language': {'en': 'Language', 'ar': 'اللغة', 'fr': 'Langue'},
  'systemDefault': {'en': 'System default', 'ar': 'لغة النظام', 'fr': 'Langue du système'},
  'privacyTitle': {'en': 'Privacy', 'ar': 'الخصوصية', 'fr': 'Confidentialité'},
  'privacyBody': {'en': 'Clearspace works entirely on your device. No account, no cloud, no analytics, no ads. Your media is never uploaded anywhere. It cannot clean system caches or other apps, and it does not do RAM or battery "boosting" — those claims are fake, and this app does not make them.', 'ar': 'يعمل كلير سبيس بالكامل على جهازك. لا حساب، لا سحابة، لا تحليلات، لا إعلانات. وسائطك لا تُرفع إلى أي مكان. لا يمكنه تنظيف ذاكرة النظام أو التطبيقات الأخرى، ولا يدّعي "تسريع" الذاكرة أو البطارية — تلك الادعاءات زائفة وهذا التطبيق لا يقدّمها.', 'fr': 'Clearspace fonctionne entièrement sur l\'appareil. Aucun compte, aucun cloud, aucune analyse, aucune pub. Vos médias ne sont jamais envoyés. Il ne nettoie ni caches système ni autres apps, et ne "booste" ni RAM ni batterie — ces promesses sont fausses.'},
  'version': {'en': 'Version', 'ar': 'الإصدار', 'fr': 'Version'},

  // Added for review/history/settings pages
  'groups': {'en': 'groups', 'ar': 'مجموعات', 'fr': 'groupes'},
  'groupOf': {'en': 'Group {a} of {b}', 'ar': 'المجموعة {a} من {b}', 'fr': 'Groupe {a} sur {b}'},
  'newest': {'en': 'NEWEST', 'ar': 'الأحدث', 'fr': 'RÉCENT'},
  'scanFirst': {'en': 'Run a scan from the Storage tab first, then review what it finds here.', 'ar': 'شغّل فحصًا من تبويب التخزين أولًا، ثم راجع النتائج هنا.', 'fr': 'Lancez une analyse depuis l\'onglet Stockage, puis révisez les résultats ici.'},
  'nextGroup': {'en': 'Next group', 'ar': 'المجموعة التالية', 'fr': 'Groupe suivant'},
  'confirmDeleteTitle': {'en': 'Review before delete', 'ar': 'مراجعة قبل الحذف', 'fr': 'Réviser avant suppression'},
  'confirmDelete': {'en': 'Delete {count} items ({size})? Android will ask you to confirm, and deleted items may not be recoverable on every device.', 'ar': 'حذف {count} عناصر ({size})؟ سيطلب أندرويد تأكيدك، وقد لا تكون العناصر المحذوفة قابلة للاسترجاع على كل الأجهزة.', 'fr': 'Supprimer {count} éléments ({size}) ? Android demandera confirmation et la récupération n\'est pas garantie.'},
  'delete': {'en': 'Delete', 'ar': 'حذف', 'fr': 'Supprimer'},
  'deleteCancelled': {'en': 'Deletion cancelled or denied by the system.', 'ar': 'تم إلغاء الحذف أو رفضه من النظام.', 'fr': 'Suppression annulée ou refusée par le système.'},
  'deletedMsg': {'en': 'Deleted {count} items · {size} freed', 'ar': 'حُذف {count} عناصر · تم تحرير {size}', 'fr': '{count} éléments supprimés · {size} libérés'},
  'nothingHere': {'en': 'Nothing found here', 'ar': 'لا شيء هنا', 'fr': 'Rien trouvé'},
  'clearAll': {'en': 'None', 'ar': 'لا شيء', 'fr': 'Aucun'},
  'emptyHistory': {'en': 'No scans or cleanups yet.', 'ar': 'لا عمليات فحص أو تنظيف بعد.', 'fr': 'Aucune analyse ni nettoyage.'},
  'historyScan': {'en': 'Scan', 'ar': 'فحص', 'fr': 'Analyse'},
  'historyCleanup': {'en': 'Cleanup', 'ar': 'تنظيف', 'fr': 'Nettoyage'},
  'about': {'en': 'About Clearspace', 'ar': 'عن كلير سبيس', 'fr': 'À propos'},
  'aboutBody': {'en': 'Clearspace works entirely on your device. No account, no cloud, no analytics, no ads. Your media is never uploaded anywhere. It cannot clean system caches or other apps, and it does not do RAM or battery "boosting" — those claims are fake, and this app does not make them.', 'ar': 'يعمل كلير سبيس بالكامل على جهازك. لا حساب، لا سحابة، لا تحليلات، لا إعلانات. وسائطك لا تُرفع إلى أي مكان. لا يمكنه تنظيف ذاكرة النظام أو التطبيقات الأخرى، ولا يدّعي "تسريع" الذاكرة أو البطارية — تلك الادعاءات زائفة وهذا التطبيق لا يقدّمها.', 'fr': 'Clearspace fonctionne entièrement sur l\'appareil. Aucun compte, aucun cloud, aucune analyse, aucune pub. Vos médias ne sont jamais envoyés. Il ne nettoie ni caches système ni autres apps, et ne "booste" ni RAM ni batterie — ces promesses sont fausses.'},
  'scanFailed': {'en': 'The scan stopped because of an error:', 'ar': 'توقف الفحص بسبب خطأ:', 'fr': 'L\'analyse s\'est arrêtée à cause d\'une erreur :'},
  'permDenied': {'en': 'Photo and video access was not granted, so Clearspace cannot scan. Allow it in system settings and try again.', 'ar': 'لم يتم منح إذن الصور والفيديو، لذلك لا يمكن للفحص أن يبدأ. اسمح به من إعدادات النظام ثم أعد المحاولة.', 'fr': 'L\'accès aux photos et vidéos n\'a pas été accordé. Autorisez-le dans les réglages puis réessayez.'},
  'retry': {'en': 'Try again', 'ar': 'أعد المحاولة', 'fr': 'Réessayer'},
  'limitedNote': {'en': 'You gave access to selected photos only. Only those will be scanned. For a full scan, allow all photos in system settings.', 'ar': 'منحت الوصول لصور محددة فقط، وسيتم فحصها فقط. للفحص الكامل اسمح بكل الصور من إعدادات النظام.', 'fr': 'Accès limité aux photos choisies : seules celles-ci seront analysées. Pour tout analyser, autorisez toutes les photos dans les réglages.'},
  'analyzingDupes': {'en': 'Looking for duplicates... (other results are ready below)', 'ar': 'جارٍ البحث عن التكرارات... (النتائج الأخرى جاهزة أدناه)', 'fr': 'Recherche de doublons... (les autres résultats sont prêts)'},
  'skipStep': {'en': 'Stop here and show results', 'ar': 'توقف هنا واعرض النتائج', 'fr': 'Arrêter ici et afficher les résultats'},
  'comparingNow': {'en': 'Comparing now', 'ar': 'تتم المقارنة الآن', 'fr': 'Comparaison en cours'},
  'foundSoFar': {'en': 'Duplicate groups found', 'ar': 'مجموعات مكررة وُجدت', 'fr': 'Groupes de doublons trouvés'},
  'whatsappMedia': {'en': 'WhatsApp media', 'ar': 'وسائط واتساب', 'fr': 'Médias WhatsApp'},
  'folders': {'en': 'Biggest folders', 'ar': 'أكبر المجلدات', 'fr': 'Plus gros dossiers'},
  'quickClean': {'en': 'Quick clean: exact duplicates', 'ar': 'تنظيف سريع: التكرارات المطابقة', 'fr': 'Nettoyage rapide : doublons exacts'},
  'quickCleanBody': {'en': 'Remove every extra copy and keep the newest of each. Android asks you to confirm before anything is deleted.', 'ar': 'احذف كل نسخة زائدة مع الاحتفاظ بالأحدث من كل مجموعة. سيطلب أندرويد تأكيدك قبل حذف أي شيء.', 'fr': 'Supprime chaque copie en trop en gardant la plus récente. Android demande confirmation avant toute suppression.'},
  'trend': {'en': 'Media size over time', 'ar': 'حجم الوسائط عبر الزمن', 'fr': 'Taille des médias dans le temps'},
  'trendHint': {'en': 'Based on your scans. Scan again later to see the trend.', 'ar': 'اعتمادًا على عمليات الفحص. افحص لاحقًا لرؤية الاتجاه.', 'fr': 'Basé sur vos analyses. Relancez plus tard pour voir la tendance.'},
  'scanDone': {'en': 'Scan complete in {sec}s. {groups} duplicate groups found. Open Review to clean up.', 'ar': 'اكتمل الفحص خلال {sec} ثانية. وُجدت {groups} مجموعات مكررة. افتح المراجعة للتنظيف.', 'fr': 'Analyse terminée en {sec}s. {groups} groupes de doublons trouvés. Ouvrez Révision pour nettoyer.'},
  'langAuto': {'en': 'System default', 'ar': 'لغة النظام', 'fr': 'Langue du système'},
  'langEn': {'en': 'English', 'ar': 'الإنجليزية', 'fr': 'Anglais'},
  'langAr': {'en': 'Arabic', 'ar': 'العربية', 'fr': 'Arabe'},
  'langFr': {'en': 'French', 'ar': 'الفرنسية', 'fr': 'Français'},
};
