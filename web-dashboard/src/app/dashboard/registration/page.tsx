// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  ClipboardList, 
  CheckCircle2, 
  AlertCircle, 
  User, 
  Plus, 
  AlertTriangle,
  ArrowRight
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { Patient, VisitRegistration, UserRole, Doctor, AuditLog } from '@/types';
import { mockPatients, mockVisits, mockDoctors } from '@/data/mockData';

export default function OperatorRegistration() {
  const router = useRouter();
  const [role, setRole] = useState<UserRole>('operator');
  const [fullName, setFullName] = useState('');
  const [age, setAge] = useState('');
  const [gender, setGender] = useState('Erkak');
  const [phone, setPhone] = useState('');
  const [region, setRegion] = useState('Toshkent shahri');
  const [complaint, setComplaint] = useState('');
  const [specialty, setSpecialty] = useState('Terapevt');
  const [assignedDocId, setAssignedDocId] = useState('');
  const [clinicName, setClinicName] = useState('Akfa Medline');

  const [patients, setPatients] = useState<Patient[]>([]);
  const [visits, setVisits] = useState<VisitRegistration[]>([]);
  const [doctors, setDoctors] = useState<Doctor[]>([]);
  
  const [duplicates, setDuplicates] = useState<Patient[]>([]);
  const [showDuplicateWarning, setShowDuplicateWarning] = useState(false);
  const [showSuccess, setShowSuccess] = useState(false);
  const [newVisit, setNewVisit] = useState<VisitRegistration | null>(null);

  useEffect(() => {
    // Role check
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);

    // Sync localStorage lists
    const storedPatients = localStorage.getItem('patients');
    if (storedPatients) {
      setPatients(JSON.parse(storedPatients));
    } else {
      localStorage.setItem('patients', JSON.stringify(mockPatients));
      setPatients(mockPatients);
    }

    const storedVisits = localStorage.getItem('visit_registrations');
    if (storedVisits) {
      setVisits(JSON.parse(storedVisits));
    } else {
      localStorage.setItem('visit_registrations', JSON.stringify(mockVisits));
      setVisits(mockVisits);
    }

    const storedDocs = localStorage.getItem('doctors');
    if (storedDocs) {
      setDoctors(JSON.parse(storedDocs));
    } else {
      localStorage.setItem('doctors', JSON.stringify(mockDoctors));
      setDoctors(mockDoctors);
    }
  }, []);

  const checkForDuplicates = (nameInput: string) => {
    const inputCleaned = nameInput.trim().toLowerCase();
    if (!inputCleaned) return;
    
    // Find matching names
    const matches = patients.filter(p => p.fullName.toLowerCase() === inputCleaned);
    setDuplicates(matches);
    setShowDuplicateWarning(matches.length > 0);
  };

  const handleRegister = (e: React.FormEvent) => {
    e.preventDefault();

    if (!fullName || !age || !phone || !complaint) {
      alert('Iltimos, barcha majburiy maydonlarni to‘ldiring.');
      return;
    }

    // Check if duplicate is active and user didn't proceed, etc. Let's register as a new visit.
    const cleanName = fullName.trim();
    
    // 1. Find or generate Patient ID
    let finalPatientId = '';
    const existingPatient = patients.find(p => p.fullName.toLowerCase() === cleanName.toLowerCase() && p.phone === phone);
    if (existingPatient) {
      finalPatientId = existingPatient.patientId;
    } else {
      // Generate new patient record
      const randId = Math.floor(100000 + Math.random() * 900000);
      finalPatientId = `MT-2026-${randId}`;
      const newPatientRec: Patient = {
        patientId: finalPatientId,
        fullName: cleanName,
        age: parseInt(age),
        birthYear: 2026 - parseInt(age),
        gender,
        phone,
        region,
        createdAt: new Date().toISOString()
      };
      
      const updatedPatients = [newPatientRec, ...patients];
      setPatients(updatedPatients);
      localStorage.setItem('patients', JSON.stringify(updatedPatients));
    }

    // 2. Generate new Visit
    const randVis = Math.floor(100000 + Math.random() * 900000);
    const visitId = `VIS-2026-${randVis}`;
    const queueNum = `K-0${visits.length + 1}`;
    
    const docName = doctors.find(d => d.id === assignedDocId)?.fullName || 'Navbatchi shifokor';

    const registeredVisit: VisitRegistration = {
      id: visitId,
      patientId: finalPatientId,
      visitId,
      queueNumber: queueNum,
      fullName: cleanName,
      birthYear: 2026 - parseInt(age),
      age: parseInt(age),
      gender,
      phoneLast4: phone.substring(phone.length - 4),
      registeredAt: new Date().toISOString(),
      assignedDoctorId: assignedDocId || undefined,
      assignedDoctorName: docName,
      specialty,
      complaintShort: complaint,
      status: 'waiting',
      clinicName,
      createdByOperatorId: localStorage.getItem('user_name') || 'Operator 02',
      riskLevel: 'green' // Default low risk till AI / Doctor runs analysis
    };

    // Save visit
    const updatedVisits = [registeredVisit, ...visits];
    setVisits(updatedVisits);
    localStorage.setItem('visit_registrations', JSON.stringify(updatedVisits));

    // Save Audit log
    const auditId = `LOG-0${Math.floor(100 + Math.random() * 900)}`;
    const newAuditLog: AuditLog = {
      id: auditId,
      userId: localStorage.getItem('user_role') || 'operator',
      userName: localStorage.getItem('user_name') || 'Ziyodullayev Bobur',
      role: (localStorage.getItem('user_role') as UserRole) || 'operator',
      action: 'Bemor ro‘yxatdan o‘tkazildi',
      entityType: 'patient',
      entityId: finalPatientId,
      timestamp: new Date().toISOString(),
      details: `${cleanName} ismli bemor ${specialty} mutaxassisligiga ${queueNum} navbat bilan ro‘yxatga kiritildi.`
    };
    const storedLogs = localStorage.getItem('audit_logs');
    const existingLogs: AuditLog[] = storedLogs ? JSON.parse(storedLogs) : [];
    localStorage.setItem('audit_logs', JSON.stringify([newAuditLog, ...existingLogs]));

    setNewVisit(registeredVisit);
    setShowSuccess(true);
  };

  const resetForm = () => {
    setFullName('');
    setAge('');
    setPhone('');
    setComplaint('');
    setAssignedDocId('');
    setNewVisit(null);
    setShowSuccess(false);
    setShowDuplicateWarning(false);
    setDuplicates([]);
  };

  // Roles permission check
  if (role !== 'operator' && role !== 'admin') {
    return (
      <DashboardLayout>
        <div className="bg-medical-dangerBg border border-medical-danger/20 rounded-3xl p-8 max-w-lg mx-auto text-center mt-12">
          <AlertCircle className="w-12 h-12 text-medical-danger mx-auto mb-4" />
          <h2 className="text-lg font-black text-medical-navy">Ruxsat etilmagan bo‘lim</h2>
          <p className="text-sm text-medical-slate mt-2">
            Ushbu qabulxona ro‘yxatga olish bo‘limiga faqat Operator va Admin roliga ega xodimlar kira oladi.
          </p>
        </div>
      </DashboardLayout>
    );
  }

  if (role !== 'admin' && role !== 'operator') {
    return (
      <DashboardLayout>
        <div className="bg-white border border-medical-border rounded-[28px] p-8 max-w-lg mx-auto text-center mt-12 space-y-4 shadow-premium">
          <h2 className="text-lg font-black text-medical-navy">Kirish taqiqlangan</h2>
          <p className="text-xs text-medical-slate">Bemor ro‘yxatga olish sahifasi faqat Operatorlar va Administratorlar uchun ochiq.</p>
        </div>
      </DashboardLayout>
    );
  }

  return (
    <DashboardLayout>
      <div className="max-w-4xl mx-auto space-y-6">
        
        {/* Header */}
        <div>
          <h1 className="text-2xl font-black text-medical-navy tracking-tight">Bemor ro‘yxatdan o‘tkazish</h1>
          <p className="text-sm text-medical-slate">Qabulxonada yangi bemorni kartasini ochish va shifokorga yo‘naltirish</p>
        </div>

        <AnimatePresence mode="wait">
          {!showSuccess ? (
            <motion.div 
              key="form-container"
              initial={{ opacity: 0, y: 15 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -15 }}
              className="bg-white border border-medical-border rounded-[28px] p-6 md:p-8 shadow-premium"
            >
              {/* Duplicate Warning Panel */}
              {showDuplicateWarning && (
                <motion.div 
                  initial={{ opacity: 0, height: 0 }}
                  animate={{ opacity: 1, height: 'auto' }}
                  className="bg-medical-warningBg/30 border border-medical-warning/20 p-4 rounded-2xl mb-6 space-y-3"
                >
                  <div className="flex gap-2 text-medical-warning">
                    <AlertTriangle className="w-5 h-5 flex-shrink-0" />
                    <div>
                      <p className="text-xs font-black">Ism-sharif o‘xshashligi aniqlandi</p>
                      <p className="text-[10px] text-medical-slate mt-0.5">
                        Tizimda ushbu ismli bemorlar allaqachon ro‘yxatga olingan. Adashtirmaslik uchun quyidagi ma’lumotlarni solishtiring:
                      </p>
                    </div>
                  </div>
                  
                  {/* Duplicate Comparison Table */}
                  <div className="overflow-x-auto">
                    <table className="w-full text-[11px] text-left border-t border-medical-warning/10 mt-2">
                      <thead>
                        <tr className="text-medical-slate font-bold">
                          <th className="py-2">ID</th>
                          <th className="py-2">Yosh / Tug‘ilgan yil</th>
                          <th className="py-2">Hudud</th>
                          <th className="py-2">Telefon oxiri</th>
                          <th className="py-2">Ro‘yxatdan o‘tgan vaqti</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-medical-warning/5 text-medical-navy font-semibold">
                        {duplicates.map(dup => (
                          <tr key={dup.patientId}>
                            <td className="py-2 font-mono text-medical-blue">{dup.patientId}</td>
                            <td className="py-2">{dup.age} yosh ({dup.birthYear})</td>
                            <td className="py-2">{dup.region}</td>
                            <td className="py-2">...{dup.phone.slice(-4)}</td>
                            <td className="py-2">
                              {new Date(dup.createdAt).toLocaleDateString()} {new Date(dup.createdAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </motion.div>
              )}

              <form onSubmit={handleRegister} className="space-y-6">
                <div className="grid md:grid-cols-2 gap-5">
                  {/* Name field */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Ism va Familiya *</label>
                    <input
                      type="text"
                      required
                      value={fullName}
                      onChange={(e) => {
                        setFullName(e.target.value);
                        checkForDuplicates(e.target.value);
                      }}
                      placeholder="Masalan: Aliyev Sardor"
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none focus:border-medical-blue text-medical-navy"
                    />
                  </div>

                  {/* Age field */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Yoshi *</label>
                    <input
                      type="number"
                      required
                      min="1"
                      max="120"
                      value={age}
                      onChange={(e) => setAge(e.target.value)}
                      placeholder="Masalan: 45"
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none focus:border-medical-blue text-medical-navy"
                    />
                  </div>

                  {/* Gender drop */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Jinsi *</label>
                    <select
                      value={gender}
                      onChange={(e) => setGender(e.target.value)}
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2.5 text-sm outline-none focus:border-medical-blue text-medical-navy font-semibold"
                    >
                      <option value="Erkak">Erkak</option>
                      <option value="Ayol">Ayol</option>
                    </select>
                  </div>

                  {/* Phone field */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Telefon raqam *</label>
                    <input
                      type="text"
                      required
                      value={phone}
                      onChange={(e) => setPhone(e.target.value)}
                      placeholder="Masalan: +998901234567"
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none focus:border-medical-blue text-medical-navy"
                    />
                  </div>

                  {/* Region drop */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Viloyat / Hudud</label>
                    <select
                      value={region}
                      onChange={(e) => setRegion(e.target.value)}
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2.5 text-sm outline-none focus:border-medical-blue text-medical-navy font-semibold"
                    >
                      <option value="Toshkent shahri">Toshkent shahri</option>
                      <option value="Samarqand viloyati">Samarqand viloyati</option>
                      <option value="Buxoro viloyati">Buxoro viloyati</option>
                      <option value="Farg'ona viloyati">Farg‘ona viloyati</option>
                      <option value="Andijon viloyati">Andijon viloyati</option>
                      <option value="Namangan viloyati">Namangan viloyati</option>
                    </select>
                  </div>

                  {/* Clinic drop */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Klinika / Filial</label>
                    <select
                      value={clinicName}
                      onChange={(e) => setClinicName(e.target.value)}
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2.5 text-sm outline-none focus:border-medical-blue text-medical-navy font-semibold"
                    >
                      <option value="Akfa Medline">Akfa Medline</option>
                      <option value="Shifo Nur">Shifo Nur</option>
                      <option value="Medion Clinic">Medion Clinic</option>
                    </select>
                  </div>

                  {/* Specialty selection */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Mutaxassislik yo‘nalishi</label>
                    <select
                      value={specialty}
                      onChange={(e) => setSpecialty(e.target.value)}
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2.5 text-sm outline-none focus:border-medical-blue text-medical-navy font-semibold"
                    >
                      <option value="Terapevt">Terapevt</option>
                      <option value="Kardiolog">Kardiolog</option>
                      <option value="Endokrinolog">Endokrinolog</option>
                      <option value="Nevrolog">Nevrolog</option>
                      <option value="Pediatr">Pediatr</option>
                    </select>
                  </div>

                  {/* Assigned Doctor */}
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1.5">Biriktirilgan shifokor (Ixtiyoriy)</label>
                    <select
                      value={assignedDocId}
                      onChange={(e) => setAssignedDocId(e.target.value)}
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2.5 text-sm outline-none focus:border-medical-blue text-medical-navy font-semibold"
                    >
                      <option value="">Shifokorni tanlash...</option>
                      {doctors.filter(d => d.specialty === specialty).map(doc => (
                        <option key={doc.id} value={doc.id}>{doc.fullName}</option>
                      ))}
                    </select>
                  </div>
                </div>

                {/* Complaint field */}
                <div>
                  <label className="text-xs font-bold text-medical-navy block mb-1.5">Birlamchi qisqa shikoyat *</label>
                  <textarea
                    required
                    rows={3}
                    value={complaint}
                    onChange={(e) => setComplaint(e.target.value)}
                    placeholder="Masalan: Qon bosimi ko‘tarilgan, ensa sohasida kuchli sanchiq og‘riqlar."
                    className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2.5 text-sm outline-none focus:border-medical-blue text-medical-navy"
                  />
                </div>

                <div className="flex justify-end pt-4">
                  <button
                    type="submit"
                    className="px-6 py-3 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-sm rounded-xl shadow-active flex items-center gap-2 transition-all"
                  >
                    Bemor navbatini yaratish
                    <Plus className="w-4 h-4" />
                  </button>
                </div>
              </form>
            </motion.div>
          ) : (
            <motion.div
              key="success-container"
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0 }}
              className="bg-white border border-medical-border rounded-[28px] p-8 shadow-premium text-center space-y-6"
            >
              <div className="w-16 h-16 bg-medical-success/10 rounded-full flex items-center justify-center text-medical-success mx-auto">
                <CheckCircle2 className="w-10 h-10 animate-bounce" />
              </div>

              <div className="space-y-2">
                <h2 className="text-2xl font-black text-medical-navy">Bemor muvaffaqiyatli ro‘yxatdan o‘tdi</h2>
                <p className="text-sm text-medical-slate">Shifokorga yo‘llanma va navbat raqami generatsiya qilindi.</p>
              </div>

              {/* Patient Queue info ticket */}
              <div className="max-w-md mx-auto bg-medical-bgLight border border-medical-border rounded-2xl p-6 text-left space-y-4">
                <div className="flex justify-between items-center border-b border-medical-border pb-3">
                  <div>
                    <span className="text-[10px] text-medical-slate font-bold uppercase">Bemor ismi</span>
                    <h3 className="text-base font-black text-medical-navy">{newVisit?.fullName}</h3>
                  </div>
                  <div className="bg-medical-blue text-white px-4 py-2 rounded-xl text-center">
                    <span className="text-[9px] block uppercase font-bold text-white/85">Navbat raqami</span>
                    <span className="text-lg font-black">{newVisit?.queueNumber}</span>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4 text-xs font-semibold">
                  <div>
                    <span className="text-[10px] text-medical-slate font-bold block">PATIENT ID</span>
                    <span className="font-mono text-medical-blue">{newVisit?.patientId}</span>
                  </div>
                  <div>
                    <span className="text-[10px] text-medical-slate font-bold block">VISIT ID</span>
                    <span className="font-mono text-medical-slate">{newVisit?.visitId}</span>
                  </div>
                  <div>
                    <span className="text-[10px] text-medical-slate font-bold block">Assigned Specialty</span>
                    <span>{newVisit?.specialty}</span>
                  </div>
                  <div>
                    <span className="text-[10px] text-medical-slate font-bold block">Shifokor</span>
                    <span>{newVisit?.assignedDoctorName}</span>
                  </div>
                </div>

                <div className="pt-2 text-[10px] text-medical-slate text-center border-t border-medical-border">
                  Qayd etilgan vaqt: {new Date(newVisit?.registeredAt || '').toLocaleTimeString()}
                </div>
              </div>

              <div className="flex justify-center gap-3">
                <button
                  onClick={resetForm}
                  className="px-5 py-2.5 bg-medical-bgLight border border-medical-border hover:bg-white text-medical-navy font-bold text-xs rounded-xl transition-all"
                >
                  Yangi ro‘yxatga olish
                </button>
                <button
                  onClick={() => router.push('/dashboard/queue')}
                  className="px-5 py-2.5 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center gap-1"
                >
                  Bugungi navbatga o‘tish
                  <ArrowRight className="w-3.5 h-3.5" />
                </button>
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </div>
    </DashboardLayout>
  );
}
