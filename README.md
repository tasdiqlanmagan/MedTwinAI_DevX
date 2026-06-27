# MedTwin AI — Medical Safety & Decision Support Platform

Ushbu loyiha bemorlar uchun mo'ljallangan mobil ilova (Flutter) va klinika xodimlari (Operator, Hamshira, Shifokor va Admin) uchun mo'ljallangan Next.js boshqaruv panelini (Web Dashboard) o'z ichiga oladi.

---

## 📁 Loyiha Strukturasi (Folder Structure)

Loyiha ikkita asosiy qismdan tashkil topgan:
1. **Bemor mobil ilovasi (Flutter)**: Loyihaning ildiz (root) papkasida joylashgan (`lib/`, `android/`, `ios/`, `pubspec.yaml`).
2. **Klinika boshqaruv paneli (Next.js)**: `web-dashboard/` papkasi ichida joylashgan (`web-dashboard/src/`, `web-dashboard/package.json`).

---

## ⚕️ Klinik Xavfsizlik Qoidalari (Core Medical Safety Rule)

* **AI yakuniy tashxis qo'ymaydi**: Sun'iy intellekt tahlillari faqatgina shifokorlar uchun qaror qabul qilishda yordamchi vosita (Doctor-facing Decision Support) hisoblanadi.
* **Bemorga xavfsiz xulosa**: Bemor mobil ilovasida faqatgina shifokor tomonidan tasdiqlangan va xavfsizlik filtri (`MedicalSafetyGuard`) orqali tekshirilgan xulosalarni ko'ra oladi. AI xom-tashxislari bemorga to‘g‘ridan-to‘g‘ri ko‘rsatilmaydi.

---

## 👥 Xodimlarning Vazifalari va Cheklovlari (Roles & Permissions)

Tizimda rollarga ko‘ra kirish huquqlari (RBAC) qat'iy cheklangan. Ruxsati yo‘q sahifalarga kirishga urinilganda tizim **Kirish taqiqlangan (Access Denied)** bloklash oynasini ko‘rsatadi.

### 1. 📞 Operator (Qabulxona)
* **Vazifasi**: Bemorlarni ro'yxatdan o'tkazish, ularga shifokor va yo'nalish biriktirish, faol navbat chiptasini yaratish.
* **Qayerda ishlaydi**:
  * `/dashboard/registration`: Yangi bemor qo'shish formasi (ism-sharif o'xshash bo'lsa ogohlantirish beradi).
  * `/dashboard/queue`: Navbat ro'yxatini ko'rish.
  * `/dashboard/patient/[id]`: Bemorning birlamchi chiptasi (Ticket) va navbat bosqichlarini (Timeline) ko'rish.
* **Cheklovlar**: Shifokorlar, qabul jadvali, integratsiya va audit jurnallarini ko'ra olmaydi. Bemorning hayatiy ko'rsatkichlarini o'zgartira olmaydi.

### 2. 🩺 Hamshira (Nurse)
* **Vazifasi**: Bemorning hayatiy ko'rsatkichlarini (Vitals: qon bosimi, puls, glyukoza, kislorod, tana harorati) o'lchab tizimga kiritish.
* **Qayerda ishlaydi**:
  * `/dashboard/queue`: Navbatdagi bemorni tanlab `Ko‘rikni boshlash` tugmasini bosadi.
  * `/dashboard/patient/[id]`: Bemorning hayatiy ko'rsatkichlarini kiritadi va tahlil hujjatlarini (PDF/Rentgen/MRT) yuklaydi.
* **Cheklovlar**: AI tahlillarini ishga tushirish, xavfsizlik checklisti va yakuniy xulosalarni tasdiqlash huquqiga ega emas.

