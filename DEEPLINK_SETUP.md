# إعداد Deep Link لاستعادة كلمة المرور

## الخطوة 1: Supabase Dashboard
1. افتح: Authentication > URL Configuration
2. Site URL: `madrasati://login`
3. Redirect URLs — أضف هذين:
   - `madrasati://reset-password`
   - `madrasati://login`

## الخطوة 2: AndroidManifest.xml
افتح: android/app/src/main/AndroidManifest.xml
داخل <activity android:name=".MainActivity"> أضف:

```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW"/>
    <category android:name="android.intent.category.DEFAULT"/>
    <category android:name="android.intent.category.BROWSABLE"/>
    <data android:scheme="madrasati"/>
</intent-filter>
```

## ملاحظة مهمة: كلمات المرور
لا يمكن عرض كلمات مرور المستخدمين حتى للأدمن — هذا بسبب أن Supabase يخزنها
مشفرة (bcrypt hash) ولا يمكن فك تشفيرها. البديل الآمن:
الأدمن يضغط زر "إرسال رابط تغيير كلمة المرور" للمستخدم المعني.

## بيانات حساب الأدمن الحالي
البريد: alajab2428@gmail.com
الدور: admin ✅
المدرسة: مدرسة المستقبل النموذجية (DEMO2025) ✅
