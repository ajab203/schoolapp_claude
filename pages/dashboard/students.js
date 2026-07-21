import { useEffect, useState } from 'react';
import AdminGuard from '../../components/AdminGuard';
import Layout from '../../components/Layout';
import { supabase } from '../../lib/supabaseClient';

function StudentsContent({ profile, school, isSuperAdmin }) {
  const [students, setStudents] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');

  useEffect(() => {
    loadStudents();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  async function loadStudents() {
    setLoading(true);
    let query = supabase.from('students').select('*, schools(name)');
    if (!isSuperAdmin) {
      query = query.eq('school_id', profile.school_id);
    }
    const { data } = await query.order('full_name');
    setStudents(data || []);
    setLoading(false);
  }

  function exportToExcel() {
    const filtered = students.filter((s) =>
      s.full_name?.toLowerCase().includes(search.toLowerCase())
    );

    const headers = isSuperAdmin
      ? ['الاسم', 'المدرسة', 'رقم الطالب', 'الجنس', 'الحالة']
      : ['الاسم', 'رقم الطالب', 'الجنس', 'الحالة'];

    const rows = filtered.map((s) => {
      const gender = s.gender === 'male' ? 'ذكر' : s.gender === 'female' ? 'أنثى' : '—';
      const status = s.is_active ? 'نشط' : 'غير نشط';
      if (isSuperAdmin) {
        return [s.full_name, s.schools?.name || '—', s.student_number || '—', gender, status];
      }
      return [s.full_name, s.student_number || '—', gender, status];
    });

    const wbData = [headers, ...rows];
    let csv = '';
    wbData.forEach((row) => {
      csv += row.map((cell) => `"${String(cell).replace(/"/g, '""')}"`).join(',') + '\n';
    });

    const BOM = '\uFEFF';
    const blob = new Blob([BOM + csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', 'قائمة_الطلاب.csv');
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
  }

  const filtered = students.filter((s) =>
    s.full_name?.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <Layout schoolName={school?.name} isSuperAdmin={isSuperAdmin}>
      <h1 className="page-title">الطلاب</h1>
      <p className="page-subtitle">
        إجمالي الطلاب: {students.length} {isSuperAdmin && '(كل المدارس)'}
      </p>

      <div style={{ display: 'flex', gap: 12, marginBottom: 20, flexWrap: 'wrap' }}>
        <input
          placeholder="بحث بالاسم..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          style={{ maxWidth: 300 }}
        />
        <button className="btn btn-primary" onClick={exportToExcel}>
          📥 تصدير إلى Excel
        </button>
      </div>

      {loading ? (
        <div className="loader"></div>
      ) : filtered.length === 0 ? (
        <div className="empty-state">
          <div className="icon">👥</div>
          <p>لا يوجد طلاب مسجَّلون بعد</p>
        </div>
      ) : (
        <div className="card">
          <table>
            <thead>
              <tr>
                <th>الاسم</th>
                {isSuperAdmin && <th>المدرسة</th>}
                <th>رقم الطالب</th>
                <th>الجنس</th>
                <th>الحالة</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((s) => (
                <tr key={s.id}>
                  <td>{s.full_name}</td>
                  {isSuperAdmin && <td>{s.schools?.name || '—'}</td>}
                  <td>{s.student_number || '—'}</td>
                  <td>{s.gender === 'male' ? 'ذكر' : s.gender === 'female' ? 'أنثى' : '—'}</td>
                  <td>
                    <span className={`badge ${s.is_active ? 'approved' : 'rejected'}`}>
                      {s.is_active ? 'نشط' : 'غير نشط'}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </Layout>
  );
}

export default function Students() {
  return <AdminGuard>{({ profile, school, isSuperAdmin }) => (
    <StudentsContent profile={profile} school={school} isSuperAdmin={isSuperAdmin} />
  )}</AdminGuard>;
}
