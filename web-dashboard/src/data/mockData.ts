// Loyiha DevX jamoasi tomonidan tuzildi!!!
import { Patient, VisitRegistration, Doctor, Hospital, DoctorVisitRecord, AuditLog, VisitStatus } from '../types';

export const mockPatients: Patient[] = [
  {
    patientId: 'MT-2026-102948',
    fullName: 'Aliyev Sardor',
    age: 45,
    birthYear: 1981,
    gender: 'Erkak',
    phone: '+998901234567',
    region: 'Toshkent shahri',
    createdAt: '2026-06-25T10:35:00Z',
  },
  {
    patientId: 'MT-2026-928475',
    fullName: 'Aliyev Sardor',
    age: 62,
    birthYear: 1964,
    gender: 'Erkak',
    phone: '+998939876543',
    region: 'Toshkent shahri',
    createdAt: '2026-06-25T11:10:00Z',
  },
  {
    patientId: 'MT-2026-384729',
    fullName: 'Karimova Zilola',
    age: 29,
    birthYear: 1997,
    gender: 'Ayol',
    phone: '+998944567890',
    region: 'Samarqand viloyati',
    createdAt: '2026-06-26T08:15:00Z',
  },
  {
    patientId: 'MT-2026-485729',
    fullName: 'Toshmatov Jamshid',
    age: 38,
    birthYear: 1988,
    gender: 'Erkak',
    phone: '+998991238899',
    region: 'Farg\'ona viloyati',
    createdAt: '2026-06-26T09:20:00Z',
  },
  {
    patientId: 'MT-2026-583920',
    fullName: 'Rahmonova Dilnoza',
    age: 50,
    birthYear: 1976,
    gender: 'Ayol',
    phone: '+998971112233',
    region: 'Buxoro viloyati',
    createdAt: '2026-06-26T14:40:00Z',
  },
  {
    patientId: 'MT-2026-682910',
    fullName: 'Usmanov Rustam',
    age: 67,
    birthYear: 1959,
    gender: 'Erkak',
    phone: '+998905554433',
    region: 'Namangan viloyati',
    createdAt: '2026-06-27T08:00:00Z',
  },
  {
    patientId: 'MT-2026-781920',
    fullName: 'Abdullayeva Malika',
    age: 34,
    birthYear: 1992,
    gender: 'Ayol',
    phone: '+998936667788',
    region: 'Andijon viloyati',
    createdAt: '2026-06-27T08:10:00Z',
  },
  {
    patientId: 'MT-2026-883920',
    fullName: 'Soliyev Elbek',
    age: 19,
    birthYear: 2007,
    gender: 'Erkak',
    phone: '+998918889900',
    region: 'Xorazm viloyati',
    createdAt: '2026-06-27T08:20:00Z',
  },
  {
    patientId: 'MT-2026-984920',
    fullName: 'Umarova Nigora',
    age: 58,
    birthYear: 1968,
    gender: 'Ayol',
    phone: '+998959990011',
    region: 'Qashqadaryo viloyati',
    createdAt: '2026-06-27T08:30:00Z',
  },
  {
    patientId: 'MT-2026-104928',
    fullName: 'Davronov Bobur',
    age: 42,
    birthYear: 1984,
    gender: 'Erkak',
    phone: '+998907776655',
    region: 'Surxondaryo viloyati',
    createdAt: '2026-06-27T08:40:00Z',
  },
  {
    patientId: 'MT-2026-204928',
    fullName: 'Irisova Kamola',
    age: 23,
    birthYear: 2003,
    gender: 'Ayol',
    phone: '+998934443322',
    region: 'Sirdaryo viloyati',
    createdAt: '2026-06-27T08:50:00Z',
  },
  {
    patientId: 'MT-2026-304928',
    fullName: 'Qodirov Farrux',
    age: 72,
    birthYear: 1954,
    gender: 'Erkak',
    phone: '+998993332211',
    region: 'Jizzax viloyati',
    createdAt: '2026-06-27T09:00:00Z',
  },
  {
    patientId: 'MT-2026-404928',
    fullName: 'Zokirova Shahnoza',
    age: 31,
    birthYear: 1995,
    gender: 'Ayol',
    phone: '+998902221133',
    region: 'Navoiy viloyati',
    createdAt: '2026-06-27T09:10:00Z',
  },
  {
    patientId: 'MT-2026-504928',
    fullName: 'Muradov Sherzod',
    age: 47,
    birthYear: 1979,
    gender: 'Erkak',
    phone: '+998974447788',
    region: 'Qoraqalpog\'iston',
    createdAt: '2026-06-27T09:20:00Z',
  },
  {
    patientId: 'MT-2026-604928',
    fullName: 'Azimova Laylo',
    age: 60,
    birthYear: 1966,
    gender: 'Ayol',
    phone: '+998908889988',
    region: 'Toshkent shahri',
    createdAt: '2026-06-27T09:30:00Z',
  }
];

