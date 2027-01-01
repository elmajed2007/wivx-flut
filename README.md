# WivX — تطبيق الموكل (Flutter)

عميل جوال بلغة Flutter لمنصة **WivX LFM**. يستهلك واجهة `v1` القائمة في الخادم
ولا يكرّر منطق الأعمال — البوابات والصلاحيات تبقى في الخادم، والتطبيق واجهة فقط.

WivX client mobile app (Flutter). It consumes the existing server `v1` API and
duplicates no business logic — authorization and gates stay on the server.

## الحالة — Status

الدفعة الأولى (Phase 1): السقالة، التوطين العربي/الإنجليزي مع RTL، التوجيه،
و**شاشة دخول الموكل** موصولة بخادم التجربة (جوال → رمز → جلسة). القضايا
والمستندات وطلبات الخدمة تأتي في دفعات لاحقة.

## التشغيل — Run

```bash
flutter create --platforms=android .   # مجلّد أندرويد يُولَّد ولا يُحفَظ في git
flutter pub get
flutter run
```

الخادم والمكتب الافتراضيان في `lib/src/config.dart` (خادم التجربة، مكتب `manara`).
رمز المكتب يُدخَل في شاشة الدخول.

## نسخة APK — APK

يبني CI (GitHub Actions) نسخة `release` على كل دفعة ويرفعها كـ artifact،
وعلى فرع `main` ينشرها أيضاً في إصدار `ci-latest`. نزّلها من تبويب **Actions**
أو من **Releases**. (البناء هنا بتوقيع debug لغرض التجربة.)

## البنية — Layout

```
lib/
  main.dart
  src/
    app.dart            جذر التطبيق (MaterialApp.router، RTL)
    config.dart         الخادم ورمز المكتب
    theme.dart          ثيم WivX
    router.dart         go_router + إعادة التوجيه حسب الدخول
    data/               عميل dio + مستودع المصادقة
    state/              حالة المصادقة (Riverpod)
    features/login      شاشة الدخول
    features/home       شاشة ما بعد الدخول (مؤقتة)
    l10n/               ملفات الترجمة (ar/en)
```

الحزمة: Flutter 3.24، Riverpod، go_router، dio (+ ملفات تعريف ارتباط للجلسة).