### 👨‍⚕️ 3. Shifokor (Doctor)
* **Vazifasi**: Sun'iy intellekt tahlillarini ko'rish, xavfsizlik checklistini to'ldirish va yakuniy xulosani bemor ilovasiga tasdiqlab yuborish.
* **Qayerda ishlaydi**:
  * `/dashboard/patient/[id]`: Bemor ishchi oynasida 4 ta bosqichni bajaradi:
    1. **Vitals**: Hayatiy ko'rsatkichlarni tekshirish va AI tahlilini yuklash.
    2. **AI Yordamchi Tahlil**: Laboratoriya analizlari (Lab), Rentgen (X-Ray) hamda MRT (MRI) AI xulosalarini alohida-alohida tablarda ko'rish (har biri uchun alohida fayl yuklangan bo'lishi shart).
    3. **Xavfsizlik checklisti**: 7 ta majburiy tibbiy xavfsizlik talablarini tasdiqlash.
    4. **Xulosa yuborish**: Bemorga xulosa yozish. `MedicalSafetyGuard` tizimi yozilgan matndagi noxush so'zlarni (masalan: *rak*, *saraton*, *insult*, *infarkt*) tekshiradi va ularni shifokorga xavfsizroq ilmiy atamalarga almashtirishni tavsiya qiladi.
  * `/dashboard/appointments`: O'zining qabul kunlari va vaqtlarini boshqarish.

### 🔑 4. Administrator (Admin)
* **Vazifasi**: Shifokorlar va shifoxonalar ma'lumotlarini boshqarish, tizim auditi va integratsiyalarini sozlash.
* **Qayerda ishlaydi**:
  * `/dashboard/doctors`: Yangi shifokorlarni qo'shish va ularning malaka darajasini (Standart, Tajribali, Ekspert) boshqarish. Bu yerda qo‘shilgan shifokorlar ro‘yxatga olish oynasidagi dropdown ro'yxatida darhol ko'rinadi.
  * `/dashboard/hospitals`: Shifoxonalarning xarita koordinatalari va ishlash vaqtini sozlash.
  * `/dashboard/integrations`: HIS/EMR ulanish holatlari va HL7/FHIR adapterlarini ko'rish.
  * `/dashboard/audit`: Klinik xavfsizlik va xodimlarning harakatlar jurnalini ko'rish.

---

## 🛠️ Tizimni Ishga Tushirish Yo'riqnomasi

### 💻 Web Dashboard (Next.js) ni ishga tushirish

Tizim ishlashi uchun kompyuteringizda [Node.js](https://nodejs.org/) o'rnatilgan bo'lishi kerak. Windows tizimida npm buyruqlarini `.cmd` kengaytmasi bilan bajarish tavsiya etiladi.

1. Terminal orqali `web-dashboard` papkasiga o'ting:
   ```bash
   cd web-dashboard
   ```
2. Kerakli kutubxonalarni o'rnating:
   ```bash
   npm.cmd install
   ```
3. Loyihani ishlab chiquvchilar rejimida ishga tushiring:
   ```bash
   npm.cmd run dev
   ```
4. Brauzerda ushbu manzildan kiring: `http://localhost:3000`

*Loyiha to'g'ri yig'ilganligini tekshirish uchun:*
* TypeScript tekshiruvi: `npm.cmd run typecheck`
* Linter tekshiruvi: `npm.cmd run lint`
* Production build yig‘ish: `npm.cmd run build`

---

### 📱 Bemor Mobil Ilovasi (Flutter) ni ishga tushirish

Loyiha ishlashi uchun kompyuteringizda [Flutter SDK](https://docs.flutter.dev/get-started/install) o'rnatilgan bo'lishi kerak.

1. Loyihaning asosiy (root) papkasida terminalni oching.
2. Kerakli paketlarni yuklab oling:
   ```bash
   flutter pub get
   ```
3. Mobil ilovani ishga tushiring (Android/iOS emulyator yoki telefon ulangan bo'lishi kerak):
   ```bash
   flutter run
   ```

---

## 🧪 Tizimni Test Qilish (Rollar orasida o'tish)

Tizimda rollarning cheklovlarini tekshirish juda oson:
1. Boshqaruv panelining chap menyusidagi eng pastida joychan **`Sozlamalar`** (Settings) tugmasini bosing.
2. Sahifaning yuqori qismidagi ko'k rangli **"Rol almashtirish"** blokidan o'zingiz sinamoqchi bo'lgan rolni (Hamshira, Operator, Shifokor, Admin) tanlang.
3. **`Sozlamalarni saqlash`** tugmasini bosing. 
4. Sahifa avtomatik yangilanadi va tanlangan rolga ruxsat etilgan funksiyalar va cheklovlar darhol ishga tushadi.
