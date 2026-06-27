// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { motion } from 'framer-motion';
import { 
  History, 
  Search, 
  Filter, 
  ShieldAlert, 
  FileCheck2, 
  Users, 
  DownloadCloud
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { AuditLog, UserRole } from '@/types';
import { mockAuditLogs } from '@/data/mockData';

export default function AuditLogsPage() {
  const [role, setRole] = useState<UserRole>('admin');
  const [logs, setLogs] = useState<AuditLog[]>([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [roleFilter, setRoleFilter] = useState('All');

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);

    const storedLogs = localStorage.getItem('audit_logs');
    if (storedLogs) {
      setLogs(JSON.parse(storedLogs));
    } else {
      localStorage.setItem('audit_logs', JSON.stringify(mockAuditLogs));
      setLogs(mockAuditLogs);
    }
  }, []);

  const filteredLogs = logs.filter(log => {
    const matchesSearch = 
      log.action.toLowerCase().includes(searchQuery.toLowerCase()) || 
      log.details.toLowerCase().includes(searchQuery.toLowerCase()) ||
      log.userName.toLowerCase().includes(searchQuery.toLowerCase());
    
    const matchesRole = roleFilter === 'All' || log.role === roleFilter;
    return matchesSearch && matchesRole;
  });

  if (role !== 'admin') {
    return (
      <DashboardLayout>
        <div className="bg-white border border-medical-border rounded-[28px] p-8 max-w-lg mx-auto text-center mt-12 space-y-4 shadow-premium">
          <h2 className="text-lg font-black text-medical-navy">Kirish taqiqlangan</h2>
          <p className="text-xs text-medical-slate">Audit jurnali faqat Administratorlar uchun ochiq.</p>
        </div>
      </DashboardLayout>
    );
  }

  return (
    <DashboardLayout>
      <div className="space-y-6">
        
        {/* Header */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h1 className="text-2xl font-black text-medical-navy tracking-tight">Tizim auditi jurnali</h1>
            <p className="text-sm text-medical-slate">Klinik xavfsizlik va foydalanuvchilar harakati qaydlari</p>
          </div>
          <button 
            onClick={() => alert('Excel export (Mock UI)')}
            className="px-4 py-2.5 bg-white border border-medical-border hover:bg-medical-bgLight text-medical-navy font-bold text-xs rounded-xl shadow-sm flex items-center gap-2 transition-all"
          >
            <DownloadCloud className="w-4 h-4" />
            Eksport (CSV)
          </button>
        </div>

        {/* Safety compliance note - User Correction 3 */}
        <div className="bg-medical-cyanBg border border-medical-cyan/15 rounded-3xl p-5 flex gap-3">
          <ShieldAlert className="w-5 h-5 text-medical-blue flex-shrink-0 mt-0.5" />
          <div className="space-y-1">
            <h4 className="text-xs font-black text-medical-navy">Xavfsizlik va javobgarlik monitoringi</h4>
            <p className="text-[11px] text-medical-slate leading-relaxed">
              Audit logs for medical safety, accountability, and future compliance readiness. 
              Tizimda bemor kartasini ochish, klinik vitals kiritish, AI analizini chaqirish hamda yakuniy bemor xulosasini tasdiqlash kabi barcha amallar shaxsiy foydalanuvchi hisobi orqali qayd qilinadi.
            </p>
          </div>
        </div>

        {/* Toolbar */}
        <div className="bg-white border border-medical-border rounded-2xl p-4 shadow-premium grid grid-cols-1 sm:grid-cols-3 gap-3 text-xs">
          {/* Search */}
          <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Search className="w-4 h-4 text-medical-slate absolute left-3" />
            <input 
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Amal turi, mazmuni yoki xodim..." 
              className="w-full bg-transparent text-xs pl-7 outline-none text-medical-navy placeholder:text-medical-slate"
            />
          </div>

          {/* Role select */}
          <div className="flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Filter className="w-4 h-4 text-medical-slate mr-2" />
            <select
              value={roleFilter}
              onChange={(e) => setRoleFilter(e.target.value)}
              className="bg-transparent w-full outline-none text-medical-navy font-semibold"
            >
              <option value="All">Barcha rollar</option>
              <option value="doctor">Shifokor</option>
              <option value="nurse">Hamshira</option>
              <option value="operator">Operator</option>
              <option value="admin">Admin</option>
            </select>
          </div>
        </div>

        {/* Audit Table */}
        <div className="bg-white border border-medical-border rounded-3xl overflow-hidden shadow-premium">
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-medical-bgLight border-b border-medical-border text-medical-slate text-xs font-bold">
                  <th className="py-4 px-6">Vaqti</th>
                  <th className="py-4 px-6">Xodim ism-sharifi</th>
                  <th className="py-4 px-6">Roli</th>
                  <th className="py-4 px-6">Amal turi</th>
                  <th className="py-4 px-6">Batafsil mazmuni</th>
                  <th className="py-4 px-6">Entity ID</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-medical-border text-xs text-medical-navy font-semibold">
                {filteredLogs.map((log, idx) => (
                  <motion.tr 
                    key={log.id}
                    initial={{ opacity: 0, y: 8 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: idx * 0.03 }}
                    className="hover:bg-medical-bgLight/40 transition-colors"
                  >
                    <td className="py-4 px-6 text-medical-slate font-medium">
                      {new Date(log.timestamp).toLocaleDateString()} {new Date(log.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </td>
                    <td className="py-4 px-6 font-black">{log.userName}</td>
                    <td className="py-4 px-6">
                      <span className="uppercase text-[9px] font-bold text-medical-blue bg-medical-blue/5 px-2 py-0.5 rounded">
                        {log.role}
                      </span>
                    </td>
                    <td className="py-4 px-6 font-bold text-medical-blue">{log.action}</td>
                    <td className="py-4 px-6 text-medical-slate max-w-sm leading-normal">{log.details}</td>
                    <td className="py-4 px-6 font-mono text-medical-slate">{log.entityId}</td>
                  </motion.tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

      </div>
    </DashboardLayout>
  );
}
