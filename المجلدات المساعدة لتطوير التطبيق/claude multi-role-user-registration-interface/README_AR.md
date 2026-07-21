# 🎓 صفحة تسجيل مستخدم جديد - Flutter

<div dir="rtl">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Arabic](https://img.shields.io/badge/اللغة-العربية-green?style=for-the-badge)

## 📱 نظرة عامة

واجهة تسجيل مستخدم جديد احترافية وجميلة مصممة بالكامل باستخدام **Flutter** مع دعم كامل للغة العربية. تدعم ثلاثة أنواع من المستخدمين:

<div align="center">

| 👨‍👩‍👧 ولي أمر | 👨‍🏫 معلم | 🎓 طالب |
|:---:|:---:|:---:|
| متابعة تقدم الأبناء | إدارة الفصول | الوصول للدروس |

</div>

---

## ✨ المميزات

- 🎨 **تصميم عصري وجذاب** - واجهة مستخدم مصممة بعناية مع تدرجات لونية جميلة
- 🌍 **دعم كامل للعربية** - RTL، خط Cairo، جميع النصوص بالعربية
- 📱 **متجاوب** - يعمل على جميع أحجام الشاشات (جوال، تابلت، سطح المكتب)
- ✅ **التحقق من البيانات** - Validation شامل لجميع الحقول
- 🎯 **نماذج مخصصة** - حقول خاصة لكل نوع مستخدم
- 🚀 **سهل التخصيص** - كود منظم وواضح
- 📦 **جاهز للاستخدام** - انسخ والصق مباشرة في مشروعك

---

## 📸 لقطات الشاشة

### شاشة اختيار نوع المستخدم
```
┌─────────────────────────────────────┐
│       إنشاء حساب جديد              │
│                                     │
│  ┌──────┐  ┌──────┐  ┌──────┐      │
│  │ 👨‍👩‍👧 │  │ 👨‍🏫 │  │ 🎓  │      │
│  │ ولي  │  │ معلم │  │طالب │      │
│  │ أمر  │  │      │  │     │      │
│  └──────┘  └──────┘  └──────┘      │
└─────────────────────────────────────┘
```

### نموذج التسجيل
```
┌─────────────────────────────────────┐
│  🎓 طالب                            │
│  ─────────────────────────────────  │
│  الاسم الكامل     [______________] │
│  البريد الإلكتروني[______________] │
│  كلمة المرور      [______________] │
│  تأكيد كلمة المرور[______________] │
│  رقم الجوال       [______________] │
│  الرقم الطلابي    [______________] │
│  الصف الدراسي     [▼ اختر الصف  ] │
│  ☑ أوافق على الشروط والأحكام       │
│  ┌──────────────────────────────┐  │
│  │      إنشاء الحساب          │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
```

---

## 🚀 البدء السريع

### 1. نسخ الملف
```bash
# انسخ registration_page.dart إلى مشروعك
cp registration_page.dart your_project/lib/screens/
```

### 2. تثبيت الخط العربي
```bash
# استخدم Google Fonts (الطريقة السهلة)
flutter pub add google_fonts
```

### 3. التشغيل
```bash
flutter pub get
flutter run
```

**🎉 هذا كل شيء! التطبيق جاهز الآن**

---

## 📚 الملفات المتوفرة

| الملف | الوصف | الاستخدام |
|------|------|---------|
| **registration_page.dart** | الملف الرئيسي للصفحة | ✅ **ضروري** |
| **QUICK_START.md** | دليل البدء السريع | للمبتدئين |
| **FLUTTER_README.md** | دليل شامل مفصل | للفهم العميق |
| **integration_example.dart** | أمثلة التكامل | للمطورين المتقدمين |
| **CODE_SNIPPETS.md** | أكواد جاهزة للنسخ | مرجع سريع |
| **FILES_SUMMARY.md** | ملخص جميع الملفات | نظرة عامة |
| **pubspec.yaml** | إعدادات Flutter | للمرجع |

---

## 🎯 من أين تبدأ؟

### للمبتدئين 🌱
1. اقرأ `QUICK_START.md` للبدء السريع
2. انسخ `registration_page.dart`
3. شغل التطبيق!

### للمطورين المحترفين 💪
1. اقرأ `FLUTTER_README.md` للفهم الكامل
2. استخدم أمثلة من `integration_example.dart`
3. راجع `CODE_SNIPPETS.md` للأكواد الجاهزة
4. خصص حسب احتياجك

---

## 💡 مثال بسيط للاستخدام

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/registration_page.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تسجيل مستخدم جديد',
      home: RegistrationPage(),
    );
  }
}
```

---

## 🎨 التخصيص

### تغيير الألوان
```dart
// في registration_page.dart
colors: [Color(0xFF3B82F6), Color(0xFF2563EB)]  // أزرق
colors: [Color(0xFF22C55E), Color(0xFF16A34A)]  // أخضر
colors: [Color(0xFFA855F7), Color(0xFF9333EA)]  // بنفسجي
```

### إضافة حقول جديدة
```dart
_buildTextField(
  controller: _newFieldController,
  label: 'حقل جديد',
  icon: Icons.add,
  validator: (value) => value?.isEmpty ?? true ? 'مطلوب' : null,
),
```

---

## 🔧 الحقول المتوفرة

### حقول مشتركة (جميع الأنواع)
- ✅ الاسم الكامل
- ✅ البريد الإلكتروني
- ✅ كلمة المرور + تأكيد
- ✅ رقم الجوال

### حقول الطالب
- 📚 الرقم الطلابي
- 📖 الصف الدراسي (1-12)

### حقول المعلم
- 📝 التخصص/المادة

### حقول ولي الأمر
- 👨‍👩‍👧 عدد الأبناء

---

## 🌐 التكامل مع API

```dart
// معالجة التسجيل
Future<void> _handleSubmit() async {
  if (_formKey.currentState!.validate() && acceptTerms) {
    final userData = {
      'type': selectedType.toString(),
      'fullName': _fullNameController.text,
      'email': _emailController.text,
      // ... باقي البيانات
    };
    
    // إرسال للـ API
    final response = await ApiService.register(userData);
    
    if (response['success']) {
      Navigator.push(...); // الانتقال للصفحة الرئيسية
    }
  }
}
```

راجع `integration_example.dart` لأمثلة كاملة.

---

## 📦 الحزم الموصى بها

```yaml
dependencies:
  # أساسية
  flutter:
    sdk: flutter
  
  # الخطوط
  google_fonts: ^6.1.0
  
  # الشبكة
  dio: ^5.4.0
  http: ^1.1.0
  
  # التخزين
  shared_preferences: ^2.2.2
  
  # إدارة الحالة
  provider: ^6.1.1
