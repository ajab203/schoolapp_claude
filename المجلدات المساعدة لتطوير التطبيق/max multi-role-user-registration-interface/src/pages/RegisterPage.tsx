import { useState } from "react";
import { Link } from "react-router-dom";
import {
  Eye,
  EyeOff,
  UserPlus,
  Mail,
  Lock,
  User,
  Phone,
  Loader2,
  GraduationCap,
  BookOpen,
  Users,
  ArrowRight,
  CheckCircle2,
  Circle,
  Check,
} from "lucide-react";
import AuthLayout from "../components/AuthLayout";

type UserRole = "student" | "teacher" | "parent" | null;

interface RoleOption {
  value: UserRole;
  label: string;
  description: string;
  icon: React.ReactNode;
  color: string;
  bgColor: string;
  borderColor: string;
  shadowColor: string;
}

const roles: RoleOption[] = [
  {
    value: "student",
    label: "طالب",
    description: "الوصول للدروس والواجبات والاختبارات",
    icon: <GraduationCap className="h-7 w-7" />,
    color: "text-blue-600",
    bgColor: "bg-blue-50",
    borderColor: "border-blue-500",
    shadowColor: "shadow-blue-100",
  },
  {
    value: "teacher",
    label: "معلم",
    description: "إدارة الفصول وتقييم الطلاب",
    icon: <BookOpen className="h-7 w-7" />,
    color: "text-emerald-600",
    bgColor: "bg-emerald-50",
    borderColor: "border-emerald-500",
    shadowColor: "shadow-emerald-100",
  },
  {
    value: "parent",
    label: "ولي أمر",
    description: "متابعة مستوى الأبناء الدراسي",
    icon: <Users className="h-7 w-7" />,
    color: "text-purple-600",
    bgColor: "bg-purple-50",
    borderColor: "border-purple-500",
    shadowColor: "shadow-purple-100",
  },
];

