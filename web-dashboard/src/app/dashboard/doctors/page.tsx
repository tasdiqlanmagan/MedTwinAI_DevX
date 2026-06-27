// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  Users, 
  Search, 
  Filter, 
  Plus, 
  Trash2, 
  Edit2, 
  CheckCircle, 
  Video, 
  MessageSquare, 
  X,
  AlertTriangle,
  UserCheck
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { Doctor, UserRole } from '@/types';
import { mockDoctors } from '@/data/mockData';

export default function DoctorsManagement() {
  const [role, setRole] = useState<UserRole>('admin');
  const [doctors, setDoctors] = useState<Doctor[]>([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [specialtyFilter, setSpecialtyFilter] = useState('All');
  const [regionFilter, setRegionFilter] = useState('All');
  const [highRiskFilter, setHighRiskFilter] = useState(false);

  // Add/Edit Modal
  const [showModal, setShowModal] = useState(false);
  const [isEditMode, setIsEditMode] = useState(false);
  const [currentDoc, setCurrentDoc] = useState<Doctor | null>(null);

  // Form states
  const [fullName, setFullName] = useState('');
  const [specialty, setSpecialty] = useState('Terapevt');
  const [clinicName, setClinicName] = useState('Akfa Medline');
  const [region, setRegion] = useState('Toshkent shahri');
  const [experience, setExperience] = useState('5');
  const [rating, setRating] = useState('4.8');
  const [qualLevel, setQualLevel] = useState<'standard' | 'experienced' | 'expert'>('standard');
  const [hospLevel, setHospLevel] = useState<'clinic' | 'city' | 'regional' | 'republican'>('clinic');
  const [handlesRisk, setHandlesRisk] = useState(false);
  const [isOnline, setIsOnline] = useState(true);
  const [phone, setPhone] = useState('');

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);

    const storedDocs = localStorage.getItem('doctors');
    if (storedDocs) {
      setDoctors(JSON.parse(storedDocs));
    } else {
      localStorage.setItem('doctors', JSON.stringify(mockDoctors));
      setDoctors(mockDoctors);
    }
  }, []);

  const saveDoctors = (list: Doctor[]) => {
    setDoctors(list);
    localStorage.setItem('doctors', JSON.stringify(list));
  };

  const handleOpenAdd = () => {
    setIsEditMode(false);
    setFullName('');
    setSpecialty('Terapevt');
    setClinicName('Akfa Medline');
    setRegion('Toshkent shahri');
    setExperience('5');
    setRating('4.8');
    setQualLevel('standard');
    setHospLevel('clinic');
    setHandlesRisk(false);
    setIsOnline(true);
    setPhone('');
    setShowModal(true);
  };

  const handleOpenEdit = (doc: Doctor) => {
    setIsEditMode(true);
    setCurrentDoc(doc);
    setFullName(doc.fullName);
    setSpecialty(doc.specialty);
    setClinicName(doc.clinicName);
    setRegion(doc.region);
    setExperience(doc.experienceYears.toString());
    setRating(doc.rating.toString());
    setQualLevel(doc.qualificationLevel);
    setHospLevel(doc.hospitalLevel);
    setHandlesRisk(doc.handlesHighRisk);
    setIsOnline(doc.isOnline);
    setPhone(doc.phone);
    setShowModal(true);
  };

  const handleSave = (e: React.FormEvent) => {
    e.preventDefault();
    if (!fullName || !phone) return;

    if (isEditMode && currentDoc) {
      const updatedList = doctors.map(d => {
        if (d.id === currentDoc.id) {
          return {
            ...d,
            fullName,
            specialty,
            clinicName,
            region,
            experienceYears: parseInt(experience) || 5,
            rating: parseFloat(rating) || 4.8,
            qualificationLevel: qualLevel,
            hospitalLevel: hospLevel,
            handlesHighRisk: handlesRisk,
            isOnline,
            phone
          };
        }
        return d;
      });
      saveDoctors(updatedList);
    } else {
      const newDoc: Doctor = {
        id: `DOC-00${doctors.length + 1}`,
        fullName,
        specialty,
        clinicName,
        region,
        experienceYears: parseInt(experience) || 5,
        rating: parseFloat(rating) || 4.8,
        qualificationLevel: qualLevel,
        hospitalLevel: hospLevel,
        handlesHighRisk: handlesRisk,
        isOnline,
        chatAvailable: true,
        videoAvailable: true,
        nextAvailableTime: 'Bugun, 15:00',
        phone,
        telegramUsername: `dr_${fullName.toLowerCase().replace(/ /g, '_')}`,
        videoRoomUrl: 'https://meet.google.com/test-room'
      };
      saveDoctors([newDoc, ...doctors]);
    }
    setShowModal(false);
  };

  const handleDelete = (id: string) => {
    if (confirm('Ushbu shifokorni tizimdan o‘chirmoqchimisiz?')) {
      const updated = doctors.filter(d => d.id !== id);
      saveDoctors(updated);
    }
  };

  // Specialties
  const specialties = ['All', ...Array.from(new Set(doctors.map(d => d.specialty)))];

  // Filtering
  const filteredDoctors = doctors.filter(d => {
    const matchesSearch = d.fullName.toLowerCase().includes(searchQuery.toLowerCase()) || d.clinicName.toLowerCase().includes(searchQuery.toLowerCase());
    const matchesSpecialty = specialtyFilter === 'All' || d.specialty === specialtyFilter;
    const matchesRegion = regionFilter === 'All' || d.region === regionFilter;
    const matchesHighRisk = !highRiskFilter || d.handlesHighRisk;
    return matchesSearch && matchesSpecialty && matchesRegion && matchesHighRisk;
  });

  if (role !== 'admin' && role !== 'doctor') {
    return (
      <DashboardLayout>
        <div className="bg-white border border-medical-border rounded-[28px] p-8 max-w-lg mx-auto text-center mt-12 space-y-4 shadow-premium">
          <h2 className="text-lg font-black text-medical-navy">Kirish taqiqlangan</h2>
          <p className="text-xs text-medical-slate">Shifokorlar ro‘yxati faqat Shifokorlar va Administratorlar uchun ochiq.</p>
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
            <h1 className="text-2xl font-black text-medical-navy tracking-tight">Tizim shifokorlari</h1>
            <p className="text-sm text-medical-slate">MedTwin AI tarmog‘idagi mutaxassis shifokorlar ro‘yxati</p>
          </div>
          {role === 'admin' && (
            <button 
              onClick={handleOpenAdd}
              className="px-4 py-2.5 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-xs rounded-xl shadow-active flex items-center gap-2 transition-all"
            >
              <Plus className="w-4 h-4" />
              Yangi shifokor qo‘shish
            </button>
          )}
        </div>

        {/* Toolbar */}
        <div className="bg-white border border-medical-border rounded-2xl p-4 shadow-premium grid grid-cols-1 sm:grid-cols-4 gap-3 text-xs">
          {/* Search */}
          <div className="relative flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Search className="w-4 h-4 text-medical-slate absolute left-3" />
            <input 
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Shifokor ismi yoki klinika..." 
              className="w-full bg-transparent text-xs pl-7 outline-none text-medical-navy placeholder:text-medical-slate"
            />
          </div>

          {/* Specialty */}
          <div className="flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Filter className="w-4 h-4 text-medical-slate mr-2" />
            <select
              value={specialtyFilter}
              onChange={(e) => setSpecialtyFilter(e.target.value)}
              className="bg-transparent w-full outline-none text-medical-navy font-semibold"
            >
              <option value="All">Barcha mutaxassisliklar</option>
              {specialties.filter(s => s !== 'All').map(s => (
                <option key={s} value={s}>{s}</option>
              ))}
            </select>
          </div>

          {/* Region */}
          <div className="flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Filter className="w-4 h-4 text-medical-slate mr-2" />
            <select
              value={regionFilter}
              onChange={(e) => setRegionFilter(e.target.value)}
              className="bg-transparent w-full outline-none text-medical-navy font-semibold"
            >
              <option value="All">Barcha viloyatlar</option>
              <option value="Toshkent shahri">Toshkent shahri</option>
              <option value="Samarqand viloyati">Samarqand viloyati</option>
            </select>
          </div>

          {/* High risk toggle */}
          <label className="flex items-center justify-center gap-2 p-2 bg-medical-bgLight border border-medical-border rounded-xl cursor-pointer hover:bg-white transition-all font-semibold text-medical-navy">
            <input 
              type="checkbox" 
              checked={highRiskFilter}
              onChange={(e) => setHighRiskFilter(e.target.checked)}
              className="w-4 h-4 rounded text-medical-blue"
            />
            Faqat yuqori xavfli (Red-risk)
          </label>
        </div>

        {/* Doctor Cards Grid */}
        <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredDoctors.map((doc, idx) => (
            <motion.div
              key={doc.id}
              initial={{ opacity: 0, y: 15 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: idx * 0.05 }}
              className="bg-white border border-medical-border rounded-[24px] p-5 shadow-premium flex flex-col justify-between relative overflow-hidden"
            >
              {/* High-risk matching badge */}
              {doc.handlesHighRisk && (
                <div className="absolute top-0 right-0 bg-medical-danger text-white text-[9px] font-black px-3 py-1 rounded-bl-xl uppercase tracking-wider flex items-center gap-1">
                  <AlertTriangle className="w-3 h-3" />
                  Red-risk
                </div>
              )}

              <div className="space-y-4">
                <div className="flex gap-4">
                  <div className="w-12 h-12 bg-medical-blue/10 rounded-2xl flex items-center justify-center font-black text-medical-blue text-lg">
                    {doc.fullName.split(' ').map(n => n[0]).join('')}
                  </div>
                  <div>
                    <h3 className="font-black text-sm text-medical-navy leading-tight">{doc.fullName}</h3>
                    <p className="text-xs text-medical-slate font-bold mt-0.5">{doc.specialty}</p>
                    <div className="flex items-center gap-1 text-[10px] text-medical-slate font-medium mt-1">
                      <span className={`w-1.5 h-1.5 rounded-full ${doc.isOnline ? 'bg-medical-success' : 'bg-medical-slate'}`} />
                      <span>{doc.isOnline ? 'On-line' : 'Off-line'}</span>
                      <span>• {doc.experienceYears} yil staj</span>
                    </div>
                  </div>
                </div>

                <div className="bg-medical-bgLight border border-medical-border rounded-xl p-3 space-y-1.5 text-xs text-medical-navy">
                  <p className="font-semibold"><span className="text-medical-slate">Klinika:</span> {doc.clinicName}</p>
                  <p className="font-semibold"><span className="text-medical-slate">Hudud:</span> {doc.region}</p>
                  <p className="font-semibold"><span className="text-medical-slate">Tel:</span> {doc.phone}</p>
                  <div className="flex gap-4 pt-1.5 text-[10px] font-bold text-medical-slate">
                    <span className="flex items-center gap-1"><UserCheck className="w-3.5 h-3.5" /> Level: {doc.qualificationLevel.toUpperCase()}</span>
                    <span className="flex items-center gap-1"><LandmarkIcon className="w-3.5 h-3.5" /> Hosp: {doc.hospitalLevel.toUpperCase()}</span>
                  </div>
                </div>
              </div>

              {/* Actions */}
              {role === 'admin' && (
                <div className="flex gap-2 mt-5 border-t border-medical-border pt-4">
                  <button
                    onClick={() => handleOpenEdit(doc)}
                    className="flex-1 py-2 bg-medical-bgLight hover:bg-medical-blue/10 text-medical-navy hover:text-medical-blue border border-medical-border rounded-lg text-xs font-bold transition-all flex items-center justify-center gap-1"
                  >
                    <Edit2 className="w-3.5 h-3.5" />
                    Tahrirlash
                  </button>
                  <button
                    onClick={() => handleDelete(doc.id)}
                    className="p-2 border border-medical-border hover:bg-medical-dangerBg text-medical-danger rounded-lg transition-all"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              )}
            </motion.div>
          ))}
        </div>

        {/* Add/Edit Modal */}
        <AnimatePresence>
          {showModal && (
            <>
              <div className="fixed inset-0 bg-black/40 z-40 backdrop-blur-sm" onClick={() => setShowModal(false)} />
              <motion.div
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 0.95 }}
                className="fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-full max-w-lg bg-white border border-medical-border rounded-[28px] shadow-2xl p-6 md:p-8 z-50 overflow-y-auto max-h-[90vh]"
              >
                <div className="flex justify-between items-center pb-4 border-b border-medical-border mb-6">
                  <h2 className="text-lg font-black text-medical-navy">{isEditMode ? 'Shifokor ma’lumotlarini tahrirlash' : 'Yangi shifokor qo‘shish'}</h2>
                  <button onClick={() => setShowModal(false)} className="p-1.5 rounded-lg hover:bg-medical-bgLight text-medical-slate">
                    <X className="w-5 h-5" />
                  </button>
                </div>

                <form onSubmit={handleSave} className="space-y-4">
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1">To‘liq Ism Sharif *</label>
                    <input 
                      type="text" required value={fullName} onChange={(e) => setFullName(e.target.value)}
                      placeholder="Dr. Alimov Farhod"
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                    />
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Mutaxassisligi *</label>
                      <select value={specialty} onChange={(e) => setSpecialty(e.target.value)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy font-semibold"
                      >
                        <option value="Terapevt">Terapevt</option>
                        <option value="Kardiolog">Kardiolog</option>
                        <option value="Endokrinolog">Endokrinolog</option>
                        <option value="Nevrolog">Nevrolog</option>
                        <option value="Pediatr">Pediatr</option>
                      </select>
                    </div>

                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Telefon *</label>
                      <input 
                        type="text" required value={phone} onChange={(e) => setPhone(e.target.value)}
                        placeholder="+998901234567"
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                      />
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Klinika Nomi *</label>
                      <input 
                        type="text" required value={clinicName} onChange={(e) => setClinicName(e.target.value)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                      />
                    </div>

                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Viloyat *</label>
                      <select value={region} onChange={(e) => setRegion(e.target.value)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy font-semibold"
                      >
                        <option value="Toshkent shahri">Toshkent shahri</option>
                        <option value="Samarqand viloyati">Samarqand viloyati</option>
                        <option value="Buxoro viloyati">Buxoro viloyati</option>
                      </select>
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Tajribasi (yil) *</label>
                      <input 
                        type="number" required value={experience} onChange={(e) => setExperience(e.target.value)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                      />
                    </div>

                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Tizim darajasi *</label>
                      <select value={qualLevel} onChange={(e) => setQualLevel(e.target.value as any)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy font-semibold"
                      >
                        <option value="standard">Standard</option>
                        <option value="experienced">Experienced</option>
                        <option value="expert">Expert (Red-risk)</option>
                      </select>
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Shifoxona bosqichi *</label>
                      <select value={hospLevel} onChange={(e) => setHospLevel(e.target.value as any)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy font-semibold"
                      >
                        <option value="clinic">Clinic (Birlamchi)</option>
                        <option value="city">City (Shahar)</option>
                        <option value="regional">Regional (Viloyat)</option>
                        <option value="republican">Republican (Respublika)</option>
                      </select>
                    </div>

                    <div className="flex flex-col justify-end">
                      <label className="flex items-center gap-2 p-2 border border-medical-border rounded-xl bg-medical-bgLight cursor-pointer text-xs font-bold text-medical-navy select-none">
                        <input 
                          type="checkbox" checked={handlesRisk} onChange={(e) => setHandlesRisk(e.target.checked)}
                          className="w-4 h-4 rounded text-medical-blue"
                        />
                        High-risk bemorlarni qabul qiladi
                      </label>
                    </div>
                  </div>

                  <div className="flex justify-end gap-2 pt-4 border-t border-medical-border">
                    <button
                      type="button" onClick={() => setShowModal(false)}
                      className="px-4 py-2 border border-medical-border text-medical-navy font-bold text-xs rounded-xl"
                    >
                      Bekor qilish
                    </button>
                    <button
                      type="submit"
                      className="px-4 py-2 bg-medical-blue text-white font-bold text-xs rounded-xl shadow-md"
                    >
                      Saqlash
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

// Simple custom inline component because we don't have Lucide's Landmark
function LandmarkIcon(props: any) {
  return (
    <svg
      {...props}
      xmlns="http://www.w3.org/2000/svg"
      width="24"
      height="24"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      className={props.className}
    >
      <line x1="3" y1="22" x2="21" y2="22" />
      <line x1="6" y1="18" x2="6" y2="11" />
      <line x1="10" y1="18" x2="10" y2="11" />
      <line x1="14" y1="18" x2="14" y2="11" />
      <line x1="18" y1="18" x2="18" y2="11" />
      <polygon points="12 2 20 7 4 7" />
    </svg>
  );
}
