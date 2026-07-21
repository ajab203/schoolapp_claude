import { useState } from "react";
import { Link } from "react-router-dom";
import { ArrowRight, Mail, KeyRound, Loader2, CheckCircle2, Send } from "lucide-react";
import AuthLayout from "../components/AuthLayout";

export default function ForgotPasswordPage() {
  const [email, setEmail] = useState("");
  const [isLoading, setIsLoading] = useState(false);
  const [isSent, setIsSent] = useState(false);
  const [error, setError] = useState("");

  const validate = () => {
    if (!email.trim()) {
      setError("البريد الإلكتروني مطلوب");
      return false;
    }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
      setError("صيغة البريد الإلكتروني غير صحيحة");
      return false;
    }
    setError("");
    return true;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!validate()) return;

    setIsLoading(true);
    await new Promise((resolve) => setTimeout(resolve, 2000));
    setIsLoading(false);
    setIsSent(true);
  };

  return (
    <AuthLayout>
      <div className="animate-fade-in">
        {/* Back Button */}
        <Link
          to="/"
          className="mb-6 inline-flex items-center gap-2 text-sm font-semibold text-slate-500 hover:text-primary-600 transition-colors group"
        >
          <ArrowRight className="h-4 w-4 transition-transform group-hover:translate-x-1" />
          العودة لتسجيل الدخول
        </Link>

        {!isSent ? (
          <>
            {/* Title */}
            <div className="mb-8 text-center">
              <div className="mb-4 inline-flex h-16 w-16 items-center justify-center rounded-2xl bg-gradient-to-br from-amber-400 to-orange-500 shadow-lg shadow-orange-200">
                <KeyRound className="h-8 w-8 text-white" />
              </div>
              <h1 className="text-3xl font-bold text-slate-800">نسيت كلمة المرور؟ 🔐</h1>
              <p className="mt-2 text-slate-500 leading-relaxed">
                لا تقلق! أدخل بريدك الإلكتروني وسنرسل لك
                <br />
                رابط لإعادة تعيين كلمة المرور
              </p>
            </div>

            {/* Form */}
            <form onSubmit={handleSubmit} className="space-y-5">
              <div>
                <label className="mb-2 block text-sm font-semibold text-slate-700">
                  البريد الإلكتروني
                </label>
                <div className="relative">
                  <div className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2">
                    <Mail className="h-5 w-5 text-slate-400" />
                  </div>
                  <input
                    type="email"
                    value={email}
                    onChange={(e) => { setEmail(e.target.value); setError(""); }}
                    className={`w-full rounded-xl border-2 bg-slate-50/50 py-3 pr-11 pl-4 text-slate-700 outline-none transition-all duration-300 placeholder:text-slate-400 focus:bg-white focus:shadow-lg focus:shadow-primary-100 ${
                      error ? "border-red-400 focus:border-red-500" : "border-slate-200 focus:border-primary-500"
                    }`}
                    placeholder="example@email.com"
                    dir="ltr"
                  />
                </div>
                {error && (
                  <p className="mt-1.5 text-sm text-red-500 animate-fade-in">{error}</p>
                )}
              </div>

              <button
                type="submit"
                disabled={isLoading}
                className="group relative w-full overflow-hidden rounded-xl bg-gradient-to-l from-amber-500 to-orange-500 py-3.5 text-base font-bold text-white shadow-lg shadow-orange-200 transition-all duration-300 hover:shadow-xl hover:shadow-orange-300 hover:from-amber-600 hover:to-orange-600 disabled:opacity-70 disabled:cursor-not-allowed active:scale-[0.98]"
              >
                <span className="relative z-10 flex items-center justify-center gap-2">
                  {isLoading ? (
                    <>
                      <Loader2 className="h-5 w-5 animate-spin" />
                      جارٍ الإرسال...
                    </>
                  ) : (
                    <>
                      <Send className="h-5 w-5" />
                      إرسال رابط الاستعادة
                    </>
                  )}
                </span>
              </button>
            </form>
          </>
        ) : (
          /* Success State */
          <div className="text-center animate-fade-in">
            <div className="mb-6 inline-flex h-20 w-20 items-center justify-center rounded-full bg-gradient-to-br from-green-400 to-emerald-500 shadow-lg shadow-green-200">
              <CheckCircle2 className="h-10 w-10 text-white" />
            </div>
            <h2 className="text-2xl font-bold text-slate-800 mb-3">تم الإرسال بنجاح! ✉️</h2>
            <p className="text-slate-500 mb-2 leading-relaxed">
              تم إرسال رابط إعادة تعيين كلمة المرور إلى
            </p>
            <p className="text-primary-600 font-bold text-lg mb-6 dir-ltr" dir="ltr">{email}</p>
            <p className="text-sm text-slate-400 mb-8 leading-relaxed">
              يرجى فحص بريدك الإلكتروني بما في ذلك مجلد الرسائل غير المرغوب فيها.
              <br />
              الرابط صالح لمدة 30 دقيقة فقط.
            </p>

            <div className="space-y-3">
              <button
                onClick={() => { setIsSent(false); setEmail(""); }}
                className="w-full rounded-xl border-2 border-slate-200 bg-white py-3 text-sm font-bold text-slate-700 transition-all duration-300 hover:border-primary-300 hover:bg-primary-50 hover:text-primary-700 active:scale-[0.98]"
              >
                إعادة إرسال الرابط
              </button>
              <Link
                to="/"
                className="block w-full rounded-xl bg-gradient-to-l from-primary-600 to-primary-700 py-3 text-center text-sm font-bold text-white shadow-lg shadow-primary-200 transition-all duration-300 hover:shadow-xl active:scale-[0.98]"
              >
                العودة لتسجيل الدخول
              </Link>
            </div>
          </div>
        )}

        {/* Help text */}
        {!isSent && (
          <p className="mt-6 text-center text-sm text-slate-500">
            تذكرت كلمة المرور؟{" "}
            <Link
              to="/"
              className="font-bold text-primary-600 hover:text-primary-700 transition-colors hover:underline"
            >
              تسجيل الدخول
            </Link>
          </p>
        )}
      </div>
    </AuthLayout>
  );
}