export const mockVisits: VisitRegistration[] = [
  {
    id: 'VIS-2026-000101',
    patientId: 'MT-2026-102948',
    visitId: 'VIS-2026-000101',
    queueNumber: 'K-014',
    fullName: 'Aliyev Sardor',
    birthYear: 1981,
    age: 45,
    gender: 'Erkak',
    phoneLast4: '4567',
    registeredAt: '2026-06-27T10:35:00Z',
    assignedDoctorId: 'DOC-001',
    assignedDoctorName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
    specialty: 'Terapevt',
    complaintShort: 'Qon bosimi yuqori va bosh og\'rig\'i',
    status: 'inProgress',
    clinicName: 'Akfa Medline',
    createdByOperatorId: 'OP-02',
    riskLevel: 'yellow'
  },
  {
    id: 'VIS-2026-000102',
    patientId: 'MT-2026-928475',
    visitId: 'VIS-2026-000102',
    queueNumber: 'K-021',
    fullName: 'Aliyev Sardor',
    birthYear: 1964,
    age: 62,
    gender: 'Erkak',
    phoneLast4: '6543',
    registeredAt: '2026-06-27T11:10:00Z',
    assignedDoctorId: 'DOC-003',
    assignedDoctorName: 'Alimova Shahlo',
    specialty: 'Endokrinolog',
    complaintShort: 'Glyukoza yuqori va holsizlik',
    status: 'waiting',
    clinicName: 'Akfa Medline',
    createdByOperatorId: 'OP-02',
    riskLevel: 'red'
  },
  {
    id: 'VIS-2026-000103',
    patientId: 'MT-2026-384729',
    visitId: 'VIS-2026-000103',
    queueNumber: 'K-002',
    fullName: 'Karimova Zilola',
    birthYear: 1997,
    age: 29,
    gender: 'Ayol',
    phoneLast4: '7890',
    registeredAt: '2026-06-27T08:15:00Z',
    assignedDoctorId: 'DOC-002',
    assignedDoctorName: 'Karimov Diyor',
    specialty: 'Kardiolog',
    complaintShort: 'Yurak sohasida sanchiq og\'riqlar',
    status: 'completed',
    clinicName: 'Shifo Nur',
    createdByOperatorId: 'OP-01',
    riskLevel: 'green'
  },
  {
    id: 'VIS-2026-000104',
    patientId: 'MT-2026-485729',
    visitId: 'VIS-2026-000104',
    queueNumber: 'K-003',
    fullName: 'Toshmatov Jamshid',
    birthYear: 1988,
    age: 38,
    gender: 'Erkak',
    phoneLast4: '8899',
    registeredAt: '2026-06-27T09:20:00Z',
    assignedDoctorId: 'DOC-004',
    assignedDoctorName: 'Usmanova Dilfuza',
    specialty: 'Nevrolog',
    complaintShort: 'Uyqusizlik va kuchli bel og\'rig\'i',
    status: 'waiting',
    clinicName: 'Akfa Medline',
    createdByOperatorId: 'OP-02',
    riskLevel: 'yellow'
  },
  {
    id: 'VIS-2026-000105',
    patientId: 'MT-2026-583920',
    visitId: 'VIS-2026-000105',
    queueNumber: 'K-004',
    fullName: 'Rahmonova Dilnoza',
    birthYear: 1976,
    age: 50,
    gender: 'Ayol',
    phoneLast4: '2233',
    registeredAt: '2026-06-27T09:40:00Z',
    assignedDoctorId: 'DOC-001',
    assignedDoctorName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
    specialty: 'Terapevt',
    complaintShort: 'Tomoq og\'rig\'i, isitma 38.5C',
    status: 'waiting',
    clinicName: 'Akfa Medline',
    createdByOperatorId: 'OP-01',
    riskLevel: 'yellow'
  },
  // Add another 15 visits to reach 20
  ...Array.from({ length: 15 }, (_, index) => {
    const queueNum = `K-0${index + 6}`;
    const visId = `VIS-2026-000${106 + index}`;
    const pat = mockPatients[index % mockPatients.length];
    
    return {
      id: visId,
      patientId: pat.patientId,
      visitId: visId,
      queueNumber: queueNum,
      fullName: pat.fullName,
      birthYear: pat.birthYear,
      age: pat.age,
      gender: pat.gender,
      phoneLast4: pat.phone.substring(pat.phone.length - 4),
      registeredAt: new Date(new Date('2026-06-27T10:00:00Z').getTime() + index * 600000).toISOString(),
      assignedDoctorId: 'DOC-001',
      assignedDoctorName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
      specialty: 'Terapevt',
      complaintShort: 'Umumiy shamollash belgilari',
      status: 'waiting' as VisitStatus,
      clinicName: 'Akfa Medline',
      createdByOperatorId: 'OP-02',
      riskLevel: 'green' as const
    };
  })
];

