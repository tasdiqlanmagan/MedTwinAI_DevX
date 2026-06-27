// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { 
  Sliders, 
  Code2, 
  FileSpreadsheet, 
  FileText, 
  RefreshCcw, 
  Cpu, 
  AlertCircle,
  Database
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { UserRole } from '@/types';

export default function Integrations() {
  const [role, setRole] = useState<UserRole>('doctor');

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);
  }, []);

  const integrationOptions = [
    {
      title: "API (REST / JSON) orqali ulanish",
      desc: "Mavjud klinika HIS (Hospital Information System) tizimi orqali to'g'ridan-to'g'ri integratsiya qilish va ma'lumotlarni sinxronlash.",
      status: "MVP mock",
      statusColor: "bg-medical-successBg text-medical-success",
      icon: Code2,
    },
    {
      title: "Excel / CSV fayllardan import",
      desc: "Klinikaga kelgan bemorlar va shifokorlar ro'yxatini Excel/CSV jadval ko'rinishida bir martalik yuklash va navbat yaratish.",
      status: "planned",
      statusColor: "bg-medical-warningBg text-medical-warning",
      icon: FileSpreadsheet,
    },
    {
      title: "PDF / Lab report parser",
      desc: "Tahlil natijalari (lab report) varaqalarini avtomatlashtirilgan tarzda yuklash va PubMedBERT orqali ma'lumotlarni ajratish.",
      status: "MVP mock",
      statusColor: "bg-medical-successBg text-medical-success",
      icon: FileText,
    },
    {
      title: "Webhook sinxronizatsiyasi",
      desc: "Bemor navbati yoki shifokor tashrif holati o'zgarganda real vaqtda tashqi HIS/CRM tizimlariga bildirishnomalar yuborish.",
      status: "future",
      statusColor: "bg-purple-100 text-purple-800",
      icon: RefreshCcw,
    },
    {
      title: "HL7 / FHIR xalqaro adapteri",
      desc: "Tibbiyot sohasida qo'llaniladigan xalqaro HL7 FHIR standarti asosidagi ma'lumotlar almashinuvi adapteri.",
      status: "future",
      statusColor: "bg-purple-100 text-purple-800",
      icon: Cpu,
    }
  ];

  if (role !== 'admin') {
    return (
      <DashboardLayout>
        <div className="bg-white border border-medical-border rounded-[28px] p-8 max-w-lg mx-auto text-center mt-12 space-y-4 shadow-premium">
          <h2 className="text-lg font-black text-medical-navy">Kirish taqiqlangan</h2>
          <p className="text-xs text-medical-slate">Integratsiya sozlamalari faqat Administratorlar uchun ochiq.</p>
        </div>
      </DashboardLayout>
    );
  }

  return (
    <DashboardLayout>
      <div className="space-y-6 max-w-4xl">
        
        {/* Header */}
        <div>
          <h1 className="text-2xl font-black text-medical-navy tracking-tight">Klinika tizimlari integratsiyasi</h1>
          <p className="text-sm text-medical-slate">MedTwin AI mustaqil tizim sifatida mavjud klinika HIS/ERP platformalariga ulanadi</p>
        </div>

        {/* Explain Banner */}
        <div className="bg-white border border-medical-blue/20 rounded-3xl p-6 shadow-premium flex gap-4">
          <div className="w-12 h-12 rounded-2xl bg-medical-blue/10 flex items-center justify-center text-medical-blue flex-shrink-0">
            <Database className="w-6 h-6" />
          </div>
          <div className="space-y-1">
            <h4 className="text-sm font-black text-medical-navy">AI Clinical Support Layer</h4>
            <p className="text-xs text-medical-slate leading-relaxed">
              MedTwin AI klinikaning ichki boshqaruv tizimini butunlay almashtirmaydi. U qo‘shimcha aqlli klinik tahlil, xavf darajasini baholash va shifokorlar qarorlarini qo‘llab-quvvatlash qatlami (decision support layer) sifatida integratsiya qilinadi.
            </p>
          </div>
        </div>

        {/* Option Grid */}
        <div className="grid md:grid-cols-2 gap-4">
          {integrationOptions.map((opt, i) => {
            const Icon = opt.icon;
            return (
              <div 
                key={i}
                className="bg-white border border-medical-border rounded-[22px] p-5 shadow-premium flex flex-col justify-between h-48 hover:shadow-active transition-all"
              >
                <div className="space-y-2">
                  <div className="flex justify-between items-start">
                    <div className="w-9 h-9 bg-medical-bgLight border border-medical-border rounded-xl flex items-center justify-center text-medical-blue">
                      <Icon className="w-5 h-5" />
                    </div>
                    <span className={`px-2 py-0.5 rounded text-[8px] font-black uppercase tracking-wider ${opt.statusColor}`}>
                      {opt.status}
                    </span>
                  </div>
                  <h3 className="text-xs font-black text-medical-navy leading-normal">{opt.title}</h3>
                  <p className="text-[10px] text-medical-slate leading-relaxed">{opt.desc}</p>
                </div>

                <div className="border-t border-medical-border pt-3 flex justify-between items-center text-[9px] font-bold text-medical-slate">
                  <span>Protokol: HTTPS / secure</span>
                  <span>Ulanish testi</span>
                </div>
              </div>
            );
          })}
        </div>

      </div>
    </DashboardLayout>
  );
}
