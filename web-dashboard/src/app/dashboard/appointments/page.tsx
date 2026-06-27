// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  CalendarDays, 
  Clock, 
  Plus, 
  Trash2, 
  Video, 
  Users, 
  CheckCircle,
  X,
  Sliders,
  ShieldAlert
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { UserRole } from '@/types';

interface TimeSlot {
  id: string;
  day: string;
  time: string;
  type: 'online' | 'offline';
  isAvailable: boolean;
}

export default function Appointments() {
  const [role, setRole] = useState<UserRole>('doctor');
  const [activeDay, setActiveDay] = useState('Dushanba');
  const [showAddModal, setShowAddModal] = useState(false);
  
  // Form states
  const [time, setTime] = useState('09:00 - 10:00');
  const [type, setType] = useState<'online' | 'offline'>('offline');

  const [slots, setSlots] = useState<TimeSlot[]>([
    { id: '1', day: 'Dushanba', time: '09:00 - 10:00', type: 'offline', isAvailable: true },
    { id: '2', day: 'Dushanba', time: '10:00 - 11:00', type: 'online', isAvailable: true },
    { id: '3', day: 'Dushanba', time: '11:00 - 12:00', type: 'offline', isAvailable: false },
    { id: '4', day: 'Seshanba', time: '14:00 - 15:00', type: 'online', isAvailable: true },
    { id: '5', day: 'Seshanba', time: '15:00 - 16:00', type: 'offline', isAvailable: true },
  ]);

  const handleAddSlot = (e: React.FormEvent) => {
    e.preventDefault();
    const newSlot: TimeSlot = {
      id: Math.random().toString(),
      day: activeDay,
      time,
      type,
      isAvailable: true
    };
    setSlots([...slots, newSlot]);
    setShowAddModal(false);
  };

  const handleDeleteSlot = (id: string) => {
    setSlots(slots.filter(s => s.id !== id));
  };

  const toggleSlotAvailability = (id: string) => {
    setSlots(slots.map(s => {
      if (s.id === id) {
        return { ...s, isAvailable: !s.isAvailable };
      }
      return s;
    }));
  };

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);
  }, []);

  const days = ['Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba'];

  if (role !== 'admin' && role !== 'doctor') {
    return (
      <DashboardLayout>
        <div className="bg-white border border-medical-border rounded-[28px] p-8 max-w-lg mx-auto text-center mt-12 space-y-4 shadow-premium">
          <h2 className="text-lg font-black text-medical-navy">Kirish taqiqlangan</h2>
          <p className="text-xs text-medical-slate">Konsultatsiya jadvali faqat Shifokorlar va Administratorlar uchun ochiq.</p>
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
            <h1 className="text-2xl font-black text-medical-navy tracking-tight">Qabul vaqtlari va jadval</h1>
            <p className="text-sm text-medical-slate">Konsultatsiyalar va qabul soatlarini sozlashingiz mumkin</p>
          </div>
          <button 
            onClick={() => setShowAddModal(true)}
            className="px-4 py-2.5 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-xs rounded-xl shadow-active flex items-center gap-2 transition-all"
          >
            <Plus className="w-4 h-4" />
            Yangi vaqt oralig‘i
          </button>
        </div>

        {/* Days selector tabs */}
        <div className="flex gap-2 overflow-x-auto pb-2 no-scrollbar">
          {days.map(day => (
            <button
              key={day}
              onClick={() => setActiveDay(day)}
              className={`px-5 py-3 rounded-2xl border text-xs font-bold transition-all whitespace-nowrap ${
                activeDay === day 
                  ? 'bg-white border-medical-blue text-medical-blue shadow-premium' 
                  : 'bg-white/60 border-medical-border text-medical-slate hover:bg-white'
              }`}
            >
              {day}
            </button>
          ))}
        </div>

        {/* Video room placeholder banner */}
        <div className="bg-medical-cyanBg border border-medical-cyan/15 rounded-3xl p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-medical-cyan rounded-xl flex items-center justify-center text-white">
              <Video className="w-5 h-5" />
            </div>
            <div>
              <h4 className="text-xs font-black text-medical-navy">Video maslahat linki (Jitsi/Google Meet)</h4>
              <p className="text-[10px] text-medical-slate mt-0.5">Real chat va video keyingi bosqichda faollashtiriladi.</p>
            </div>
          </div>
          <span className="px-3 py-1.5 bg-white border border-medical-border rounded-xl text-[10px] font-mono text-medical-blue font-bold">
            https://meet.google.com/abc-defg-hij
          </span>
        </div>

        {/* Slots grid */}
        <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-4">
          {slots.filter(s => s.day === activeDay).length > 0 ? (
            slots.filter(s => s.day === activeDay).map(slot => (
              <motion.div
                key={slot.id}
                initial={{ opacity: 0, scale: 0.98 }}
                animate={{ opacity: 1, scale: 1 }}
                className={`bg-white border rounded-[22px] p-5 shadow-premium flex flex-col justify-between h-40 transition-all ${
                  slot.isAvailable ? 'border-medical-border' : 'border-medical-border opacity-65 bg-gray-50/20'
                }`}
              >
                <div className="flex justify-between items-start">
                  <div className="flex items-center gap-2">
                    <div className="w-8 h-8 rounded-lg bg-medical-bgLight border border-medical-border flex items-center justify-center text-medical-blue">
                      <Clock className="w-4.5 h-4.5" />
                    </div>
                    <span className="text-xs font-black text-medical-navy">{slot.time}</span>
                  </div>
                  <span className={`px-2 py-0.5 rounded text-[8px] font-black uppercase tracking-wider ${
                    slot.type === 'online' ? 'bg-purple-100 text-purple-800' : 'bg-emerald-100 text-emerald-800'
                  }`}>
                    {slot.type === 'online' ? 'Video' : 'Klinika'}
                  </span>
                </div>

                <div className="flex items-center justify-between border-t border-medical-border pt-4 mt-4">
                  <label className="flex items-center gap-2 text-[10px] font-bold text-medical-navy cursor-pointer select-none">
                    <input 
                      type="checkbox" 
                      checked={slot.isAvailable}
                      onChange={() => toggleSlotAvailability(slot.id)}
                      className="w-3.5 h-3.5 rounded text-medical-blue"
                    />
                    Bron uchun ochiq
                  </label>
                  
                  <button
                    onClick={() => handleDeleteSlot(slot.id)}
                    className="p-1.5 hover:bg-medical-dangerBg text-medical-slate hover:text-medical-danger rounded-lg transition-colors"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>
              </motion.div>
            ))
          ) : (
            <div className="sm:col-span-2 lg:col-span-3 bg-white border border-medical-border rounded-[24px] p-12 text-center text-medical-slate font-medium text-xs">
              Ushbu kunga qabul soatlari belgilanmagan.
            </div>
          )}
        </div>

        {/* Add Modal */}
        <AnimatePresence>
          {showAddModal && (
            <>
              <div className="fixed inset-0 bg-black/40 z-40 backdrop-blur-sm" onClick={() => setShowAddModal(false)} />
              <motion.div
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 0.95 }}
                className="fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-full max-w-sm bg-white border border-medical-border rounded-[28px] shadow-2xl p-6 z-50"
              >
                <div className="flex justify-between items-center pb-4 border-b border-medical-border mb-6">
                  <h2 className="text-base font-black text-medical-navy">Vaqt oralig‘ini qo‘shish</h2>
                  <button onClick={() => setShowAddModal(false)} className="p-1 rounded-lg hover:bg-medical-bgLight text-medical-slate">
                    <X className="w-5 h-5" />
                  </button>
                </div>

                <form onSubmit={handleAddSlot} className="space-y-4">
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1">Vaqt (Oraliq) *</label>
                    <input 
                      type="text" required value={time} onChange={(e) => setTime(e.target.value)}
                      placeholder="09:00 - 10:00"
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy"
                    />
                  </div>

                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1">Konsultatsiya Turi *</label>
                    <select value={type} onChange={(e) => setType(e.target.value as any)}
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy font-semibold"
                    >
                      <option value="offline">Klinikada qabul (Offline)</option>
                      <option value="online">Online Video-maslahat</option>
                    </select>
                  </div>

                  <div className="flex justify-end gap-2 pt-4 border-t border-medical-border">
                    <button
                      type="button" onClick={() => setShowAddModal(false)}
                      className="px-4 py-2 border border-medical-border text-medical-navy font-bold text-xs rounded-xl"
                    >
                      Bekor qilish
                    </button>
                    <button
                      type="submit"
                      className="px-4 py-2 bg-medical-blue text-white font-bold text-xs rounded-xl shadow-md"
                    >
                      Qo‘shish
                    </button>
                  </div>
                </form>
              </motion.div>
            </>
          )}
        </AnimatePresence>

      </div>
    </DashboardLayout>
  );
}