export const mockDoctors: Doctor[] = [
  {
    id: 'DOC-001',
    fullName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
    specialty: 'Terapevt',
    clinicName: 'Akfa Medline',
    region: 'Toshkent shahri',
    experienceYears: 12,
    rating: 4.8,
    qualificationLevel: 'experienced',
    hospitalLevel: 'regional',
    handlesHighRisk: true,
    isOnline: true,
    chatAvailable: true,
    videoAvailable: true,
    nextAvailableTime: 'Bugun, 14:00',
    phone: '+998901112233',
    telegramUsername: 'dr_toshmatov',
    videoRoomUrl: 'https://meet.google.com/abc-defg-hij',
  },
  {
    id: 'DOC-002',
    fullName: 'Karimov Diyor',
    specialty: 'Kardiolog',
    clinicName: 'Shifo Nur',
    region: 'Toshkent shahri',
    experienceYears: 15,
    rating: 4.9,
    qualificationLevel: 'expert',
    hospitalLevel: 'republican',
    handlesHighRisk: true,
    isOnline: true,
    chatAvailable: true,
    videoAvailable: true,
    nextAvailableTime: 'Ertaga, 09:30',
    phone: '+998935556677',
    telegramUsername: 'dr_karimov_diyor',
    videoRoomUrl: 'https://meet.google.com/xyz-uvwx-yza',
  },
  {
    id: 'DOC-003',
    fullName: 'Alimova Shahlo',
    specialty: 'Endokrinolog',
    clinicName: 'Akfa Medline',
    region: 'Toshkent shahri',
    experienceYears: 8,
    rating: 4.6,
    qualificationLevel: 'standard',
    hospitalLevel: 'clinic',
    handlesHighRisk: false,
    isOnline: false,
    chatAvailable: true,
    videoAvailable: false,
    nextAvailableTime: 'Dushanba, 11:00',
    phone: '+998917778899',
    telegramUsername: 'dr_alimova_sh',
    videoRoomUrl: 'https://meet.google.com/mnp-qrst-uvw',
  },
  {
    id: 'DOC-004',
    fullName: 'Usmanova Dilfuza',
    specialty: 'Nevrolog',
    clinicName: 'Akfa Medline',
    region: 'Toshkent shahri',
    experienceYears: 18,
    rating: 4.9,
    qualificationLevel: 'expert',
    hospitalLevel: 'republican',
    handlesHighRisk: true,
    isOnline: true,
    chatAvailable: true,
    videoAvailable: true,
    nextAvailableTime: 'Bugun, 16:30',
    phone: '+998909990022',
    telegramUsername: 'dr_usmanova',
    videoRoomUrl: 'https://meet.google.com/jkl-mno-pqr',
  },
  // Add another 8 doctors to make 12
  ...Array.from({ length: 8 }, (_, index) => {
    const id = `DOC-00${index + 5}`;
    const specialties = ['Pediatr', 'Dermatolog', 'Gastroenterolog', 'LOR', 'Oftalmolog', 'Urolog', 'Ginekolog', 'Xirurg'];
    const spec = specialties[index % specialties.length];
    
    return {
      id,
      fullName: `Shifokor Axmedov ${index + 1}`,
      specialty: spec,
      clinicName: 'Respublika Klinik Shifoxonasi',
      region: 'Toshkent shahri',
      experienceYears: 5 + index,
      rating: 4.5 + (index % 5) * 0.1,
      qualificationLevel: (index % 3 === 0 ? 'expert' : index % 3 === 1 ? 'experienced' : 'standard') as 'expert' | 'experienced' | 'standard',
      hospitalLevel: 'republican' as const,
      handlesHighRisk: index % 2 === 0,
      isOnline: index % 2 === 1,
      chatAvailable: true,
      videoAvailable: index % 3 !== 0,
      nextAvailableTime: 'Dushanba, 10:00',
      phone: `+99890888990${index}`,
      telegramUsername: `dr_axmedov_${index}`,
      videoRoomUrl: 'https://meet.google.com/test-room-url',
    };
  })
];

