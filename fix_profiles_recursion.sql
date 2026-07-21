-- =====================================================
-- إصلاح: infinite recursion detected in policy for relation "profiles"
-- شغّل هذا الملف بالكامل في Supabase SQL Editor
-- =====================================================

-- 1) حذف كل السياسات الحالية على profiles (المسبِّبة للتكرار اللانهائي)
DO $$
DECLARE
  pol RECORD;
BEGIN
  FOR pol IN
    SELECT policyname FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'profiles'
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.profiles;', pol.policyname);
  END LOOP;
END $$;

-- 2) دوال مساعدة بصلاحية SECURITY DEFINER (تتجاوز RLS فتكسر التكرار)
CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS TEXT
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT role FROM public.profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION public.current_user_school_id()
RETURNS UUID
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT school_id FROM public.profiles WHERE id = auth.uid();
$$;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid()
    AND role IN ('admin','super_admin')
  );
$$;

-- 3) سياسات جديدة على profiles بدون أي استعلام مباشر من profiles داخل الـ USING
--    (نعتمد على الدوال أعلاه لتجنّب التكرار)

-- كل مستخدم يقرأ ملفه الشخصي
CREATE POLICY "Users read own profile" ON public.profiles
  FOR SELECT USING (id = auth.uid());

-- كل مستخدم يعدّل ملفه الشخصي
CREATE POLICY "Users update own profile" ON public.profiles
  FOR UPDATE USING (id = auth.uid());

-- المدير يقرأ ملفات مدرسته (بدون تكرار - يستخدم الدوال)
CREATE POLICY "Admin reads school profiles" ON public.profiles
  FOR SELECT USING (
    public.is_admin() AND school_id = public.current_user_school_id()
  );

-- المدير يدير (تحديث/حذف) ملفات مدرسته
CREATE POLICY "Admin updates school profiles" ON public.profiles
  FOR UPDATE USING (
    public.is_admin() AND school_id = public.current_user_school_id()
  );

-- السماح بالإدراج (لدعم trigger handle_new_user و التسجيل الذاتي)
CREATE POLICY "Users insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (id = auth.uid());

-- =====================================================
-- تم الإصلاح ✓
-- =====================================================
