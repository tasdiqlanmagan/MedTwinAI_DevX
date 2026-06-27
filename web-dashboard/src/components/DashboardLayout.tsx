// Loyiha DevX jamoasi tomonidan tuzildi!!!
'use client';

import React, { useState, useEffect } from 'react';
import Link from 'next/link';
import { usePathname, useRouter } from 'next/navigation';
import { motion, AnimatePresence } from 'framer-motion';
import { 
  Activity, 
  Users, 
  Home, 
  ClipboardList, 
  Calendar, 
  MapPin, 
  Sliders, 
  History, 
  Settings, 
  Search, 
  Bell, 
  LogOut, 
  Menu, 
  X,
  ChevronLeft,
  ChevronRight,
  ShieldCheck
} from 'lucide-react';
import { UserRole } from '@/types';

interface SidebarItem {
  name: string;
  href: string;
  icon: React.ComponentType<any>;
  roles: UserRole[];
}

const sidebarItems: SidebarItem[] = [
  { name: 'Boshqaruv paneli', href: '/dashboard', icon: Home, roles: ['operator', 'nurse', 'doctor', 'admin'] },
  { name: 'Qabulxona', href: '/dashboard/registration', icon: ClipboardList, roles: ['operator', 'admin'] },
  { name: 'Bugungi navbat', href: '/dashboard/queue', icon: Activity, roles: ['operator', 'nurse', 'doctor', 'admin'] },
  { name: 'Shifokorlar', href: '/dashboard/doctors', icon: Users, roles: ['doctor', 'admin'] },
  { name: 'Shifoxonalar', href: '/dashboard/hospitals', icon: MapPin, roles: ['admin', 'operator', 'doctor'] },
  { name: 'Qabul vaqtlari', href: '/dashboard/appointments', icon: Calendar, roles: ['doctor', 'admin'] },
  { name: 'Integratsiya', href: '/dashboard/integrations', icon: Sliders, roles: ['admin'] },
  { name: 'Audit jurnali', href: '/dashboard/audit', icon: History, roles: ['admin'] },
  { name: 'Sozlamalar', href: '/dashboard/settings', icon: Settings, roles: ['operator', 'nurse', 'doctor', 'admin'] },
];

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const [role, setRole] = useState<UserRole>('doctor');
  const [userName, setUserName] = useState('Dr. Alimov');
  const [isCollapsed, setIsCollapsed] = useState(false);
  const [isMobileOpen, setIsMobileOpen] = useState(false);
  const [showNotifications, setShowNotifications] = useState(false);

  useEffect(() => {
    const storedRole = localStorage.getItem('user_role') as UserRole;
    const storedName = localStorage.getItem('user_name');
    if (storedRole) setRole(storedRole);
    if (storedName) setUserName(storedName);
  }, []);

  const handleLogout = () => {
    localStorage.removeItem('user_role');
    localStorage.removeItem('user_name');
    router.push('/');
  };

  const getRoleLabel = (role: UserRole) => {
    switch (role) {
      case 'doctor': return 'Shifokor';
      case 'nurse': return 'Hamshira';
      case 'operator': return 'Operator / Qabulxona';
      case 'admin': return 'Administrator';
    }
  };

  const filteredSidebarItems = sidebarItems.filter(item => item.roles.includes(role));

  return (
    <div className="flex h-screen bg-medical-bgLight overflow-hidden">
      {/* Sidebar for Desktop */}
      <motion.aside 
        animate={{ width: isCollapsed ? 80 : 260 }}
        className="hidden md:flex flex-col bg-white border-r border-medical-border h-full relative z-20"
      >
        {/* Logo Section */}
        <div className="h-16 flex items-center justify-between px-4 border-b border-medical-border">
          <Link href="/dashboard" className="flex items-center gap-3 overflow-hidden">
            <div className="w-10 h-10 flex-shrink-0">
              <img src="/logo.png" alt="MedTwin AI Logo" className="w-full h-full object-contain rounded-xl" />
            </div>
            {!isCollapsed && (
              <motion.span 
                initial={{ opacity: 0 }}
                animate={{ opacity: 1 }}
                className="font-black text-lg text-medical-navy tracking-tight whitespace-nowrap"
              >
                MedTwin <span className="text-medical-blue">AI</span>
              </motion.span>
            )}
          </Link>
          <button 
            onClick={() => setIsCollapsed(!isCollapsed)}
            className="p-1.5 rounded-lg border border-medical-border hover:bg-medical-bgLight text-medical-slate transition-colors"
          >
            {isCollapsed ? <ChevronRight className="w-4 h-4" /> : <ChevronLeft className="w-4 h-4" />}
          </button>
        </div>

        {/* Navigation Items */}
        <nav className="flex-1 overflow-y-auto py-4 px-3 space-y-1 no-scrollbar">
          {filteredSidebarItems.map((item) => {
            const isActive = pathname === item.href || pathname.startsWith(item.href + '/');
            const Icon = item.icon;
            
            return (
              <Link 
                key={item.href} 
                href={item.href}
                className={`flex items-center gap-3 px-3 py-3 rounded-xl transition-all relative group ${
                  isActive 
                    ? 'text-white font-bold bg-gradient-to-r from-medical-blue to-medical-blueLight shadow-active' 
                    : 'text-medical-slate hover:bg-medical-bgLight hover:text-medical-navy'
                }`}
              >
                <Icon className={`w-5 h-5 flex-shrink-0 ${isActive ? 'text-white' : 'text-medical-slate group-hover:text-medical-blue'}`} />
                {!isCollapsed && (
                  <motion.span 
                    initial={{ opacity: 0 }}
                    animate={{ opacity: 1 }}
                    className="text-[14px] whitespace-nowrap"
                  >
                    {item.name}
                  </motion.span>
                )}
              </Link>
            );
          })}
        </nav>

        {/* Safety Disclaimer Banner in Sidebar */}
        {!isCollapsed && (
          <div className="p-4 m-3 bg-medical-cyanBg border border-medical-cyan/20 rounded-2xl">
            <div className="flex gap-2">
              <ShieldCheck className="w-5 h-5 text-medical-cyan flex-shrink-0 mt-0.5" />
              <div>
                <p className="text-[11px] font-bold text-medical-navy">Shifokor yordamchisi</p>
                <p className="text-[10px] text-medical-slate mt-1 leading-normal">
                  AI tahlili faqat shifokor uchun. Yakuniy qarorni shifokor qabul qiladi.
                </p>
              </div>
            </div>
          </div>
        )}

        {/* Bottom User Profile Section */}
        <div className="p-4 border-t border-medical-border">
          <div className="flex items-center gap-3 overflow-hidden">
            <div className="w-10 h-10 rounded-xl bg-medical-blue/10 flex items-center justify-center font-bold text-medical-blue flex-shrink-0">
              {userName.split(' ').map(n => n[0]).join('')}
            </div>
            {!isCollapsed && (
              <div className="flex-1 min-w-0">
                <p className="text-sm font-bold text-medical-navy truncate">{userName}</p>
                <p className="text-xs text-medical-slate truncate">{getRoleLabel(role)}</p>
              </div>
            )}
            <button 
              onClick={handleLogout}
              className="p-2 rounded-xl text-medical-danger hover:bg-medical-dangerBg transition-colors"
              title="Logout"
            >
              <LogOut className="w-5 h-5" />
            </button>
          </div>
        </div>
      </motion.aside>

      {/* Mobile Drawer Sidebar */}
      <AnimatePresence>
        {isMobileOpen && (
          <>
            <motion.div 
              initial={{ opacity: 0 }}
              animate={{ opacity: 0.5 }}
              exit={{ opacity: 0 }}
              onClick={() => setIsMobileOpen(false)}
              className="fixed inset-0 bg-black z-30 md:hidden"
            />
            <motion.aside 
              initial={{ x: -280 }}
              animate={{ x: 0 }}
              exit={{ x: -280 }}
              transition={{ type: 'spring', damping: 20 }}
              className="fixed top-0 bottom-0 left-0 w-64 bg-white border-r border-medical-border z-40 flex flex-col md:hidden"
            >
              <div className="h-16 flex items-center justify-between px-4 border-b border-medical-border">
                <Link href="/dashboard" className="flex items-center gap-3">
                  <div className="w-10 h-10 flex-shrink-0">
                    <img src="/logo.png" alt="MedTwin AI Logo" className="w-full h-full object-contain rounded-xl" />
                  </div>
                  <span className="font-black text-lg text-medical-navy">MedTwin <span className="text-medical-blue">AI</span></span>
                </Link>
                <button 
                  onClick={() => setIsMobileOpen(false)}
                  className="p-1 rounded-lg hover:bg-medical-bgLight text-medical-slate"
                >
                  <X className="w-6 h-6" />
                </button>
              </div>

              <nav className="flex-1 overflow-y-auto py-4 px-3 space-y-1">
                {filteredSidebarItems.map((item) => {
                  const isActive = pathname === item.href || pathname.startsWith(item.href + '/');
                  const Icon = item.icon;
                  return (
                    <Link 
                      key={item.href} 
                      href={item.href}
                      onClick={() => setIsMobileOpen(false)}
                      className={`flex items-center gap-3 px-3 py-3 rounded-xl transition-all relative ${
                        isActive 
                          ? 'text-white font-bold bg-gradient-to-r from-medical-blue to-medical-blueLight shadow-active' 
                          : 'text-medical-slate hover:bg-medical-bgLight hover:text-medical-navy'
                      }`}
                    >
                      <Icon className="w-5 h-5 flex-shrink-0" />
                      <span className="text-[14px]">{item.name}</span>
                    </Link>
                  );
                })}
              </nav>

              <div className="p-4 border-t border-medical-border">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-xl bg-medical-blue/10 flex items-center justify-center font-bold text-medical-blue flex-shrink-0">
                    {userName.split(' ').map(n => n[0]).join('')}
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-bold text-medical-navy truncate">{userName}</p>
                    <p className="text-xs text-medical-slate truncate">{getRoleLabel(role)}</p>
                  </div>
                  <button 
                    onClick={handleLogout}
                    className="p-2 rounded-xl text-medical-danger hover:bg-medical-dangerBg transition-colors"
                  >
                    <LogOut className="w-5 h-5" />
                  </button>
                </div>
              </div>
            </motion.aside>
          </>
        )}
      </AnimatePresence>

      {/* Main Content Area */}
      <div className="flex-1 flex flex-col overflow-hidden h-full">
        {/* Topbar */}
        <header className="h-16 bg-white border-b border-medical-border flex items-center justify-between px-6 z-10">
          <div className="flex items-center gap-4">
            <button 
              onClick={() => setIsMobileOpen(true)}
              className="p-2 -ml-2 rounded-lg hover:bg-medical-bgLight text-medical-slate md:hidden"
            >
              <Menu className="w-6 h-6" />
            </button>
            <div className="hidden sm:flex items-center gap-3 bg-medical-bgLight border border-medical-border rounded-xl px-3 py-1.5 w-64 md:w-80">
              <Search className="w-4 h-4 text-medical-slate" />
              <input 
                type="text" 
                placeholder="Bemor ID yoki ismi bo‘yicha qidirish..." 
                className="bg-transparent text-sm w-full outline-none text-medical-navy placeholder:text-medical-slate"
              />
            </div>
          </div>

          <div className="flex items-center gap-4">
            {/* Role indicator tag */}
            <div className="hidden lg:flex items-center gap-2 bg-medical-blue/5 border border-medical-blue/10 px-3 py-1.5 rounded-full">
              <span className="w-2 h-2 rounded-full bg-medical-blue animate-pulse"></span>
              <span className="text-xs font-bold text-medical-blue">{getRoleLabel(role)}</span>
            </div>

            {/* Notification Badge */}
            <div className="relative">
              <button 
                onClick={() => setShowNotifications(!showNotifications)}
                className="p-2 rounded-xl border border-medical-border hover:bg-medical-bgLight text-medical-slate transition-all relative"
              >
                <Bell className="w-5 h-5" />
                <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-medical-danger rounded-full"></span>
              </button>

              <AnimatePresence>
                {showNotifications && (
                  <>
                    <div className="fixed inset-0 z-40" onClick={() => setShowNotifications(false)} />
                    <motion.div 
                      initial={{ opacity: 0, y: 10 }}
                      animate={{ opacity: 1, y: 0 }}
                      exit={{ opacity: 0, y: 10 }}
                      className="absolute right-0 mt-2 w-80 bg-white border border-medical-border rounded-2xl shadow-xl z-50 py-3"
                    >
                      <div className="px-4 pb-2 border-b border-medical-border flex justify-between items-center">
                        <span className="font-bold text-sm text-medical-navy">Bildirishnomalar</span>
                        <span className="text-xs text-medical-blue font-semibold hover:underline cursor-pointer">Hammasi</span>
                      </div>
                      <div className="max-h-64 overflow-y-auto no-scrollbar">
                        <div className="px-4 py-3 hover:bg-medical-bgLight border-b border-medical-border cursor-pointer">
                          <p className="text-xs font-bold text-medical-navy">Yangi bemor navbati</p>
                          <p className="text-[11px] text-medical-slate mt-0.5">Aliyev Sardor (K-021) navbatga qo‘shildi.</p>
                          <span className="text-[9px] text-medical-slate mt-1 block">5 daqiqa oldin</span>
                        </div>
                        <div className="px-4 py-3 hover:bg-medical-bgLight border-b border-medical-border cursor-pointer">
                          <p className="text-xs font-bold text-medical-navy">AI xulosasi tayyor</p>
                          <p className="text-[11px] text-medical-slate mt-0.5">VIS-2026-000101 tahlili tayyor bo‘ldi.</p>
                          <span className="text-[9px] text-medical-slate mt-1 block">15 daqiqa oldin</span>
                        </div>
                      </div>
                    </motion.div>
                  </>
                )}
              </AnimatePresence>
            </div>

            {/* Quick avatar */}
            <div className="w-9 h-9 rounded-xl bg-medical-cyan/10 flex items-center justify-center font-black text-medical-cyan text-sm">
              {userName.split(' ').map(n => n[0]).join('')}
            </div>
          </div>
        </header>

        {/* Page Content Scrollable Body */}
        <main className="flex-1 overflow-y-auto p-6 md:p-8 no-scrollbar">
          {children}
        </main>
      </div>
    </div>
  );
}
