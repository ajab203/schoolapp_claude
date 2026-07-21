-- =====================================================
-- SchoolApp — Supabase Setup Guide
-- قم بتشغيل هذا الكود كاملاً في Supabase SQL Editor
-- =====================================================

-- ===== 1. جدول المدارس =====
CREATE TABLE IF NOT EXISTS schools (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  school_code TEXT UNIQUE NOT NULL,
  logo_url TEXT,
  address TEXT,
  phone TEXT,
  email TEXT,
  subscription_plan TEXT DEFAULT 'free',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 2. جدول المستخدمين =====
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  role TEXT CHECK (role IN (
    'super_admin','admin','teacher','class_teacher',
    'subject_teacher','parent','student',
    'counselor','vice_principal','dept_head'
  )) NOT NULL DEFAULT 'parent',
  school_id UUID REFERENCES schools(id),
  avatar_url TEXT,
  phone TEXT,
  is_approved BOOLEAN DEFAULT FALSE,
  device_id TEXT,
  last_login TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 3. طلبات الانضمام المعلّقة (SEC-02) =====
CREATE TABLE IF NOT EXISTS pending_registrations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  school_id UUID,
  school_code TEXT,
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

-- ===== 4. الفصول الدراسية =====
CREATE TABLE IF NOT EXISTS classes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  name TEXT NOT NULL,
  grade_level TEXT NOT NULL,
  academic_year TEXT NOT NULL DEFAULT '2025-2026',
  class_teacher_id UUID REFERENCES profiles(id),
  capacity INTEGER DEFAULT 30,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 5. المواد الدراسية =====
CREATE TABLE IF NOT EXISTS subjects (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  name TEXT NOT NULL,
  name_en TEXT,
  class_id UUID REFERENCES classes(id),
  teacher_id UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 6. الطلاب =====
CREATE TABLE IF NOT EXISTS students (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  class_id UUID REFERENCES classes(id),
  profile_id UUID REFERENCES profiles(id),
  full_name TEXT NOT NULL,
  student_number TEXT,
  parent_id UUID REFERENCES profiles(id),
  second_parent_id UUID REFERENCES profiles(id),
  photo_url TEXT,
  date_of_birth DATE,
  gender TEXT CHECK (gender IN ('male','female')),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 7. الواجبات =====
CREATE TABLE IF NOT EXISTS assignments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id),
  class_id UUID REFERENCES classes(id),
  subject_id UUID REFERENCES subjects(id),
  teacher_id UUID REFERENCES profiles(id) NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  audio_instructions_url TEXT,
  due_date TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '7 days'),
  max_score NUMERIC DEFAULT 100,
  assignment_type TEXT DEFAULT 'homework',
  attachments JSONB DEFAULT '[]',
  is_published BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 8. سجلات الحضور =====
CREATE TABLE IF NOT EXISTS attendance_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id),
  student_id UUID REFERENCES students(id) NOT NULL,
  class_id UUID REFERENCES classes(id),
  subject_id UUID REFERENCES subjects(id),
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  status TEXT CHECK (status IN ('present','absent','late','excused','sick')) NOT NULL,
  recorded_by UUID REFERENCES profiles(id),
  recording_method TEXT DEFAULT 'manual',
  absence_reason TEXT,
  parent_notified BOOLEAN DEFAULT FALSE,
  is_synced BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(student_id, date, COALESCE(subject_id, '00000000-0000-0000-0000-000000000000'::UUID))
);

-- ===== 9. الدرجات =====
CREATE TABLE IF NOT EXISTS grades (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  student_id UUID REFERENCES students(id) NOT NULL,
  subject_id UUID REFERENCES subjects(id) NOT NULL,
  teacher_id UUID REFERENCES profiles(id) NOT NULL,
  school_id UUID REFERENCES schools(id),
  term TEXT NOT NULL DEFAULT 'الفصل الأول',
  academic_year TEXT NOT NULL DEFAULT '2025-2026',
  grade_type TEXT CHECK (grade_type IN ('oral','written','project','participation','final')) NOT NULL,
  weight NUMERIC DEFAULT 1.0,
  score NUMERIC NOT NULL,
  max_score NUMERIC DEFAULT 100,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 10. التعاميم =====
CREATE TABLE IF NOT EXISTS announcements (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id) NOT NULL,
  created_by UUID REFERENCES profiles(id) NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  type TEXT CHECK (type IN ('general','class','urgent','event')) NOT NULL DEFAULT 'general',
  target_roles TEXT[] DEFAULT '{teacher,parent}',
  is_sent BOOLEAN DEFAULT TRUE,
  sent_at TIMESTAMPTZ DEFAULT NOW(),
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 11. سجل الأنشطة (SEC-03) =====
CREATE TABLE IF NOT EXISTS activity_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id),
  user_id UUID REFERENCES profiles(id) NOT NULL,
  action TEXT NOT NULL,
  table_name TEXT,
  record_id UUID,
  old_value JSONB,
  new_value JSONB,
  ip_address INET,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 12. نقاط التحفيز =====
