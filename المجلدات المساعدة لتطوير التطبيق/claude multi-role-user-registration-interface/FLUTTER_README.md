# صفحة تسجيل مستخدم جديد - Flutter

## 📱 نظرة عامة
واجهة تسجيل مستخدم جديد مصممة بالكامل باستخدام Flutter و Dart مع دعم كامل للغة العربية وثلاثة أنواع من المستخدمين:
- 👨‍👩‍👧 **ولي أمر** - لمتابعة تقدم الأبناء الدراسي
- 👨‍🏫 **معلم** - لإدارة الفصول والطلاب  
- 🎓 **طالب** - للوصول للدروس والمواد

## 🚀 كيفية الاستخدام

### الخطوة 1: نسخ الملفات
انسخ الملف `registration_page.dart` إلى مجلد `lib` في مشروع Flutter الخاص بك.

### الخطوة 2: تحديث pubspec.yaml
أضف خط Cairo العربي إلى ملف `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  
  fonts:
    - family: Cairo
      fonts:
        - asset: fonts/Cairo-Regular.ttf
        - asset: fonts/Cairo-Bold.ttf
          weight: 700
```

### الخطوة 3: تحميل خط Cairo
1. قم بإنشاء مجلد `fonts` في جذر المشروع
2. حمل خط Cairo من [Google Fonts](https://fonts.google.com/specimen/Cairo)
3. ضع ملفات الخط في مجلد `fonts`

**بديل أسهل:** استخدم حزمة google_fonts:

```yaml
dependencies:
  google_fonts: ^6.1.0
```

ثم في الكود، استبدل:
```dart
theme: ThemeData(
  fontFamily: 'Cairo',
),
```
بـ:
```dart
import 'package:google_fonts/google_fonts.dart';

theme: ThemeData(
  textTheme: GoogleFonts.cairoTextTheme(),
),
```

### الخطوة 4: استخدام الصفحة
في ملف `main.dart` الخاص بك:

```dart
import 'package:flutter/material.dart';
import 'registration_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تسجيل مستخدم جديد',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        fontFamily: 'Cairo',
        useMaterial3: true,
      ),
      home: const RegistrationPage(),
    );
  }
}
```

## ✨ المميزات

### 1. تصميم متجاوب وجميل
- تدرجات لونية جذابة لكل نوع مستخدم
- أيقونات Material Design واضحة
- تأثيرات تفاعلية عند اللمس
- تصميم يتكيف مع جميع أحجام الشاشات

### 2. دعم كامل للعربية
- اتجاه RTL صحيح
- خط Cairo الجميل والواضح
- جميع النصوص والرسائل بالعربية

### 3. نماذج مخصصة
كل نوع مستخدم له حقول خاصة به:

**الطالب:**
- الرقم الطلابي
- الصف الدراسي (من 1 إلى 12)

**المعلم:**
- التخصص/المادة (رياضيات، علوم، عربي، إلخ)

**ولي الأمر:**
- عدد الأبناء

### 4. حقول مشتركة
- الاسم الكامل
- البريد الإلكتروني
- كلمة المرور وتأكيدها
- رقم الجوال
- موافقة على الشروط والأحكام

### 5. التحقق من البيانات (Validation)
- جميع الحقول المطلوبة مفعلة
- التحقق من صحة البريد الإلكتروني
- التأكد من تطابق كلمة المرور
- التحقق من طول كلمة المرور (6 أحرف على الأقل)

## 🎨 تخصيص التصميم

### تغيير الألوان
يمكنك تغيير ألوان كل نوع مستخدم في قائمة `userTypes`:

```dart
UserTypeOption(
  type: UserType.parent,
  title: 'ولي أمر',
  description: 'متابعة تقدم الأبناء الدراسي',
  icon: Icons.family_restroom,
  colors: [Color(0xFF3B82F6), Color(0xFF2563EB)], // غير هذه الألوان
),
```

### تغيير الأيقونات
غير قيمة `icon` لأي `IconData` من Material Icons:

```dart
icon: Icons.school, // يمكنك استخدام أي أيقونة
```

### إضافة حقول جديدة
أضف حقول إضافية باستخدام `_buildTextField`:

```dart
_buildTextField(
  controller: _newFieldController,
  label: 'اسم الحقل',
  icon: Icons.add,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'الرجاء إدخال البيانات';
    }
    return null;
  },
),
```

## 🔧 معالجة البيانات

عند الضغط على زر "إنشاء الحساب"، يتم استدعاء دالة `_handleSubmit()`.

يمكنك تعديلها لإرسال البيانات إلى API أو قاعدة بيانات:

```dart
void _handleSubmit() async {
  if (_formKey.currentState!.validate() && acceptTerms) {
    // جمع البيانات
    Map<String, dynamic> userData = {
      'type': selectedType.toString(),
      'fullName': _fullNameController.text,
      'email': _emailController.text,
      'password': _passwordController.text,
      'phone': _phoneController.text,
    };
    
    // إضافة الحقول المخصصة حسب النوع
    if (selectedType == UserType.student) {
      userData['studentId'] = _studentIdController.text;
      userData['grade'] = selectedGrade;
    }
    
    // إرسال البيانات للـ API
    // await apiService.register(userData);
    
    // عرض رسالة نجاح
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نجح التسجيل'),
        content: const Text('تم إنشاء الحساب بنجاح!'),
      ),
    );
  }
}
```

## 📦 الحزم الموصى بها (اختياري)

لتحسين المشروع، يمكنك إضافة هذه الحزم:

```yaml
dependencies:
  # خطوط Google
  google_fonts: ^6.1.0
  
  # طلبات HTTP
  dio: ^5.4.0
  http: ^1.1.0
  
  # إدارة الحالة
  provider: ^6.1.1
  riverpod: ^2.4.9
  
  # التخزين المحلي
  shared_preferences: ^2.2.2
  
  # التحقق من البيانات
  form_validator: ^1.0.0
```

## 🔐 نصائح أمنية

1. **لا تخزن كلمات المرور بشكل نصي** - استخدم التشفير
2. **استخدم HTTPS** للاتصال بالـ API
3. **تحقق من البيانات** على جانب الخادم أيضاً
4. **استخدم JWT** للمصادقة والتفويض

## 📱 لقطات الشاشة

الصفحة تحتوي على:
- شاشة اختيار نوع المستخدم (3 بطاقات جميلة)
- نموذج التسجيل مع جميع الحقول المطلوبة
- تصميم متجاوب يعمل على جميع الأجهزة

## 🤝 المساهمة

يمكنك تحسين الكود وإضافة المزيد من المميزات مثل:
- صفحة تسجيل الدخول
- نسيت كلمة المرور
- التحقق من البريد الإلكتروني
- تسجيل الدخول بالبصمة
- تسجيل الدخول بحسابات Google/Apple

## 📄 الترخيص

هذا الكود مفتوح المصدر ومتاح للاستخدام الحر.

---

**ملاحظة:** تذكر تشغيل `flutter pub get` بعد إضافة أي حزم جديدة!

تم التطوير بـ ❤️ باستخدام Flutter
