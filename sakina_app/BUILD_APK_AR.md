# دليل بناء ملف APK لتطبيق «سكينة» (خطوة بخطوة)

> **ملاحظة مهمة لمسار المشروع على Windows:**
> يحتوي المسار الحالي (`تطبيق 1`) على مسافة وحروف عربية، وأدوات Gradle / Android SDK أحياناً تواجه مشاكل مع المسارات غير اللاتينية.
> يُفضّل **نسخ مجلد `sakina_app`** إلى مسار إنجليزي بسيط مثل:
> `C:\dev\sakina_app`

---

## 1. المتطلبات الأساسية (مرة واحدة فقط)
1. ثبّت **Flutter SDK** (الإصدار 3.22 أو أحدث): https://docs.flutter.dev/get-started/install/windows
2. ثبّت **Android Studio** وأضف من داخل **SDK Manager**:
   - Android SDK Platform 35
   - Android SDK Build-Tools
   - Android SDK Command-line Tools (latest)
3. شغّل في Terminal للتحقق:
   ```powershell
   flutter doctor --android-licenses
   flutter doctor
   ```

---

## 2. إضافة نص القرآن الموثّق (Tanzil) — اختياري لكن مهم قبل النشر
التزاماً بالتقرير (ص20 وص21)، لم يُكتب أو يُولَّد أي نص قرآني داخل الكود.
لتنزيل النص العثماني الموثّق مباشرة من Tanzil إلى `assets/quran/quran_tanzil.json`:
```powershell
cd C:\dev\sakina_app
python scripts\fetch_tanzil.py
```
> لرواية ورش المغاربية (ص11)، يمكنك إضافة ملف مطابق في `assets/quran/quran_warsh.json`.

---

## 3. توليد ملفات Android الناقصة (Gradle Wrapper + أيقونة التطبيق)
بما أن ملفات Gradle الثنائية (`gradlew`, `gradle-wrapper.jar`) والأيقونات (`mipmap-*`) ملفات ثنائية، نفّذ الأمر التالي **داخل مجلد المشروع** (لن يحذف كود `lib/` أو `assets/`):
```powershell
cd C:\dev\sakina_app
flutter create . --platforms=android --org com.sakina --project-name sakina_app
```
> بعد ذلك، تأكد من بقاء `coreLibraryDesugaringEnabled true` في `android/app/build.gradle` وصلاحيات الأذان في `android/app/src/main/AndroidManifest.xml` (إذا طلب الأمر استبدال ملفات، اختر عدم الكتابة فوق `AndroidManifest.xml` أو راجعه).

---

## 4. تثبيت الحزم والتحقق والاختبار
```powershell
flutter pub get
flutter analyze
flutter test
```

---

## 5. بناء ملف APK
### نسخة تجريبية سريعة (Debug):
```powershell
flutter build apk --debug
```
الناتج: `build\app\outputs\flutter-apk\app-debug.apk`

### نسخة نهائية للتثبيت على الهواتف (Release):
```powershell
flutter build apk --release
```
الناتج: `build\app\outputs\flutter-apk\app-release.apk`

أو لتقليل الحجم لكل معمارية معالج:
```powershell
flutter build apk --split-per-abi --release
```

---

## 6. توسيعات اختيارية لاحقاً
- **ملفات صوت الأذان المرخّصة**: ضع `adhan_default.mp3` داخل `android/app/src/main/res/raw/` ثم اربط اسم الصوت في `NotificationService`.
- **أداة الشاشة الرئيسية (Home Widget)**: فعّل حزمة `home_widget` في `pubspec.yaml` ووصّلها مع `WidgetBridgeService`.
- **خرائط OpenStreetMap التفاعلية للقبلة**: فعّل `flutter_map` و`latlong2` داخل `QiblaScreen`.
- **خادم المجتمع (Supabase)**: فعّل `supabase_flutter` وبدّل `LocalCommunityRepository` داخل `AppController` بجداول `posts`, `comments`, `reports`, `moderation_queue`.
- **الخطوط العربية**: ضع `Cairo-Regular.ttf` و`Cairo-Bold.ttf` و`Amiri-Regular.ttf` داخل `assets/fonts/` وأزل التعليق من قسم `fonts:` في `pubspec.yaml`.

---

## 7. قائمة التحقق قبل النشر (التقرير ص22)
- [ ] مراجعة نص القرآن والأذكار والمراجع من مختص.
- [ ] اختبار الأذان على عدة هواتف Android والهاتف في وضع السكون.
- [ ] مقارنة مواقيت الصلاة في الجزائر (18° / 17°) برزنامة وزارة الشؤون الدينية لمدينتك، وضبط فرق الدقائق إن وُجد.
- [ ] مقارنة اتجاه القبلة بمصدر موثوق.
- [ ] مراجعة سياسة الخصوصية وزر حذف البيانات المحلية.
- [ ] عدم تفعيل إجابات شرعية آلية (AI) دون مراجعة بشرية مختصة.