```

---

## ✅ قائمة التحقق

- [ ] نسخت `registration_page.dart`
- [ ] ثبت `google_fonts` أو خط Cairo
- [ ] شغلت `flutter pub get`
- [ ] اختبرت التطبيق
- [ ] خصصت الألوان والنصوص
- [ ] أضفت معالجة API (اختياري)
- [ ] أضفت التخزين المحلي (اختياري)

---

## 🐛 حل المشاكل الشائعة

### المشكلة: الخط لا يظهر
```bash
flutter pub add google_fonts
```

### المشكلة: النص معكوس
```dart
// تأكد من إضافة
textDirection: TextDirection.rtl
```

### المشكلة: Validation لا يعمل
```dart
// تأكد من إضافة
final _formKey = GlobalKey<FormState>();
```

راجع `QUICK_START.md` للمزيد من الحلول.

---

## 🎓 الخطوات التالية

بعد الانتهاء من التسجيل، يمكنك إضافة:

1. ✅ صفحة تسجيل الدخول
2. 🔐 نسيت كلمة المرور
3. ✉️ التحقق من البريد الإلكتروني
4. 🔄 تحديث الملف الشخصي
5. 🌍 متعدد اللغات (i18n)
6. 🎨 الوضع الليلي (Dark Mode)
7. 📱 تسجيل الدخول بالبصمة
8. 🔗 تسجيل الدخول بـ Google/Apple

---

## 📊 الإحصائيات

- **الأسطر البرمجية:** ~700 سطر
- **الملفات:** 7 ملفات
- **الوثائق:** 6 ملفات توثيق
- **أمثلة الكود:** 50+ مثال
- **الأيقونات:** Material Icons
- **الخطوط:** Cairo
- **الألوان:** 6 تدرجات جاهزة

---

## 🤝 المساهمة

يمكنك تحسين الكود وإضافة مميزات جديدة. جميع المساهمات مرحب بها!

---

## 📄 الترخيص

هذا المشروع مفتوح المصدر ومتاح للاستخدام الحر.

---

## 📞 الدعم

### واجهت مشكلة؟
- راجع `QUICK_START.md` للحلول السريعة
- راجع `FLUTTER_README.md` للتفاصيل
- راجع `CODE_SNIPPETS.md` للأكواد الجاهزة

### تريد التخصيص؟
- راجع قسم التخصيص في `FLUTTER_README.md`
- استخدم الأمثلة من `integration_example.dart`
- راجع `CODE_SNIPPETS.md` للأكواد الجاهزة

---

## 🌟 ميزات قادمة

- [ ] دعم Riverpod لإدارة الحالة
- [ ] دعم GetX
- [ ] نماذج جاهزة للـ API
- [ ] اختبارات آلية (Unit Tests)
- [ ] دعم التعددية اللغوية (i18n)
- [ ] مكتبة Widgets قابلة لإعادة الاستخدام

---

## 💖 شكر خاص

تم التطوير بـ ❤️ للمجتمع العربي

---

<div align="center">

**جاهز للبدء؟**

[📖 اقرأ دليل البدء السريع](QUICK_START.md) • [💻 شاهد الأمثلة](integration_example.dart) • [📝 الأكواد الجاهزة](CODE_SNIPPETS.md)

</div>

---

**نسخة:** 1.0.0  
**آخر تحديث:** 2024  
**Flutter SDK:** >=3.0.0

</div>
