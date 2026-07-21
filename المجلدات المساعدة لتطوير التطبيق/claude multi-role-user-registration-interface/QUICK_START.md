# 🚀 البدء السريع - Flutter Registration Page

## خطوات سريعة للبدء

### 1️⃣ نسخ الملف الرئيسي
انسخ محتوى ملف `registration_page.dart` إلى مشروعك.

### 2️⃣ تثبيت خط Cairo (اختياري ولكن موصى به)

**الطريقة السهلة - استخدام Google Fonts:**

```bash
flutter pub add google_fonts
```

ثم في `main.dart`:

```dart
import 'package:google_fonts/google_fonts.dart';

MaterialApp(
  theme: ThemeData(
    textTheme: GoogleFonts.cairoTextTheme(),
  ),
)
```

**أو استخدم خط مدمج:**

قم بتحميل خط Cairo من [fonts.google.com](https://fonts.google.com/specimen/Cairo)

### 3️⃣ تشغيل التطبيق

```bash
flutter pub get
flutter run
```

---

## 📋 نسخة مبسطة - للاستخدام المباشر

إذا كنت تريد نسخة بسيطة بدون تعقيدات، استخدم هذا الكود:

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'registration_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تسجيل المستخدمين',
      debugShowCheckedModeBanner: false,
      home: const RegistrationPage(),
    );
  }
}
```

---

## 🎯 التخصيص السريع

### تغيير الألوان

في ملف `registration_page.dart`، ابحث عن:

```dart
colors: [Color(0xFF3B82F6), Color(0xFF2563EB)], // أزرق
colors: [Color(0xFF22C55E), Color(0xFF16A34A)], // أخضر
colors: [Color(0xFFA855F7), Color(0xFF9333EA)], // بنفسجي
```

### إضافة معالجة البيانات

في دالة `_handleSubmit()`:

```dart
void _handleSubmit() {
  if (_formKey.currentState!.validate() && acceptTerms) {
    // احصل على البيانات
    final data = {
      'name': _fullNameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'type': selectedType.toString(),
    };
    
    // أرسلها للـ API أو قاعدة البيانات
    print(data);
    
    // أو استخدم:
    // await ApiService.register(data);
  }
}
```

---

## 📦 الحزم المهمة (اختياري)

إذا أردت التوسع، أضف هذه الحزم:

```bash
# للخطوط
flutter pub add google_fonts

# لطلبات HTTP
flutter pub add dio

# للتخزين المحلي
flutter pub add shared_preferences

# لإدارة الحالة
flutter pub add provider
```

---

## ✅ قائمة التحقق

- [ ] نسخت ملف `registration_page.dart`
- [ ] أضفت خط Cairo (أو google_fonts)
- [ ] شغلت `flutter pub get`
- [ ] اختبرت التطبيق
- [ ] خصصت الألوان والنصوص
- [ ] أضفت معالجة البيانات

---

## 🆘 المشاكل الشائعة

### المشكلة: "Cannot find module 'registration_page.dart'"
**الحل:** تأكد من وضع الملف في مجلد `lib`

### المشكلة: الخط لا يظهر بشكل صحيح
**الحل:** استخدم `google_fonts` بدلاً من الخطوط المحلية

### المشكلة: النص معكوس
**الحل:** تأكد من إضافة `dir="rtl"` و `textDirection: TextDirection.rtl`

---

## 📞 هل تحتاج مساعدة؟

راجع ملف `FLUTTER_README.md` للتفاصيل الكاملة
أو `integration_example.dart` لأمثلة التكامل

---

**استمتع بالتطوير! 🎉**
