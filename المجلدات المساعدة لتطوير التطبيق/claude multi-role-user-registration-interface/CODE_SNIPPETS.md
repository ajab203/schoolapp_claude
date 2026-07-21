# 📝 مقتطفات كود مفيدة - Flutter Registration

مجموعة من الأكواد الجاهزة للنسخ واللصق مباشرة في مشروعك.

---

## 🎨 1. تخصيص الألوان

### تغيير ألوان نوع المستخدم
```dart
// في قائمة userTypes
UserTypeOption(
  type: UserType.parent,
  title: 'ولي أمر',
  description: 'متابعة تقدم الأبناء الدراسي',
  icon: Icons.family_restroom,
  colors: [
    Color(0xFFFF6B6B),  // أحمر فاتح
    Color(0xFFEE5A6F),  // أحمر داكن
  ],
),
```

### ألوان جاهزة للاستخدام
```dart
// أزرق
colors: [Color(0xFF3B82F6), Color(0xFF2563EB)]

// أخضر
colors: [Color(0xFF22C55E), Color(0xFF16A34A)]

// برتقالي
colors: [Color(0xFFF59E0B), Color(0xFFD97706)]

// وردي
colors: [Color(0xFFEC4899), Color(0xFFDB2777)]

// أحمر
colors: [Color(0xFFEF4444), Color(0xFFDC2626)]

// فيروزي
colors: [Color(0xFF14B8A6), Color(0xFF0D9488)]
```

---

## 🎯 2. إضافة حقول جديدة

### حقل نصي بسيط
```dart
_buildTextField(
  controller: _customFieldController,
  label: 'اسم الحقل',
  icon: Icons.text_fields,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'هذا الحقل مطلوب';
    }
    return null;
  },
),
```

### حقل رقم
```dart
_buildTextField(
  controller: _ageController,
  label: 'العمر',
  icon: Icons.calendar_today,
  keyboardType: TextInputType.number,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'الرجاء إدخال العمر';
    }
    if (int.tryParse(value) == null) {
      return 'الرجاء إدخال رقم صحيح';
    }
    return null;
  },
),
```

### قائمة منسدلة (Dropdown)
```dart
_buildDropdown(
  label: 'المدينة',
  icon: Icons.location_city,
  value: selectedCity,
  items: const ['الرياض', 'جدة', 'الدمام', 'مكة', 'المدينة'],
  onChanged: (value) {
    setState(() {
      selectedCity = value;
    });
  },
),
```

### حقل تاريخ
```dart
InkWell(
  onTap: () async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  },
  child: InputDecorator(
    decoration: InputDecoration(
      labelText: 'تاريخ الميلاد',
      suffixIcon: Icon(Icons.calendar_today),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    child: Text(
      selectedDate != null 
        ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
        : 'اختر التاريخ',
    ),
  ),
),
```

---

## 🔐 3. التحقق من البيانات (Validators)

### التحقق من البريد الإلكتروني
```dart
String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال البريد الإلكتروني';
  }
  
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!emailRegex.hasMatch(value)) {
    return 'البريد الإلكتروني غير صحيح';
  }
  
  return null;
}
```

### التحقق من رقم الجوال السعودي
```dart
String? validateSaudiPhone(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال رقم الجوال';
  }
  
  final phoneRegex = RegExp(r'^(05|5)[0-9]{8}$');
  if (!phoneRegex.hasMatch(value)) {
    return 'رقم الجوال يجب أن يبدأ بـ 05 ويحتوي على 10 أرقام';
  }
  
  return null;
}
```

### التحقق من كلمة مرور قوية
```dart
String? validateStrongPassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال كلمة المرور';
  }
  
  if (value.length < 8) {
    return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
  }
  
  if (!value.contains(RegExp(r'[A-Z]'))) {
    return 'يجب أن تحتوي على حرف كبير واحد';
  }
  
  if (!value.contains(RegExp(r'[a-z]'))) {
    return 'يجب أن تحتوي على حرف صغير واحد';
  }
  
  if (!value.contains(RegExp(r'[0-9]'))) {
    return 'يجب أن تحتوي على رقم واحد';
  }
  
  if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
    return 'يجب أن تحتوي على رمز خاص واحد';
  }
  
  return null;
}
```

---

## 🌐 4. الاتصال بـ API

### استخدام Dio لإرسال البيانات
```dart
import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.example.com',
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: userData,
      );
      
      return response.data;
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(e.response!.data['message']);
      } else {
        throw Exception('خطأ في الاتصال بالخادم');
      }
    }
  }
}
```

### استخدام HTTP package
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
  final response = await http.post(
    Uri.parse('https://api.example.com/auth/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(userData),
  );

  if (response.statusCode == 200 || response.statusCode == 201) {
    return jsonDecode(response.body);
  } else {
    throw Exception('فشل التسجيل: ${response.body}');
  }
}
```

---

## 💾 5. التخزين المحلي

### حفظ واسترجاع البيانات
```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// حفظ بيانات المستخدم
Future<void> saveUserData(Map<String, dynamic> userData) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('user_data', jsonEncode(userData));
}

// استرجاع بيانات المستخدم
Future<Map<String, dynamic>?> getUserData() async {
  final prefs = await SharedPreferences.getInstance();
  final userDataString = prefs.getString('user_data');
  
  if (userDataString != null) {
    return jsonDecode(userDataString);
  }
  return null;
}

