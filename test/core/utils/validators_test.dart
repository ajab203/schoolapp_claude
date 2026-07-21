import 'package:flutter_test/flutter_test.dart';
import 'package:school_app/core/utils/validators.dart';

void main() {
  group('AppValidators.email()', () {
    test('يُرجع خطأ عندما يكون البريد فارغاً', () {
      expect(AppValidators.email(null), isNotNull);
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('   '), isNotNull);
    });

    test('يُرجع null للبريد الصحيح', () {
      expect(AppValidators.email('user@example.com'), isNull);
      expect(AppValidators.email('test@school.edu.sa'), isNull);
      expect(AppValidators.email('a.b@c.co'), isNull);
      expect(AppValidators.email('user+tag@domain.org'), isNull);
    });

    test('يُرجع خطأ للبريد غير الصحيح', () {
      expect(AppValidators.email('user@'), isNotNull);
      expect(AppValidators.email('@domain.com'), isNotNull);
      expect(AppValidators.email('user'), isNotNull);
      expect(AppValidators.email('user@.com'), isNotNull);
      expect(AppValidators.email('   user@example.com   '), isNull);
    });
  });

  group('AppValidators.password()', () {
    test('يُرجع خطأ عندما تكون كلمة المرور فارغة', () {
      expect(AppValidators.password(null), isNotNull);
      expect(AppValidators.password(''), isNotNull);
    });

    test('يُرجع خطأ عندما تكون أقل من 8 خانات', () {
      expect(AppValidators.password('Ab1!'), isNotNull);
      expect(AppValidators.password('1234567'), isNotNull);
      expect(AppValidators.password('Abc!12'), isNotNull);
    });

    test('يُرجع خطأ عندما تفتقر لرمز خاص', () {
      final result = AppValidators.password('Password1');
      expect(result, isNotNull);
      expect(result, contains('رمز'));
    });

    test('يُرجع خطأ عندما تفتقر لرقم', () {
      final result = AppValidators.password('Password!');
      expect(result, isNotNull);
      expect(result, contains('رقم'));
    });

    test('يُرجع خطأ عندما تفتقر لحرف كبير', () {
      final result = AppValidators.password('password1!');
      expect(result, isNotNull);
      expect(result, contains('كبير'));
    });

    test('يُرجع خطأ عندما تفتقر لحرف صغير', () {
      final result = AppValidators.password('PASSWORD1!');
      expect(result, isNotNull);
      expect(result, contains('صغير'));
    });

    test('يُرجع null لكلمة مرور صحيحة 8+ خانات', () {
      expect(AppValidators.password('Pass123!'), isNull);
      expect(AppValidators.password('Strong#2024'), isNull);
      expect(AppValidators.password('Abc@1234'), isNull);
      expect(AppValidators.password('V3ryStr0ng!Pwd'), isNull);
    });
  });

  group('AppValidators.name()', () {
    test('يُرجع خطأ عندما يكون الاسم فارغاً', () {
      expect(AppValidators.name(null), isNotNull);
      expect(AppValidators.name(''), isNotNull);
      expect(AppValidators.name('   '), isNotNull);
    });

    test('يُرجع خطأ عندما يكون حرفاً واحداً', () {
      expect(AppValidators.name('أ'), isNotNull);
      expect(AppValidators.name('A'), isNotNull);
    });

    test('يُرجع null للاسم الصحيح', () {
      expect(AppValidators.name('أحمد'), isNull);
      expect(AppValidators.name('Mohammed'), isNull);
      expect(AppValidators.name('محمد أحمد علي'), isNull);
    });

    test('يستخدم اسم الحقل المخصص في رسالة الخطأ', () {
      final result = AppValidators.name(null, 'الاسم الكامل');
      expect(result, contains('الاسم الكامل'));
    });

    test('يقبل حرفين بالضبط', () {
      expect(AppValidators.name('أب'), isNull);
    });
  });

  group('AppValidators.schoolCode()', () {
    test('يُرجع خطأ عندما يكون الكود فارغاً', () {
      expect(AppValidators.schoolCode(null), isNotNull);
      expect(AppValidators.schoolCode(''), isNotNull);
      expect(AppValidators.schoolCode('   '), isNotNull);
    });

    test('يُرجع خطأ عندما يكون أقل من 4 خانات', () {
      expect(AppValidators.schoolCode('AB'), isNotNull);
      expect(AppValidators.schoolCode('12'), isNotNull);
      expect(AppValidators.schoolCode('A1'), isNotNull);
    });

    test('يُرجع خطأ عندما يحتوي على أحرف صغيرة', () {
      expect(AppValidators.schoolCode('abcd'), isNotNull);
      expect(AppValidators.schoolCode('Code123'), isNotNull);
    });

    test('يُرجع خطأ عندما يحتوي على رموز خاصة', () {
      expect(AppValidators.schoolCode('AB-12'), isNotNull);
      expect(AppValidators.schoolCode('SCH_OOL'), isNotNull);
    });

    test('يُرجع null للكود الصحيح', () {
      expect(AppValidators.schoolCode('ABCD'), isNull);
      expect(AppValidators.schoolCode('DEMO2025'), isNull);
      expect(AppValidators.schoolCode('SCHOOL1'), isNull);
    });

    test('يقبل بالضبط 4 خانات', () {
      expect(AppValidators.schoolCode('ABCD'), isNull);
      expect(AppValidators.schoolCode('1234'), isNull);
    });
  });

  group('AppValidators.phone()', () {
    test('يُرجع null عندما يكون الهاتف فارغاً وغير مطلوب', () {
      expect(AppValidators.phone(null), isNull);
      expect(AppValidators.phone(''), isNull);
    });

    test('يُرجع خطأ عندما يكون الهاتف فارغاً ومطلوباً', () {
      expect(AppValidators.phone(null, required: true), isNotNull);
      expect(AppValidators.phone('', required: true), isNotNull);
    });

    test('يُرجع خطأ عندما يحتوي على أحرف', () {
      expect(AppValidators.phone('123abc'), isNotNull);
      expect(AppValidators.phone('09-123'), isNotNull);
    });

    test('يُرجع خطأ عندما يكون أقل من عدد الخانات المطلوب', () {
      expect(AppValidators.phone('12345', digits: 9), isNotNull);
    });

    test('يُرجع null للرقم الصحيح', () {
      expect(AppValidators.phone('0912345678'), isNull);
      expect(AppValidators.phone('123456789'), isNull);
    });

    test('يتجاهل المسافات والشرطات', () {
      expect(AppValidators.phone('091 234 5678'), isNull);
      expect(AppValidators.phone('091-234-5678'), isNull);
    });
  });

  group('AppValidators.required()', () {
    test('يُرجع خطأ عندما تكون القيمة فارغة', () {
      expect(AppValidators.required(null), isNotNull);
      expect(AppValidators.required(''), isNotNull);
      expect(AppValidators.required('   '), isNotNull);
    });

    test('يُرجع null عندما تكون القيمة موجودة', () {
      expect(AppValidators.required('قيمة'), isNull);
    });

    test('يستخدم اسم الحقل المخصص', () {
      final result = AppValidators.required(null, 'العنوان');
      expect(result, contains('العنوان'));
    });
  });
}
