import { FormEvent, useMemo, useState } from "react";

type AuthView = "login" | "register" | "forgot";
type UserRole = "ولي امر" | "معلم" | "طالب";

const userRoles: UserRole[] = ["ولي امر", "معلم", "طالب"];

export default function App() {
  const [currentView, setCurrentView] = useState<AuthView>("login");

  const [loginData, setLoginData] = useState({ email: "", password: "" });
  const [registerData, setRegisterData] = useState({
    fullName: "",
    email: "",
    password: "",
    confirmPassword: "",
    role: "" as UserRole | "",
  });
  const [forgotEmail, setForgotEmail] = useState("");

  const [message, setMessage] = useState("");
  const [error, setError] = useState("");

  const pageTitle = useMemo(() => {
    if (currentView === "login") return "تسجيل الدخول";
    if (currentView === "register") return "تسجيل مستخدم جديد";
    return "نسيت كلمة المرور";
  }, [currentView]);

  const resetFeedback = () => {
    setError("");
    setMessage("");
  };

  const handleLogin = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    resetFeedback();

    if (!loginData.email || !loginData.password) {
      setError("يرجى إدخال البريد الإلكتروني وكلمة المرور.");
      return;
    }

    setMessage("تم التحقق من البيانات بنجاح. يمكنك ربطها بواجهة API لاحقا.");
  };

  const handleRegister = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    resetFeedback();

    if (!registerData.fullName || !registerData.email || !registerData.password) {
      setError("يرجى إكمال جميع الحقول المطلوبة.");
      return;
    }

    if (!userRoles.includes(registerData.role as UserRole)) {
      setError("يرجى اختيار نوع المستخدم من الخيارات المتاحة فقط.");
      return;
    }

    if (registerData.password.length < 6) {
      setError("كلمة المرور يجب أن تكون 6 أحرف على الأقل.");
      return;
    }

    if (registerData.password !== registerData.confirmPassword) {
      setError("تأكيد كلمة المرور غير مطابق.");
      return;
    }

    setMessage(`تم إنشاء حساب ${registerData.role} بنجاح (واجهة تجريبية).`);
  };

  const handleForgotPassword = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    resetFeedback();

    if (!forgotEmail) {
      setError("يرجى إدخال البريد الإلكتروني.");
      return;
    }

    setMessage("تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.");
  };

  return (
    <main
      dir="rtl"
      className="min-h-screen bg-gradient-to-br from-slate-900 via-indigo-900 to-blue-900 px-4 py-10 text-slate-100 sm:px-6"
    >
      <section className="mx-auto w-full max-w-5xl">
        <div className="overflow-hidden rounded-3xl bg-white/10 backdrop-blur-sm">
          <div className="grid min-h-[680px] md:grid-cols-[1.1fr_1fr]">
            <div className="relative overflow-hidden p-8 sm:p-10">
              <div className="absolute inset-0 bg-[radial-gradient(circle_at_top_right,_rgba(255,255,255,0.25),_transparent_55%)]" />
              <div className="relative flex h-full flex-col justify-between">
                <div className="space-y-4">
                  <p className="text-sm text-slate-200/80">بوابة المدرسة الرقمية</p>
                  <h1 className="text-3xl font-bold leading-tight sm:text-4xl">{pageTitle}</h1>
                  <p className="max-w-md text-sm leading-7 text-slate-200/85 sm:text-base">
                    نظام مصمم لتسهيل الوصول للحسابات التعليمية. يمكنك تسجيل الدخول، استعادة كلمة المرور،
                    أو إنشاء حساب جديد حسب دورك.
                  </p>
                </div>

                <div className="mt-10 flex gap-2 text-sm">
                  <button
                    type="button"
                    onClick={() => {
                      setCurrentView("login");
                      resetFeedback();
                    }}
                    className={`rounded-full px-4 py-2 transition ${
                      currentView === "login" ? "bg-white text-slate-900" : "bg-white/15 hover:bg-white/25"
                    }`}
                  >
                    تسجيل الدخول
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setCurrentView("register");
                      resetFeedback();
                    }}
                    className={`rounded-full px-4 py-2 transition ${
                      currentView === "register" ? "bg-white text-slate-900" : "bg-white/15 hover:bg-white/25"
                    }`}
                  >
                    مستخدم جديد
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setCurrentView("forgot");
                      resetFeedback();
                    }}
                    className={`rounded-full px-4 py-2 transition ${
                      currentView === "forgot" ? "bg-white text-slate-900" : "bg-white/15 hover:bg-white/25"
                    }`}
                  >
                    نسيت كلمة المرور
                  </button>
                </div>
              </div>
            </div>

            <div className="flex items-center bg-white p-6 text-slate-800 sm:p-8">
              <div className="w-full space-y-6">
                {currentView === "login" && (
                  <form key="login" className="space-y-4" onSubmit={handleLogin}>
                    <FieldLabel htmlFor="login-email" label="البريد الإلكتروني" />
                    <TextInput
                      id="login-email"
                      type="email"
                      value={loginData.email}
                      placeholder="name@example.com"
                      onChange={(value) => setLoginData((prev) => ({ ...prev, email: value }))}
                    />

                    <FieldLabel htmlFor="login-password" label="كلمة المرور" />
                    <TextInput
                      id="login-password"
                      type="password"
                      value={loginData.password}
                      placeholder="********"
                      onChange={(value) => setLoginData((prev) => ({ ...prev, password: value }))}
                    />

                    <button
                      type="submit"
                      className="w-full rounded-xl bg-indigo-700 px-4 py-3 text-sm font-semibold text-white transition hover:bg-indigo-600"
                    >
                      دخول
                    </button>

                    <p className="text-center text-sm text-slate-600">
                      نسيت كلمة المرور؟{" "}
                      <button
                        type="button"
                        onClick={() => {
                          setCurrentView("forgot");
                          resetFeedback();
                        }}
                        className="font-semibold text-indigo-700 hover:text-indigo-600"
                      >
                        استعادة الآن
                      </button>
                    </p>

                    <p className="text-center text-sm text-slate-600">
                      ليس لديك حساب؟{" "}
                      <button
                        type="button"
                        onClick={() => {
                          setCurrentView("register");
                          resetFeedback();
                        }}
                        className="font-semibold text-indigo-700 hover:text-indigo-600"
                      >
                        تسجيل مستخدم جديد
                      </button>
                    </p>
                  </form>
                )}

                {currentView === "register" && (
                  <form key="register" className="space-y-4" onSubmit={handleRegister}>
                    <FieldLabel htmlFor="register-name" label="الاسم الكامل" />
                    <TextInput
                      id="register-name"
                      type="text"
                      value={registerData.fullName}
                      placeholder="أدخل الاسم"
                      onChange={(value) => setRegisterData((prev) => ({ ...prev, fullName: value }))}
                    />

                    <FieldLabel htmlFor="register-email" label="البريد الإلكتروني" />
                    <TextInput
                      id="register-email"
                      type="email"
                      value={registerData.email}
                      placeholder="name@example.com"
                      onChange={(value) => setRegisterData((prev) => ({ ...prev, email: value }))}
                    />

                    <FieldLabel htmlFor="register-password" label="كلمة المرور" />
                    <TextInput
                      id="register-password"
                      type="password"
                      value={registerData.password}
                      placeholder="6 أحرف أو أكثر"
                      onChange={(value) => setRegisterData((prev) => ({ ...prev, password: value }))}
                    />

                    <FieldLabel htmlFor="register-confirm" label="تأكيد كلمة المرور" />
                    <TextInput
                      id="register-confirm"
                      type="password"
                      value={registerData.confirmPassword}
                      placeholder="أعد إدخال كلمة المرور"
                      onChange={(value) =>
                        setRegisterData((prev) => ({ ...prev, confirmPassword: value }))
                      }
                    />

                    <div className="space-y-2 pt-1">
                      <p className="text-sm font-medium text-slate-700">نوع الحساب (ثلاثة خيارات فقط)</p>
                      <div className="grid gap-2 sm:grid-cols-3">
                        {userRoles.map((role) => {
                          const isActive = registerData.role === role;

                          return (
                            <button
                              key={role}
                              type="button"
                              onClick={() => setRegisterData((prev) => ({ ...prev, role }))}
                              className={`rounded-xl border px-3 py-2 text-sm transition ${
                                isActive
                                  ? "border-indigo-700 bg-indigo-700 text-white"
                                  : "border-slate-300 bg-white text-slate-700 hover:border-indigo-500"
                              }`}
                            >
                              {role}
                            </button>
                          );
                        })}
                      </div>
                    </div>

                    <button
                      type="submit"
                      className="w-full rounded-xl bg-indigo-700 px-4 py-3 text-sm font-semibold text-white transition hover:bg-indigo-600"
                    >
                      إنشاء حساب
                    </button>

                    <p className="text-center text-sm text-slate-600">
                      لديك حساب بالفعل؟{" "}
                      <button
                        type="button"
                        onClick={() => {
                          setCurrentView("login");
                          resetFeedback();
                        }}
                        className="font-semibold text-indigo-700 hover:text-indigo-600"
                      >
                        العودة لتسجيل الدخول
                      </button>
                    </p>
                  </form>
                )}

                {currentView === "forgot" && (
                  <form key="forgot" className="space-y-4" onSubmit={handleForgotPassword}>
                    <p className="text-sm leading-7 text-slate-600">
                      أدخل بريدك الإلكتروني وسيتم إرسال رابط إعادة تعيين كلمة المرور.
                    </p>

                    <FieldLabel htmlFor="forgot-email" label="البريد الإلكتروني" />
                    <TextInput
                      id="forgot-email"
                      type="email"
                      value={forgotEmail}
                      placeholder="name@example.com"
                      onChange={setForgotEmail}
                    />

                    <button
                      type="submit"
                      className="w-full rounded-xl bg-indigo-700 px-4 py-3 text-sm font-semibold text-white transition hover:bg-indigo-600"
                    >
                      إرسال الرابط
                    </button>

                    <div className="flex items-center justify-center gap-2 text-sm text-slate-600">
                      <button
                        type="button"
                        onClick={() => {
                          setCurrentView("login");
                          resetFeedback();
                        }}
                        className="font-semibold text-indigo-700 hover:text-indigo-600"
                      >
                        تسجيل الدخول
                      </button>
                      <span>/</span>
                      <button
                        type="button"
                        onClick={() => {
                          setCurrentView("register");
                          resetFeedback();
                        }}
                        className="font-semibold text-indigo-700 hover:text-indigo-600"
                      >
                        تسجيل مستخدم جديد
                      </button>
                    </div>
                  </form>
                )}

                {error && <p className="rounded-xl bg-red-100 px-3 py-2 text-sm text-red-700">{error}</p>}
                {message && (
                  <p className="rounded-xl bg-green-100 px-3 py-2 text-sm text-green-700">{message}</p>
                )}
              </div>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}

type FieldLabelProps = {
  htmlFor: string;
  label: string;
};

function FieldLabel({ htmlFor, label }: FieldLabelProps) {
  return (
    <label htmlFor={htmlFor} className="mb-1 block text-sm font-medium text-slate-700">
      {label}
    </label>
  );
}

type TextInputProps = {
  id: string;
  type: string;
  value: string;
  placeholder: string;
  onChange: (value: string) => void;
};

function TextInput({ id, type, value, placeholder, onChange }: TextInputProps) {
  return (
    <input
      id={id}
      type={type}
      value={value}
      placeholder={placeholder}
      onChange={(event) => onChange(event.target.value)}
      className="w-full rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm outline-none transition focus:border-indigo-600 focus:ring-2 focus:ring-indigo-100"
      autoComplete="off"
    />
  );
}
