// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { motion } from 'framer-motion';
import { Activity, ShieldAlert, Key, User, Landmark } from 'lucide-react';
import { UserRole } from '@/types';

export default function LoginPage() {
  const router = useRouter();
  const [role, setRole] = useState<UserRole>('doctor');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [isLoading, setIsLoading] = useState(false);

  const handleLogin = (e: React.FormEvent) => {
    e.preventDefault();
    if (!email || !password) {
      setError('Iltimos, barcha maydonlarni to‘ldiring.');
      return;
    }
    
    setIsLoading(true);
    
    // Store mock credentials
    setTimeout(() => {
      let defaultName = 'Dr. Toshmatov';
      if (role === 'nurse') defaultName = 'Karimova Malika';
      if (role === 'operator') defaultName = 'Ziyodullayev Bobur';
      if (role === 'admin') defaultName = 'Sattorov Elyor';

      localStorage.setItem('user_role', role);
      localStorage.setItem('user_name', defaultName);
      router.push('/dashboard');
    }, 1000);
  };

  return (
    <div className="min-h-screen flex flex-col items-center justify-center p-6 bg-gradient-to-tr from-medical-bgLight via-white to-medical-cyanBg relative overflow-hidden">
      
      {/* Decorative Blur Spheres */}
      <div className="absolute w-[500px] h-[500px] bg-medical-blue/5 rounded-full blur-3xl -top-40 -left-40 pointer-events-none" />
      <div className="absolute w-[400px] h-[400px] bg-medical-cyan/5 rounded-full blur-3xl -bottom-20 -right-20 pointer-events-none" />

      <motion.div 
        initial={{ opacity: 0, y: 30 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6 }}
        className="w-full max-w-4xl grid md:grid-cols-12 bg-white/80 backdrop-blur-xl border border-medical-border rounded-[32px] overflow-hidden shadow-premium relative z-10"
      >
        
        {/* Left Column: Branding / Info */}
        <div className="md:col-span-5 bg-gradient-to-b from-medical-blue to-medical-blueDark p-8 md:p-12 text-white flex flex-col justify-between">
          <div className="space-y-6">
            <div className="w-14 h-14 flex-shrink-0">
              <img src="/logo.png" alt="MedTwin AI Logo" className="w-full h-full object-contain rounded-2xl" />
            </div>
            <div className="space-y-3">
              <h1 className="text-3xl font-black tracking-tight">MedTwin AI</h1>
              <p className="text-sm text-medical-cyanBg/85 font-medium leading-relaxed">
                Shifokorlar uchun AI yordamchi tahlil va xavfsiz qaror qo‘llab-quvvatlash platformasi
              </p>
            </div>
          </div>

          <div className="space-y-6 mt-12 md:mt-0">
            <div className="flex gap-3 bg-white/10 p-4 rounded-2xl backdrop-blur-md">
              <ShieldAlert className="w-5 h-5 text-white flex-shrink-0 mt-0.5" />
              <p className="text-[11px] text-white/90 leading-normal">
                <strong>Xavfsizlik eslatmasi:</strong> AI yakuniy tashxis qo‘ymaydi. Yakuniy qaror shifokor tomonidan tasdiqlanadi.
              </p>
            </div>
            <p className="text-[10px] text-white/50 text-center">MedTwin AI Web Portal v1.0.0</p>
          </div>
        </div>

        {/* Right Column: Forms / Role selection */}
        <div className="md:col-span-7 p-8 md:p-12 flex flex-col justify-center">
          <h2 className="text-xl font-black text-medical-navy">Tizimga kirish</h2>
          <p className="text-xs text-medical-slate mt-1 mb-6">Ilovadan foydalanish uchun rolingizni tanlang</p>

          <form onSubmit={handleLogin} className="space-y-6">
            {/* Role Selection Grid */}
            <div className="grid grid-cols-2 gap-3">
              {[
                { id: 'doctor', label: 'Shifokor', desc: 'Tahlil va tasdiqlash' },
                { id: 'nurse', label: 'Hamshira', desc: 'Vitals kiritish' },
                { id: 'operator', label: 'Operator', desc: 'Bemor ro‘yxatdan o‘tkazish' },
                { id: 'admin', label: 'Admin', desc: 'Loyiha boshqaruvi' }
              ].map((r) => (
                <button
                  key={r.id}
                  type="button"
                  onClick={() => setRole(r.id as UserRole)}
                  className={`p-3 rounded-2xl text-left border transition-all ${
                    role === r.id 
                      ? 'border-medical-blue bg-medical-blue/5 ring-2 ring-medical-blue/20' 
                      : 'border-medical-border bg-white hover:bg-medical-bgLight'
                  }`}
                >
                  <p className={`text-xs font-black ${role === r.id ? 'text-medical-blue' : 'text-medical-navy'}`}>{r.label}</p>
                  <p className="text-[10px] text-medical-slate mt-0.5 font-medium leading-none">{r.desc}</p>
                </button>
              ))}
            </div>

            {error && (
              <p className="text-xs font-bold text-medical-danger bg-medical-dangerBg/50 p-3 rounded-xl border border-medical-danger/20">
                {error}
              </p>
            )}

            {/* Inputs */}
            <div className="space-y-4">
              <div>
                <label className="text-xs font-bold text-medical-navy block mb-1.5">E-mail yoki Telefon raqam</label>
                <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
                  <User className="w-4 h-4 text-medical-slate absolute left-3" />
                  <input
                    type="text"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="shifokor@medtwin.ai"
                    className="w-full bg-transparent text-sm pl-7 outline-none text-medical-navy placeholder:text-medical-slate"
                  />
                </div>
              </div>

              <div>
                <label className="text-xs font-bold text-medical-navy block mb-1.5">Parol</label>
                <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
                  <Key className="w-4 h-4 text-medical-slate absolute left-3" />
                  <input
                    type="password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full bg-transparent text-sm pl-7 outline-none text-medical-navy placeholder:text-medical-slate"
                  />
                </div>
              </div>
            </div>

            {/* Submit Button */}
            <button
              type="submit"
              disabled={isLoading}
              className="w-full py-3 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-sm rounded-xl transition-all shadow-active flex items-center justify-center gap-2"
            >
              {isLoading ? (
                <span className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
              ) : 'Tizimga kirish'}
            </button>
          </form>
        </div>
      </motion.div>
    </div>
  );
}
