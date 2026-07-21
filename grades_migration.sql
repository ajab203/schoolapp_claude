-- ============================================
-- شغّل هذا في Supabase SQL Editor
-- ============================================

-- إضافة unique constraint لدعم upsert في الدرجات
ALTER TABLE grades DROP CONSTRAINT IF EXISTS grades_unique_entry;
ALTER TABLE grades ADD CONSTRAINT grades_unique_entry
  UNIQUE (student_id, subject_id, term, grade_type, academic_year);

-- سياسة: الطالب يرى درجاته فقط
DROP POLICY IF EXISTS "Students see own grades" ON grades;
CREATE POLICY "Students see own grades"
  ON grades FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM students s
      WHERE s.id = grades.student_id
        AND s.profile_id = auth.uid()
    )
  );
