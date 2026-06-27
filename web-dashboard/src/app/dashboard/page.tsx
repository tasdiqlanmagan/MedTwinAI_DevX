// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { motion } from 'framer-motion';
import { 
  Users, 
  Clock, 
  Hourglass, 
  CheckCircle, 
  AlertTriangle, 
  Cpu, 
  FileCheck2, 
  ArrowRight,
  ClipboardPlus,
  ShieldCheck,
  History
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { VisitRegistration, AuditLog } from '@/types';
import { mockVisits, mockAuditLogs } from '@/data/mockData';

export default function DashboardHome() {
  const router = useRouter();
  const [visits, setVisits] = useState<VisitRegistration[]>([]);
  const [logs, setLogs] = useState<AuditLog[]>([]);

  useEffect(() => {
    // Sync localStorage
    const storedVisits = localStorage.getItem('visit_registrations');
    if (storedVisits) {
      setVisits(JSON.parse(storedVisits));
    } else {
      localStorage.setItem('visit_registrations', JSON.stringify(mockVisits));
      setVisits(mockVisits);
    }

    const storedLogs = localStorage.getItem('audit_logs');
    if (storedLogs) {
      setLogs(JSON.parse(storedLogs));
    } else {
      localStorage.setItem('audit_logs', JSON.stringify(mockAuditLogs));
      setLogs(mockAuditLogs);
    }
  }, []);

  // Compute metrics
  const todayCount = visits.length;
  const waitingCount = visits.filter(v => v.status === 'waiting').length;
  const inProgressCount = visits.filter(v => v.status === 'inProgress').length;
  const completedCount = visits.filter(v => v.status === 'completed' || v.status === 'referred').length;
  const redRiskCount = visits.filter(v => v.riskLevel === 'red').length;
  const pendingAiReview = visits.filter(v => v.status === 'inProgress' || v.status === 'waiting').length;
  const doctorApprovedCount = visits.filter(v => v.status === 'completed' || v.status === 'referred').length;

  const greenCount = visits.filter(v => v.riskLevel === 'green').length;
  const yellowCount = visits.filter(v => v.riskLevel === 'yellow').length;

  return (
    <DashboardLayout>
      <div className="space-y-8">
        {/* Top Header greeting */}
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div>
            <h1 className="text-2xl font-black text-medical-navy tracking-tight">Klinik boshqaruv markazi</h1>
            <p className="text-sm text-medical-slate">Tizim holati, navbatlar va AI klinik qarorlarni qo‘llab-quvvatlash paneli</p>
          </div>
          <div className="flex gap-2">
            <button 
              onClick={() => router.push('/dashboard/registration')}
              className="px-4 py-2.5 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-xs rounded-xl shadow-active flex items-center gap-2 transition-all"
            >
              <ClipboardPlus className="w-4 h-4" />
              Yangi bemor ro‘yxatdan o‘tkazish
            </button>
          </div>
        </div>

        {/* Core Stats Section Grid */}
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 md:gap-6">
          {[
            { label: 'Bugungi bemorlar', count: todayCount, icon: Users, color: 'from-blue-500 to-blue-600', text: 'Jami ro‘yxatga olingan' },
            { label: 'Navbatda kutilmoqda', count: waitingCount, icon: Hourglass, color: 'from-amber-500 to-amber-600', text: 'Ko‘rikni kutmoqda' },
            { label: 'Ko‘rik jarayonida', count: inProgressCount, icon: Clock, color: 'from-cyan-500 to-cyan-600', text: 'Shifokor xonasida' },
            { label: 'Tugallangan ko‘riklar', count: completedCount, icon: CheckCircle, color: 'from-emerald-500 to-emerald-600', text: 'Bemorga tasdiqlangan' },
          ].map((stat, i) => {
            const Icon = stat.icon;
            return (
              <motion.div
                key={i}
                initial={{ opacity: 0, y: 15 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: i * 0.1 }}
                className="bg-white border border-medical-border rounded-[24px] p-5 shadow-premium flex flex-col justify-between h-36"
              >
                <div className="flex justify-between items-start">
                  <span className="text-xs font-bold text-medical-slate">{stat.label}</span>
                  <div className={`w-8 h-8 rounded-xl bg-gradient-to-tr ${stat.color} flex items-center justify-center text-white shadow-md`}>
                    <Icon className="w-4 h-4" />
                  </div>
                </div>
                <div className="mt-3">
                  <h3 className="text-3xl font-black text-medical-navy tracking-tight">{stat.count}</h3>
                  <p className="text-[10px] font-medium text-medical-slate mt-1">{stat.text}</p>
                </div>
              </motion.div>
            );
          })}
        </div>

        {/* Alert Metrics Section */}
        <div className="grid md:grid-cols-3 gap-6">
          <div className="bg-medical-dangerBg/40 border border-medical-danger/10 rounded-[24px] p-5 flex items-center gap-4">
            <div className="w-12 h-12 bg-medical-danger rounded-2xl flex items-center justify-center text-white shadow-md">
              <AlertTriangle className="w-6 h-6 animate-pulse" />
            </div>
            <div>
              <h4 className="text-sm font-bold text-medical-danger">Yuqori xavfli holatlar</h4>
              <p className="text-2xl font-black text-medical-navy mt-1">{redRiskCount} bemor</p>
              <p className="text-[10px] text-medical-slate font-medium">Qizil daraja - shoshilinch tekshiruv</p>
            </div>
          </div>

          <div className="bg-medical-cyanBg border border-medical-cyan/10 rounded-[24px] p-5 flex items-center gap-4">
            <div className="w-12 h-12 bg-medical-cyan rounded-2xl flex items-center justify-center text-white shadow-md">
              <Cpu className="w-6 h-6" />
            </div>
            <div>
              <h4 className="text-sm font-bold text-medical-blue">AI tahlili kutilmoqda</h4>
              <p className="text-2xl font-black text-medical-navy mt-1">{pendingAiReview} ko‘rik</p>
              <p className="text-[10px] text-medical-slate font-medium">AI saralash tayyor</p>
            </div>
          </div>

          <div className="bg-medical-successBg/40 border border-medical-success/10 rounded-[24px] p-5 flex items-center gap-4">
            <div className="w-12 h-12 bg-medical-success rounded-2xl flex items-center justify-center text-white shadow-md">
              <FileCheck2 className="w-6 h-6" />
            </div>
            <div>
              <h4 className="text-sm font-bold text-medical-success">Tasdiqlangan xulosalar</h4>
              <p className="text-2xl font-black text-medical-navy mt-1">{doctorApprovedCount} bemor</p>
              <p className="text-[10px] text-medical-slate font-medium">Bemor ilovasida faollashtirildi</p>
            </div>
          </div>
        </div>

        {/* Charts & Interactive Quick Links */}
        <div className="grid lg:grid-cols-12 gap-6">
          {/* Quick links & risk analysis */}
          <div className="lg:col-span-8 space-y-6">
            <div className="bg-white border border-medical-border rounded-[24px] p-6 shadow-premium">
              <h2 className="text-base font-black text-medical-navy">Tezkor harakatlar paneli</h2>
              <p className="text-xs text-medical-slate mt-0.5">Navbatlar va ro‘yxatlarni boshqarishga tezkor o‘tish</p>
              
              <div className="grid sm:grid-cols-3 gap-4 mt-6">
                {[
                  { title: 'Bugungi navbat', desc: 'Faol navbatni ochish', href: '/dashboard/queue' },
                  { title: 'Yangi bemor', desc: 'Operator ro‘yxatga olishi', href: '/dashboard/registration' },
                  { title: 'Audit jurnali', desc: 'Xavfsizlik auditini ko‘rish', href: '/dashboard/audit' }
                ].map((action, i) => (
                  <button
                    key={i}
                    onClick={() => router.push(action.href)}
                    className="p-4 rounded-2xl border border-medical-border bg-medical-bgLight hover:bg-white hover:border-medical-blue hover:shadow-active group transition-all text-left flex flex-col justify-between h-28"
                  >
                    <span className="text-xs font-black text-medical-navy group-hover:text-medical-blue transition-colors">{action.title}</span>
                    <span className="flex items-center justify-between w-full text-[10px] text-medical-slate mt-4">
                      {action.desc}
                      <ArrowRight className="w-3.5 h-3.5 text-medical-slate group-hover:text-medical-blue group-hover:translate-x-1 transition-all" />
                    </span>
                  </button>
                ))}
              </div>
            </div>

            {/* Risk Distribution Chart */}
            <div className="bg-white border border-medical-border rounded-[24px] p-6 shadow-premium">
              <h2 className="text-base font-black text-medical-navy">Bemorlar xavf darajasi taqsimoti</h2>
              <p className="text-xs text-medical-slate mt-0.5">Yashil, Sariq va Qizil darajadagi holatlar ulushi</p>
              
              <div className="flex flex-col sm:flex-row items-center gap-8 mt-6">
                <div className="w-32 h-32 flex-shrink-0 relative">
                  {/* SVG Pie Chart */}
                  <svg viewBox="0 0 36 36" className="w-full h-full transform -rotate-90">
                    <circle cx="18" cy="18" r="15.915" fill="none" stroke="#E2E8F0" strokeWidth="3" />
                    {/* Green Segment */}
                    <circle 
                      cx="18" 
                      cy="18" 
                      r="15.915" 
                      fill="none" 
                      stroke="#10B981" 
                      strokeWidth="3.2" 
                      strokeDasharray={`${(greenCount / todayCount) * 100 || 50} ${100 - (greenCount / todayCount) * 100 || 50}`} 
                      strokeDashoffset="0" 
                    />
                    {/* Yellow Segment */}
                    <circle 
                      cx="18" 
                      cy="18" 
                      r="15.915" 
                      fill="none" 
                      stroke="#F59E0B" 
                      strokeWidth="3.2" 
                      strokeDasharray={`${(yellowCount / todayCount) * 100 || 30} ${100 - (yellowCount / todayCount) * 100 || 30}`} 
                      strokeDashoffset={`-${(greenCount / todayCount) * 100 || 50}`} 
                    />
                    {/* Red Segment */}
                    <circle 
                      cx="18" 
                      cy="18" 
                      r="15.915" 
                      fill="none" 
                      stroke="#EF4444" 
                      strokeWidth="3.2" 
                      strokeDasharray={`${(redRiskCount / todayCount) * 100 || 20} ${100 - (redRiskCount / todayCount) * 100 || 20}`} 
                      strokeDashoffset={`-${((greenCount + yellowCount) / todayCount) * 100 || 80}`} 
                    />
                  </svg>
                  <div className="absolute inset-0 flex items-center justify-center flex-col">
                    <span className="text-xl font-black text-medical-navy">{todayCount}</span>
                    <span className="text-[9px] text-medical-slate font-medium">Jami</span>
                  </div>
                </div>

                <div className="flex-1 space-y-3 w-full">
                  <div className="flex justify-between items-center bg-medical-successBg/20 px-3 py-2 rounded-xl border border-medical-success/10">
                    <div className="flex items-center gap-2">
                      <span className="w-2.5 h-2.5 rounded-full bg-medical-success" />
                      <span className="text-xs font-semibold text-medical-navy">Yashil daraja (Kuzatuv)</span>
                    </div>
                    <span className="text-xs font-bold text-medical-success">{greenCount} bemor</span>
                  </div>
                  <div className="flex justify-between items-center bg-medical-warningBg/20 px-3 py-2 rounded-xl border border-medical-warning/10">
                    <div className="flex items-center gap-2">
                      <span className="w-2.5 h-2.5 rounded-full bg-medical-warning" />
                      <span className="text-xs font-semibold text-medical-navy">Sariq daraja (Ko‘rik)</span>
                    </div>
                    <span className="text-xs font-bold text-medical-warning">{yellowCount} bemor</span>
                  </div>
                  <div className="flex justify-between items-center bg-medical-dangerBg/20 px-3 py-2 rounded-xl border border-medical-danger/10">
                    <div className="flex items-center gap-2">
                      <span className="w-2.5 h-2.5 rounded-full bg-medical-danger" />
                      <span className="text-xs font-semibold text-medical-navy">Qizil daraja (Shoshilinch)</span>
                    </div>
                    <span className="text-xs font-bold text-medical-danger">{redRiskCount} bemor</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Right Column: Recent activity log logs */}
          <div className="lg:col-span-4 bg-white border border-medical-border rounded-[24px] p-6 shadow-premium flex flex-col">
            <div className="flex items-center gap-2 mb-4">
              <History className="w-5 h-5 text-medical-blue" />
              <h2 className="text-base font-black text-medical-navy">Oxirgi amallar auditi</h2>
            </div>
            <p className="text-[11px] text-medical-slate mb-6">
              Audit logs for medical safety, accountability, and future compliance readiness.
            </p>

            <div className="flex-1 space-y-4 max-h-[380px] overflow-y-auto pr-1 no-scrollbar">
              {logs.slice(0, 5).map((log, i) => (
                <div key={log.id} className="text-xs border-b border-medical-border pb-3 last:border-0 last:pb-0">
                  <div className="flex justify-between font-bold text-medical-navy">
                    <span>{log.action}</span>
                    <span className="text-[10px] font-semibold text-medical-blue">
                      {new Date(log.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </span>
                  </div>
                  <p className="text-[10px] text-medical-slate mt-1 leading-normal">{log.details}</p>
                  <div className="flex justify-between text-[9px] text-medical-slate mt-1.5 font-semibold">
                    <span>Aylanma: {log.userName}</span>
                    <span className="uppercase text-medical-blue bg-medical-blue/5 px-1.5 py-0.5 rounded">
                      {log.role}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </DashboardLayout>
  );
}
