// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  Search, 
  Filter, 
  ArrowUpDown, 
  Activity,
  User,
  ExternalLink,
  Play,
  Heart,
  ChevronDown
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { VisitRegistration, UserRole, VisitStatus } from '@/types';
import { mockVisits } from '@/data/mockData';

export default function TodayQueue() {
  const router = useRouter();
  const [role, setRole] = useState<UserRole>('doctor');
  const [visits, setVisits] = useState<VisitRegistration[]>([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('All');
  const [specialtyFilter, setSpecialtyFilter] = useState<string>('All');
  const [sortByTime, setSortByTime] = useState<'asc' | 'desc'>('asc');

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);

    const storedVisits = localStorage.getItem('visit_registrations');
    if (storedVisits) {
      setVisits(JSON.parse(storedVisits));
    } else {
      localStorage.setItem('visit_registrations', JSON.stringify(mockVisits));
      setVisits(mockVisits);
    }
  }, []);

  const handleStartVisit = (visit: VisitRegistration) => {
    // Update visit status to 'inProgress' if it was 'waiting'
    const updated = visits.map(v => {
      if (v.id === visit.id && v.status === 'waiting') {
        return { ...v, status: 'inProgress' as const };
      }
      return v;
    });
    setVisits(updated);
    localStorage.setItem('visit_registrations', JSON.stringify(updated));
    
    // Redirect to patient detail page
    router.push(`/dashboard/patient/${visit.patientId}?visitId=${visit.visitId}`);
  };

  const getStatusBadge = (status: VisitStatus) => {
    switch (status) {
      case 'waiting':
        return <span className="px-2.5 py-1 text-[10px] font-bold rounded-full bg-amber-100 text-amber-800">Kutilmoqda</span>;
      case 'inProgress':
        return <span className="px-2.5 py-1 text-[10px] font-bold rounded-full bg-blue-100 text-blue-800 animate-pulse">Ko‘rikda</span>;
      case 'completed':
        return <span className="px-2.5 py-1 text-[10px] font-bold rounded-full bg-emerald-100 text-emerald-800">Yakunlandi</span>;
      case 'referred':
        return <span className="px-2.5 py-1 text-[10px] font-bold rounded-full bg-purple-100 text-purple-800">Yo‘naltirildi</span>;
    }
  };

  const getRiskBadge = (risk?: 'green' | 'yellow' | 'red') => {
    if (!risk) return <span className="text-[10px] font-semibold text-medical-slate">Hali yo‘q</span>;
    switch (risk) {
      case 'green':
        return <span className="inline-flex items-center gap-1 px-2 py-0.5 text-[9px] font-extrabold rounded bg-medical-successBg text-medical-success">YASHIL</span>;
      case 'yellow':
        return <span className="inline-flex items-center gap-1 px-2 py-0.5 text-[9px] font-extrabold rounded bg-medical-warningBg text-medical-warning">SARIQ</span>;
      case 'red':
        return <span className="inline-flex items-center gap-1 px-2 py-0.5 text-[9px] font-extrabold rounded bg-medical-dangerBg text-medical-danger animate-pulse">QIZIL</span>;
    }
  };

  // Unique specialties for drop filter
  const specialties = ['All', ...Array.from(new Set(visits.map(v => v.specialty)))];

  // Filtering & Sorting Logic
  const filteredVisits = visits.filter(v => {
    const matchesSearch = 
      v.fullName.toLowerCase().includes(searchQuery.toLowerCase()) ||
      v.queueNumber.toLowerCase().includes(searchQuery.toLowerCase()) ||
      v.phoneLast4.includes(searchQuery);

    const matchesStatus = statusFilter === 'All' || v.status === statusFilter;
    const matchesSpecialty = specialtyFilter === 'All' || v.specialty === specialtyFilter;

    return matchesSearch && matchesStatus && matchesSpecialty;
  }).sort((a, b) => {
    const timeA = new Date(a.registeredAt).getTime();
    const timeB = new Date(b.registeredAt).getTime();
    return sortByTime === 'asc' ? timeA - timeB : timeB - timeA;
  });

  return (
    <DashboardLayout>
      <div className="space-y-6">
        
        {/* Header */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h1 className="text-2xl font-black text-medical-navy tracking-tight">Bugungi qabul navbati</h1>
            <p className="text-sm text-medical-slate">Klinikaga kelgan bemorlarning faol ko‘rik ro‘yxati</p>
          </div>
          <div className="flex items-center gap-2 text-xs font-bold text-medical-slate">
            <span>Saralash:</span>
            <button 
              onClick={() => setSortByTime(sortByTime === 'asc' ? 'desc' : 'asc')}
              className="flex items-center gap-1 px-3 py-1.5 bg-white border border-medical-border rounded-lg text-medical-navy hover:bg-medical-bgLight"
            >
              Vaqt bo‘yicha {sortByTime === 'asc' ? 'Avvalgi' : 'Keyingi'}
              <ArrowUpDown className="w-3.5 h-3.5 text-medical-slate" />
            </button>
          </div>
        </div>

        {/* Filter Toolbar */}
        <div className="bg-white border border-medical-border rounded-2xl p-4 shadow-premium grid grid-cols-1 sm:grid-cols-3 gap-3">
          {/* Search */}
          <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Search className="w-4 h-4 text-medical-slate absolute left-3" />
            <input 
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Ism, navbat, yoki telefon..." 
              className="w-full bg-transparent text-xs pl-7 outline-none text-medical-navy placeholder:text-medical-slate"
            />
          </div>

          {/* Status filter */}
          <div className="flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs">
            <Filter className="w-4 h-4 text-medical-slate mr-2" />
            <select
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="bg-transparent w-full outline-none text-medical-navy font-semibold"
            >
              <option value="All">Barcha holatlar</option>
              <option value="waiting">Kutilmoqda</option>
              <option value="inProgress">Ko‘rikda</option>
              <option value="completed">Yakunlandi</option>
              <option value="referred">Yo‘naltirildi</option>
            </select>
          </div>

          {/* Specialty filter */}
          <div className="flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs">
            <Filter className="w-4 h-4 text-medical-slate mr-2" />
            <select
              value={specialtyFilter}
              onChange={(e) => setSpecialtyFilter(e.target.value)}
              className="bg-transparent w-full outline-none text-medical-navy font-semibold"
            >
              <option value="All">Barcha yo‘nalishlar</option>
              {specialties.filter(s => s !== 'All').map(spec => (
                <option key={spec} value={spec}>{spec}</option>
              ))}
            </select>
          </div>
        </div>

        {/* Queue Table */}
        <div className="bg-white border border-medical-border rounded-3xl overflow-hidden shadow-premium">
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-medical-bgLight border-b border-medical-border text-medical-slate text-xs font-bold">
                  <th className="py-4 px-6">Navbat</th>
                  <th className="py-4 px-6">Bemor ismi</th>
                  <th className="py-4 px-6">Yo‘nalish</th>
                  <th className="py-4 px-6">Shikoyati</th>
                  <th className="py-4 px-6">Xavf darajasi</th>
                  <th className="py-4 px-6">Vaqt</th>
                  <th className="py-4 px-6">Holat</th>
                  <th className="py-4 px-6 text-right">Amallar</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-medical-border text-xs text-medical-navy font-semibold">
                {filteredVisits.length > 0 ? (
                  filteredVisits.map((visit, index) => (
                    <motion.tr 
                      key={visit.id}
                      initial={{ opacity: 0, y: 10 }}
                      animate={{ opacity: 1, y: 0 }}
                      transition={{ delay: index * 0.05 }}
                      className="hover:bg-medical-bgLight/40 transition-colors"
                    >
                      <td className="py-4 px-6">
                        <span className="bg-medical-blue/10 text-medical-blue font-black px-3 py-1.5 rounded-xl">
                          {visit.queueNumber}
                        </span>
                      </td>
                      <td className="py-4 px-6">
                        <div>
                          <p className="font-black text-medical-navy">{visit.fullName}</p>
                          <p className="text-[10px] text-medical-slate font-medium mt-0.5">
                            {visit.age} yosh • ...{visit.phoneLast4}
                          </p>
                        </div>
                      </td>
                      <td className="py-4 px-6">
                        <div>
                          <p className="font-bold">{visit.specialty}</p>
                          <p className="text-[9px] text-medical-slate font-medium">{visit.assignedDoctorName}</p>
                        </div>
                      </td>
                      <td className="py-4 px-6 max-w-xs truncate" title={visit.complaintShort}>
                        {visit.complaintShort}
                      </td>
                      <td className="py-4 px-6">
                        {getRiskBadge(visit.riskLevel)}
                      </td>
                      <td className="py-4 px-6 text-medical-slate font-medium">
                        {new Date(visit.registeredAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                      </td>
                      <td className="py-4 px-6">
                        {getStatusBadge(visit.status)}
                      </td>
                      <td className="py-4 px-6 text-right space-x-2">
                        {role === 'doctor' || role === 'nurse' ? (
                          visit.status === 'waiting' ? (
                            <button
                              onClick={() => handleStartVisit(visit)}
                              className="inline-flex items-center gap-1 px-3 py-1.5 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-[10px] rounded-xl shadow transition-colors"
                            >
                              <Play className="w-3 h-3 fill-current" />
                              Ko‘rikni boshlash
                            </button>
                          ) : (
                            <button
                              onClick={() => router.push(`/dashboard/patient/${visit.patientId}?visitId=${visit.visitId}`)}
                              className="inline-flex items-center gap-1 px-3 py-1.5 bg-medical-blue/10 hover:bg-medical-blue/20 text-medical-blue font-bold text-[10px] rounded-xl transition-colors"
                            >
                              <ExternalLink className="w-3 h-3" />
                              Kartasini ochish
                            </button>
                          )
                        ) : (
                          <button
                            onClick={() => router.push(`/dashboard/patient/${visit.patientId}?visitId=${visit.visitId}`)}
                            className="inline-flex items-center gap-1 px-3 py-1.5 bg-medical-bgLight border border-medical-border hover:bg-white text-medical-navy font-bold text-[10px] rounded-xl transition-colors"
                          >
                            <ExternalLink className="w-3 h-3" />
                            Kartasini ochish
                          </button>
                        )}
                      </td>
                    </motion.tr>
                  ))
                ) : (
                  <tr>
                    <td colSpan={8} className="py-12 text-center text-medical-slate font-medium">
                      Navbatda mos bemorlar topilmadi.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </DashboardLayout>
  );
}
