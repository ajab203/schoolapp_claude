// مثال على كيفية دمج صفحة التسجيل مع باقي التطبيق

import 'package:flutter/material.dart';

// ===== 1. نموذج بيانات المستخدم =====
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserType type;
  final String? studentId;
  final String? grade;
  final String? subject;
  final int? numberOfChildren;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.type,
    this.studentId,
    this.grade,
    this.subject,
    this.numberOfChildren,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'type': type.toString(),
      'studentId': studentId,
      'grade': grade,
      'subject': subject,
      'numberOfChildren': numberOfChildren,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['fullName'],
      email: json['email'],
      phone: json['phone'],
      type: UserType.values.firstWhere(
        (e) => e.toString() == json['type'],
      ),
      studentId: json['studentId'],
      grade: json['grade'],
      subject: json['subject'],
      numberOfChildren: json['numberOfChildren'],
    );
  }
}

enum UserType { parent, teacher, student }

// ===== 2. خدمة API للتسجيل =====
class AuthService {
  // محاكاة طلب API
  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(seconds: 2));
    
    // هنا يمكنك استخدام dio أو http لإرسال البيانات للخادم
    /*
    final response = await dio.post(
      'https://api.example.com/register',
      data: userData,
    );
    return response.data;
    */
    
    // محاكاة استجابة ناجحة
    return {
      'success': true,
      'message': 'تم التسجيل بنجاح',
      'user': {
        'id': '12345',
        ...userData,
      },
      'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
    };
  }

  // محاكاة تسجيل الدخول
  Future<Map<String, dynamic>> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'success': true,
      'message': 'تم تسجيل الدخول بنجاح',
      'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
    };
  }
}

// ===== 3. صفحة التسجيل المحدثة مع API =====
class RegistrationPageWithAPI extends StatefulWidget {
  const RegistrationPageWithAPI({super.key});

  @override
  State<RegistrationPageWithAPI> createState() => _RegistrationPageWithAPIState();
}

class _RegistrationPageWithAPIState extends State<RegistrationPageWithAPI> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  Future<void> handleSubmit(Map<String, dynamic> userData) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authService.register(userData);
      
      if (response['success']) {
        // التسجيل نجح
        if (mounted) {
          // الانتقال إلى الصفحة الرئيسية
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => HomePage(
                user: UserModel.fromJson(response['user']),
              ),
            ),
          );
        }
      }
    } catch (error) {
      // معالجة الأخطاء
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // استخدم صفحة التسجيل الأصلية
    // وأضف مؤشر التحميل عند الإرسال
    return Stack(
      children: [
        // RegistrationPage(onSubmit: handleSubmit),
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}

// ===== 4. الصفحة الرئيسية بعد التسجيل =====
class HomePage extends StatelessWidget {
  final UserModel user;

  const HomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الصفحة الرئيسية'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 100,
            ),
            const SizedBox(height: 20),
            const Text(
              'تم التسجيل بنجاح!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text('مرحباً ${user.fullName}'),
            const SizedBox(height: 10),
            Text('نوع الحساب: ${_getUserTypeText(user.type)}'),
          ],
        ),
      ),
    );
  }

  String _getUserTypeText(UserType type) {
    switch (type) {
      case UserType.parent:
        return 'ولي أمر';
      case UserType.teacher:
        return 'معلم';
      case UserType.student:
        return 'طالب';
    }
  }
}

// ===== 5. مثال على التحقق من صحة كلمة المرور =====
class PasswordValidator {
  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'الرجاء إدخال كلمة المرور';
    }
    
    if (value.length < 8) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
    }
    
    // التحقق من وجود حرف كبير
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'كلمة المرور يجب أن تحتوي على حرف كبير واحد على الأقل';
    }
    
    // التحقق من وجود رقم
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
    }
    
    // التحقق من وجود رمز خاص
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'كلمة المرور يجب أن تحتوي على رمز خاص واحد على الأقل';
    }
    
    return null;
  }
}

// ===== 6. مثال على استخدام SharedPreferences لحفظ البيانات =====
/*
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';

  // حفظ بيانات المستخدم
  static Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json.encode(user.toJson()));
  }

  // استرجاع بيانات المستخدم
  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return UserModel.fromJson(json.decode(userJson));
    }
    return null;
  }

  // حفظ التوكن
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // استرجاع التوكن
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // تسجيل الخروج
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
  }
}
*/

// ===== 7. مثال على استخدام Provider لإدارة الحالة =====
/*
import 'package:provider/provider.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _isAuthenticated = false;

  UserModel? get user => _user;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> register(Map<String, dynamic> userData) async {
    try {
      final authService = AuthService();
      final response = await authService.register(userData);
      
      if (response['success']) {
        _user = UserModel.fromJson(response['user']);
        _token = response['token'];
        _isAuthenticated = true;
        
        // حفظ البيانات محلياً
        await StorageService.saveUser(_user!);
        await StorageService.saveToken(_token!);
        
        notifyListeners();
      }
    } catch (error) {
      rethrow;
    }
  }

  Future<void> logout() async {
    _user = null;
    _token = null;
    _isAuthenticated = false;
    await StorageService.logout();
    notifyListeners();
  }

  Future<void> checkAuth() async {
    final user = await StorageService.getUser();
    final token = await StorageService.getToken();
    
    if (user != null && token != null) {
      _user = user;
      _token = token;
      _isAuthenticated = true;
      notifyListeners();
    }
  }
}

// في main.dart
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const MyApp(),
    ),
  );
}

// استخدام Provider في الصفحة
class SomeWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (authProvider.isAuthenticated) {
      return HomePage(user: authProvider.user!);
    } else {
      return RegistrationPage();
    }
  }
}
*/

// ===== 8. مثال على صفحة Splash للتحقق من المصادقة =====
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    await Future.delayed(const Duration(seconds: 2));
    
    // التحقق من وجود مستخدم محفوظ
    // final user = await StorageService.getUser();
    
    if (mounted) {
      // if (user != null) {
      //   Navigator.pushReplacement(...);
      // } else {
      //   Navigator.pushReplacement(...);
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4F46E5), Color(0xFF9333EA)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school,
                size: 100,
                color: Colors.white,
              ),
              SizedBox(height: 20),
              Text(
                'المنصة التعليمية',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 40),
              CircularProgressIndicator(
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
