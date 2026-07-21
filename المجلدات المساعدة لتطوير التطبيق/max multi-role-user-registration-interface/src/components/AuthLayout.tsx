import { ReactNode } from "react";
import { BookOpen, GraduationCap, Users } from "lucide-react";

interface AuthLayoutProps {
  children: ReactNode;
}

export default function AuthLayout({ children }: AuthLayoutProps) {
  return (
    <div className="flex min-h-screen font-cairo">
      {/* Left Side - Form */}
      <div className="flex w-full flex-col items-center justify-center px-4 py-8 lg:w-1/2 bg-gradient-to-bl from-slate-50 via-white to-blue-50">
        <div className="w-full max-w-md">
          {children}
        </div>
        
        {/* Footer */}
        <div className="mt-8 text-center text-sm text-slate-400">
          <p>© 2026 منصة التعليم الذكي. جميع الحقوق محفوظة</p>
        </div>
      </div>
      
      {/* Right Side - Decorative */}
      <div className="relative hidden lg:flex lg:w-1/2 items-center justify-center overflow-hidden">
        {/* Background Image */}
        <div 
          className="absolute inset-0 bg-cover bg-center"
          style={{ backgroundImage: "url('/images/auth-bg.jpg')" }}
        />
        <div className="absolute inset-0 bg-gradient-to-br from-primary-900/90 via-primary-800/85 to-accent-600/80" />
        
        {/* Floating shapes */}
        <div className="absolute top-20 right-20 h-32 w-32 rounded-full bg-white/10 animate-float" />
        <div className="absolute bottom-32 left-16 h-24 w-24 rounded-2xl bg-white/10 animate-float delay-200" style={{ animationDelay: "1s" }} />
        <div className="absolute top-1/3 left-32 h-16 w-16 rounded-full bg-white/10 animate-float" style={{ animationDelay: "2s" }} />
        
        {/* Content */}
        <div className="relative z-10 px-12 text-center text-white">
          <div className="mb-8 flex justify-center">
            <div className="rounded-3xl bg-white/15 p-6 backdrop-blur-sm animate-pulse-glow">
              <GraduationCap className="h-16 w-16" />
            </div>
          </div>
          
          <h2 className="animate-slide-in-left mb-4 text-4xl font-bold leading-tight">
            منصة التعليم الذكي
          </h2>
          <p className="animate-slide-in-left delay-200 mb-10 text-lg text-white/80 leading-relaxed">
            بيئة تعليمية متكاملة تربط بين الطلاب والمعلمين وأولياء الأمور
            <br />
            لتحقيق أفضل النتائج التعليمية
          </p>
          
          {/* Feature Cards */}
          <div className="space-y-4 animate-slide-in-left delay-300">
            <div className="flex items-center gap-4 rounded-2xl bg-white/10 p-4 backdrop-blur-sm text-right">
              <div className="rounded-xl bg-white/20 p-3">
                <GraduationCap className="h-6 w-6" />
              </div>
              <div>
                <h3 className="font-semibold">للطلاب</h3>
                <p className="text-sm text-white/70">متابعة الدروس والواجبات والاختبارات</p>
              </div>
            </div>
            
            <div className="flex items-center gap-4 rounded-2xl bg-white/10 p-4 backdrop-blur-sm text-right">
              <div className="rounded-xl bg-white/20 p-3">
                <BookOpen className="h-6 w-6" />
              </div>
              <div>
                <h3 className="font-semibold">للمعلمين</h3>
                <p className="text-sm text-white/70">إدارة الفصول وتقييم الطلاب بسهولة</p>
              </div>
            </div>
            
            <div className="flex items-center gap-4 rounded-2xl bg-white/10 p-4 backdrop-blur-sm text-right">
              <div className="rounded-xl bg-white/20 p-3">
                <Users className="h-6 w-6" />
              </div>
              <div>
                <h3 className="font-semibold">لأولياء الأمور</h3>
                <p className="text-sm text-white/70">متابعة مستوى الأبناء والتواصل مع المعلمين</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