export const mockHospitals: Hospital[] = [
  {
    id: 'HOSP-001',
    hospitalName: 'Akfa Medline Ko\'p Tarmoqli Tibbiy Markazi',
    type: 'Klinika',
    region: 'Toshkent shahri',
    address: 'Olmazor tumani, Kichik halqa yo\'li, 5A',
    phone: '+998712033003',
    openHours: '24/7 (Kechayu-kunduz)',
    latitude: 41.3444,
    longitude: 69.2081,
    availableSpecialties: ['Terapevt', 'Kardiolog', 'Nevrolog', 'Endokrinolog', 'Dermatolog', 'Pediatr', 'Gastroenterolog'],
    isOpenNow: true,
    hospitalLevel: 'republican',
  },
  {
    id: 'HOSP-002',
    hospitalName: 'Shifo Nur Ko\'z Klinikasi',
    type: 'Klinika',
    region: 'Toshkent shahri',
    address: 'Yunusobod tumani, Amir Temur ko\'chasi, 82',
    phone: '+998712345050',
    openHours: '08:00 - 18:00 (Yakshanba yopiq)',
    latitude: 41.3323,
    longitude: 69.2789,
    availableSpecialties: ['Oftalmolog', 'Pediatr', 'Terapevt'],
    isOpenNow: true,
    hospitalLevel: 'city',
  },
  {
    id: 'HOSP-003',
    hospitalName: 'Respublika Shoshilinch Tibbiy Yordam Ilmiy Markazi (16-gorbolnitsa)',
    type: 'Shifoxona',
    region: 'Toshkent shahri',
    address: 'Chilonzor tumani, Kichik halqa yo\'li, 2',
    phone: '+998712781222',
    openHours: '24/7 (Kechayu-kunduz)',
    latitude: 41.2829,
    longitude: 69.1915,
    availableSpecialties: ['Xirurg', 'Nevrolog', 'Kardiolog', 'Terapevt', 'Urolog', 'Travmatolog'],
    isOpenNow: true,
    hospitalLevel: 'republican',
  },
  {
    id: 'HOSP-004',
    hospitalName: 'Medion Estetik va Jarrohlik Klinikasi',
    type: 'Klinika',
    region: 'Toshkent shahri',
    address: 'Shayxontohur tumani, Zulfiyaxonim ko\'chasi, 18',
    phone: '+998711400010',
    openHours: '08:00 - 20:00 (Har kuni)',
    latitude: 41.3284,
    longitude: 69.2514,
    availableSpecialties: ['Dermatolog', 'Kosmetolog', 'Xirurg', 'LOR', 'Terapevt'],
    isOpenNow: true,
    hospitalLevel: 'clinic',
  },
  // Add 4 more hospitals to make 8
  ...Array.from({ length: 4 }, (_, index) => {
    const id = `HOSP-00${index + 5}`;
    const types = ['Diagnostika', 'Shifoxona', 'Klinika', 'Diagnostika'] as const;
    const type = types[index];
    
    return {
      id,
      hospitalName: `Hududiy Diagnostika Markazi ${index + 1}`,
      type,
      region: 'Samarqand viloyati',
      address: `Samarqand shahri, Al-Xorazmiy ko\'chasi, ${12 + index * 3}-uy`,
      phone: `+99866233440${index}`,
      openHours: '08:00 - 17:00',
      latitude: 39.6542 + index * 0.01,
      longitude: 66.9597 + index * 0.01,
      availableSpecialties: ['Terapevt', 'Kardiolog', 'Tahlillar', 'UZI', 'EKG'],
      isOpenNow: index % 2 === 0,
      hospitalLevel: 'regional' as const,
    };
  })
];