export default function RegisterPage() {
  const [step, setStep] = useState<1 | 2>(1);
  const [selectedRole, setSelectedRole] = useState<UserRole>(null);
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const [agreeTerms, setAgreeTerms] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [isSuccess, setIsSuccess] = useState(false);
  const [errors, setErrors] = useState<Record<string, string>>({});

  const validateStep2 = () => {
    const newErrors: Record<string, string> = {};
    
    if (!fullName.trim()) newErrors.fullName = "الاسم الكامل مطلوب";
    else if (fullName.trim().length < 3) newErrors.fullName = "الاسم يجب أن يكون 3 أحرف على الأقل";
    
    if (!email.trim()) newErrors.email = "البريد الإلكتروني مطلوب";
    else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) newErrors.email = "صيغة البريد الإلكتروني غير صحيحة";
    
    if (!phone.trim()) newErrors.phone = "رقم الجوال مطلوب";
    else if (!/^(05|5)\d{8}$/.test(phone.replace(/\s/g, ""))) newErrors.phone = "صيغة رقم الجوال غير صحيحة";
    
    if (!password) newErrors.password = "كلمة المرور مطلوبة";
    else if (password.length < 8) newErrors.password = "كلمة المرور يجب أن تكون 8 أحرف على الأقل";
    else if (!/(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/.test(password)) newErrors.password = "يجب أن تحتوي على حرف كبير وصغير ورقم";
    
    if (!confirmPassword) newErrors.confirmPassword = "تأكيد كلمة المرور مطلوب";
    else if (password !== confirmPassword) newErrors.confirmPassword = "كلمتا المرور غير متطابقتين";
    
    if (!agreeTerms) newErrors.agreeTerms = "يجب الموافقة على الشروط والأحكام";
    
    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!validateStep2()) return;

    setIsLoading(true);
    await new Promise((resolve) => setTimeout(resolve, 2000));
    setIsLoading(false);
    setIsSuccess(true);
  };

  const getPasswordStrength = (): { label: string; color: string; width: string; level: number } => {
    let score = 0;
    if (password.length >= 8) score++;
    if (/[a-z]/.test(password)) score++;
    if (/[A-Z]/.test(password)) score++;
    if (/\d/.test(password)) score++;
    if (/[!@#$%^&*(),.?":{}|<>]/.test(password)) score++;

    if (score <= 1) return { label: "ضعيفة", color: "bg-red-500", width: "w-1/5", level: 1 };
    if (score === 2) return { label: "مقبولة", color: "bg-orange-500", width: "w-2/5", level: 2 };
    if (score === 3) return { label: "متوسطة", color: "bg-yellow-500", width: "w-3/5", level: 3 };
    if (score === 4) return { label: "قوية", color: "bg-green-500", width: "w-4/5", level: 4 };
    return { label: "ممتازة", color: "bg-emerald-500", width: "w-full", level: 5 };
  };

  const passwordStrength = getPasswordStrength();

  if (isSuccess) {
    return (
      <AuthLayout>
        <div className="animate-fade-in text-center">
          <div className="mb-6 inline-flex h-24 w-24 items-center justify-center rounded-full bg-gradient-to-br from-green-400 to-emerald-500 shadow-xl shadow-green-200 animate-pulse-glow">
            <CheckCircle2 className="h-12 w-12 text-white" />
          </div>
          <h2 className="text-3xl font-bold text-slate-800 mb-3">تم التسجيل بنجاح! 🎉</h2>
          <p className="text-slate-500 mb-2 leading-relaxed">
            تم إنشاء حسابك بنجاح كـ
          </p>
          <span className={`inline-block rounded-full px-4 py-1.5 text-sm font-bold mb-6 ${
            selectedRole === "student" ? "bg-blue-100 text-blue-700" :
            selectedRole === "teacher" ? "bg-emerald-100 text-emerald-700" :
            "bg-purple-100 text-purple-700"
          }`}>
            {roles.find(r => r.value === selectedRole)?.label}
          </span>
          <p className="text-sm text-slate-400 mb-8 leading-relaxed">
            تم إرسال رسالة تأكيد إلى بريدك الإلكتروني
            <br />
            يرجى تفعيل حسابك قبل تسجيل الدخول
          </p>
          <Link
            to="/"
            className="block w-full rounded-xl bg-gradient-to-l from-primary-600 to-primary-700 py-3.5 text-center text-base font-bold text-white shadow-lg shadow-primary-200 transition-all duration-300 hover:shadow-xl active:scale-[0.98]"
          >
            الذهاب لتسجيل الدخول
          </Link>
        </div>
      </AuthLayout>
    );
  }

  return (
    <AuthLayout>
      <div className="animate-fade-in">
        {/* Back Button */}
        <Link
          to="/"
          className="mb-4 inline-flex items-center gap-2 text-sm font-semibold text-slate-500 hover:text-primary-600 transition-colors group"
        >
          <ArrowRight className="h-4 w-4 transition-transform group-hover:translate-x-1" />
          العودة لتسجيل الدخول
        </Link>

        {/* Progress Steps */}
        <div className="mb-6 flex items-center justify-center gap-3">
          <div className={`flex items-center gap-2 rounded-full px-4 py-2 text-sm font-bold transition-all duration-300 ${
            step >= 1 ? "bg-primary-100 text-primary-700" : "bg-slate-100 text-slate-400"
          }`}>
            <div className={`flex h-6 w-6 items-center justify-center rounded-full text-xs font-bold ${
              step > 1 ? "bg-primary-600 text-white" : step === 1 ? "bg-primary-600 text-white" : "bg-slate-300 text-white"
            }`}>
              {step > 1 ? <Check className="h-3.5 w-3.5" /> : "1"}
            </div>
            نوع الحساب
          </div>
          <div className={`h-0.5 w-8 rounded-full transition-all duration-300 ${step >= 2 ? "bg-primary-400" : "bg-slate-200"}`} />
          <div className={`flex items-center gap-2 rounded-full px-4 py-2 text-sm font-bold transition-all duration-300 ${
            step >= 2 ? "bg-primary-100 text-primary-700" : "bg-slate-100 text-slate-400"
          }`}>
            <div className={`flex h-6 w-6 items-center justify-center rounded-full text-xs font-bold ${
              step >= 2 ? "bg-primary-600 text-white" : "bg-slate-300 text-white"
            }`}>
              2
            </div>
            البيانات
          </div>
        </div>

        {/* Title */}
        <div className="mb-6 text-center">
          <div className="mb-3 inline-flex h-14 w-14 items-center justify-center rounded-2xl bg-gradient-to-br from-primary-500 to-primary-700 shadow-lg shadow-primary-200">
            <UserPlus className="h-7 w-7 text-white" />
          </div>
          <h1 className="text-2xl font-bold text-slate-800">
            {step === 1 ? "اختر نوع حسابك" : "أكمل بياناتك"}
          </h1>
          <p className="mt-1 text-sm text-slate-500">
            {step === 1 ? "حدد الدور المناسب لك في المنصة" : "أدخل معلوماتك الشخصية لإنشاء الحساب"}
          </p>
        </div>

        {/* Step 1: Role Selection */}
        {step === 1 && (
          <div className="space-y-4 animate-fade-in">
            {roles.map((role) => (
              <button
                key={role.value}
                type="button"
                onClick={() => setSelectedRole(role.value)}
                className={`group w-full rounded-2xl border-2 p-4 text-right transition-all duration-300 hover:shadow-lg active:scale-[0.98] ${
                  selectedRole === role.value
                    ? `${role.borderColor} ${role.bgColor} ${role.shadowColor} shadow-lg`
                    : "border-slate-200 bg-white hover:border-slate-300 hover:shadow-md"
                }`}
              >
                <div className="flex items-center gap-4">
                  <div className={`rounded-xl p-3 transition-all duration-300 ${
                    selectedRole === role.value
                      ? `${role.bgColor} ${role.color}`
                      : "bg-slate-100 text-slate-400 group-hover:bg-slate-200"
                  }`}>
                    {role.icon}
                  </div>
                  <div className="flex-1">
                    <h3 className={`text-lg font-bold transition-colors ${
                      selectedRole === role.value ? role.color : "text-slate-700"
                    }`}>
                      {role.label}
                    </h3>
                    <p className="text-sm text-slate-500">{role.description}</p>
                  </div>
                  <div className={`flex h-6 w-6 items-center justify-center rounded-full border-2 transition-all duration-300 ${
                    selectedRole === role.value
                      ? `${role.borderColor} ${role.bgColor}`
                      : "border-slate-300"
                  }`}>
                    {selectedRole === role.value && (
                      <Circle className={`h-3 w-3 fill-current ${role.color}`} />
                    )}
                  </div>
                </div>
              </button>
            ))}

            <button
              type="button"
              onClick={() => {
                if (selectedRole) setStep(2);
              }}
              disabled={!selectedRole}
              className="w-full rounded-xl bg-gradient-to-l from-primary-600 to-primary-700 py-3.5 text-base font-bold text-white shadow-lg shadow-primary-200 transition-all duration-300 hover:shadow-xl hover:from-primary-700 hover:to-primary-800 disabled:opacity-50 disabled:cursor-not-allowed disabled:shadow-none active:scale-[0.98] mt-4"
            >
              التالي
            </button>

            <p className="text-center text-sm text-slate-500 mt-4">
              لديك حساب بالفعل؟{" "}
              <Link
                to="/"
                className="font-bold text-primary-600 hover:text-primary-700 transition-colors hover:underline"
              >
                تسجيل الدخول
              </Link>
            </p>
          </div>
        )}

        {/* Step 2: Registration Form */}
        {step === 2 && (
          <form onSubmit={handleSubmit} className="space-y-4 animate-fade-in">
            {/* Selected Role Badge */}
            <div className="flex items-center justify-center mb-2">
              <span className={`inline-flex items-center gap-2 rounded-full px-4 py-1.5 text-sm font-bold ${
                selectedRole === "student" ? "bg-blue-100 text-blue-700" :
                selectedRole === "teacher" ? "bg-emerald-100 text-emerald-700" :
                "bg-purple-100 text-purple-700"
              }`}>
                {roles.find(r => r.value === selectedRole)?.icon && (
                  <span className="h-4 w-4">
                    {selectedRole === "student" ? <GraduationCap className="h-4 w-4" /> :
                     selectedRole === "teacher" ? <BookOpen className="h-4 w-4" /> :
                     <Users className="h-4 w-4" />}
                  </span>
                )}
                تسجيل كـ {roles.find(r => r.value === selectedRole)?.label}
                <button type="button" onClick={() => setStep(1)} className="mr-1 hover:opacity-70 text-xs underline">
                  تغيير
                </button>
              </span>
            </div>

            {/* Full Name */}
            <div>
              <label className="mb-1.5 block text-sm font-semibold text-slate-700">الاسم الكامل</label>
              <div className="relative">
                <div className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2">
                  <User className="h-5 w-5 text-slate-400" />
                </div>
                <input
                  type="text"
                  value={fullName}
                  onChange={(e) => { setFullName(e.target.value); setErrors(prev => ({ ...prev, fullName: "" })); }}
                  className={`w-full rounded-xl border-2 bg-slate-50/50 py-3 pr-11 pl-4 text-slate-700 outline-none transition-all duration-300 placeholder:text-slate-400 focus:bg-white focus:shadow-lg focus:shadow-primary-100 ${
                    errors.fullName ? "border-red-400" : "border-slate-200 focus:border-primary-500"
                  }`}
                  placeholder="مثال: أحمد محمد العلي"
                />
              </div>
              {errors.fullName && <p className="mt-1 text-xs text-red-500">{errors.fullName}</p>}
            </div>

            {/* Email */}
            <div>
              <label className="mb-1.5 block text-sm font-semibold text-slate-700">البريد الإلكتروني</label>
              <div className="relative">
                <div className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2">
                  <Mail className="h-5 w-5 text-slate-400" />
                </div>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => { setEmail(e.target.value); setErrors(prev => ({ ...prev, email: "" })); }}
                  className={`w-full rounded-xl border-2 bg-slate-50/50 py-3 pr-11 pl-4 text-slate-700 outline-none transition-all duration-300 placeholder:text-slate-400 focus:bg-white focus:shadow-lg focus:shadow-primary-100 ${
                    errors.email ? "border-red-400" : "border-slate-200 focus:border-primary-500"
                  }`}
                  placeholder="example@email.com"
                  dir="ltr"
                />
              </div>
              {errors.email && <p className="mt-1 text-xs text-red-500">{errors.email}</p>}
            </div>

            {/* Phone */}
            <div>
              <label className="mb-1.5 block text-sm font-semibold text-slate-700">رقم الجوال</label>
              <div className="relative">
                <div className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2">
                  <Phone className="h-5 w-5 text-slate-400" />
                </div>
                <input
                  type="tel"
                  value={phone}
                  onChange={(e) => { setPhone(e.target.value); setErrors(prev => ({ ...prev, phone: "" })); }}
                  className={`w-full rounded-xl border-2 bg-slate-50/50 py-3 pr-11 pl-4 text-slate-700 outline-none transition-all duration-300 placeholder:text-slate-400 focus:bg-white focus:shadow-lg focus:shadow-primary-100 ${
                    errors.phone ? "border-red-400" : "border-slate-200 focus:border-primary-500"
                  }`}
                  placeholder="05XXXXXXXX"
                  dir="ltr"
                />
              </div>
              {errors.phone && <p className="mt-1 text-xs text-red-500">{errors.phone}</p>}
            </div>

            {/* Password */}
            <div>
              <label className="mb-1.5 block text-sm font-semibold text-slate-700">كلمة المرور</label>
              <div className="relative">
                <div className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2">
                  <Lock className="h-5 w-5 text-slate-400" />
                </div>
                <input
                  type={showPassword ? "text" : "password"}
                  value={password}
                  onChange={(e) => { setPassword(e.target.value); setErrors(prev => ({ ...prev, password: "" })); }}
                  className={`w-full rounded-xl border-2 bg-slate-50/50 py-3 pr-11 pl-11 text-slate-700 outline-none transition-all duration-300 placeholder:text-slate-400 focus:bg-white focus:shadow-lg focus:shadow-primary-100 ${
                    errors.password ? "border-red-400" : "border-slate-200 focus:border-primary-500"
                  }`}
                  placeholder="••••••••"
                  dir="ltr"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 transition-colors"
                >
                  {showPassword ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
                </button>
              </div>
              {/* Password Strength */}
              {password && (
                <div className="mt-2">
                  <div className="flex items-center gap-2">
                    <div className="h-1.5 flex-1 rounded-full bg-slate-200 overflow-hidden">
                      <div className={`h-full rounded-full transition-all duration-500 ${passwordStrength.color} ${passwordStrength.width}`} />
                    </div>
                    <span className={`text-xs font-bold ${
                      passwordStrength.level <= 2 ? "text-red-500" :
                      passwordStrength.level === 3 ? "text-yellow-600" : "text-green-600"
                    }`}>
                      {passwordStrength.label}
                    </span>
                  </div>
                </div>
              )}
              {errors.password && <p className="mt-1 text-xs text-red-500">{errors.password}</p>}
            </div>

            {/* Confirm Password */}
            <div>
              <label className="mb-1.5 block text-sm font-semibold text-slate-700">تأكيد كلمة المرور</label>
              <div className="relative">
                <div className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2">
                  <Lock className="h-5 w-5 text-slate-400" />
                </div>
                <input
                  type={showConfirmPassword ? "text" : "password"}
                  value={confirmPassword}
                  onChange={(e) => { setConfirmPassword(e.target.value); setErrors(prev => ({ ...prev, confirmPassword: "" })); }}
                  className={`w-full rounded-xl border-2 bg-slate-50/50 py-3 pr-11 pl-11 text-slate-700 outline-none transition-all duration-300 placeholder:text-slate-400 focus:bg-white focus:shadow-lg focus:shadow-primary-100 ${
                    errors.confirmPassword ? "border-red-400" : "border-slate-200 focus:border-primary-500"
                  }`}
                  placeholder="••••••••"
                  dir="ltr"
                />
                <button
                  type="button"
                  onClick={() => setShowConfirmPassword(!showConfirmPassword)}
                  className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 transition-colors"
                >
                  {showConfirmPassword ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
                </button>
              </div>
              {confirmPassword && password === confirmPassword && (
                <p className="mt-1 text-xs text-green-600 flex items-center gap-1">
                  <CheckCircle2 className="h-3.5 w-3.5" />
                  كلمتا المرور متطابقتان
                </p>
              )}
              {errors.confirmPassword && <p className="mt-1 text-xs text-red-500">{errors.confirmPassword}</p>}
            </div>

            {/* Terms */}
            <div>
              <label className="flex cursor-pointer items-start gap-2">
                <input
                  type="checkbox"
                  checked={agreeTerms}
                  onChange={(e) => { setAgreeTerms(e.target.checked); setErrors(prev => ({ ...prev, agreeTerms: "" })); }}
                  className="mt-1 h-4 w-4 rounded border-slate-300 text-primary-600 accent-primary-600"
                />
                <span className="text-sm text-slate-600 leading-relaxed">
                  أوافق على{" "}
                  <button type="button" className="font-bold text-primary-600 hover:underline">الشروط والأحكام</button>
                  {" "}و{" "}
                  <button type="button" className="font-bold text-primary-600 hover:underline">سياسة الخصوصية</button>
                </span>
              </label>
              {errors.agreeTerms && <p className="mt-1 text-xs text-red-500">{errors.agreeTerms}</p>}
            </div>

            {/* Buttons */}
            <div className="flex gap-3 pt-2">
              <button
                type="button"
                onClick={() => setStep(1)}
                className="rounded-xl border-2 border-slate-200 bg-white px-6 py-3 text-sm font-bold text-slate-700 transition-all duration-300 hover:border-slate-300 hover:bg-slate-50 active:scale-[0.98]"
              >
                السابق
              </button>
              <button
                type="submit"
                disabled={isLoading}
                className="flex-1 rounded-xl bg-gradient-to-l from-primary-600 to-primary-700 py-3 text-base font-bold text-white shadow-lg shadow-primary-200 transition-all duration-300 hover:shadow-xl hover:from-primary-700 hover:to-primary-800 disabled:opacity-70 disabled:cursor-not-allowed active:scale-[0.98]"
              >
                <span className="flex items-center justify-center gap-2">
                  {isLoading ? (
                    <>
                      <Loader2 className="h-5 w-5 animate-spin" />
                      جارٍ التسجيل...
                    </>
                  ) : (
                    <>
                      <UserPlus className="h-5 w-5" />
                      إنشاء الحساب
                    </>
                  )}
                </span>
              </button>
            </div>

            <p className="text-center text-sm text-slate-500 mt-3">
              لديك حساب بالفعل؟{" "}
              <Link
                to="/"
                className="font-bold text-primary-600 hover:text-primary-700 transition-colors hover:underline"
              >
                تسجيل الدخول
              </Link>
            </p>
          </form>
        )}
      </div>
    </AuthLayout>
  );
}
