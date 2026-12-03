# NEON LIVE — Event Registration (Static / No Node.js)

เว็บลงทะเบียนอีเวนต์ธีมคอนเสิร์ตนีออน ใช้ HTML, CSS, JavaScript และ Supabase JS ผ่าน CDN ไม่มี Node.js, npm หรือขั้นตอน build

## ใน ZIP นี้
- `index.html` — หน้าสาธารณะ, login/signup, modal ลงทะเบียน และ Admin Dashboard
- `style.css` — Responsive neon UI สำหรับ desktop / tablet / mobile
- `app.js` — การเชื่อม Supabase, โหลดอีเวนต์, ลงทะเบียน, Admin CRUD ขั้นพื้นฐาน, filter และ CSV
- `supabase.sql` — ตาราง, RLS policies และ capacity trigger

## ตั้งค่า Supabase
1. สร้าง Supabase project
2. เปิด **SQL Editor** แล้วรันไฟล์ `supabase.sql`
3. ไปที่ Project Settings → API แล้วคัดลอก Project URL และ **Publishable key / anon public key** เท่านั้น
4. เปิด `app.js` แล้วแทนที่ `YOUR_SUPABASE_URL` และ `YOUR_SUPABASE_ANON_KEY`
5. สมัครสมาชิกผ่านหน้าเว็บ จากนั้นไปที่ Authentication → Users คัดลอก UUID ของบัญชีที่ต้องเป็น Admin
6. ใน SQL Editor รันคำสั่งนี้ โดยแทน UUID ของคุณ:
   `insert into public.event_admins(user_id) values ('YOUR_AUTH_USER_UUID');`
7. ออกจากระบบแล้วเข้าสู่ระบบใหม่ บัญชีที่ได้รับสิทธิ์จะเห็น Admin Dashboard

**ห้ามใส่ `service_role` / secret key ในไฟล์เว็บ** เพราะไฟล์ฝั่งผู้ใช้ทุกคนสามารถอ่านได้

## เปิดทดสอบในเครื่อง
ดับเบิลคลิก `index.html` เพื่อดูหน้าเว็บและตัวอย่างอีเวนต์ได้ แต่การเชื่อม Supabase/Auth อาจต้องเปิดผ่านเว็บเซิร์ฟเวอร์และตั้งค่า Auth URL ให้ตรงกับโดเมนที่ใช้จริง

## เผยแพร่ผ่าน GitHub Pages
1. แตก ZIP แล้วอัปโหลดไฟล์ทั้ง 5 ไฟล์ไว้ที่ root ของ repository
2. GitHub → Settings → Pages → Deploy from a branch → เลือก `main` และ `/ (root)`
3. รอ URL Pages แล้วเพิ่ม URL นั้นใน Supabase → Authentication → URL Configuration (Site URL และ Redirect URLs)

## ข้อควรรู้ก่อนใช้งานจริง
- เวอร์ชันนี้เป็นต้นแบบใช้งานจริงระดับพื้นฐาน ต้องตั้งค่า Supabase และทดสอบด้วยบัญชีผู้ใช้/Admin ของคุณก่อน
- การยืนยันอีเมล, นโยบายความเป็นส่วนตัว, ข้อกำหนดการลงทะเบียน, การชำระเงิน และการส่งบัตร/QR ยังไม่ได้ทำ
- ผู้ใช้สมัครและลงทะเบียนได้เมื่อเชื่อม Supabase; Admin เห็นข้อมูลทั้งหมดได้ตาม RLS
- การแก้ไขรายละเอียดอีเวนต์, ระบบเช็กอิน QR และระบบจ่ายเงินยังไม่รวมในเวอร์ชันนี้