export const mockDoctorVisitRecords: DoctorVisitRecord[] = [
  {
    id: 'REC-001',
    patientId: 'MT-2026-102948',
    visitId: 'VIS-2026-000101',
    doctorId: 'DOC-001',
    doctorName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
    clinicName: 'Akfa Medline',
    visitDate: '2026-06-27T10:45:00Z',
    bloodPressure: '150/95',
    pulse: 88,
    glucose: 6.2,
    spo2: 97,
    temperature: 36.8,
    diabetesHistory: false,
    hypertensionHistory: true,
    mainComplaint: 'Bosh og\'rig\'i, ko\'z lillillashi, ensa sohasida og\'riq.',
    currentMedicines: 'Enap 5mg',
    allergies: 'Penitsillin allergiyasi bor',
    labReportFileUrl: 'https://medtwin.ai/mock/labs/report_sardor_aliyev.pdf',
    structuredLabJson: JSON.stringify({
      cholesterol: "6.1 mmol/L (Yuqori)",
      creatinine: "92 umol/L (Normal)",
      hemoglobin: "148 g/L (Normal)",
      white_blood_cells: "7.8 *10^9/L (Normal)",
      platelets: "260 *10^9/L (Normal)"
    }, null, 2),
    
    // Doctor-only AI decisions
    aiDoctorAnalysis: "Bemorda surunkali arterial gipertenziya fonida qon bosimining nazoratdan chiqishi (150/95 mm Hg) kuzatilmoqda. Cholesterol miqdori yuqori (6.1 mmol/L). Penitsillinga allergiya borligini inobatga olgan holda davolash rejalashtirilishi lozim.",
    aiRiskReasoning: [
      "Qon bosimi maqsadli ko'rsatkichdan ancha yuqori (150/95)",
      "Surunkali arterial gipertenziya tarixi bor",
      "Kardiolog ko'rigi va qon tahlilining o'zgarishi (Giperxolesterinemiya)"
    ],
    abnormalValues: [
      "Qon bosimi: 150/95 mm Hg (Arterial Gipertoniya II-bosqich)",
      "Umumiy xolesterin: 6.1 mmol/L (Normal < 5.0)"
    ],
    protocolReferences: [
      "Arterial Gipertenziyani tashxislash va davolash bo'yicha Milliy klinik qo'llanma, 2024-yil",
      "Kardiologiya va dislipidemiya dislipidemiya milliy protokol 2023"
    ],
    suggestedTests: [
      "Yurak exokardiografiyasi (ExoKG)",
      "Lipid profili to'liq (LPNP, LPVP, Triglitseridlar)",
      "Elektrokardiogramma (EKG)"
    ],
    suggestedSpecialties: [
      "Kardiolog",
      "Neyropatolog"
    ],
    doctorDecisionSupportNote: "Terapiyaga Liprimar (Atorvastatin) 10mg va Enap 10mg ga o'zgartirish tavsiya etiladi. Penitsillin guruhiga mansub preparatlar mutlaqo taqiqlanadi.",
    riskLevel: 'yellow',
    isApprovedForPatient: false
  },
  // Add 9 more doctor visit records to make it 10
  ...Array.from({ length: 9 }, (_, index) => {
    const id = `REC-00${index + 2}`;
    const visId = `VIS-2026-000${102 + index}`;
    const pat = mockPatients[(index + 2) % mockPatients.length];
    
    return {
      id,
      patientId: pat.patientId,
      visitId: visId,
      doctorId: 'DOC-001',
      doctorName: 'Toshmatov Nodir Ravshanbek o\'g\'li',
      clinicName: 'Akfa Medline',
      visitDate: '2026-06-27T09:00:00Z',
      bloodPressure: '120/80',
      pulse: 72,
      glucose: 5.1,
      spo2: 99,
      temperature: 36.5,
      diabetesHistory: false,
      hypertensionHistory: false,
      mainComplaint: 'Umumiy tekshiruvdan o\'tish',
      currentMedicines: 'Yo\'q',
      allergies: 'Yo\'q',
      isApprovedForPatient: true,
      doctorApprovedSummary: 'Sog\'lom. Hech qanday shikoyatlar aniqlanmadi.',
      doctorFinalRecommendation: 'Sog\'lom turmush tarzi va yiliga bir marta umumiy ko\'rikdan o\'tib turish tavsiya qilinadi.',
      nextSteps: ['1 yildan keyin profilaktik ko\'rik'],
      followUpDate: '2027-06-27'
    };
  })
];

