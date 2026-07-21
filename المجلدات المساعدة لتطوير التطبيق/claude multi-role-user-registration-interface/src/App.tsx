import { useState } from 'react'
import { User, GraduationCap, BookOpen, Users } from 'lucide-react'

type UserType = 'parent' | 'teacher' | 'student' | null

function App() {
  const [selectedType, setSelectedType] = useState<UserType>(null)
  const [formData, setFormData] = useState({
    fullName: '',
    email: '',
    password: '',
    confirmPassword: '',
    phone: '',
    studentId: '',
    subject: '',
    grade: ''
  })

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value
    })
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    console.log('تم التسجيل:', { type: selectedType, ...formData })
    alert('تم إنشاء الحساب بنجاح!')
  }

  const userTypes = [
    {
      id: 'parent' as UserType,
      title: 'ولي أمر',
      icon: Users,
      description: 'متابعة تقدم الأبناء الدراسي',
      color: 'from-blue-500 to-blue-600'
    },
    {
      id: 'teacher' as UserType,
      title: 'معلم',
      icon: BookOpen,
      description: 'إدارة الفصول والطلاب',
      color: 'from-green-500 to-green-600'
    },
    {
      id: 'student' as UserType,
      title: 'طالب',
      icon: GraduationCap,
      description: 'الوصول للدروس والمواد',
      color: 'from-purple-500 to-purple-600'
    }
  ]

  return (
    <div className="min-h-screen bg-gradient-to-br from-indigo-100 via-purple-50 to-pink-100" dir="rtl">
      <div className="container mx-auto px-4 py-8 md:py-12">
        {/* Header */}
        <div className="text-center mb-8 md:mb-12">
          <div className="flex justify-center mb-4">
            <div className="bg-white p-4 rounded-full shadow-lg">
              <User className="w-12 h-12 text-indigo-600" />
            </div>
          </div>
          <h1 className="text-3xl md:text-4xl font-bold text-gray-800 mb-2">
            إنشاء حساب جديد
          </h1>
          <p className="text-gray-600 text-lg">
            اختر نوع الحساب وأكمل البيانات المطلوبة
          </p>
        </div>

        <div className="max-w-4xl mx-auto">
          {/* User Type Selection */}
          {!selectedType ? (
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
              {userTypes.map((type) => {
                const Icon = type.icon
                return (
                  <button
                    key={type.id}
                    onClick={() => setSelectedType(type.id)}
                    className="group relative bg-white rounded-2xl shadow-lg hover:shadow-2xl transition-all duration-300 transform hover:-translate-y-2 p-8 text-center overflow-hidden"
                  >
                    <div className={`absolute inset-0 bg-gradient-to-br ${type.color} opacity-0 group-hover:opacity-10 transition-opacity duration-300`}></div>
                    <div className={`w-20 h-20 mx-auto mb-4 bg-gradient-to-br ${type.color} rounded-full flex items-center justify-center shadow-lg transform group-hover:scale-110 transition-transform duration-300`}>
                      <Icon className="w-10 h-10 text-white" />
                    </div>
                    <h3 className="text-2xl font-bold text-gray-800 mb-2">
                      {type.title}
                    </h3>
                    <p className="text-gray-600">
                      {type.description}
                    </p>
                  </button>
                )
              })}
            </div>
          ) : (
            <div className="bg-white rounded-2xl shadow-2xl p-6 md:p-10">
              {/* Selected Type Header */}
              <div className="flex items-center justify-between mb-8 pb-6 border-b-2 border-gray-100">
                <div className="flex items-center gap-4">
                  {(() => {
                    const currentType = userTypes.find(t => t.id === selectedType)
                    const Icon = currentType?.icon
                    return (
                      <>
                        <div className={`w-16 h-16 bg-gradient-to-br ${currentType?.color} rounded-full flex items-center justify-center shadow-lg`}>
                          {Icon && <Icon className="w-8 h-8 text-white" />}
                        </div>
                        <div>
                          <p className="text-sm text-gray-500">التسجيل كـ</p>
                          <h2 className="text-2xl font-bold text-gray-800">
                            {currentType?.title}
                          </h2>
                        </div>
                      </>
                    )
                  })()}
                </div>
                <button
                  onClick={() => setSelectedType(null)}
                  className="text-gray-500 hover:text-gray-700 text-sm underline"
                >
                  تغيير نوع الحساب
                </button>
              </div>

              {/* Registration Form */}
              <form onSubmit={handleSubmit} className="space-y-6">
                {/* Common Fields */}
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label className="block text-sm font-semibold text-gray-700 mb-2">
                      الاسم الكامل <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="text"
                      name="fullName"
                      required
                      value={formData.fullName}
                      onChange={handleInputChange}
                      className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                      placeholder="أدخل الاسم الكامل"
                    />
                  </div>

                  <div>
                    <label className="block text-sm font-semibold text-gray-700 mb-2">
                      البريد الإلكتروني <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="email"
                      name="email"
                      required
                      value={formData.email}
                      onChange={handleInputChange}
                      className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                      placeholder="example@email.com"
                      dir="ltr"
                    />
                  </div>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label className="block text-sm font-semibold text-gray-700 mb-2">
                      كلمة المرور <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="password"
                      name="password"
                      required
                      value={formData.password}
                      onChange={handleInputChange}
                      className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                      placeholder="••••••••"
                    />
                  </div>

                  <div>
                    <label className="block text-sm font-semibold text-gray-700 mb-2">
                      تأكيد كلمة المرور <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="password"
                      name="confirmPassword"
                      required
                      value={formData.confirmPassword}
                      onChange={handleInputChange}
                      className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                      placeholder="••••••••"
                    />
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-semibold text-gray-700 mb-2">
                    رقم الجوال <span className="text-red-500">*</span>
                  </label>
                  <input
                    type="tel"
                    name="phone"
                    required
                    value={formData.phone}
                    onChange={handleInputChange}
                    className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                    placeholder="05xxxxxxxx"
                    dir="ltr"
                  />
                </div>

                {/* Conditional Fields Based on User Type */}
                {selectedType === 'student' && (
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                      <label className="block text-sm font-semibold text-gray-700 mb-2">
                        الرقم الطلابي <span className="text-red-500">*</span>
                      </label>
                      <input
                        type="text"
                        name="studentId"
                        required
                        value={formData.studentId}
                        onChange={handleInputChange}
                        className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                        placeholder="أدخل الرقم الطلابي"
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-semibold text-gray-700 mb-2">
                        الصف الدراسي <span className="text-red-500">*</span>
                      </label>
                      <select
                        name="grade"
                        required
                        value={formData.grade}
                        onChange={handleInputChange}
                        className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none bg-white"
                      >
                        <option value="">اختر الصف</option>
                        <option value="1">الصف الأول</option>
                        <option value="2">الصف الثاني</option>
                        <option value="3">الصف الثالث</option>
                        <option value="4">الصف الرابع</option>
                        <option value="5">الصف الخامس</option>
                        <option value="6">الصف السادس</option>
                        <option value="7">الصف السابع</option>
                        <option value="8">الصف الثامن</option>
                        <option value="9">الصف التاسع</option>
                        <option value="10">الصف العاشر</option>
                        <option value="11">الصف الحادي عشر</option>
                        <option value="12">الصف الثاني عشر</option>
                      </select>
                    </div>
                  </div>
                )}

                {selectedType === 'teacher' && (
                  <div>
                    <label className="block text-sm font-semibold text-gray-700 mb-2">
                      التخصص / المادة <span className="text-red-500">*</span>
                    </label>
                    <select
                      name="subject"
                      required
                      value={formData.subject}
                      onChange={handleInputChange}
                      className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none bg-white"
                    >
                      <option value="">اختر المادة</option>
                      <option value="math">الرياضيات</option>
                      <option value="science">العلوم</option>
                      <option value="arabic">اللغة العربية</option>
                      <option value="english">اللغة الإنجليزية</option>
                      <option value="social">الدراسات الاجتماعية</option>
                      <option value="islamic">التربية الإسلامية</option>
                      <option value="art">التربية الفنية</option>
                      <option value="pe">التربية البدنية</option>
                    </select>
                  </div>
                )}

                {selectedType === 'parent' && (
                  <div>
                    <label className="block text-sm font-semibold text-gray-700 mb-2">
                      عدد الأبناء
                    </label>
                    <input
                      type="number"
                      name="numberOfChildren"
                      min="1"
                      value={formData.grade}
                      onChange={handleInputChange}
                      className="w-full px-4 py-3 border-2 border-gray-200 rounded-lg focus:border-indigo-500 focus:ring focus:ring-indigo-200 transition-all outline-none"
                      placeholder="أدخل عدد الأبناء"
                    />
                  </div>
                )}

                {/* Terms and Conditions */}
                <div className="flex items-start gap-3 bg-gray-50 p-4 rounded-lg">
                  <input
                    type="checkbox"
                    id="terms"
                    required
                    className="mt-1 w-4 h-4 text-indigo-600 border-gray-300 rounded focus:ring-indigo-500"
                  />
                  <label htmlFor="terms" className="text-sm text-gray-700">
                    أوافق على{' '}
                    <a href="#" className="text-indigo-600 hover:underline font-semibold">
                      الشروط والأحكام
                    </a>
                    {' '}و{' '}
                    <a href="#" className="text-indigo-600 hover:underline font-semibold">
                      سياسة الخصوصية
                    </a>
                  </label>
                </div>

                {/* Submit Button */}
                <button
                  type="submit"
                  className="w-full bg-gradient-to-r from-indigo-600 to-purple-600 text-white py-4 rounded-lg font-bold text-lg hover:from-indigo-700 hover:to-purple-700 transform hover:scale-[1.02] transition-all duration-200 shadow-lg hover:shadow-xl"
                >
                  إنشاء الحساب
                </button>

                {/* Login Link */}
                <p className="text-center text-gray-600 text-sm">
                  لديك حساب بالفعل؟{' '}
                  <a href="#" className="text-indigo-600 hover:underline font-semibold">
                    تسجيل الدخول
                  </a>
                </p>
              </form>
            </div>
          )}
        </div>

        {/* Footer */}
        <div className="text-center mt-12 text-gray-500 text-sm">
          <p>جميع الحقوق محفوظة © 2024</p>
        </div>
      </div>
    </div>
  )
}

export default App
