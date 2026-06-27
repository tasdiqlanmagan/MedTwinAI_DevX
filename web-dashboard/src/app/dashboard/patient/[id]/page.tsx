// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { useRouter, useSearchParams, useParams } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  ArrowLeft, 
  User, 
  Activity, 
  Heart, 
  FileText, 
  CheckSquare, 
  Cpu, 
  ShieldAlert, 
  UploadCloud, 
  CheckCircle, 
  FileSpreadsheet,
  AlertTriangle,
  History,
  ShieldCheck,
  Plus,
  Trash
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { 
  Patient, 
  VisitRegistration, 
  DoctorVisitRecord, 
  UserRole, 
  AuditLog 
} from '@/types';
import { mockPatients, mockVisits, mockDoctorVisitRecords } from '@/data/mockData';
import { validatePatientFacingText, sanitizePatientFacingText } from '@/utils/safetyGuard';

export default function PatientDetail() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const params = useParams();
  const patientId = params.id as string;
  const visitIdParam = searchParams.get('visitId');

  const [role, setRole] = useState<UserRole>('doctor');
  const [userName, setUserName] = useState('Dr. Toshmatov');
  const [patient, setPatient] = useState<Patient | null>(null);
  const [visit, setVisit] = useState<VisitRegistration | null>(null);
  const [record, setRecord] = useState<DoctorVisitRecord | null>(null);

  // Tabs
  const [activeTab, setActiveTab] = useState<'vitals' | 'ai' | 'checklist' | 'approval'>('vitals');

  // Vitals inputs
  const [bp, setBp] = useState('120/80');
  const [pulse, setPulse] = useState('72');
  const [glucose, setGlucose] = useState('5.2');
  const [spo2, setSpo2] = useState('99');
  const [temp, setTemp] = useState('36.6');
  const [diabetes, setDiabetes] = useState(false);
  const [hypertension, setHypertension] = useState(false);
  const [medicines, setMedicines] = useState('');
  const [allergies, setAllergies] = useState('');
  const [notes, setNotes] = useState('');

  // AI Mock values
  const [isAiRunning, setIsAiRunning] = useState(false);
  const [aiAbnormalValues, setAiAbnormalValues] = useState<string[]>([]);
  const [aiSuggestions, setAiSuggestions] = useState<string[]>([]);
  const [aiRiskLevel, setAiRiskLevel] = useState<'green' | 'yellow' | 'red'>('green');
  const [aiSubTab, setAiSubTab] = useState<'labs' | 'xray' | 'mri'>('labs');
  const [labFile, setLabFile] = useState<string | null>(null);
  const [xrayFile, setXrayFile] = useState<string | null>(null);
  const [mriFile, setMriFile] = useState<string | null>(null);

  // Checklist items
  const [checklist, setChecklist] = useState({
    notDiagnosis: false,
    matchedObservation: false,
    vitalsChecked: false,
    labsChecked: false,
    redFlagsEvaluated: false,
    safeLanguage: false,
    finalApprovedByDoc: false
  });

  // Approval inputs
  const [approvedSummary, setApprovedSummary] = useState('');
  const [recommendation, setRecommendation] = useState('');
  const [followUpDate, setFollowUpDate] = useState('');
  const [nextStepInput, setNextStepInput] = useState('');
  const [nextSteps, setNextSteps] = useState<string[]>([]);
  const [safetyWarning, setSafetyWarning] = useState('');

  // Success screen states
  const [showApprovalSuccess, setShowApprovalSuccess] = useState(false);

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    const storedName = localStorage.getItem('user_name');
    if (storedRole) setRole(storedRole);
    if (storedName) setUserName(storedName);

    // Patients lookup
    const storedPatients = localStorage.getItem('patients') || JSON.stringify(mockPatients);
    const patList: Patient[] = JSON.parse(storedPatients);
    const matchedPat = patList.find(p => p.patientId === patientId) || null;
    setPatient(matchedPat);

    // Visit lookup
    const storedVisits = localStorage.getItem('visit_registrations') || JSON.stringify(mockVisits);
    const visList: VisitRegistration[] = JSON.parse(storedVisits);
    const matchedVis = visList.find(v => v.patientId === patientId && (!visitIdParam || v.visitId === visitIdParam)) || null;
    setVisit(matchedVis);

    // Record lookup (vitals, history etc.)
    const storedRecords = localStorage.getItem('doctor_visit_records') || JSON.stringify(mockDoctorVisitRecords);
    const recList: DoctorVisitRecord[] = JSON.parse(storedRecords);
    let matchedRec = recList.find(r => r.patientId === patientId && (!visitIdParam || r.visitId === visitIdParam)) || null;

    if (matchedRec) {
      setRecord(matchedRec);
      setBp(matchedRec.bloodPressure);
      setPulse(matchedRec.pulse.toString());
      setGlucose(matchedRec.glucose.toString());
      setSpo2(matchedRec.spo2.toString());
      setTemp(matchedRec.temperature.toString());
      setDiabetes(matchedRec.diabetesHistory);
      setHypertension(matchedRec.hypertensionHistory);
      setMedicines(matchedRec.currentMedicines);
      setAllergies(matchedRec.allergies);
      setNotes(matchedRec.doctorDecisionSupportNote || '');
      setApprovedSummary(matchedRec.doctorApprovedSummary || '');
      setRecommendation(matchedRec.doctorFinalRecommendation || '');
      setFollowUpDate(matchedRec.followUpDate || '');
      setNextSteps(matchedRec.nextSteps || []);
      if (matchedRec.riskLevel) setAiRiskLevel(matchedRec.riskLevel);
      if (matchedRec.abnormalValues) setAiAbnormalValues(matchedRec.abnormalValues);
      if (matchedRec.suggestedTests) setAiSuggestions(matchedRec.suggestedTests);
    } else if (matchedVis) {
      // Create a fresh empty record for the visit
      const newRec: DoctorVisitRecord = {
        id: `REC-${Math.floor(100000 + Math.random() * 900000)}`,
        patientId: matchedVis.patientId,
        visitId: matchedVis.visitId,
        doctorId: 'DOC-001',
        doctorName: 'Dr. Toshmatov',
        clinicName: matchedVis.clinicName,
        visitDate: new Date().toISOString(),
        bloodPressure: '120/80',
        pulse: 72,
        glucose: 5.2,
        spo2: 99,
        temperature: 36.6,
        diabetesHistory: false,
        hypertensionHistory: false,
        mainComplaint: matchedVis.complaintShort,
        currentMedicines: '',
        allergies: '',
        isApprovedForPatient: false
      };
      setRecord(newRec);
    }

    if (patientId === 'MT-2026-102948') {
      setLabFile('tahlil_natijalari_sardor_aliyev.pdf');
      setXrayFile('xray_chest_sardor_aliyev.png');
      setMriFile('mri_brain_sardor_aliyev.png');
    }
  }, [patientId, visitIdParam]);

  const handleSaveVitals = (e?: React.FormEvent) => {
    if (e) e.preventDefault();
    if (!record || !visit) return;

    const updatedRecord: DoctorVisitRecord = {
      ...record,
      bloodPressure: bp,
      pulse: parseInt(pulse) || 72,
      glucose: parseFloat(glucose) || 5.2,
      spo2: parseInt(spo2) || 99,
      temperature: parseFloat(temp) || 36.6,
      diabetesHistory: diabetes,
      hypertensionHistory: hypertension,
      currentMedicines: medicines,
      allergies,
      doctorDecisionSupportNote: notes
    };

    setRecord(updatedRecord);
    saveRecordToStorage(updatedRecord);
    alert('Hayatiy ko‘rsatkichlar saqlandi.');

    // Log action
    logAuditAction('Hayatiy ko‘rsatkichlar kiritildi', `Bemor hayatiy ko‘rsatkichlari yangilandi: BP ${bp}, Glucose ${glucose}`);
  };

  const saveRecordToStorage = (updatedRec: DoctorVisitRecord) => {
    const stored = localStorage.getItem('doctor_visit_records') || JSON.stringify(mockDoctorVisitRecords);
    const list: DoctorVisitRecord[] = JSON.parse(stored);
    const index = list.findIndex(r => r.visitId === updatedRec.visitId);
    if (index !== -1) {
      list[index] = updatedRec;
    } else {
      list.push(updatedRec);
    }
    localStorage.setItem('doctor_visit_records', JSON.stringify(list));
  };

  const logAuditAction = (action: string, details: string) => {
    const auditId = `LOG-0${Math.floor(100 + Math.random() * 900)}`;
    const newLog: AuditLog = {
      id: auditId,
      userId: role,
      userName,
      role,
      action,
      entityType: 'visit',
      entityId: patientId,
      timestamp: new Date().toISOString(),
      details
    };
    const stored = localStorage.getItem('audit_logs');
    const logsList: AuditLog[] = stored ? JSON.parse(stored) : [];
    localStorage.setItem('audit_logs', JSON.stringify([newLog, ...logsList]));
  };

  const runAiAnalysis = () => {
    setIsAiRunning(true);
    setTimeout(() => {
      let risk: 'green' | 'yellow' | 'red' = 'green';
      const abnormalList: string[] = [];
      const suggList: string[] = [];

      const sysBp = parseInt(bp.split('/')[0]) || 120;
      const glucVal = parseFloat(glucose) || 5.2;
      const spo2Val = parseInt(spo2) || 99;
      const tempVal = parseFloat(temp) || 36.6;

      if (sysBp >= 160 || glucVal >= 11.0 || spo2Val < 93) {
        risk = 'red';
        if (sysBp >= 160) abnormalList.push(`Qon bosimi o‘ta yuqori: ${bp} mm Hg`);
        if (glucVal >= 11.0) abnormalList.push(`Glyukoza darajasi kritik yuqori: ${glucVal} mmol/L`);
        if (spo2Val < 93) abnormalList.push(`Kislorod saturatsiyasi past: ${spo2}%`);
        suggList.push('Shoshilinch UZI/ExoKG', 'Lipid profili to‘liq', 'Kardiogramma (EKG) tezkor');
      } else if (sysBp >= 140 || glucVal >= 7.0 || tempVal >= 38.0) {
        risk = 'yellow';
        if (sysBp >= 140) abnormalList.push(`Qon bosimi yuqori: ${bp} mm Hg`);
        if (glucVal >= 7.0) abnormalList.push(`Glyukoza miqdori yuqori: ${glucVal} mmol/L`);
        if (tempVal >= 38.0) abnormalList.push(`Tana harorati yuqori: ${temp}°C`);
        suggList.push('EKG', 'Lipid paneli', 'Qonning umumiy tahlili');
      } else {
        abnormalList.push("Barcha ko‘rsatkichlar me'yorda.");
      }

      setAiRiskLevel(risk);
      setAiAbnormalValues(abnormalList);
      setAiSuggestions(suggList);
      setIsAiRunning(false);
      setActiveTab('ai');

      // Update record with AI data
      if (record) {
        const updatedWithAi: DoctorVisitRecord = {
          ...record,
          riskLevel: risk,
          abnormalValues: abnormalList,
          suggestedTests: suggList,
          aiDoctorAnalysis: `Bemor holatini AI baholadi. Xavf darajasi: ${risk.toUpperCase()}. abnormal values: ${abnormalList.join(', ')}`,
        };
        setRecord(updatedWithAi);
        saveRecordToStorage(updatedWithAi);

        // Update visit record risk status in queue
        const visStored = localStorage.getItem('visit_registrations');
        if (visStored) {
          const visList: VisitRegistration[] = JSON.parse(visStored);
          const idx = visList.findIndex(v => v.visitId === visit?.visitId);
          if (idx !== -1) {
            visList[idx].riskLevel = risk;
            localStorage.setItem('visit_registrations', JSON.stringify(visList));
            setVisit(visList[idx]);
          }
        }
      }

      logAuditAction('AI klinik tahlili ishga tushirildi', `AI tahlil amalga oshirildi, xavf darajasi: ${risk.toUpperCase()}`);
    }, 1200);
  };

  const handleNextStepAdd = () => {
    if (!nextStepInput.trim()) return;
    setNextSteps([...nextSteps, nextStepInput.trim()]);
    setNextStepInput('');
  };

  const handleNextStepDelete = (idx: number) => {
    setNextSteps(nextSteps.filter((_, i) => i !== idx));
  };

  const checkSafetyAndApprove = (e: React.FormEvent) => {
    e.preventDefault();
    if (!record || !visit) return;

    // Check checklist
    const allChecked = Object.values(checklist).every(val => val === true);
    if (!allChecked) {
      alert('Iltimos, tasdiqlashdan oldin xavfsizlik checklistidagi barcha 7 ta bandni to‘liq tasdiqlang.');
      return;
    }

    // Run Safety Guard Validation
    const validationResult = validatePatientFacingText(approvedSummary + ' ' + recommendation);
    if (!validationResult.isValid) {
      setSafetyWarning(`Taqiqlangan so‘z aniqlandi: "${validationResult.flaggedWord}". Bemorga tushunarli, qo‘rqitmaydigan so‘zlardan foydalaning (Masalan: 'saraton' o‘rniga 'kuzatuv talab etiladigan asorat').`);
      return;
    }

    setSafetyWarning('');

    // Update record as approved
    const approvedRec: DoctorVisitRecord = {
      ...record,
      doctorApprovedSummary: approvedSummary,
      doctorFinalRecommendation: recommendation,
      nextSteps,
      followUpDate,
      isApprovedForPatient: true
    };
    setRecord(approvedRec);
    saveRecordToStorage(approvedRec);

    // Update visit status in queue as completed
    const visStored = localStorage.getItem('visit_registrations');
    if (visStored) {
      const visList: VisitRegistration[] = JSON.parse(visStored);
      const idx = visList.findIndex(v => v.visitId === visit.visitId);
      if (idx !== -1) {
        visList[idx].status = 'completed';
        localStorage.setItem('visit_registrations', JSON.stringify(visList));
        setVisit(visList[idx]);
      }
    }

    logAuditAction('Xavfsizlik checklisti va Xulosa tasdiqlandi', `Bemor xulosasi tasdiqlandi va bemor mobil ilovasiga yuborildi.`);
    setShowApprovalSuccess(true);
  };

  const handleSanitizeText = () => {
    setApprovedSummary(sanitizePatientFacingText(approvedSummary));
    setRecommendation(sanitizePatientFacingText(recommendation));
    setSafetyWarning('');
  };

  if (!patient || !visit) {
    return (
      <DashboardLayout>
        <div className="text-center py-12 text-medical-slate">
          Bemor yoki faol ko‘rik ma’lumotlari topilmadi.
        </div>
      </DashboardLayout>
    );
  }

  // Operator view only
  const isOperator = role === 'operator';
  const isNurse = role === 'nurse';

  return (
    <DashboardLayout>
      <div className="space-y-6">
        
        {/* Back navigation */}
        <button 
          onClick={() => router.push('/dashboard/queue')}
          className="flex items-center gap-1.5 text-xs font-bold text-medical-blue hover:underline"
        >
          <ArrowLeft className="w-4 h-4" />
          Faol navbat ro‘yxatiga qaytish
        </button>

        {/* Patient Dashboard Header */}
        <div className="bg-white border border-medical-border rounded-[28px] p-6 shadow-premium grid md:grid-cols-12 gap-6 items-center">
          <div className="md:col-span-8 flex flex-col sm:flex-row items-center sm:items-start gap-4">
            <div className="w-16 h-16 rounded-2xl bg-gradient-to-tr from-medical-blue to-medical-blueLight flex items-center justify-center text-white font-black text-xl shadow-md">
              {patient.fullName.split(' ').map(n => n[0]).join('')}
            </div>
            <div className="text-center sm:text-left space-y-1">
              <div className="flex flex-wrap items-center gap-2 justify-center sm:justify-start">
                <h2 className="text-lg font-black text-medical-navy tracking-tight">{patient.fullName}</h2>
                <span className="text-[10px] font-bold px-2 py-0.5 rounded bg-medical-bgLight border border-medical-border uppercase text-medical-blue">
                  {visit.queueNumber}
                </span>
                {visit.riskLevel === 'red' && (
                  <span className="text-[9px] font-extrabold px-1.5 py-0.5 bg-medical-dangerBg text-medical-danger rounded animate-pulse">
                    SHOSHILINCH
                  </span>
                )}
              </div>
              <p className="text-xs font-medium text-medical-slate">
                {patient.age} yosh ({patient.birthYear}) • {patient.gender} • Hudud: {patient.region}
              </p>
              <div className="flex flex-wrap items-center gap-4 text-[10px] text-medical-slate font-mono pt-1">
                <span>PATIENT ID: {patient.patientId}</span>
                <span>VISIT ID: {visit.visitId}</span>
              </div>
            </div>
          </div>

          <div className="md:col-span-4 border-t md:border-t-0 md:border-l border-medical-border pt-4 md:pt-0 md:pl-6 space-y-2">
            <div className="flex justify-between items-center text-xs">
              <span className="text-medical-slate font-semibold">Birlamchi shikoyat:</span>
              <span className="font-bold text-medical-navy truncate max-w-[180px]">{visit.complaintShort}</span>
            </div>
            <div className="flex justify-between items-center text-xs">
              <span className="text-medical-slate font-semibold">Navbat holati:</span>
              <span className={`px-2 py-0.5 rounded-full font-bold text-[9px] ${
                visit.status === 'waiting' ? 'bg-amber-100 text-amber-800' :
                visit.status === 'inProgress' ? 'bg-blue-100 text-blue-800' :
                'bg-emerald-100 text-emerald-800'
              }`}>
                {visit.status.toUpperCase()}
              </span>
            </div>
            <div className="flex justify-between items-center text-xs">
              <span className="text-medical-slate font-semibold">Biriktirilgan shifokor:</span>
              <span className="font-bold text-medical-navy">{visit.assignedDoctorName}</span>
            </div>
          </div>
        </div>

        {/* Roles Permission Notification banners */}
        {isOperator && (
          <div className="bg-medical-warningBg/30 border border-medical-warning/10 p-4 rounded-2xl flex gap-2">
            <ShieldAlert className="w-5 h-5 text-medical-warning flex-shrink-0" />
            <div>
              <p className="text-xs font-black text-medical-navy">Operator ko‘rish rejimi</p>
              <p className="text-[10px] text-medical-slate mt-0.5">
                Siz faqat bemor ro‘yxati va navbat holatlarini ko‘ra olasiz. AI klinik tahlillari va checklistlar faqat shifokorga ko‘rsatiladi.
              </p>
            </div>
          </div>
        )}

        {/* Workspace Panels for Clinicians (Nurses / Doctors) */}
        {!isOperator && (
          <div className="grid lg:grid-cols-12 gap-6 items-start">
            
            {/* Tabs sidebar menu */}
            <div className="lg:col-span-3 space-y-2">
              <button 
                onClick={() => setActiveTab('vitals')}
                className={`w-full p-4 rounded-2xl border text-left flex items-center gap-3 transition-all ${
                  activeTab === 'vitals' 
                    ? 'bg-white border-medical-blue text-medical-blue font-bold shadow-premium' 
                    : 'bg-white/60 border-medical-border text-medical-slate hover:bg-white'
                }`}
              >
                <Activity className="w-5 h-5" />
                <div className="text-xs">
                  <p className="font-black">Hayatiy ko‘rsatkichlar</p>
                  <p className="text-[9px] text-medical-slate mt-0.5">Vitals va tibbiy tarix</p>
                </div>
              </button>

              {/* Doctor Only Tabs */}
              {!isNurse && (
                <>
                  <button 
                    onClick={() => setActiveTab('ai')}
                    className={`w-full p-4 rounded-2xl border text-left flex items-center gap-3 transition-all ${
                      activeTab === 'ai' 
                        ? 'bg-white border-medical-blue text-medical-blue font-bold shadow-premium' 
                        : 'bg-white/60 border-medical-border text-medical-slate hover:bg-white'
                    }`}
                  >
                    <Cpu className="w-5 h-5" />
                    <div className="text-xs">
                      <p className="font-black">AI Yordamchi Tahlil</p>
                      <p className="text-[9px] text-medical-slate mt-0.5">Qaror qo‘llab-quvvatlash</p>
                    </div>
                  </button>

                  <button 
                    onClick={() => setActiveTab('checklist')}
                    className={`w-full p-4 rounded-2xl border text-left flex items-center gap-3 transition-all ${
                      activeTab === 'checklist' 
                        ? 'bg-white border-medical-blue text-medical-blue font-bold shadow-premium' 
                        : 'bg-white/60 border-medical-border text-medical-slate hover:bg-white'
                    }`}
                  >
                    <CheckSquare className="w-5 h-5" />
                    <div className="text-xs">
                      <p className="font-black">Xavfsizlik checklisti</p>
                      <p className="text-[9px] text-medical-slate mt-0.5">7 ta majburiy talablar</p>
                    </div>
                  </button>

                  <button 
                    onClick={() => setActiveTab('approval')}
                    className={`w-full p-4 rounded-2xl border text-left flex items-center gap-3 transition-all ${
                      activeTab === 'approval' 
                        ? 'bg-white border-medical-blue text-medical-blue font-bold shadow-premium' 
                        : 'bg-white/60 border-medical-border text-medical-slate hover:bg-white'
                    }`}
                  >
                    <FileText className="w-5 h-5" />
                    <div className="text-xs">
                      <p className="font-black">Bemorga Xulosa yuborish</p>
                      <p className="text-[9px] text-medical-slate mt-0.5">Xavfsiz yakuniy tasdiq</p>
                    </div>
                  </button>
                </>
              )}
            </div>

            {/* Active tab content container */}
            <div className="lg:col-span-9">
              <AnimatePresence mode="wait">
                {showApprovalSuccess ? (
                  <motion.div 
                    initial={{ opacity: 0, scale: 0.98 }}
                    animate={{ opacity: 1, scale: 1 }}
                    className="bg-white border border-medical-border rounded-[28px] p-8 shadow-premium text-center space-y-6"
                  >
                    <div className="w-16 h-16 bg-medical-success/10 rounded-full flex items-center justify-center text-medical-success mx-auto">
                      <CheckCircle className="w-10 h-10" />
                    </div>
                    <div className="space-y-2">
                      <h2 className="text-xl font-black text-medical-navy">Xulosa muvaffaqiyatli tasdiqlandi</h2>
                      <p className="text-xs text-medical-slate leading-relaxed">
                        Audit logs for medical safety, accountability, and future compliance readiness.
                      </p>
                    </div>
                    <div className="bg-medical-successBg/30 border border-medical-success/15 p-4 rounded-2xl text-xs font-semibold text-medical-navy max-w-lg mx-auto leading-relaxed">
                      Xulosa bemor ilovasida xavfsiz ko‘rinishda ko‘rsatiladi. AI xom-tashxislari butunlay berkitildi.
                    </div>
                    <button
                      onClick={() => router.push('/dashboard/queue')}
                      className="px-6 py-2.5 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-xs rounded-xl transition-all"
                    >
                      Bosh sahifaga qaytish
                    </button>
                  </motion.div>
                ) : (
                  <div className="bg-white border border-medical-border rounded-[28px] p-6 md:p-8 shadow-premium space-y-6">
                    
                    {/* 1. Hayatiy ko'rsatkichlar tab */}
                    {activeTab === 'vitals' && (
                      <form onSubmit={handleSaveVitals} className="space-y-6">
                        <h2 className="text-base font-black text-medical-navy">Hayatiy ko‘rsatkichlar (Vitals) va Anamnez</h2>
                        
                        <div className="grid sm:grid-cols-2 md:grid-cols-3 gap-4">
                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Qon bosimi (BP) *</label>
                            <input 
                              type="text" 
                              required
                              value={bp} 
                              onChange={(e) => setBp(e.target.value)} 
                              placeholder="120/80"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                            />
                          </div>

                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Pulse (Puls) *</label>
                            <input 
                              type="number" 
                              required
                              value={pulse} 
                              onChange={(e) => setPulse(e.target.value)} 
                              placeholder="72"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                            />
                          </div>

                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Glyukoza (mmol/L) *</label>
                            <input 
                              type="text" 
                              required
                              value={glucose} 
                              onChange={(e) => setGlucose(e.target.value)} 
                              placeholder="5.2"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                            />
                          </div>

                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Kislorod SpO₂ (%) *</label>
                            <input 
                              type="number" 
                              required
                              value={spo2} 
                              onChange={(e) => setSpo2(e.target.value)} 
                              placeholder="99"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                            />
                          </div>

                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Tana harorati (°C) *</label>
                            <input 
                              type="text" 
                              required
                              value={temp} 
                              onChange={(e) => setTemp(e.target.value)} 
                              placeholder="36.6"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                            />
                          </div>
                        </div>

                        {/* Medical histories toggles */}
                        <div className="border-t border-medical-border pt-4">
                          <label className="text-xs font-bold text-medical-navy block mb-2">Tibbiy anamnez tarixi</label>
                          <div className="flex gap-6">
                            <label className="flex items-center gap-2 text-xs font-semibold text-medical-navy cursor-pointer">
                              <input 
                                type="checkbox" 
                                checked={diabetes} 
                                onChange={(e) => setDiabetes(e.target.checked)} 
                                className="w-4 h-4 rounded text-medical-blue"
                              />
                              Qandli diabet tarixi bor
                            </label>
                            <label className="flex items-center gap-2 text-xs font-semibold text-medical-navy cursor-pointer">
                              <input 
                                type="checkbox" 
                                checked={hypertension} 
                                onChange={(e) => setHypertension(e.target.checked)} 
                                className="w-4 h-4 rounded text-medical-blue"
                              />
                              Gipertoniya tarixi bor
                            </label>
                          </div>
                        </div>

                        {/* Text fields */}
                        <div className="grid md:grid-cols-2 gap-4 border-t border-medical-border pt-4">
                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Qabul qilayotgan dorilari</label>
                            <textarea 
                              rows={2}
                              value={medicines}
                              onChange={(e) => setMedicines(e.target.value)}
                              placeholder="Masalan: Enap 5mg, Kardiomagnil"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy"
                            />
                          </div>

                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Allergiyalar</label>
                            <textarea 
                              rows={2}
                              value={allergies}
                              onChange={(e) => setAllergies(e.target.value)}
                              placeholder="Masalan: Penitsillin, chang allergiyasi"
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy"
                            />
                          </div>
                        </div>

                         {/* Separate Lab, X-ray, MRI file uploaders */}
                        <div className="border-t border-medical-border pt-4 space-y-4">
                          <label className="text-xs font-black text-medical-navy block">Tibbiy hujjatlar va tahlillarni yuklash</label>
                          <div className="grid sm:grid-cols-3 gap-4">
                            {/* 1. Lab file */}
                            <div className="border border-medical-border rounded-2xl p-4 bg-medical-bgLight/40 flex flex-col justify-between h-36">
                              <div>
                                <span className="text-[10px] font-bold text-medical-slate uppercase">1. Laboratoriya Analizlari</span>
                                {labFile ? (
                                  <div className="mt-2 bg-white border border-medical-border p-2 rounded-xl flex items-center justify-between">
                                    <span className="text-[10px] text-medical-blue font-bold truncate max-w-[100px]">{labFile}</span>
                                    <button 
                                      type="button" 
                                      onClick={() => setLabFile(null)} 
                                      className="text-medical-danger hover:text-red-700 font-bold text-xs"
                                    >
                                      O‘chirish
                                    </button>
                                  </div>
                                ) : (
                                  <p className="text-[10px] text-medical-slate mt-1">Qon, peshob va b. tahlil qog‘ozlari</p>
                                )}
                              </div>
                              {!labFile && (
                                <button
                                  type="button"
                                  onClick={() => setLabFile('tahlil_natijalari.pdf')}
                                  className="w-full py-1.5 bg-white border border-medical-blue text-medical-blue hover:bg-medical-blue/5 text-[10px] font-bold rounded-lg transition-all"
                                >
                                  Fayl yuklash (PDF)
                                </button>
                              )}
                            </div>

                            {/* 2. X-ray file */}
                            <div className="border border-medical-border rounded-2xl p-4 bg-medical-bgLight/40 flex flex-col justify-between h-36">
                              <div>
                                <span className="text-[10px] font-bold text-medical-slate uppercase">2. Rentgen (X-Ray) Tasviri</span>
                                {xrayFile ? (
                                  <div className="mt-2 bg-white border border-medical-border p-2 rounded-xl flex items-center justify-between">
                                    <span className="text-[10px] text-medical-blue font-bold truncate max-w-[100px]">{xrayFile}</span>
                                    <button 
                                      type="button" 
                                      onClick={() => setXrayFile(null)} 
                                      className="text-medical-danger hover:text-red-700 font-bold text-xs"
                                    >
                                      O‘chirish
                                    </button>
                                  </div>
                                ) : (
                                  <p className="text-[10px] text-medical-slate mt-1">Ko‘krak qafasi yoki a’zolar rentgen tasvirlari</p>
                                )}
                              </div>
                              {!xrayFile && (
                                <button
                                  type="button"
                                  onClick={() => setXrayFile('xray_chest.png')}
                                  className="w-full py-1.5 bg-white border border-medical-blue text-medical-blue hover:bg-medical-blue/5 text-[10px] font-bold rounded-lg transition-all"
                                >
                                  Tasvir yuklash (Rasm)
                                </button>
                              )}
                            </div>

                            {/* 3. MRI file */}
                            <div className="border border-medical-border rounded-2xl p-4 bg-medical-bgLight/40 flex flex-col justify-between h-36">
                              <div>
                                <span className="text-[10px] font-bold text-medical-slate uppercase">3. MRT (MRI) Tasviri</span>
                                {mriFile ? (
                                  <div className="mt-2 bg-white border border-medical-border p-2 rounded-xl flex items-center justify-between">
                                    <span className="text-[10px] text-medical-blue font-bold truncate max-w-[100px]">{mriFile}</span>
                                    <button 
                                      type="button" 
                                      onClick={() => setMriFile(null)} 
                                      className="text-medical-danger hover:text-red-700 font-bold text-xs"
                                    >
                                      O‘chirish
                                    </button>
                                  </div>
                                ) : (
                                  <p className="text-[10px] text-medical-slate mt-1">Bosh miya yoki umurtqa MRT qatlamlari</p>
                                )}
                              </div>
                              {!mriFile && (
                                <button
                                  type="button"
                                  onClick={() => setMriFile('mri_brain.png')}
                                  className="w-full py-1.5 bg-white border border-medical-blue text-medical-blue hover:bg-medical-blue/5 text-[10px] font-bold rounded-lg transition-all"
                                >
                                  Fayl yuklash (MRT)
                                </button>
                              )}
                            </div>
                          </div>
                        </div>

                        <div className="flex justify-between border-t border-medical-border pt-4">
                          <button
                            type="submit"
                            className="px-5 py-2 bg-medical-bgLight hover:bg-white border border-medical-border text-medical-navy font-bold text-xs rounded-lg transition-colors"
                          >
                            Qoralama saqlash
                          </button>
                          
                          {!isNurse && (
                            <button
                              type="button"
                              onClick={runAiAnalysis}
                              disabled={isAiRunning}
                              className="px-5 py-2 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-xs rounded-lg shadow flex items-center gap-1.5 transition-all"
                            >
                              {isAiRunning ? (
                                <>
                                  <span className="w-3.5 h-3.5 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                                  AI hisoblamoqda...
                                </>
                              ) : (
                                <>
                                  <Cpu className="w-4 h-4" />
                                  AI klinik tahlilni ishga tushirish
                                </>
                              )}
                            </button>
                          )}
                        </div>
                      </form>
                    )}

                    {/* 2. AI Support Analysis Tab (Doctor only) */}
                    {activeTab === 'ai' && (
                      <div className="space-y-6">
                        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                          <h2 className="text-base font-black text-medical-navy">Doctor-Facing AI Clinical Support</h2>
                          <div className="flex items-center gap-1">
                            <span className="text-xs text-medical-slate font-semibold">AI Risk Level:</span>
                            {aiRiskLevel === 'red' && <span className="px-2 py-0.5 text-[10px] font-black rounded bg-medical-dangerBg text-medical-danger animate-pulse">QIZIL (SHOSHILINCH)</span>}
                            {aiRiskLevel === 'yellow' && <span className="px-2 py-0.5 text-[10px] font-black rounded bg-medical-warningBg text-medical-warning">SARIQ (Klinik nazorat)</span>}
                            {aiRiskLevel === 'green' && <span className="px-2 py-0.5 text-[10px] font-black rounded bg-medical-successBg text-medical-success">YASHIL (Kuzatuv)</span>}
                          </div>
                        </div>

                        {/* Safety Disclaimer Banner */}
                        <div className="bg-medical-blue/5 border border-medical-blue/10 p-4 rounded-2xl flex gap-3">
                          <ShieldAlert className="w-6 h-6 text-medical-blue flex-shrink-0" />
                          <p className="text-xs text-medical-navy font-semibold leading-relaxed">
                            <strong>Eslatma:</strong> Bu AI tahlillari faqat shifokorga yordamchi ma’lumot sifatida beriladi. Diagnostika va davolash qarorlarini shaxsan shifokor belgilaydi. Bemor mobil ilovasiga bu xom-tashxislar to‘g‘ridan-to‘g‘ri yuborilmaydi.
                          </p>
                        </div>

                        {/* Sub-Tabs Navigation for Modalities */}
                        <div className="flex border-b border-medical-border pb-1 gap-4">
                          {[
                            { id: 'labs', label: 'Laboratoriya Analizlari (Lab)', icon: FileSpreadsheet },
                            { id: 'xray', label: 'Rentgen (X-Ray) AI', icon: Activity },
                            { id: 'mri', label: 'MRT (MRI) AI', icon: Heart }
                          ].map(sub => {
                            const SubIcon = sub.icon;
                            return (
                              <button
                                key={sub.id}
                                type="button"
                                onClick={() => setAiSubTab(sub.id as any)}
                                className={`pb-2.5 text-xs font-bold transition-all border-b-2 flex items-center gap-1.5 ${
                                  aiSubTab === sub.id
                                    ? 'border-medical-blue text-medical-blue font-extrabold'
                                    : 'border-transparent text-medical-slate hover:text-medical-navy'
                                }`}
                              >
                                <SubIcon className="w-4 h-4" />
                                {sub.label}
                              </button>
                            );
                          })}
                        </div>

                        {/* Modal-specific Renderings */}
                        <AnimatePresence mode="wait">
                          {aiSubTab === 'labs' && (
                            <motion.div
                              key="labs-ai"
                              initial={{ opacity: 0, y: 5 }}
                              animate={{ opacity: 1, y: 0 }}
                              exit={{ opacity: 0 }}
                              className="space-y-6"
                            >
                              {!labFile ? (
                                <div className="bg-medical-warningBg/30 border border-medical-warning/15 p-6 rounded-2xl text-center space-y-3">
                                  <ShieldAlert className="w-8 h-8 text-medical-warning mx-auto" />
                                  <h4 className="text-xs font-black text-medical-navy">Laboratoriya analiz hujjati yuklanmagan</h4>
                                  <p className="text-[10px] text-medical-slate max-w-sm mx-auto">
                                    Ushbu yo‘nalish bo‘yicha AI tahlilini ko‘rish uchun avval Hayatiy ko‘rsatkichlar (Vitals) bo‘limida Laboratoriya Analizlari (PDF) faylini yuklang.
                                  </p>
                                  <button
                                    type="button"
                                    onClick={() => setActiveTab('vitals')}
                                    className="px-4 py-1.5 bg-white border border-medical-border hover:bg-medical-bgLight text-medical-navy font-bold text-[10px] rounded-lg transition-all"
                                  >
                                    Hujjat yuklashga o‘tish
                                  </button>
                                </div>
                              ) : (
                                <>
                                  {/* Labs Abnormal Values */}
                                  <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-5 space-y-3">
                                    <h4 className="text-xs font-black text-medical-navy">Analizlardan aniqlangan og‘ishlar</h4>
                                    <ul className="list-disc pl-4 text-xs font-semibold text-medical-navy space-y-1.5">
                                      {aiAbnormalValues.length > 0 ? (
                                        aiAbnormalValues.map((val, i) => <li key={i} className="text-medical-danger">{val}</li>)
                                      ) : (
                                        <li className="text-medical-slate">Barcha ko‘rsatkichlar me’yorda.</li>
                                      )}
                                      <li className="text-medical-slate font-medium text-medical-slate">Cholesterol miqdori yuqori: 6.1 mmol/L (Normal &lt; 5.0)</li>
                                    </ul>
                                  </div>

                                  {/* Labs Suggested Tests */}
                                  <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-5 space-y-3">
                                    <h4 className="text-xs font-black text-medical-navy">Tavsiya etiladigan qo‘shimcha testlar</h4>
                                    <div className="flex flex-wrap gap-2">
                                      {aiSuggestions.length > 0 ? (
                                        aiSuggestions.map((sug, i) => (
                                          <span key={i} className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">
                                            {sug}
                                          </span>
                                        ))
                                      ) : (
                                        <>
                                          <span className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">Qon lipid profili to‘liq</span>
                                          <span className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">Elektrokardiogramma (EKG)</span>
                                        </>
                                      )}
                                    </div>
                                  </div>

                                  {/* Labs JSON */}
                                  <div className="space-y-2">
                                    <h4 className="text-xs font-bold text-medical-navy">Strukturali Lab JSON (PubMedBERT parser)</h4>
                                    <pre className="bg-medical-navy text-[10px] text-white/90 p-4 rounded-2xl font-mono overflow-x-auto">
                                      {JSON.stringify({
                                        analysis_status: "SUCCESS",
                                        classifier: "PubMedBERT-medical-labs",
                                        abnormal_findings: [
                                          ...aiAbnormalValues,
                                          "hypercholesterolemia"
                                        ],
                                        measurements: {
                                          blood_pressure: bp,
                                          glucose: parseFloat(glucose),
                                          cholesterol: 6.1,
                                          oxygen: parseInt(spo2)
                                        }
                                      }, null, 2)}
                                    </pre>
                                  </div>
                                </>
                              )}
                            </motion.div>
                          )}

                          {aiSubTab === 'xray' && (
                            <motion.div
                              key="xray-ai"
                              initial={{ opacity: 0, y: 5 }}
                              animate={{ opacity: 1, y: 0 }}
                              exit={{ opacity: 0 }}
                              className="space-y-6"
                            >
                              {!xrayFile ? (
                                <div className="bg-medical-warningBg/30 border border-medical-warning/15 p-6 rounded-2xl text-center space-y-3">
                                  <ShieldAlert className="w-8 h-8 text-medical-warning mx-auto" />
                                  <h4 className="text-xs font-black text-medical-navy">Rentgen (X-Ray) tasviri yuklanmagan</h4>
                                  <p className="text-[10px] text-medical-slate max-w-sm mx-auto">
                                    Ushbu yo‘nalish bo‘yicha AI tahlilini ko‘rish uchun avval Hayatiy ko‘rsatkichlar (Vitals) bo‘limida Rentgen tasviri faylini yuklang.
                                  </p>
                                  <button
                                    type="button"
                                    onClick={() => setActiveTab('vitals')}
                                    className="px-4 py-1.5 bg-white border border-medical-border hover:bg-medical-bgLight text-medical-navy font-bold text-[10px] rounded-lg transition-all"
                                  >
                                    Hujjat yuklashga o‘tish
                                  </button>
                                </div>
                              ) : (
                                <>
                                  {/* X-Ray Abnormal Values */}
                                  <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-5 space-y-3">
                                    <h4 className="text-xs font-black text-medical-navy">Ko‘krak qafasi Rentgen AI tahlil xulosasi</h4>
                                    <ul className="list-disc pl-4 text-xs font-semibold text-medical-navy space-y-1.5">
                                      <li className="text-medical-navy">O‘pka rasmining bronxial qatlamda bir oz kuchayishi (bronxit belgilari).</li>
                                      <li className="text-medical-slate">O‘pka to‘qimasida o‘tkir pnevmonik o‘choqli soyalar aniqlanmadi (No focal consolidation).</li>
                                      <li className="text-medical-slate">Yurak soyasi o‘lchamlari normada. Diafragma gumbazlari silliq.</li>
                                    </ul>
                                  </div>

                                  {/* X-Ray Suggestions */}
                                  <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-5 space-y-3">
                                    <h4 className="text-xs font-black text-medical-navy">Tavsiya etiladigan qo‘shimcha tekshiruvlar</h4>
                                    <div className="flex flex-wrap gap-2">
                                      <span className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">Tashqi nafas funksiyasi (Spirometriya)</span>
                                      <span className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">Balg‘am ekish tahlili</span>
                                    </div>
                                  </div>

                                  {/* X-Ray JSON */}
                                  <div className="space-y-2">
                                    <h4 className="text-xs font-bold text-medical-navy">Strukturali Rentgen JSON (CheXNet-vision classifier)</h4>
                                    <pre className="bg-medical-navy text-[10px] text-white/90 p-4 rounded-2xl font-mono overflow-x-auto">
                                      {JSON.stringify({
                                        analysis_status: "SUCCESS",
                                        classifier: "CheXNet-121-lungs",
                                        findings: {
                                          cardiomegaly: 0.05,
                                          effusion: 0.08,
                                          infiltration: 0.12,
                                          bronchitis_indices: 0.65,
                                          pneumonia: 0.02
                                        },
                                        suggested_specialties: ["Pulmonolog"]
                                      }, null, 2)}
                                    </pre>
                                  </div>
                                </>
                              )}
                            </motion.div>
                          )}

                          {aiSubTab === 'mri' && (
                            <motion.div
                              key="mri-ai"
                              initial={{ opacity: 0, y: 5 }}
                              animate={{ opacity: 1, y: 0 }}
                              exit={{ opacity: 0 }}
                              className="space-y-6"
                            >
                              {!mriFile ? (
                                <div className="bg-medical-warningBg/30 border border-medical-warning/15 p-6 rounded-2xl text-center space-y-3">
                                  <ShieldAlert className="w-8 h-8 text-medical-warning mx-auto" />
                                  <h4 className="text-xs font-black text-medical-navy">MRT (MRI) tasviri yuklanmagan</h4>
                                  <p className="text-[10px] text-medical-slate max-w-sm mx-auto">
                                    Ushbu yo‘nalish bo‘yicha AI tahlilini ko‘rish uchun avval Hayatiy ko‘rsatkichlar (Vitals) bo‘limida MRT tasviri faylini yuklang.
                                  </p>
                                  <button
                                    type="button"
                                    onClick={() => setActiveTab('vitals')}
                                    className="px-4 py-1.5 bg-white border border-medical-border hover:bg-medical-bgLight text-medical-navy font-bold text-[10px] rounded-lg transition-all"
                                  >
                                    Hujjat yuklashga o‘tish
                                  </button>
                                </div>
                              ) : (
                                <>
                                  {/* MRI Abnormal Values */}
                                  <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-5 space-y-3">
                                    <h4 className="text-xs font-black text-medical-navy">Bosh miya MRT (MRI) AI tahlil xulosasi</h4>
                                    <ul className="list-disc pl-4 text-xs font-semibold text-medical-navy space-y-1.5">
                                      <li className="text-medical-navy">Miya yon qorinchalari biroz kengaygan (mild ventriculomegaly).</li>
                                      <li className="text-medical-slate">Miya po‘stlog‘i atrofiyasi belgilari (yoshga doir o‘zgarishlar).</li>
                                      <li className="text-medical-success">O‘tkir qon quyilish o‘choqlari (haemorrhage) yoki o‘sma patologiyalari (mass lesions) aniqlanmadi.</li>
                                    </ul>
                                  </div>

                                  {/* MRI Suggestions */}
                                  <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-5 space-y-3">
                                    <h4 className="text-xs font-black text-medical-navy">Tavsiya etiladigan keyingi qadamlar</h4>
                                    <div className="flex flex-wrap gap-2">
                                      <span className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">Neyropatolog / Nevrolog ko‘rigi</span>
                                      <span className="bg-white border border-medical-border text-medical-navy px-3 py-1 rounded-xl text-xs font-semibold">Miya qon-tomirlari Dopplerografiyasi</span>
                                    </div>
                                  </div>

                                  {/* MRI JSON */}
                                  <div className="space-y-2">
                                    <h4 className="text-xs font-bold text-medical-navy">Strukturali MRT JSON (Med3D-MRI segmentation)</h4>
                                    <pre className="bg-medical-navy text-[10px] text-white/90 p-4 rounded-2xl font-mono overflow-x-auto">
                                      {JSON.stringify({
                                        analysis_status: "SUCCESS",
                                        classifier: "Med3D-MRI-segmenter",
                                        detected_regions: {
                                          ventricles_volume_ratio: 0.16,
                                          atrophy_score: 0.32,
                                          hemorrhage_volume_ml: 0.0,
                                          neoplasm_probability: 0.001
                                        },
                                        suggested_specialties: ["Nevrolog"]
                                      }, null, 2)}
                                    </pre>
                                  </div>
                                </>
                              )}
                            </motion.div>
                          )}
                        </AnimatePresence>

                        <div className="flex justify-end pt-4 border-t border-medical-border">
                          <button
                            type="button"
                            onClick={() => setActiveTab('checklist')}
                            className="px-5 py-2.5 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-xs rounded-xl shadow transition-all"
                          >
                            Xavfsizlik checklistiga o‘tish
                          </button>
                        </div>
                      </div>
                    )}

                    {/* 3. Safety Checklist Tab (Doctor only) */}
                    {activeTab === 'checklist' && (
                      <div className="space-y-6">
                        <h2 className="text-base font-black text-medical-navy">Shifokor xavfsizlik checklisti (Clinical Safety Checklist)</h2>
                        <p className="text-xs text-medical-slate mt-0.5">
                          Tahlillarni bemor ilovasiga yuborishdan oldin quyidagi har bir talabni tekshiring va tasdiqlang.
                        </p>

                        <div className="space-y-3">
                          {[
                            { key: 'notDiagnosis', text: 'AI javobi yakuniy tashxis emasligini va yordamchi ma’lumot ekanligini inobatga oldim' },
                            { key: 'matchedObservation', text: 'AI tahlillarini bemor bilan o‘tkazilgan shaxsiy klinik ko‘rik natijalari bilan solishtirdim' },
                            { key: 'vitalsChecked', text: 'Hayatiy ko‘rsatkichlar (BP, Pulse, Glucose) to‘g‘ri kiritilganligini qayta tekshirdim' },
                            { key: 'labsChecked', text: 'Laboratoriya natijalari va yuklangan hujjatlarni shaxsan ko‘rib chiqdim' },
                            { key: 'redFlagsEvaluated', text: 'Qizil belgilarni (red flags) va shoshilinch yordam asoratlarini alohida baholadim' },
                            { key: 'safeLanguage', text: 'Bemor uchun tayyorlanadigan yakuniy xulosada qo‘rqituvchi, to‘g‘ridan-to‘g‘ri shubhali klinik tashxislardan qochdim' },
                            { key: 'finalApprovedByDoc', text: 'Bemor uchun yakuniy tavsiya va ko‘rsatmalar shaxsan mening nazoratim ostida tasdiqlandi' }
                          ].map((item) => (
                            <label 
                              key={item.key}
                              className="flex items-start gap-3 p-4 border border-medical-border hover:bg-medical-bgLight/40 rounded-2xl cursor-pointer transition-all"
                            >
                              <input 
                                type="checkbox" 
                                checked={(checklist as any)[item.key]} 
                                onChange={(e) => setChecklist({
                                  ...checklist,
                                  [item.key]: e.target.checked
                                })}
                                className="w-5 h-5 rounded text-medical-blue mt-0.5"
                              />
                              <span className="text-xs font-semibold text-medical-navy leading-normal">{item.text}</span>
                            </label>
                          ))}
                        </div>

                        <div className="flex justify-end pt-4">
                          <button
                            type="button"
                            onClick={() => setActiveTab('approval')}
                            className="px-5 py-2.5 bg-medical-blue hover:bg-medical-blueDark text-white font-bold text-xs rounded-xl shadow transition-all"
                          >
                            Xulosani tasdiqlash sahifasiga o‘tish
                          </button>
                        </div>
                      </div>
                    )}

                    {/* 4. Doctor Final Approval Tab */}
                    {activeTab === 'approval' && (
                      <form onSubmit={checkSafetyAndApprove} className="space-y-6">
                        <h2 className="text-base font-black text-medical-navy">Doctor Final Approval & Patient Summary</h2>
                        <p className="text-xs text-medical-slate mt-0.5">
                          Bemor mobil ilovasida xavfsiz ko‘rinadigan rasmiy tavsiya va keyingi qadamlarni kiriting.
                        </p>

                        {/* Safety warnings from MedicalSafetyGuard */}
                        {safetyWarning && (
                          <motion.div 
                            initial={{ opacity: 0, y: -5 }}
                            animate={{ opacity: 1, y: 0 }}
                            className="bg-medical-dangerBg border border-medical-danger/25 p-4 rounded-2xl flex gap-3 text-xs font-semibold text-medical-danger leading-relaxed"
                          >
                            <AlertTriangle className="w-5 h-5 text-medical-danger flex-shrink-0" />
                            <div>
                              <p>{safetyWarning}</p>
                              <button 
                                type="button"
                                onClick={handleSanitizeText}
                                className="mt-2 text-medical-blue font-bold hover:underline block"
                              >
                                So‘zlarni avtomatlashtirilgan tarzda yumshatish (Sanitize)
                              </button>
                            </div>
                          </motion.div>
                        )}

                        <div className="space-y-4">
                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">
                              Tasdiqlangan klinik holat xulosasi (Bemorga ochiq matn) *
                            </label>
                            <textarea
                              required
                              rows={4}
                              value={approvedSummary}
                              onChange={(e) => setApprovedSummary(e.target.value)}
                              placeholder="Masalan: Holatingiz barqaror. Qon bosimi va xolesterin nazorati uchun qo'shimcha kardiolog ko'rigi rejalashtirildi..."
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy focus:border-medical-blue"
                            />
                            <p className="text-[10px] text-medical-slate mt-1">
                              Faqat xavfsiz, saraton yoki koma kabi to‘g‘ridan-to‘g‘ri bemorni vahimaga soladigan so‘zlardan holi klinik tavsiflarni kiriting.
                            </p>
                          </div>

                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">
                              Yakuniy shifokor tavsiyalari *
                            </label>
                            <textarea
                              required
                              rows={3}
                              value={recommendation}
                              onChange={(e) => setRecommendation(e.target.value)}
                              placeholder="Masalan: Atorvastatin 10mg kuniga 1 mahal kechqurun ovqatdan so'ng. Qon bosimini har kuni o'lchab boring."
                              className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy focus:border-medical-blue"
                            />
                          </div>

                          {/* Next steps checklist */}
                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Keyingi qadamlar (Checklist)</label>
                            <div className="flex gap-2">
                              <input 
                                type="text"
                                value={nextStepInput}
                                onChange={(e) => setNextStepInput(e.target.value)}
                                placeholder="Masalan: Lipid profili tahlilini topshirish"
                                className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy"
                              />
                              <button
                                type="button"
                                onClick={handleNextStepAdd}
                                className="px-3 bg-medical-blue text-white font-bold rounded-xl flex items-center justify-center"
                              >
                                <Plus className="w-4 h-4" />
                              </button>
                            </div>
                            
                            {/* Next Steps List */}
                            <div className="space-y-2 mt-3">
                              {nextSteps.map((step, idx) => (
                                <div key={idx} className="flex justify-between items-center bg-medical-bgLight px-3 py-2 rounded-xl border border-medical-border text-xs text-medical-navy font-semibold">
                                  <span>{step}</span>
                                  <button 
                                    type="button"
                                    onClick={() => handleNextStepDelete(idx)}
                                    className="text-medical-danger hover:text-red-700"
                                  >
                                    <Trash className="w-3.5 h-3.5" />
                                  </button>
                                </div>
                              ))}
                            </div>
                          </div>

                          {/* Follow-up date */}
                          <div>
                            <label className="text-xs font-bold text-medical-navy block mb-1">Keyingi ko‘rik sanasi (Ixtiyoriy)</label>
                            <input 
                              type="date"
                              value={followUpDate}
                              onChange={(e) => setFollowUpDate(e.target.value)}
                              className="bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-xs outline-none text-medical-navy font-semibold"
                            />
                          </div>
                        </div>

                        {/* Safety Disclaimer Banner */}
                        <div className="p-4 bg-medical-warningBg/30 border border-medical-warning/15 rounded-2xl text-[10px] text-medical-navy font-semibold leading-relaxed">
                          ⚠️ <strong>Xavfsizlik talabi:</strong> Bemor xulosasini faollashtirish uchun shifokor checklistdagi 7 ta bandni hamda safe-text validatsiyasini tasdiqlagan bo‘lishi shart.
                        </div>

                        <div className="flex justify-end pt-4">
                          <button
                            type="submit"
                            className="px-6 py-3 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-sm rounded-xl shadow-active flex items-center gap-1.5 transition-all"
                          >
                            <ShieldCheck className="w-4 h-4" />
                            Bemorga yuborish va Tasdiqlash
                          </button>
                        </div>
                      </form>
                    )}

                  </div>
                )}
              </AnimatePresence>
            </div>
          </div>
        )}

        {isOperator && (
          <div className="grid md:grid-cols-3 gap-6">
            {/* Operator registration details */}
            <div className="md:col-span-2 bg-white border border-medical-border rounded-[28px] p-6 shadow-premium space-y-6">
              <h3 className="text-base font-black text-medical-navy">Bemor qabul ma’lumotlari (Chipta)</h3>
              
              <div className="grid sm:grid-cols-2 gap-6 text-xs text-medical-navy font-semibold">
                <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-4 space-y-2">
                  <span className="text-[10px] text-medical-slate font-bold block uppercase">Birlamchi ma’lumotlar</span>
                  <p><span className="text-medical-slate">Bemor ismi:</span> {patient.fullName}</p>
                  <p><span className="text-medical-slate">Yoshi:</span> {patient.age} yosh ({patient.birthYear}-yil)</p>
                  <p><span className="text-medical-slate">Jinsi:</span> {patient.gender}</p>
                  <p><span className="text-medical-slate">Telefon:</span> {patient.phone}</p>
                  <p><span className="text-medical-slate">Hudud:</span> {patient.region}</p>
                </div>

                <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-4 space-y-2">
                  <span className="text-[10px] text-medical-slate font-bold block uppercase">Qabul tafsilotlari</span>
                  <p><span className="text-medical-slate">Klinika:</span> {visit.clinicName}</p>
                  <p><span className="text-medical-slate">Yo‘nalish:</span> {visit.specialty}</p>
                  <p><span className="text-medical-slate">Navbat raqami:</span> {visit.queueNumber}</p>
                  <p><span className="text-medical-slate">Shifokor:</span> {visit.assignedDoctorName}</p>
                  <p><span className="text-medical-slate">Ro‘yxatdan o‘tgan vaqt:</span> {new Date(visit.registeredAt).toLocaleTimeString()}</p>
                </div>
              </div>

              <div className="bg-medical-bgLight border border-medical-border rounded-2xl p-4 space-y-2 text-xs font-semibold">
                <span className="text-[10px] text-medical-slate font-bold block uppercase">Birlamchi shikoyat</span>
                <p className="text-medical-navy leading-relaxed">{visit.complaintShort}</p>
              </div>
            </div>

            {/* Queue progress timeline */}
            <div className="bg-white border border-medical-border rounded-[28px] p-6 shadow-premium space-y-6">
              <h3 className="text-base font-black text-medical-navy">Navbat bosqichlari</h3>
              
              <div className="space-y-6 relative pl-6 border-l-2 border-medical-border text-xs font-semibold">
                {/* Step 1 */}
                <div className="relative">
                  <span className="absolute -left-[31px] top-0.5 w-4 h-4 rounded-full bg-medical-success flex items-center justify-center text-white border-2 border-white shadow text-[8px]">✓</span>
                  <h4 className="text-medical-navy font-black">Qabulxona (Ro‘yxatdan o‘tish)</h4>
                  <p className="text-[10px] text-medical-slate mt-0.5">Bemor navbatga kiritildi. Operator: {visit.createdByOperatorId}</p>
                </div>

                {/* Step 2 */}
                <div className="relative">
                  <span className={`absolute -left-[31px] top-0.5 w-4 h-4 rounded-full flex items-center justify-center text-white border-2 border-white shadow text-[8px] ${
                    visit.status !== 'waiting' ? 'bg-medical-success' : 'bg-medical-border text-medical-slate'
                  }`}>{visit.status !== 'waiting' ? '✓' : '2'}</span>
                  <h4 className={visit.status !== 'waiting' ? 'text-medical-navy font-black' : 'text-medical-slate'}>Hamshira (Hayatiy ko‘rsatkichlar)</h4>
                  <p className="text-[10px] text-medical-slate mt-0.5">Qon bosimi, glyukoza va tana harorati kiritildi.</p>
                </div>

                {/* Step 3 */}
                <div className="relative">
                  <span className={`absolute -left-[31px] top-0.5 w-4 h-4 rounded-full flex items-center justify-center text-white border-2 border-white shadow text-[8px] ${
                    visit.status === 'completed' ? 'bg-medical-success' : visit.status === 'inProgress' ? 'bg-medical-blue animate-pulse' : 'bg-medical-border text-medical-slate'
                  }`}>{visit.status === 'completed' ? '✓' : '3'}</span>
                  <h4 className={visit.status !== 'waiting' ? 'text-medical-navy font-black' : 'text-medical-slate'}>Shifokor ko‘rigi (AI tahlil)</h4>
                  <p className="text-[10px] text-medical-slate mt-0.5">Tahlillar tekshirildi va checklist tasdiqlandi.</p>
                </div>

                {/* Step 4 */}
                <div className="relative">
                  <span className={`absolute -left-[31px] top-0.5 w-4 h-4 rounded-full flex items-center justify-center text-white border-2 border-white shadow text-[8px] ${
                    visit.status === 'completed' ? 'bg-medical-success' : 'bg-medical-border text-medical-slate'
                  }`}>{visit.status === 'completed' ? '✓' : '4'}</span>
                  <h4 className={visit.status === 'completed' ? 'text-medical-navy font-black' : 'text-medical-slate'}>Xulosa tasdiqlandi</h4>
                  <p className="text-[10px] text-medical-slate mt-0.5">Xavfsiz xulosa bemor ilovasiga yuborildi.</p>
                </div>
              </div>
            </div>
          </div>
        )}


      </div>
    </DashboardLayout>
  );
}
