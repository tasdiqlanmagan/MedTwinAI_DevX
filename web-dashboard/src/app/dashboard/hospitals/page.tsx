// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';


import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  MapPin, 
  Search, 
  Filter, 
  Plus, 
  Trash2, 
  Edit2, 
  X,
  ExternalLink,
  Map
} from 'lucide-react';
import DashboardLayout from '@/components/DashboardLayout';
import { Hospital, UserRole } from '@/types';
import { mockHospitals } from '@/data/mockData';

export default function HospitalsManagement() {
  const [role, setRole] = useState<UserRole>('admin');
  const [hospitals, setHospitals] = useState<Hospital[]>([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [typeFilter, setTypeFilter] = useState('All');
  const [regionFilter, setRegionFilter] = useState('All');
  const [openOnlyFilter, setOpenOnlyFilter] = useState(false);

  // Add/Edit Modal
  const [showModal, setShowModal] = useState(false);
  const [isEditMode, setIsEditMode] = useState(false);
  const [currentHosp, setCurrentHosp] = useState<Hospital | null>(null);

  // Form states
  const [hospName, setHospName] = useState('');
  const [type, setType] = useState<'Klinika' | 'Shifoxona' | 'Diagnostika'>('Klinika');
  const [region, setRegion] = useState('Toshkent shahri');
  const [address, setAddress] = useState('');
  const [phone, setPhone] = useState('');
  const [openHours, setOpenHours] = useState('24/7');
  const [lat, setLat] = useState('41.3444');
  const [lng, setLng] = useState('69.2081');
  const [hospLevel, setHospLevel] = useState<'clinic' | 'city' | 'regional' | 'republican'>('clinic');
  const [isOpenNow, setIsOpenNow] = useState(true);

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    if (storedRole) setRole(storedRole);

    const storedHospitals = localStorage.getItem('hospitals');
    if (storedHospitals) {
      setHospitals(JSON.parse(storedHospitals));
    } else {
      localStorage.setItem('hospitals', JSON.stringify(mockHospitals));
      setHospitals(mockHospitals);
    }
  }, []);

  const saveHospitals = (list: Hospital[]) => {
    setHospitals(list);
    localStorage.setItem('hospitals', JSON.stringify(list));
  };

  const handleOpenAdd = () => {
    setIsEditMode(false);
    setHospName('');
    setType('Klinika');
    setRegion('Toshkent shahri');
    setAddress('');
    setPhone('');
    setOpenHours('24/7');
    setLat('41.3444');
    setLng('69.2081');
    setHospLevel('clinic');
    setIsOpenNow(true);
    setShowModal(true);
  };

  const handleOpenEdit = (hosp: Hospital) => {
    setIsEditMode(true);
    setCurrentHosp(hosp);
    setHospName(hosp.hospitalName);
    setType(hosp.type);
    setRegion(hosp.region);
    setAddress(hosp.address);
    setPhone(hosp.phone);
    setOpenHours(hosp.openHours);
    setLat(hosp.latitude.toString());
    setLng(hosp.longitude.toString());
    setHospLevel(hosp.hospitalLevel);
    setIsOpenNow(hosp.isOpenNow);
    setShowModal(true);
  };

  const handleSave = (e: React.FormEvent) => {
    e.preventDefault();
    if (!hospName || !address || !phone) return;

    if (isEditMode && currentHosp) {
      const updatedList = hospitals.map(h => {
        if (h.id === currentHosp.id) {
          return {
            ...h,
            hospitalName: hospName,
            type,
            region,
            address,
            phone,
            openHours,
            latitude: parseFloat(lat) || 41.3444,
            longitude: parseFloat(lng) || 69.2081,
            isOpenNow,
            hospitalLevel: hospLevel
          };
        }
        return h;
      });
      saveHospitals(updatedList);
    } else {
      const newHosp: Hospital = {
        id: `HOSP-00${hospitals.length + 1}`,
        hospitalName: hospName,
        type,
        region,
        address,
        phone,
        openHours,
        latitude: parseFloat(lat) || 41.3444,
        longitude: parseFloat(lng) || 69.2081,
        isOpenNow,
        hospitalLevel: hospLevel,
        availableSpecialties: ['Terapevt', 'Kardiolog']
      };
      saveHospitals([newHosp, ...hospitals]);
    }
    setShowModal(false);
  };

  const handleDelete = (id: string) => {
    if (confirm('Ushbu shifoxona/klinikani ro‘yxatdan o‘chirmoqchimisiz?')) {
      const updated = hospitals.filter(h => h.id !== id);
      saveHospitals(updated);
    }
  };

  // Filter lists
  const filteredHospitals = hospitals.filter(h => {
    const matchesSearch = h.hospitalName.toLowerCase().includes(searchQuery.toLowerCase()) || h.address.toLowerCase().includes(searchQuery.toLowerCase());
    const matchesType = typeFilter === 'All' || h.type === typeFilter;
    const matchesRegion = regionFilter === 'All' || h.region === regionFilter;
    const matchesOpen = !openOnlyFilter || h.isOpenNow;
    return matchesSearch && matchesType && matchesRegion && matchesOpen;
  });

  if (role !== 'admin' && role !== 'doctor' && role !== 'operator') {
    return (
      <DashboardLayout>
        <div className="bg-white border border-medical-border rounded-[28px] p-8 max-w-lg mx-auto text-center mt-12 space-y-4 shadow-premium">
          <h2 className="text-lg font-black text-medical-navy">Kirish taqiqlangan</h2>
          <p className="text-xs text-medical-slate">Klinikalar ro‘yxati faqat shifokorlar, operatorlar va adminlar uchun ochiq.</p>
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
            <h1 className="text-2xl font-black text-medical-navy tracking-tight">Klinika va shifoxonalar</h1>
            <p className="text-sm text-medical-slate">Tizimga ulangan tibbiyot muassasalari va diagnostika markazlari</p>
          </div>
          {role === 'admin' && (
            <button 
              onClick={handleOpenAdd}
              className="px-4 py-2.5 bg-gradient-to-r from-medical-blue to-medical-blueLight hover:shadow-active hover:scale-[1.01] active:scale-[0.99] text-white font-bold text-xs rounded-xl shadow-active flex items-center gap-2 transition-all"
            >
              <Plus className="w-4 h-4" />
              Yangi shifoxona qo‘shish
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
              placeholder="Muassasa nomi yoki manzil..." 
              className="w-full bg-transparent text-xs pl-7 outline-none text-medical-navy placeholder:text-medical-slate"
            />
          </div>

          {/* Type */}
          <div className="flex items-center bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2">
            <Filter className="w-4 h-4 text-medical-slate mr-2" />
            <select
              value={typeFilter}
              onChange={(e) => setTypeFilter(e.target.value)}
              className="bg-transparent w-full outline-none text-medical-navy font-semibold"
            >
              <option value="All">Barcha turlari</option>
              <option value="Klinika">Klinika</option>
              <option value="Shifoxona">Shifoxona</option>
              <option value="Diagnostika">Diagnostika</option>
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

          {/* Open now toggle */}
          <label className="flex items-center justify-center gap-2 p-2 bg-medical-bgLight border border-medical-border rounded-xl cursor-pointer hover:bg-white transition-all font-semibold text-medical-navy">
            <input 
              type="checkbox" 
              checked={openOnlyFilter}
              onChange={(e) => setOpenOnlyFilter(e.target.checked)}
              className="w-4 h-4 rounded text-medical-blue"
            />
            Hozir ochiq muassasalar
          </label>
        </div>

        {/* Hospitals Table */}
        <div className="bg-white border border-medical-border rounded-3xl overflow-hidden shadow-premium">
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-medical-bgLight border-b border-medical-border text-medical-slate text-xs font-bold">
                  <th className="py-4 px-6">Muassasa nomi</th>
                  <th className="py-4 px-6">Turi</th>
                  <th className="py-4 px-6">Hudud / Bosqich</th>
                  <th className="py-4 px-6">Telefon</th>
                  <th className="py-4 px-6">Ish vaqti</th>
                  <th className="py-4 px-6">Koordinata (Maps)</th>
                  <th className="py-4 px-6 text-right">Amallar</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-medical-border text-xs text-medical-navy font-semibold">
                {filteredHospitals.map((hosp, idx) => (
                  <motion.tr 
                    key={hosp.id}
                    initial={{ opacity: 0, y: 10 }}
                    animate={{ opacity: 1, y: 0 }}
                    transition={{ delay: idx * 0.04 }}
                    className="hover:bg-medical-bgLight/40 transition-colors"
                  >
                    <td className="py-4 px-6 font-black">{hosp.hospitalName}</td>
                    <td className="py-4 px-6">
                      <span className={`px-2 py-0.5 rounded text-[10px] font-bold ${
                        hosp.type === 'Klinika' ? 'bg-cyan-100 text-cyan-800' :
                        hosp.type === 'Shifoxona' ? 'bg-blue-100 text-blue-800' :
                        'bg-amber-100 text-amber-800'
                      }`}>
                        {hosp.type.toUpperCase()}
                      </span>
                    </td>
                    <td className="py-4 px-6">
                      <div>
                        <p>{hosp.region}</p>
                        <p className="text-[10px] text-medical-slate uppercase mt-0.5">{hosp.hospitalLevel}</p>
                      </div>
                    </td>
                    <td className="py-4 px-6 text-mono">{hosp.phone}</td>
                    <td className="py-4 px-6 font-medium">
                      <p>{hosp.openHours}</p>
                      <span className={`text-[9px] font-bold uppercase ${hosp.isOpenNow ? 'text-medical-success' : 'text-medical-danger'}`}>
                        {hosp.isOpenNow ? 'Ochiq' : 'Yopiq'}
                      </span>
                    </td>
                    <td className="py-4 px-6">
                      <a 
                        href={`https://www.google.com/maps/search/?api=1&query=${hosp.latitude},${hosp.longitude}`}
                        target="_blank" 
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 text-medical-blue hover:underline font-bold"
                      >
                        <Map className="w-3.5 h-3.5" />
                        {hosp.latitude.toFixed(4)}, {hosp.longitude.toFixed(4)}
                        <ExternalLink className="w-2.5 h-2.5" />
                      </a>
                    </td>
                    <td className="py-4 px-6 text-right space-x-2">
                      {role === 'admin' && (
                        <>
                          <button
                            onClick={() => handleOpenEdit(hosp)}
                            className="p-2 border border-medical-border hover:bg-medical-blue/10 text-medical-navy hover:text-medical-blue rounded-xl transition-all inline-flex"
                          >
                            <Edit2 className="w-3.5 h-3.5" />
                          </button>
                          <button
                            onClick={() => handleDelete(hosp.id)}
                            className="p-2 border border-medical-border hover:bg-medical-dangerBg text-medical-danger rounded-xl transition-all inline-flex"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </button>
                        </>
                      )}
                    </td>
                  </motion.tr>
                ))}
              </tbody>
            </table>
          </div>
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
                  <h2 className="text-lg font-black text-medical-navy">{isEditMode ? 'Klinika ma’lumotlarini tahrirlash' : 'Yangi klinika/shifoxona qo‘shish'}</h2>
                  <button onClick={() => setShowModal(false)} className="p-1.5 rounded-lg hover:bg-medical-bgLight text-medical-slate">
                    <X className="w-5 h-5" />
                  </button>
                </div>

                <form onSubmit={handleSave} className="space-y-4">
                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1">Muassasa Nomi *</label>
                    <input 
                      type="text" required value={hospName} onChange={(e) => setHospName(e.target.value)}
                      placeholder="Akfa Medline"
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                    />
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Turi *</label>
                      <select value={type} onChange={(e) => setType(e.target.value as any)}
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy font-semibold"
                      >
                        <option value="Klinika">Klinika</option>
                        <option value="Shifoxona">Shifoxona</option>
                        <option value="Diagnostika">Diagnostika</option>
                      </select>
                    </div>

                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Ish tartibi *</label>
                      <input 
                        type="text" required value={openHours} onChange={(e) => setOpenHours(e.target.value)}
                        placeholder="24/7 yoki 08:00-18:00"
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                      />
                    </div>
                  </div>

                  <div>
                    <label className="text-xs font-bold text-medical-navy block mb-1">Manzili *</label>
                    <input 
                      type="text" required value={address} onChange={(e) => setAddress(e.target.value)}
                      placeholder="Toshkent sh, Olmazor tumani..."
                      className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                    />
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Telefon *</label>
                      <input 
                        type="text" required value={phone} onChange={(e) => setPhone(e.target.value)}
                        placeholder="+998712033003"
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
                      <label className="text-xs font-bold text-medical-navy block mb-1">Kenglik (Latitude) *</label>
                      <input 
                        type="text" required value={lat} onChange={(e) => setLat(e.target.value)}
                        placeholder="41.3444"
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                      />
                    </div>

                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Uzunlik (Longitude) *</label>
                      <input 
                        type="text" required value={lng} onChange={(e) => setLng(e.target.value)}
                        placeholder="69.2081"
                        className="w-full bg-medical-bgLight border border-medical-border rounded-xl px-3 py-2 text-sm outline-none text-medical-navy"
                      />
                    </div>
                  </div>

                  <div className="grid grid-cols-2 gap-4">
                    <div>
                      <label className="text-xs font-bold text-medical-navy block mb-1">Shifoxona Bosqichi *</label>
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
                          type="checkbox" checked={isOpenNow} onChange={(e) => setIsOpenNow(e.target.checked)}
                          className="w-4 h-4 rounded text-medical-blue"
                        />
                        Hozir ochiq / Faol rejimda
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
