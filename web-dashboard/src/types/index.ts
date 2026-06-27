// Loyiha DevX jamoasi tomonidan tuzildi!!!
export type UserRole = 'operator' | 'nurse' | 'doctor' | 'admin';

export interface Patient {
  patientId: string;
  fullName: string;
  age: number;
  birthYear: number;
  gender: string;
  phone: string;
  region: string;
  createdAt: string;
}

export type VisitStatus = 'waiting' | 'inProgress' | 'completed' | 'referred';

export interface VisitRegistration {
  id: string;
  patientId: string;
  visitId: string;
  queueNumber: string;
  fullName: string;
  birthYear: number;
  age: number;
  gender: string;
  phoneLast4: string;
  registeredAt: string;
  assignedDoctorId?: string;
  assignedDoctorName?: string;
  specialty: string;
  complaintShort: string;
  status: VisitStatus;
  clinicName: string;
  createdByOperatorId: string;
  riskLevel?: 'green' | 'yellow' | 'red';
}

export interface DoctorVisitRecord {
  id: string;
  patientId: string;
  visitId: string;
  doctorId: string;
  doctorName: string;
  clinicName: string;
  visitDate: string;
  bloodPressure: string;
  pulse: number;
  glucose: number;
  spo2: number;
  temperature: number;
  diabetesHistory: boolean;
  hypertensionHistory: boolean;
  mainComplaint: string;
  currentMedicines: string;
  allergies: string;
  labReportFileUrl?: string;
  structuredLabJson?: string;
  
  // Doctor-only AI Clinical Decision Support
  aiDoctorAnalysis?: string;
  aiRiskReasoning?: string[];
  abnormalValues?: string[];
  protocolReferences?: string[];
  suggestedTests?: string[];
  suggestedSpecialties?: string[];
  doctorDecisionSupportNote?: string;
  riskLevel?: 'green' | 'yellow' | 'red';

  // Patient-visible fields approved by doctor
  doctorApprovedSummary?: string;
  doctorFinalRecommendation?: string;
  nextSteps?: string[];
  referredSpecialties?: string[];
  followUpDate?: string;
  isApprovedForPatient: boolean;
}

export interface Doctor {
  id: string;
  fullName: string;
  specialty: string;
  clinicName: string;
  region: string;
  experienceYears: number;
  rating: number;
  qualificationLevel: 'standard' | 'experienced' | 'expert';
  hospitalLevel: 'clinic' | 'city' | 'regional' | 'republican';
  handlesHighRisk: boolean;
  isOnline: boolean;
  chatAvailable: boolean;
  videoAvailable: boolean;
  nextAvailableTime: string;
  phone: string;
  telegramUsername: string;
  videoRoomUrl: string;
}

export interface Hospital {
  id: string;
  hospitalName: string;
  type: 'Klinika' | 'Shifoxona' | 'Diagnostika';
  region: string;
  address: string;
  phone: string;
  openHours: string;
  latitude: number;
  longitude: number;
  availableSpecialties: string[];
  isOpenNow: boolean;
  hospitalLevel: 'clinic' | 'city' | 'regional' | 'republican';
}

export interface AuditLog {
  id: string;
  userId: string;
  userName: string;
  role: UserRole;
  action: string;
  entityType: 'patient' | 'visit' | 'ai' | 'approval' | 'doctor' | 'hospital' | 'auth';
  entityId: string;
  timestamp: string;
  details: string;
}
