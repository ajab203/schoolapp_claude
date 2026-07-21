# 🎓 SchoolApp — claude_directions.md
## الدليل الشامل للتطبيق (Master Reference Guide)

> **الغرض:** هذا الملف هو المرجع المعماري والتصميمي الكامل للتطبيق.
> يُستخدم للفهم العميق للمشروع، القرارات التقنية، وتوجيه أي مطور يعمل على الكود.
> **المصادر:** README.md + DEVELOPER_INSTRUCTIONS.md + مدرستي.txt + تحليل Claude Sonnet 4.6
> **آخر تحديث:** 2026-05-19

---

## 📑 فهرس المحتويات

1. [هوية المشروع والرؤية](#1-هوية-المشروع-والرؤية)
2. [المكدّس التقني (Tech Stack)](#2-المكدّس-التقني)
3. [هيكل المجلدات](#3-هيكل-المجلدات)
4. [قاعدة البيانات — Supabase Schema الكامل](#4-قاعدة-البيانات)
5. [نظام الأمان والمصادقة](#5-نظام-الأمان-والمصادقة)
6. [إدارة الحالة والمعمارية](#6-إدارة-الحالة-والمعمارية)
7. [الهوية البصرية والتصميم](#7-الهوية-البصرية-والتصميم)
8. [لوحات التحكم لكل دور](#8-لوحات-التحكم)
9. [أنظمة الـ Real-time والـ Offline](#9-real-time-و-offline)
10. [الأكواد المرجعية الجاهزة](#10-الأكواد-المرجعية)
11. [إعداد البيئة والتشغيل](#11-إعداد-البيئة)
12. [التناقضات التقنية وكيفية حلها](#12-التناقضات-التقنية)
13. [تحليل ملفات JSON والفوائد المستخرجة](#13-تحليل-ملفات-json)

---

## 1️⃣ هوية المشروع والرؤية

### اسم التطبيق
**SchoolApp** — نظام إدارة المدارس الذكي (مدرستي)

### الرؤية
تطبيق متكامل مبني بـ **Flutter + Supabase** يهدف إلى تسهيل التواصل وإدارة العملية التعليمية بأسلوب عصري وفخم. يتميز بتصميم **"Earthy Elegance"** الفريد الذي يوفر تجربة مستخدم مريحة وجذابة.

### المستخدمون المستهدفون
| الدور | الوصف | الثيم اللوني |
|-------|-------|-------------|
| 👨‍💼 المدير (Admin) | إدارة المدرسة كاملة، الإحصائيات، الموافقات | Mocha & Gold |
| 👨‍🏫 المعلم (Teacher) | إدارة الصفوف، الدرجات، الحضور | Olive & Sage |
| 👨‍👩‍👦 ولي الأمر (Parent) | متابعة الأبناء، الواجبات، الدرجات | Terracotta & Rose |
| 👨‍🎓 الطالب (Student) | متابعة ذاتية للواجبات والدرجات والجدول | Sky Blue & Mint |

### القيم الجوهرية للتصميم
- **الفخامة التربوية:** كل عنصر بصري يعكس مكانة التعليم
- **الدفء الإنساني:** ألوان ترابية تخلق بيئة آمنة ومريحة
- **الوضوح الوظيفي:** كل دور يعرف "أين هو" بمجرد النظر
- **الأمان أولاً:** لا بيانات تتسرب، لا صلاحيات تُخترق

---

## 2️⃣ المكدّس التقني

### التطبيق الأساسي (Mobile)
```yaml
# pubspec.yaml — المتطلبات الكاملة
name: school_app
description: نظام إدارة المدارس الذكي

environment:
  sdk: ">=3.0.0 <4.0.0"
  flutter: ">=3.x.x"

dependencies:
  flutter:
    sdk: flutter

  # Backend
  supabase_flutter: ^2.0.0

  # State Management (الموصى به: Riverpod)
  flutter_riverpod: ^2.4.0
  # أو البديل:
  # flutter_bloc: ^8.1.3
  # provider: ^6.0.2  # (المذكور في DEVELOPER_INSTRUCTIONS - يمكن الإبقاء عليه مؤقتاً)

  # Local Storage (Offline Support)
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  objectbox: ^2.3.0  # بديل أسرع من Hive

  # Connectivity
  connectivity_plus: ^5.0.2

  # UI & Animations
  animate_do: ^3.3.4
  flutter_svg: ^2.0.0
  cached_network_image: ^3.3.0

  # Fonts
  google_fonts: ^6.1.0  # Tajawal, Playfair Display, DM Sans

  # Notifications
  firebase_messaging: ^14.7.10
  firebase_core: ^2.24.2
  flutter_local_notifications: ^16.3.0

  # Navigation
  go_router: ^12.1.3

  # PDF & Export
  pdf: ^3.10.7
  printing: ^5.11.1

  # Charts & Analytics
  fl_chart: ^0.65.0

  # Security
  flutter_secure_storage: ^9.0.0
  local_auth: ^2.1.7  # Biometric auth

  # AI Integration
  # google_generative_ai: ^0.4.0  # Gemini API

  # Environment Variables
  flutter_dotenv: ^5.1.0

  # Error Tracking
  firebase_crashlytics: ^3.4.9
  # أو: sentry_flutter: ^7.14.0

  # Device Info
  device_info_plus: ^9.1.2

  # Image Picker
  image_picker: ^1.0.7

  # QR Code
  qr_flutter: ^4.1.0
  mobile_scanner: ^3.5.6

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  hive_generator: ^2.0.1
  build_runner: ^2.4.7
  mockito: ^5.4.4
```

### Stack التقني الكامل
| الطبقة | الأداة | الاستخدام |
|--------|--------|-----------|
| **Frontend** | Flutter 3.x (Dart) | التطبيق الأساسي |
| **Backend** | Supabase (PostgreSQL) | قاعدة البيانات والـ Auth |
| **Auth** | Supabase Auth | تسجيل الدخول والصلاحيات |
| **Real-time** | Supabase Realtime | التحديثات الفورية |
| **Storage** | Supabase Storage | ملفات الواجبات والمستندات |
| **Notifications** | Firebase Cloud Messaging | الإشعارات الفورية |
| **Local DB** | Hive / ObjectBox | التخزين المحلي (Offline) |
| **State Mgmt** | Riverpod | إدارة الحالة |
| **Navigation** | GoRouter | التنقل بين الشاشات |
| **AI** | Google Gemini API | الميزات الذكية |
| **Web Admin** | React / Next.js | لوحة تحكم الويب للإدارة |
| **CDN** | Cloudflare / AWS CloudFront | تسريع الملفات الكبيرة |
| **Monitoring** | Firebase Crashlytics / Sentry | تتبع الأخطاء |
| **CI/CD** | GitHub Actions | النشر التلقائي |

---

## 3️⃣ هيكل المجلدات

```
lib/
├── main.dart                    # نقطة دخول التطبيق
├── app.dart                     # إعداد GoRouter والثيم
│
├── core/                        # الكود المشترك بين جميع الأدوار
│   ├── constants/
│   │   ├── app_colors.dart      # ألوان الثيم لكل دور
│   │   ├── app_fonts.dart       # Tajawal, Playfair, DM Sans
│   │   └── app_strings.dart     # النصوص (AR/EN)
│   ├── theme/
│   │   ├── admin_theme.dart     # ثيم Mocha & Gold
│   │   ├── teacher_theme.dart   # ثيم Olive & Sage
│   │   ├── parent_theme.dart    # ثيم Terracotta & Rose
│   │   └── student_theme.dart   # ثيم Student
│   ├── utils/
│   │   ├── validators.dart      # التحقق من المدخلات
│   │   └── date_utils.dart      # تنسيق التواريخ
│   └── widgets/                 # مكونات مشتركة
│       ├── glass_card.dart      # بطاقة Glassmorphism
│       ├── earthy_button.dart   # زر بالثيم الترابي
│       └── loading_overlay.dart
│
├── models/                      # نماذج البيانات
│   ├── user_model.dart
│   ├── student_model.dart
│   ├── assignment_model.dart
│   ├── attendance_model.dart
│   ├── grade_model.dart
│   ├── announcement_model.dart
│   ├── school_model.dart
│   └── notification_model.dart
│
├── services/                    # طبقة الخدمات (Repository Pattern)
│   ├── supabase_config.dart     # إعداد Supabase (من .env)
│   ├── auth_service.dart        # خدمات المصادقة
│   ├── student_service.dart
│   ├── assignment_service.dart
│   ├── attendance_service.dart
│   ├── grade_service.dart
│   ├── notification_service.dart
│   ├── storage_service.dart     # Supabase Storage
│   ├── ai_service.dart          # Gemini API
│   └── offline_sync_manager.dart # مزامنة البيانات المحلية
│
├── providers/                   # Riverpod Providers
│   ├── auth_provider.dart
│   ├── student_provider.dart
│   ├── assignment_provider.dart
│   └── theme_provider.dart
│
├── screens/
│   ├── auth/
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   └── email_verification_screen.dart
│   │
│   ├── admin/
│   │   ├── admin_dashboard.dart
│   │   ├── admin_students.dart
│   │   ├── admin_teachers.dart
│   │   ├── admin_announcements.dart
│   │   ├── admin_reports.dart
│   │   ├── admin_approval.dart   # قبول/رفض طلبات الانضمام
│   │   └── admin_settings.dart
│   │
│   ├── teacher/
│   │   ├── teacher_dashboard.dart
│   │   ├── teacher_attendance.dart
│   │   ├── teacher_assignments.dart
│   │   ├── teacher_grades.dart
│   │   ├── teacher_schedule.dart
│   │   └── teacher_settings.dart
│   │
│   ├── parent/
│   │   ├── parent_dashboard.dart
│   │   ├── parent_child_profile.dart
│   │   ├── parent_assignments.dart
│   │   ├── parent_grades.dart
│   │   ├── parent_attendance.dart
│   │   └── parent_settings.dart
│   │
│   └── student/
│       ├── student_dashboard.dart
│       ├── student_assignments.dart
│       ├── student_grades.dart
│       ├── student_schedule.dart
│       └── student_portfolio.dart
│
└── widgets/                     # مكونات UI قابلة للإعادة
    ├── honor_board_widget.dart
    ├── attendance_chart.dart
    ├── grade_chart.dart
    ├── child_switcher.dart
    └── notification_bell.dart
```

---

## 4️⃣ قاعدة البيانات

### ⚠️ تعليمات مهمة
> قبل تشغيل أي كود SQL، تأكد من تفعيل RLS على جميع الجداول.
> لا تكتب أي API key مباشرة في الكود — استخدم `.env` دائماً.

### الجداول الكاملة

#### جدول `schools` — المدارس
```sql
CREATE TABLE schools (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  school_code TEXT UNIQUE NOT NULL,  -- الكود الفريد للمدرسة
  logo_url TEXT,
  address TEXT,
  phone TEXT,
  email TEXT,
  subscription_plan TEXT DEFAULT 'free',  -- free/basic/premium
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `profiles` — المستخدمون
```sql
CREATE TABLE profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  role TEXT CHECK (role IN ('super_admin','admin','teacher','parent','student','counselor','vice_principal','dept_head')) NOT NULL,
  school_id UUID REFERENCES schools(id),
  avatar_url TEXT,
  phone TEXT,
  is_approved BOOLEAN DEFAULT FALSE,  -- موافقة المدير مطلوبة
  device_id TEXT,                      -- تسجيل الجهاز
  last_login TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `pending_registrations` — طلبات الانضمام المعلّقة
```sql
CREATE TABLE pending_registrations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  school_id UUID REFERENCES schools(id),
  requested_role TEXT NOT NULL,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  status TEXT CHECK (status IN ('pending','approved','rejected')) DEFAULT 'pending',
  admin_note TEXT,
  reviewed_by UUID REFERENCES profiles(id),
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `classes` — الفصول الدراسية
```sql
CREATE TABLE classes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  name TEXT NOT NULL,               -- مثال: "الصف الأول أ"
  grade_level TEXT NOT NULL,        -- مثال: "Grade 1"
  academic_year TEXT NOT NULL,      -- مثال: "2025-2026"
  class_teacher_id UUID REFERENCES profiles(id),
  capacity INTEGER DEFAULT 30,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `subjects` — المواد الدراسية
```sql
CREATE TABLE subjects (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  name TEXT NOT NULL,               -- مثال: "الرياضيات"
  name_en TEXT,                     -- English name
  class_id UUID REFERENCES classes(id),
  teacher_id UUID REFERENCES profiles(id),
  credit_hours INTEGER DEFAULT 1,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `students` — الطلاب
```sql
CREATE TABLE students (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  class_id UUID REFERENCES classes(id),
  profile_id UUID REFERENCES profiles(id),   -- ربط بحساب الطالب (اختياري)
  full_name TEXT NOT NULL,
  student_number TEXT,
  parent_id UUID REFERENCES profiles(id),    -- ولي الأمر الرئيسي
  second_parent_id UUID REFERENCES profiles(id), -- ولي أمر ثانٍ (اختياري)
  photo_url TEXT,
  date_of_birth DATE,
  gender TEXT CHECK (gender IN ('male','female')),
  address TEXT,
  emergency_contact TEXT,
  medical_notes TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `assignments` — الواجبات
```sql
CREATE TABLE assignments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  class_id UUID REFERENCES classes(id) NOT NULL,
  subject_id UUID REFERENCES subjects(id),
  teacher_id UUID REFERENCES profiles(id) NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  audio_instructions_url TEXT,  -- تعليمات صوتية للمعلم
  due_date TIMESTAMPTZ NOT NULL,
  max_score NUMERIC DEFAULT 100,
  assignment_type TEXT CHECK (assignment_type IN ('homework','project','quiz','classwork')) DEFAULT 'homework',
  attachments JSONB DEFAULT '[]',   -- مرفقات: [{url, name, type}]
  is_published BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `assignment_submissions` — تسليم الواجبات
```sql
CREATE TABLE assignment_submissions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  assignment_id UUID REFERENCES assignments(id) NOT NULL,
  student_id UUID REFERENCES students(id) NOT NULL,
  status TEXT CHECK (status IN ('new','in_progress','submitted','late','corrected','returned')) DEFAULT 'new',
  submitted_at TIMESTAMPTZ,
  attachments JSONB DEFAULT '[]',    -- ملفات الطالب
  score NUMERIC,
  teacher_feedback TEXT,
  teacher_audio_feedback_url TEXT,   -- ملاحظات صوتية للمعلم
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(assignment_id, student_id)
);
```

#### جدول `attendance_records` — الحضور والغياب
```sql
CREATE TABLE attendance_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  student_id UUID REFERENCES students(id) NOT NULL,
  class_id UUID REFERENCES classes(id) NOT NULL,
  subject_id UUID REFERENCES subjects(id),
  date DATE NOT NULL,
  status TEXT CHECK (status IN ('present','absent','late','excused','sick')) NOT NULL,
  recorded_by UUID REFERENCES profiles(id),   -- من سجّل الحضور
  recording_method TEXT CHECK (recording_method IN ('manual','qr','face_id','nfc')) DEFAULT 'manual',
  absence_reason TEXT,
  parent_notified BOOLEAN DEFAULT FALSE,
  notified_at TIMESTAMPTZ,
  is_synced BOOLEAN DEFAULT FALSE,   -- للـ Offline Sync
  local_id TEXT,                     -- معرّف محلي قبل الرفع
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(student_id, date, subject_id)
);
```

#### جدول `grades` — الدرجات
```sql
CREATE TABLE grades (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  student_id UUID REFERENCES students(id) NOT NULL,
  subject_id UUID REFERENCES subjects(id) NOT NULL,
  teacher_id UUID REFERENCES profiles(id) NOT NULL,
  school_id UUID REFERENCES schools(id) NOT NULL,
  term TEXT NOT NULL,              -- مثال: "الفصل الأول"
  academic_year TEXT NOT NULL,
  grade_type TEXT CHECK (grade_type IN ('oral','written','project','participation','final')) NOT NULL,
  weight NUMERIC DEFAULT 1.0,      -- الوزن النسبي
  score NUMERIC NOT NULL,
  max_score NUMERIC DEFAULT 100,
  percentage NUMERIC GENERATED ALWAYS AS (score / max_score * 100) STORED,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `announcements` — التعاميم والإعلانات
```sql
CREATE TABLE announcements (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  created_by UUID REFERENCES profiles(id) NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  type TEXT CHECK (type IN ('general','class','urgent','event')) NOT NULL,
  target_roles TEXT[] DEFAULT '{teacher,parent}',  -- من يراها
  target_class_ids UUID[],         -- NULL = جميع الفصول
  is_scheduled BOOLEAN DEFAULT FALSE,
  scheduled_at TIMESTAMPTZ,
  is_sent BOOLEAN DEFAULT FALSE,
  sent_at TIMESTAMPTZ,
  attachments JSONB DEFAULT '[]',
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `announcement_receipts` — تأكيد استلام التعاميم
```sql
CREATE TABLE announcement_receipts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  announcement_id UUID REFERENCES announcements(id) NOT NULL,
  user_id UUID REFERENCES profiles(id) NOT NULL,
  read_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(announcement_id, user_id)
);
```

#### جدول `activity_logs` — سجل الأنشطة
```sql
CREATE TABLE activity_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id),
  user_id UUID REFERENCES profiles(id) NOT NULL,
  action TEXT NOT NULL,             -- مثال: 'update_grade', 'delete_student'
  table_name TEXT,                  -- الجدول المتأثر
  record_id UUID,                   -- معرّف السجل المتأثر
  old_value JSONB,                  -- القيمة قبل التغيير
  new_value JSONB,                  -- القيمة بعد التغيير
  ip_address INET,
  device_info TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `audit_logs` — سجل العمليات الحساسة
```sql
CREATE TABLE audit_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) NOT NULL,
  event_type TEXT NOT NULL,         -- 'login', 'failed_login', 'data_export'
  details JSONB,
  ip_address INET,
  user_agent TEXT,
  success BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `school_events` — الفعاليات المدرسية
```sql
CREATE TABLE school_events (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  event_date DATE NOT NULL,
  event_time TIME,
  location TEXT,
  event_type TEXT CHECK (event_type IN ('holiday','exam','activity','meeting','other')),
  is_public BOOLEAN DEFAULT TRUE,
  max_attendees INTEGER,
  created_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `event_registrations` — التسجيل في الفعاليات
```sql
CREATE TABLE event_registrations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  event_id UUID REFERENCES school_events(id) NOT NULL,
  user_id UUID REFERENCES profiles(id) NOT NULL,
  registered_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(event_id, user_id)
);
```

#### جدول `digital_vault` — خزنة المستندات
```sql
CREATE TABLE digital_vault (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  student_id UUID REFERENCES students(id),
  uploaded_by UUID REFERENCES profiles(id) NOT NULL,
  document_type TEXT CHECK (document_type IN ('birth_certificate','vaccination','id_photo','contract','report','other')) NOT NULL,
  file_name TEXT NOT NULL,
  file_url TEXT NOT NULL,           -- Signed URL من Supabase Storage
  file_size INTEGER,
  is_verified BOOLEAN DEFAULT FALSE,
  verified_by UUID REFERENCES profiles(id),
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `gamification_points` — نقاط التحفيز
```sql
CREATE TABLE gamification_points (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  student_id UUID REFERENCES students(id) NOT NULL,
  school_id UUID REFERENCES schools(id) NOT NULL,
  points INTEGER NOT NULL,
  reason TEXT NOT NULL,             -- سبب النقاط
  source TEXT CHECK (source IN ('attendance','assignment','behavior','participation','test')),
  awarded_by UUID REFERENCES profiles(id),
  awarded_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `badges` — الشارات
```sql
CREATE TABLE badges (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  student_id UUID REFERENCES students(id) NOT NULL,
  badge_type TEXT NOT NULL,         -- 'golden_attendee', 'top_reader', 'excellence'
  badge_name TEXT NOT NULL,
  awarded_by UUID REFERENCES profiles(id),
  awarded_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `tickets` — نظام التذاكر
```sql
CREATE TABLE tickets (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  opened_by UUID REFERENCES profiles(id) NOT NULL,
  assigned_to UUID REFERENCES profiles(id),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  status TEXT CHECK (status IN ('open','in_progress','resolved','closed','escalated')) DEFAULT 'open',
  priority TEXT CHECK (priority IN ('low','medium','high','urgent')) DEFAULT 'medium',
  category TEXT CHECK (category IN ('academic','administrative','technical','behavioral','other')),
  resolved_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `ticket_messages` — ردود التذاكر
```sql
CREATE TABLE ticket_messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  ticket_id UUID REFERENCES tickets(id) NOT NULL,
  sender_id UUID REFERENCES profiles(id) NOT NULL,
  message TEXT NOT NULL,
  attachments JSONB DEFAULT '[]',
  is_read BOOLEAN DEFAULT FALSE,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### جدول `timetable` — الجدول الدراسي
```sql
CREATE TABLE timetable (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  class_id UUID REFERENCES classes(id) NOT NULL,
  subject_id UUID REFERENCES subjects(id) NOT NULL,
  teacher_id UUID REFERENCES profiles(id) NOT NULL,
  day_of_week INTEGER CHECK (day_of_week BETWEEN 0 AND 6),  -- 0=Sunday
  period_number INTEGER NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  room TEXT,
  academic_year TEXT NOT NULL,
  UNIQUE(class_id, day_of_week, period_number, academic_year)
);
```

#### جدول `school_coins` — العملة الافتراضية
```sql
CREATE TABLE school_coins (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  student_id UUID REFERENCES students(id) NOT NULL,
  school_id UUID REFERENCES schools(id) NOT NULL,
  balance INTEGER DEFAULT 0,
  total_earned INTEGER DEFAULT 0,
  total_spent INTEGER DEFAULT 0,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### Supabase Storage Buckets
```sql
-- تشغيل في Supabase Dashboard > Storage
-- إنشاء Buckets المنفصلة:

-- 1. مرفقات الواجبات
INSERT INTO storage.buckets (id, name, public) VALUES ('assignments', 'assignments', false);

-- 2. صور الملفات الشخصية
INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true);

-- 3. المستندات الرسمية
INSERT INTO storage.buckets (id, name, public) VALUES ('vault', 'vault', false);

-- 4. المكتبة الرقمية
INSERT INTO storage.buckets (id, name, public) VALUES ('library', 'library', false);

-- 5. الموارد التعليمية
INSERT INTO storage.buckets (id, name, public) VALUES ('resources', 'resources', false);
```

---

## 5️⃣ نظام الأمان والمصادقة

### ⛔ قواعد أمان لا تُكسر

1. **لا تكتب أي API key مباشرة في الكود أبداً** — استخدم `.env`
2. **فعّل RLS على كل جدول** قبل أي نشر للإنتاج
3. **لا دخول مباشر** بعد إدخال كود المدرسة — يجب انتظار موافقة المدير
4. **كل عملية حساسة** يجب تسجيلها في `activity_logs`

### إعداد `.env` الآمن
```env
# .env (لا تضيفه لـ Git أبداً)
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
GEMINI_API_KEY=your-gemini-key
FCM_SERVER_KEY=your-fcm-key
```

```dart
// lib/services/supabase_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    await dotenv.load(fileName: '.env');
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
```

### سياسات RLS الكاملة
```sql
-- تفعيل RLS على جميع الجداول
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE grades ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;

-- --------------------------------
-- سياسات جدول students
-- --------------------------------

-- ولي الأمر يرى أبناءه فقط
CREATE POLICY "Parents see own children"
ON students FOR SELECT
USING (auth.uid() = parent_id OR auth.uid() = second_parent_id);

-- المعلم يرى طلاب صفوفه فقط
CREATE POLICY "Teachers see class students"
ON students FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM subjects
    WHERE teacher_id = auth.uid()
    AND class_id = students.class_id
  )
);

-- المدير يرى طلاب مدرسته فقط
CREATE POLICY "Admin sees school students"
ON students FOR ALL
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE id = auth.uid()
    AND school_id = students.school_id
    AND role IN ('admin', 'super_admin')
  )
);

-- --------------------------------
-- سياسات جدول grades
-- --------------------------------

CREATE POLICY "Parents see own children grades"
ON grades FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM students
    WHERE students.id = grades.student_id
    AND (students.parent_id = auth.uid() OR students.second_parent_id = auth.uid())
  )
);

CREATE POLICY "Teachers manage own subject grades"
ON grades FOR ALL
USING (teacher_id = auth.uid());
```

### نظام متطلبات كلمة المرور
```dart
// lib/core/utils/validators.dart
class PasswordValidator {
  static String? validate(String? password) {
    if (password == null || password.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (password.length < 8) {
      return 'يجب أن تكون 8 أحرف على الأقل';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'يجب أن تحتوي على رقم واحد على الأقل';
    }
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'يجب أن تحتوي على رمز خاص واحد على الأقل';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'يجب أن تحتوي على حرف كبير واحد على الأقل';
    }
    return null;
  }
}
```

### Rate Limiting — الحماية من Brute Force
```sql
-- في Supabase، يمكن استخدام pg_rate_limit أو Edge Functions
-- أو تتبع المحاولات الفاشلة يدوياً:

CREATE TABLE login_attempts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL,
  ip_address INET,
  success BOOLEAN DEFAULT FALSE,
  attempted_at TIMESTAMPTZ DEFAULT NOW()
);

-- دالة للتحقق من عدد المحاولات الفاشلة
CREATE OR REPLACE FUNCTION check_rate_limit(p_email TEXT, p_ip INET)
RETURNS BOOLEAN AS $$
DECLARE
  attempt_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO attempt_count
  FROM login_attempts
  WHERE (email = p_email OR ip_address = p_ip)
    AND success = FALSE
    AND attempted_at > NOW() - INTERVAL '15 minutes';

  RETURN attempt_count < 5;  -- 5 محاولات كحد أقصى كل 15 دقيقة
END;
$$ LANGUAGE plpgsql;
```

---

## 6️⃣ إدارة الحالة والمعمارية

### معمارية Clean Architecture
```
┌─────────────────────────────────────────┐
│           Presentation Layer            │
│     (Screens, Widgets, Providers)       │
├─────────────────────────────────────────┤
│            Domain Layer                 │
│     (Use Cases, Entities, Interfaces)   │
├─────────────────────────────────────────┤
│             Data Layer                  │
│  (Repositories, Services, Models)       │
├─────────────────────────────────────────┤
│          Infrastructure                 │
│  (Supabase, Hive, FCM, Gemini API)      │
└─────────────────────────────────────────┘
```

### Repository Pattern
```dart
// lib/services/student_service.dart
abstract class IStudentRepository {
  Future<List<Student>> getStudentsByClass(String classId);
  Future<Student?> getStudentById(String studentId);
  Future<void> updateStudent(Student student);
}

class StudentRepository implements IStudentRepository {
  final _client = SupabaseConfig.client;

  @override
  Future<List<Student>> getStudentsByClass(String classId) async {
    final response = await _client
        .from('students')
        .select()
        .eq('class_id', classId)
        .eq('is_active', true);

    return (response as List).map((s) => Student.fromJson(s)).toList();
  }
  // ... rest of implementation
}
```

### Riverpod Providers
```dart
// lib/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final currentUserProvider = StreamProvider<Profile?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final userRoleProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider).value?.role;
});
```

---

## 7️⃣ الهوية البصرية والتصميم

### ⚠️ حل تناقض الألوان
> **المشكلة:** DEVELOPER_INSTRUCTIONS.md يذكر `#4CAF50` و `#FF9800`، بينما التصميم الفعلي يعتمد Earthy Elegance.
> **القرار النهائي:** **تجاهل الألوان القديمة تماماً** والاعتماد على نظام Earthy Elegance الموضح أدناه.

### لوحة الألوان الرسمية النهائية
```dart
// lib/core/constants/app_colors.dart
class AppColors {
  // ===== Base =====
  static const Color background = Color(0xFFFDFCF8);  // Cream/Warm White
  static const Color surface = Color(0xFFF5F0E8);

  // ===== Admin Theme — Mocha & Gold =====
  static const Color adminPrimary = Color(0xFF6F4E37);    // Mocha Brown
  static const Color adminSecondary = Color(0xFFD4AF37);  // Gold
  static const Color adminLight = Color(0xFFF0E6D3);
  static const Color adminDark = Color(0xFF3D2B1F);

  // ===== Teacher Theme — Olive & Sage =====
  static const Color teacherPrimary = Color(0xFF556B2F);  // Olive
  static const Color teacherSecondary = Color(0xFF8F9779); // Sage
  static const Color teacherLight = Color(0xFFE8EDE0);
  static const Color teacherDark = Color(0xFF2D3A19);

  // ===== Parent Theme — Terracotta & Rose =====
  static const Color parentPrimary = Color(0xFFE2725B);   // Terracotta
  static const Color parentSecondary = Color(0xFFCC4E5C); // Rose
  static const Color parentLight = Color(0xFFF8E8E4);
  static const Color parentDark = Color(0xFF8B3020);

  // ===== Student Theme — Sky & Mint =====
  static const Color studentPrimary = Color(0xFF4A90D9);
  static const Color studentSecondary = Color(0xFF52B788);
  static const Color studentLight = Color(0xFFE8F4FF);

  // ===== Semantic Colors =====
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // ===== Dark Mode Equivalents =====
  static const Color adminDarkBg = Color(0xFF2A1810);
  static const Color teacherDarkBg = Color(0xFF1A2010);
  static const Color parentDarkBg = Color(0xFF2A1510);
}
```

### نظام الخطوط
```dart
// lib/core/constants/app_fonts.dart
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class AppFonts {
  // للعناوين الكبيرة والأرقام — فخامة وجدية
  static TextStyle playfair({double size = 24, FontWeight weight = FontWeight.bold, Color? color}) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  // للنصوص العربية والعناوين الثانوية
  static TextStyle tajawal({double size = 16, FontWeight weight = FontWeight.normal, Color? color}) {
    return GoogleFonts.tajawal(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  // للنصوص العامة والأجسام
  static TextStyle dmSans({double size = 14, FontWeight weight = FontWeight.normal, Color? color}) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }
}
```

### مكوّن Glass Card
```dart
// lib/core/widgets/glass_card.dart
import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blurRadius;
  final double borderRadius;
  final Color? backgroundColor;
  final EdgeInsets padding;

  const GlassCard({
    super.key,
    required this.child,
    this.blurRadius = 12.0,   // Backdrop Blur 12px
    this.borderRadius = 40.0, // 2.5rem ≈ 40px
    this.backgroundColor,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
            boxShadow: [
              // Soft Layered Shadows
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 8)),
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
```

### الانيميشن والحركات (animate_do)
```dart
// أمثلة الاستخدام في الشاشات
import 'package:animate_do/animate_do.dart';

// عند فتح الشاشة
FadeInUp(duration: Duration(milliseconds: 600), child: myWidget)
FadeInDown(duration: Duration(milliseconds: 400), child: headerWidget)
ZoomIn(duration: Duration(milliseconds: 500), child: cardWidget)

// للأزرار
ElasticIn(child: actionButton)
```

---

## 8️⃣ لوحات التحكم

### لوحة تحكم المدير (Admin Dashboard)
```
Layout: شريط جانبي (Sidebar) بلون الموكا الغامق + مساحة محتوى فاتحة Cream
┌──────────────────────────────────────────────────┐
│ [Sidebar Mocha]  │  [Stats Grid]                 │
│                  │  ┌──┬──┬──┬──┐               │
│ 📊 الإحصائيات   │  │👨‍🎓│👩‍🏫│📊│📋│               │
│ 👥 الطلاب       │  └──┴──┴──┴──┘               │
│ 👩‍🏫 المعلمون     │  [Performance Chart]           │
│ 📣 التعاميم     │  [School Code Section]         │
│ ✅ الموافقات    │  [Recent Announcements]        │
│ 📈 التقارير     │  [Pending Approvals Badge]     │
│ ⚙️ الإعدادات    │                                │
└──────────────────────────────────────────────────┘

المكونات:
- Stats Grid: عدد الطلاب، المعلمين، نسبة الحضور اليوم، الإعلانات النشطة
- رسم بياني تفاعلي: أداء المدرسة خلال الأشهر (fl_chart)
- قسم كود المدرسة: بارز مع زر نسخ
- قائمة التعاميم الأخيرة مع تصنيفات لونية
- طلبات الانضمام المعلّقة (Pending Approvals)
```

### لوحة تحكم المعلم (Teacher Dashboard)
```
Layout: تصميم يركز على الإنتاجية — اللون الزيتوني
┌──────────────────────────────────────────────────┐
│ [Header: اسم المعلم + الصف الحالي]              │
│ ────────────────────────────────────────          │
│ [Attendance Slider — شريط أفقي]                  │
│  [صورة الطالب] ● حاضر  ○ غائب  ○ متأخر         │
│ ────────────────────────────────────────          │
│ [Active Assignments — بطاقات مع العد التنازلي]   │
│ ────────────────────────────────────────          │
│ [Student Progress — درجات وأوسمة]               │
│ ────────────────────────────────────────          │
│ [+ واجب جديد] FAB بارز                          │
└──────────────────────────────────────────────────┘
```

### لوحة تحكم ولي الأمر (Parent Dashboard)
```
Layout: تصميم دافئ — Terracotta & Rose
┌──────────────────────────────────────────────────┐
│ [Child Switcher — دائري علوي]                    │
│  ○ أحمد  ● سارة  ○ محمد                        │
│ ────────────────────────────────────────          │
│ [Hero Card — بطاقة الطالب الرئيسية]             │
│  الحضور: 95% | المعدل: 88% | الترتيب: 3          │
│ ────────────────────────────────────────          │
│ [Homework List — قائمة الواجبات]                 │
│  ✅ مكتمل  ⏳ قيد الانتظار  ❌ متأخر             │
│ ────────────────────────────────────────          │
│ [Honor Board — لوحة الشرف والأوسمة]             │
│ ────────────────────────────────────────          │
│ [شكر المعلم بالـ AI — زر دافئ]                  │
└──────────────────────────────────────────────────┘
```

### شاشات المصادقة
```
Splash Screen → Onboarding (5 شرائح) → Login/Signup
                                        ↓
                               اختيار الدور
                                        ↓
                              إدخال كود المدرسة
                                        ↓
                           انتظار موافقة المدير
                                        ↓
                              الدخول للوحة التحكم

شاشة تسجيل الدخول:
- Split Screen: جانب ملهم بصرياً (صورة/gradient) + جانب إدخال البيانات
- البريد الإلكتروني + كلمة المرور
- تسجيل الدخول برقم الهاتف + OTP
- "نسيت كلمة المرور" → البريد الإلكتروني
- التحقق من البريد الإلكتروني عند التسجيل الجديد
- رفع الصورة الشخصية (Avatar) عند إنشاء الحساب
- زر تسجيل الخروج (Logout) في جميع لوحات التحكم
```

---

## 9️⃣ Real-time والـ Offline

### Realtime Listeners — التحديثات الفورية
```dart
// lib/services/realtime_service.dart
class RealtimeService {

  // ✅ الحضور — ينعكس فوراً على ولي الأمر
  Stream<List<Map<String, dynamic>>> attendanceStream(String studentId) {
    return SupabaseConfig.client
        .from('attendance_records')
        .stream(primaryKey: ['id'])
        .eq('student_id', studentId)
        .order('date', ascending: false);
  }

  // ✅ الواجبات الجديدة — تظهر فوراً للطلاب وأولياء الأمور
  Stream<List<Map<String, dynamic>>> assignmentsStream(String classId) {
    return SupabaseConfig.client
        .from('assignments')
        .stream(primaryKey: ['id'])
        .eq('class_id', classId)
        .eq('is_published', true)
        .order('created_at', ascending: false);
  }

  // ✅ التعاميم — تظهر فوراً لجميع المعنيين
  Stream<List<Map<String, dynamic>>> announcementsStream(String schoolId) {
    return SupabaseConfig.client
        .from('announcements')
        .stream(primaryKey: ['id'])
        .eq('school_id', schoolId)
        .eq('is_sent', true)
        .order('created_at', ascending: false);
  }

  // ✅ الدرجات — تُحدَّث فوراً عند رصد المعلم
  Stream<List<Map<String, dynamic>>> gradesStream(String studentId) {
    return SupabaseConfig.client
        .from('grades')
        .stream(primaryKey: ['id'])
        .eq('student_id', studentId)
        .order('created_at', ascending: false);
  }
}
```

### Offline Sync Manager — المزامنة بدون إنترنت
```dart
// lib/services/offline_sync_manager.dart
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OfflineSyncManager {
  final _supabaseClient = Supabase.instance.client;
  final String _attendanceBoxName = 'attendance_offline_box';

  /// تسجيل الغياب محلياً في حالة انقطاع الاتصال
  Future<void> saveAttendanceLocally(Map<String, dynamic> attendanceData) async {
    final box = await Hive.openBox<Map>(_attendanceBoxName);
    final recordId = attendanceData['student_id'] + '_' + attendanceData['date'];
    await box.put(recordId, attendanceData);

    // فحص الاتصال لمحاولة المزامنة الفورية
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      await triggerBackgroundSync();
    }
  }

  /// مزامنة البيانات المخزنة محلياً مع قاعدة بيانات Supabase فور استقرار الشبكة
  Future<void> triggerBackgroundSync() async {
    final box = await Hive.openBox<Map>(_attendanceBoxName);
    if (box.isEmpty) return;

    final offlineRecords = Map<dynamic, Map>.from(box.toMap());

    for (var entry in offlineRecords.entries) {
      try {
        await _supabaseClient
            .from('attendance')
            .upsert(Map<String, dynamic>.from(entry.value));

        // حذف السجل من التخزين المحلي بعد نجاح رفعه
        await box.delete(entry.key);
      } catch (error) {
        // الاحتفاظ بالسجل لحين إصلاح الخلل
        print("خطأ أثناء مزامنة السجل: $error");
      }
    }
  }

  /// الاستماع لاستعادة الاتصال والمزامنة التلقائية
  void listenForConnectivity() {
    Connectivity().onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        triggerBackgroundSync();
      }
    });
  }
}
```

---

## 🔟 الأكواد المرجعية

### حماية الشاشة أثناء الاختبارات (منع لقطات الشاشة)
```dart
// lib/services/screen_protection_manager.dart
import 'package:flutter/services.dart';

class ScreenProtectionManager {
  static const MethodChannel _securityChannel =
      MethodChannel('com.schoolapp.security/protection');

  /// تفعيل الحماية البرمجية وحظر لقطات الشاشة
  /// يُستدعى عند فتح شاشة الاختبار
  static Future<void> enableAppScreenshotProtection() async {
    try {
      await _securityChannel.invokeMethod('enableProtection');
    } on PlatformException catch (exception) {
      print("فشل تفعيل حماية الشاشة: ${exception.message}");
    }
  }

  /// إيقاف الحماية بعد مغادرة شاشة الاختبار
  static Future<void> disableAppScreenshotProtection() async {
    try {
      await _securityChannel.invokeMethod('disableProtection');
    } on PlatformException catch (exception) {
      print("فشل إلغاء حماية الشاشة: ${exception.message}");
    }
  }
}

// ===== الاستخدام في شاشة الاختبار =====
// في initState:
//   ScreenProtectionManager.enableAppScreenshotProtection();
// في dispose:
//   ScreenProtectionManager.disableAppScreenshotProtection();
```

> **تقني:** Android يستخدم `FLAG_SECURE` لمنع لقطات الشاشة. iOS يستخدم `isSecureTextEntry` كحيلة هندسية لإخفاء المحتوى عند التسجيل.

### Child Switcher — تبديل الأبناء
```dart
// lib/widgets/child_switcher.dart
// شريط دائري علوي سلس لولي الأمر
class ChildSwitcherWidget extends StatelessWidget {
  final List<Student> children;
  final Student? selectedChild;
  final Function(Student) onChildSelected;

  const ChildSwitcherWidget({
    super.key,
    required this.children,
    required this.selectedChild,
    required this.onChildSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: children.length,
        itemBuilder: (context, index) {
          final child = children[index];
          final isSelected = child.id == selectedChild?.id;
          return GestureDetector(
            onTap: () => onChildSelected(child),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.parentPrimary : Colors.transparent,
                  width: 3,
                ),
                boxShadow: isSelected ? [
                  BoxShadow(color: AppColors.parentPrimary.withOpacity(0.4), blurRadius: 8)
                ] : [],
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundImage: child.photoUrl != null
                    ? NetworkImage(child.photoUrl!)
                    : null,
                child: child.photoUrl == null
                    ? Text(child.fullName[0], style: AppFonts.tajawal(size: 18))
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
```

---

## 1️⃣1️⃣ إعداد البيئة والتشغيل

### خطوات الإعداد الكاملة

```bash
# 1. التأكد من تثبيت Flutter SDK
flutter --version  # يجب أن يكون 3.x.x أو أحدث

# 2. استنساخ المشروع
git clone https://github.com/your-org/school-app.git
cd school-app

# 3. إنشاء ملف .env
cp .env.example .env
# ثم ضع القيم الحقيقية في .env

# 4. تثبيت المكتبات
flutter pub get

# 5. تشغيل code generation لـ Hive
flutter packages pub run build_runner build

# 6. تشغيل التطبيق
flutter run

# 7. تشغيل الاختبارات
flutter test
```

### إعداد Supabase
1. إنشاء مشروع في [supabase.com](https://supabase.com)
2. نسخ `URL` و `anon key` إلى `.env`
3. تشغيل كود SQL من القسم 4 أعلاه في **SQL Editor**
4. تفعيل RLS على جميع الجداول
5. إنشاء Storage Buckets من **Storage > New Bucket**
6. إعداد Authentication Providers (Email + Phone)

### إعداد Firebase (للإشعارات)
1. إنشاء مشروع في [console.firebase.google.com](https://console.firebase.google.com)
2. تفعيل Cloud Messaging
3. تنزيل `google-services.json` (Android) و `GoogleService-Info.plist` (iOS)
4. وضع الملفات في مجلداتها المحددة
5. نسخ Server Key إلى `.env`

---

## 1️⃣2️⃣ التناقضات التقنية وكيفية حلها

| التناقض | الوثيقة القديمة | القرار النهائي |
|---------|----------------|---------------|
| **الألوان** | `#4CAF50` / `#FF9800` | ✅ اعتمد Earthy Elegance |
| **State Management** | `Provider` / `setState` | ✅ انتقل إلى `Riverpod` |
| **Schema** | 3 جداول فقط | ✅ 15+ جدول موثّق في القسم 4 |
| **الأمان** | لا RLS | ✅ RLS إلزامي قبل النشر |
| **Offline** | لا دعم | ✅ Hive + OfflineSyncManager |
| **Auth** | بريد فقط | ✅ بريد + هاتف + OTP |

---

## 1️⃣3️⃣ تحليل ملفات JSON والفوائد المستخرجة

### من JSON الأول (التحليلي)
- **محرك AI:** استخدام Google Gemini API بأسلوب عربي فصيح، فخم، تربوي، محفز
- **حالات الاستخدام:** تحليل إحصائيات المدير + تحسين صياغة الواجبات + رسائل التقدير
- **Recent Tasks Widget:** عرض آخر الواجبات مع إحصائيات التسليم السريعة
- **Honor Roll:** تصميم ذهبي غامق للاحتفاء بتميز الطالب
- **Parent Appreciation Tool:** زر "شكر المعلم" يستخدم AI لصياغة رسالة دافئة

### من JSON الثاني (التصميم)
- **Art Direction:** Glassmorphism + Warm Minimalism
- **Typography الرسمية:** Playfair Display للعناوين + DM Sans للجسم
- **Base Background:** `#FDFCF8` (Cream/Warm White) — اللون الأساسي للخلفية
- **Visual Effects:**
  - Glassmorphism: Backdrop Blur + White-opacity border
  - Animations: Fade-in / Slide-up انتقالات ناعمة
  - Depth: Soft Layered Shadows لإعطاء بعد حقيقي
- **التفاعلات (Interactions):**
  - Zoom-in عند دخول الصفحة الرئيسية
  - Lift effect للبطاقات عند التمرير (Hover)
  - Slide-up عند ظهور المحتوى
- **RTL Compliance:** محاذاة تامة لليمين، عكس اتجاه الأسهم، ترتيب الأولويات من اليمين
- **Micro-interactions:** تلميحات بصرية عند الضغط على الأزرار

### Admin Dashboard من JSON
- Stats Grid: الطلاب + المعلمون + الحضور + الإيرادات
- رسم بياني (School Performance) خلال الشهور
- قسم كود المدرسة بارز مع زر مشاركة
- قائمة أحدث التعاميم مع تصنيفات لونية

### Teacher Dashboard من JSON
- Attendance Slider: شريط أفقي مع صور رمزية وحالات فورية
- Student Progress: درجات وأوسمة ممنوحة لكل طالب
- Active Assignments: مؤشرات زمنية (تُسلم غداً/قريباً)
- زر "واجب جديد" FAB بارز

### Parent Dashboard من JSON
- Child Switcher: شريط دائري علوي
- Hero Card: بطاقة متدرجة بالحضور والمعدل
- Homework List: تتبع حالة الإنجاز (مكتمل/قيد الانتظار)
- Honor Board: أوسمة وتشجيع من المعلمين

---

> **ملاحظة ختامية:** هذا الملف هو الحقيقة الوحيدة (Single Source of Truth) للتطبيق.
> أي تعارض بين هذا الملف وأي وثيقة أخرى قديمة، يُقدَّم هذا الملف.
>
> **المطور المسؤول:** يرجى قراءة هذا الملف كاملاً قبل كتابة أي سطر كود.

---
*claude_directions.md — أُعدّ بواسطة Claude Sonnet 4.6 | 2026-05-19*