// حفظ التوكن
Future<void> saveToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('auth_token', token);
}

// استرجاع التوكن
Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('auth_token');
}

// تسجيل الخروج (حذف البيانات)
Future<void> clearData() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('user_data');
  await prefs.remove('auth_token');
}
```

---

## 📱 6. التنقل بين الصفحات

### الانتقال لصفحة جديدة
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => HomePage(),
  ),
);
```

### الانتقال مع استبدال الصفحة الحالية
```dart
Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => HomePage(),
  ),
);
```

### الانتقال مع مسح كل الصفحات السابقة
```dart
Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(builder: (context) => HomePage()),
  (route) => false,
);
```

### العودة للصفحة السابقة
```dart
Navigator.pop(context);
```

### تمرير بيانات للصفحة التالية
```dart
// الصفحة الأولى
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ProfilePage(userId: '12345'),
  ),
);

// الصفحة الثانية (ProfilePage)
class ProfilePage extends StatelessWidget {
  final String userId;
  
  const ProfilePage({required this.userId});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile: $userId')),
    );
  }
}
```

---

## 🎭 7. الرسائل والتنبيهات

### SnackBar بسيط
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('تمت العملية بنجاح'),
    duration: Duration(seconds: 2),
  ),
);
```

### SnackBar ملون
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('حدث خطأ'),
    backgroundColor: Colors.red,
    action: SnackBarAction(
      label: 'إعادة المحاولة',
      textColor: Colors.white,
      onPressed: () {
        // إعادة المحاولة
      },
    ),
  ),
);
```

### Dialog بسيط
```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('تأكيد'),
    content: Text('هل أنت متأكد؟'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text('إلغاء'),
      ),
      ElevatedButton(
        onPressed: () {
          // تنفيذ العملية
          Navigator.pop(context);
        },
        child: Text('تأكيد'),
      ),
    ],
  ),
);
```

### Loading Dialog
```dart
// عرض
showDialog(
  context: context,
  barrierDismissible: false,
  builder: (context) => Center(
    child: CircularProgressIndicator(),
  ),
);

// إخفاء
Navigator.pop(context);
```

---

## 🔄 8. إدارة الحالة مع Provider

### إعداد Provider
```dart
import 'package:provider/provider.dart';

// في main.dart
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MyApp(),
    ),
  );
}
```

### استخدام Provider
```dart
// القراءة
final authProvider = Provider.of<AuthProvider>(context);
final user = authProvider.user;

// أو باستخدام Consumer
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    return Text(authProvider.user?.name ?? 'غير معروف');
  },
),
```

### تحديث البيانات
```dart
final authProvider = Provider.of<AuthProvider>(context, listen: false);
await authProvider.register(userData);
```

---

## 🖼️ 9. تحميل وعرض الصور

### اختيار صورة من المعرض
```dart
import 'package:image_picker/image_picker.dart';

final ImagePicker _picker = ImagePicker();

Future<void> pickImage() async {
  final XFile? image = await _picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 800,
    maxHeight: 800,
  );
  
  if (image != null) {
    setState(() {
      selectedImage = File(image.path);
    });
  }
}
```

### عرض صورة من الإنترنت
```dart
Image.network(
  'https://example.com/image.jpg',
  loadingBuilder: (context, child, loadingProgress) {
    if (loadingProgress == null) return child;
    return CircularProgressIndicator();
  },
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.error);
  },
)
```

---

## 🎨 10. Widgets مخصصة

### زر مع تدرج لوني
```dart
Widget gradientButton({
  required String text,
  required VoidCallback onPressed,
  List<Color>? colors,
}) {
  return Container(
    height: 56,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: colors ?? [Color(0xFF4F46E5), Color(0xFF9333EA)],
      ),
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: (colors?[0] ?? Color(0xFF4F46E5)).withOpacity(0.3),
          blurRadius: 15,
          spreadRadius: 2,
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ),
  );
}
```

### بطاقة مع ظل
```dart
Widget shadowCard({required Widget child}) {
  return Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 20,
          spreadRadius: 5,
        ),
      ],
    ),
    child: child,
  );
}
```

---

## 🔍 11. البحث والتصفية

### بحث في قائمة
```dart
List<String> allItems = ['معلم', 'طالب', 'ولي أمر'];
List<String> filteredItems = [];

void filterList(String query) {
  setState(() {
    filteredItems = allItems
        .where((item) => item.contains(query))
        .toList();
  });
}
```

---

## 📊 12. معالجة الأخطاء

### Try-Catch مع رسائل مفيدة
```dart
Future<void> submitForm() async {
  try {
    setState(() => isLoading = true);
    
    await apiService.register(userData);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم التسجيل بنجاح')),
    );
    
  } on DioException catch (e) {
    String errorMessage = 'حدث خطأ غير متوقع';
    
    if (e.response?.statusCode == 400) {
      errorMessage = 'البيانات المدخلة غير صحيحة';
    } else if (e.response?.statusCode == 409) {
      errorMessage = 'البريد الإلكتروني مسجل مسبقاً';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      errorMessage = 'انتهت مهلة الاتصال';
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
      ),
    );
    
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('حدث خطأ: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
    
  } finally {
    setState(() => isLoading = false);
  }
}
```

---

**نسخ سعيد! 📋✨**