CREATE TABLE IF NOT EXISTS gamification_points (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  student_id UUID REFERENCES students(id) NOT NULL,
  school_id UUID REFERENCES schools(id),
  points INTEGER NOT NULL,
  reason TEXT NOT NULL,
  source TEXT CHECK (source IN ('attendance','assignment','behavior','participation','test')),
  awarded_by UUID REFERENCES profiles(id),
  awarded_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 13. التذاكر (SRV-04) =====
CREATE TABLE IF NOT EXISTS tickets (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  school_id UUID REFERENCES schools(id),
  opened_by UUID REFERENCES profiles(id) NOT NULL,
  assigned_to UUID REFERENCES profiles(id),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  status TEXT CHECK (status IN ('open','in_progress','resolved','closed','escalated')) DEFAULT 'open',
  priority TEXT CHECK (priority IN ('low','medium','high','urgent')) DEFAULT 'medium',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== 14. محاولات تسجيل الدخول (SEC-06 Rate Limiting) =====
CREATE TABLE IF NOT EXISTS login_attempts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL,
  ip_address INET,
  success BOOLEAN DEFAULT FALSE,
  attempted_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- تفعيل Row Level Security على جميع الجداول (SEC-01)
-- =====================================================

ALTER TABLE schools ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE grades ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE pending_registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_points ENABLE ROW LEVEL SECURITY;
ALTER TABLE tickets ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- سياسات RLS الأساسية
-- =====================================================

-- ولي الأمر يرى أبناءه فقط
CREATE POLICY "Parents see own children" ON students
  FOR SELECT USING (
    auth.uid() = parent_id OR auth.uid() = second_parent_id
  );

-- المعلم يرى طلاب صفوفه
CREATE POLICY "Teachers see class students" ON students
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM subjects
      WHERE teacher_id = auth.uid()
      AND class_id = students.class_id
    )
  );

-- المدير يرى مدرسته
CREATE POLICY "Admin sees school students" ON students
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.school_id = students.school_id
      AND p.role IN ('admin','super_admin')
    )
  );

-- المعلم يدير درجات مادته فقط
CREATE POLICY "Teachers manage own grades" ON grades
  FOR ALL USING (teacher_id = auth.uid());

-- ولي الأمر يرى درجات أبنائه
CREATE POLICY "Parents see children grades" ON grades
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM students s
      WHERE s.id = grades.student_id
      AND (s.parent_id = auth.uid() OR s.second_parent_id = auth.uid())
    )
  );

-- =====================================================
-- Trigger لإنشاء profile تلقائياً بعد التسجيل
-- =====================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role)
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'full_name', 'مستخدم جديد'),
    COALESCE(new.raw_user_meta_data->>'role', 'parent')
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- =====================================================
-- Supabase Storage Buckets (INF-03)
-- شغّلها من Storage Dashboard أو هنا:
-- =====================================================

INSERT INTO storage.buckets (id, name, public)
VALUES ('assignments', 'assignments', false)
ON CONFLICT DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true)
ON CONFLICT DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('vault', 'vault', false)
ON CONFLICT DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('library', 'library', false)
ON CONFLICT DO NOTHING;

INSERT INTO storage.buckets (id, name, public)
VALUES ('resources', 'resources', false)
ON CONFLICT DO NOTHING;

-- =====================================================
-- بيانات تجريبية (اختياري للتطوير فقط)
-- =====================================================

-- مدرسة تجريبية
INSERT INTO schools (name, school_code, address)
VALUES ('مدرسة المستقبل النموذجية', 'DEMO2025', 'الخرطوم، السودان')
ON CONFLICT DO NOTHING;

-- ملاحظة: لإنشاء مستخدمين تجريبيين، استخدم Supabase Auth Dashboard
-- أو Authentication > Users > Invite User

-- =====================================================
-- انتهى الإعداد ✓
-- =====================================================
