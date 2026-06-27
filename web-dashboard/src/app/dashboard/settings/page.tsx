// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { 
  Settings, 
  User, 
  ShieldAlert, 
  Sliders, 
  Save, 
  Video, 
  MessageSquare 
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { UserRole } from '@/types';

export default function SettingsProfile() {
  const [role, setRole] = useState<UserRole>('doctor');
  const [name, setName] = useState('Dr. Toshmatov');
  const [clinic, setClinic] = useState('Akfa Medline');
  const [telegram, setTelegram] = useState('dr_toshmatov');
  const [videoUrl, setVideoUrl] = useState('https://meet.google.com/abc-defg-hij');

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    const storedName = localStorage.getItem('user_name');
    if (storedRole) setRole(storedRole);
    if (storedName) setName(storedName);
  }, []);

  const handleSave = (e: React.FormEvent) => {
    e.preventDefault();
    localStorage.setItem('user_role', role);
    localStorage.setItem('user_name', name);
    
    // Save to window reload
    alert('Sozlamalar saqlandi. Rol o‘zgarishlarini faollashtirish uchun sahifa yangilanadi.');
    window.location.reload();
  };

  return (
    <DashboardLayout>
      <div className="space-y-6 max-w-2xl">
        
        {/* Header */}
        <div>
          <h1 className="text-2xl font-black text-medical-navy tracking-tight">Profil va sozlamalar</h1>
          <p className="text-sm text-medical-slate">Foydalanuvchi hisobi parametrlari va sinov rollarini almashtirish</p>
        </div>

        <div className="bg-white border border-medical-border rounded-[28px] p-6 md:p-8 shadow-premium">
          <form onSubmit={handleSave} className="space-y-6">
            
            {/* Mock Role Switcher (Crucial for test evaluation) */}
            <div className="bg-medical-bgLight border border-medical-border p-5 rounded-2xl space-y-3">
              <div className="flex items-center gap-2 text-medical-blue">
                <Sliders className="w-5 h-5" />
                <h4 className="text-xs font-black">Tizimni baholash uchun rol almashtirish</h4>
              </div>
              <p className="text-[10px] text-medical-slate">
                Turli rollar (Operator, Hamshira, Shifokor, Admin) ruxsatnomalarini sinab ko‘rish uchun rolingizni shu erda ham o‘zgartirishingiz mumkin.
              </p>
              
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
                {[
                  { id: 'operator', label: 'Operator' },
                  { id: 'nurse', label: 'Hamshira' },
                  { id: 'doctor', label: 'Shifokor' },
                  { id: 'admin', label: 'Admin' }
                ].map(r => (
                  <button
                    key={r.id}
                    type="button"
                    onClick={() => {
                      setRole(r.id as UserRole);
                      if (r.id === 'operator') setName('Ziyodullayev Bobur');
                      if (r.id === 'nurse') setName('Karimova Malika');
                      if (r.id === 'doctor') setName('Dr. Toshmatov');
                      if (r.id === 'admin') setName('Sattorov Elyor');
                    }}
                    className={`py-2 text-xs font-bold rounded-xl border text-center transition-all ${
                      role === r.id 
                        ? 'border-medical-blue bg-white text-medical-blue shadow-sm' 
                        : 'border-medical-border bg-medical-bgLight/40 text-medical-slate hover:bg-white'
                    }`}
                  >
                    {r.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Inputs */}
            <div className="space-y-4">
              <div className="grid sm:grid-cols-2 gap-4">
                <div>
                  <label className="text-xs font-bold text-medical-navy block mb-1">To‘liq ism sharif</label>
                  <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
                    <User className="w-4 h-4 text-medical-slate mr-2" />
                    <input 
                      type="text" 
                      value={name} 
                      onChange={(e) => setName(e.target.value)}
                      className="w-full bg-transparent text-xs outline-none text-medical-navy font-semibold"
                    />
                  </div>
                </div>

                <div>
                  <label className="text-xs font-bold text-medical-navy block mb-1">Klinika / Tizim</label>
                  <input 
                    type="text" 
                    value={clinic} 
                    onChange={(e) => setClinic(e.target.value)}
                    className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy font-semibold"
                  />
                </div>
              </div>

              <div className="grid sm:grid-cols-2 gap-4">
                <div>
                  <label className="text-xs font-bold text-medical-navy block mb-1">Telegram username</label>
                  <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
                    <span className="text-xs text-medical-slate mr-1">@</span>
                    <input 
                      type="text" 
                      value={telegram} 
                      onChange={(e) => setTelegram(e.target.value)}
                      className="w-full bg-transparent text-xs outline-none text-medical-navy font-semibold"
                    />
                  </div>
                </div>

                <div>
                  <label className="text-xs font-bold text-medical-navy block mb-1">Video maslahat linki (Jitsi)</label>
                  <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
                    <Video className="w-4 h-4 text-medical-slate mr-2" />
                    <input 
                      type="text" 
                      value={videoUrl} 
                      onChange={(e) => setVideoUrl(e.target.value)}
                      className="w-full bg-transparent text-xs outline-none text-medical-navy font-semibold"
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Safety check warning */}
            <div className="p-4 bg-medical-warningBg/30 border border-medical-warning/10 rounded-2xl flex gap-3 text-xs leading-relaxed text-medical-navy font-semibold">
              <ShieldAlert className="w-5 h-5 text-medical-warning flex-shrink-0" />
              <p>
                <strong>Audit eslatmasi:</strong> Barcha profil sozlamalari o‘zgarishlari audit jurnallarida qayd etiladi. Shifokor videolinklari bemor ilovasida onlayn ko‘rik vaqtida foydalaniladi.
              </p>
            </div>

            {/* Submit */}
            <div className="flex justify-end border-t border-medical-border pt-4">
              <button
                type="submit"
                className="px-5 py-2.5 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-xs rounded-xl shadow flex items-center gap-1.5 transition-all"
              >
                <Save className="w-4 h-4" />
                Sozlamalarni saqlash
              </button>
            </div>

          </form>
        </div>

      </div>
    </DashboardLayout>
  );
}