export const mockAuditLogs: AuditLog[] = [
  {
    id: 'LOG-001',
    userId: 'OP-02',
    userName: 'Ziyodullayev Bobur',
    role: 'operator',
    action: 'Bemor ro\'yxatdan o\'tkazildi',
    entityType: 'patient',
    entityId: 'MT-2026-102948',
    timestamp: '2026-06-27T10:35:00Z',
    details: 'Aliyev Sardor ismli yangi bemor kardiologiya yo\'nalishiga K-014 navbati bilan muvaffaqiyatli kiritildi.'
  },
  {
    id: 'LOG-002',
    userId: 'DOC-001',
    userName: 'Toshmatov Nodir',
    role: 'doctor',
    action: 'Bemor kartasi ochildi',
    entityType: 'patient',
    entityId: 'MT-2026-102948',
    timestamp: '2026-06-27T10:38:00Z',
    details: 'Shifokor Aliyev Sardor (MT-2026-102948) ning batafsil anamnez va tibbiy profil ma\'lumotlarini ko\'rdi.'
  },
  {
    id: 'LOG-003',
    userId: 'NUR-01',
    userName: 'Karimova Malika',
    role: 'nurse',
    action: 'Hayatiy ko\'rsatkichlar kiritildi',
    entityType: 'visit',
    entityId: 'VIS-2026-000101',
    timestamp: '2026-06-27T10:40:00Z',
    details: 'Bemorning qon bosimi (150/95), puls (88), tana harorati (36.8C) va SpO2 (97%) ko\'rsatkichlari tizimga qayd etildi.'
  },
  {
    id: 'LOG-004',
    userId: 'DOC-001',
    userName: 'Toshmatov Nodir',
    role: 'doctor',
    action: 'AI klinik tahlili ishga tushirildi',
    entityType: 'ai',
    entityId: 'REC-001',
    timestamp: '2026-06-27T10:43:00Z',
    details: 'Tizim bemorning vitals va shikoyatlari asosida klinik tahlillarni amalga oshirdi. Xavf darajasi: Sariq.'
  },
  {
    id: 'LOG-005',
    userId: 'DOC-001',
    userName: 'Toshmatov Nodir',
    role: 'doctor',
    action: 'Xavfsizlik checklisti tasdiqlandi',
    entityType: 'approval',
    entityId: 'REC-001',
    timestamp: '2026-06-27T10:46:00Z',
    details: 'Shifokor bemorga tavsiyalar yuborishdan oldin 7 ta xavfsizlik va axloqiy talablar checklistini to\'liq belgiladi.'
  },
  ...Array.from({ length: 10 }, (_, index) => {
    const id = `LOG-00${index + 6}`;
    const actions = [
      'Tizimga kirish',
      'Doctor ma\'lumotlari tahrirlandi',
      'Klinika kiritildi',
      'Dori eslatmasi o\'rnatildi',
      'Audit jurnali ko\'rildi'
    ];
    const action = actions[index % actions.length];
    
    return {
      id,
      userId: 'ADM-01',
      userName: 'Sattorov Elyor',
      role: 'admin' as const,
      action,
      entityType: 'auth' as const,
      entityId: 'ADM-01',
      timestamp: new Date(new Date('2026-06-27T08:00:00Z').getTime() + index * 1200000).toISOString(),
      details: `Administrator tomonidan tizimda tegishli boshqaruv amallari bajarildi.`
    };
  })
];
