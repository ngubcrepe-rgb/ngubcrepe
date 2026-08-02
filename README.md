# งับเครป (Ngubcrepe) — ระบบจัดการร้าน

เว็บแอปหน้าเดียว (`index.html`) เก็บข้อมูลบน **Supabase** (Postgres) และโฮสต์บน **Vercel**
ไม่มี backend/server แยก — ตัวเว็บคุยกับ Supabase ตรง ๆ ผ่าน `supabase-js` (โหลดจาก CDN)

---

## ขั้นตอนที่ 1: ตั้งค่า Supabase (ฐานข้อมูล)

1. ไปที่ [supabase.com](https://supabase.com) → สมัคร/ล็อกอิน → **New project**
   - ตั้งชื่อโปรเจกต์ (เช่น `ngubcrepe`) ตั้งรหัสผ่าน DB ไว้ (เก็บไว้เผื่อใช้ภายหลัง) เลือก region ใกล้ๆ (เช่น Singapore)
   - รอสักครู่ให้โปรเจกต์สร้างเสร็จ
2. ไปที่เมนู **SQL Editor** (แถบซ้าย) → **New query**
   - เปิดไฟล์ `supabase-schema.sql` ที่แนบมาด้วย copy โค้ดทั้งหมดไปวาง แล้วกด **Run**
   - ถ้าขึ้น error ตรงบรรทัด `alter publication supabase_realtime add table app_kv;` (เช่นบอกว่ามีอยู่แล้ว) ไม่ต้องตกใจ ข้ามได้ หรือลบบรรทัดนั้นแล้วไปเปิด Realtime ผ่านหน้าเว็บแทน (ดูขั้นตอน 3)
3. เปิด Realtime (ถ้ายังไม่ได้เปิดจาก SQL) → เมนู **Database → Replication** → หาตาราง `app_kv` → เปิด toggle ให้ติด
4. ไปที่เมนู **Project Settings → API** → คัดลอก 2 ค่านี้เก็บไว้:
   - **Project URL** (หน้าตาแบบ `https://xxxxxxxxxxxx.supabase.co`)
   - **anon public key** (กุญแจยาวๆ ขึ้นต้นด้วย `eyJ...`)

> ⚠️ **หมายเหตุความปลอดภัย**: ตั้งค่าไว้แบบ "เปิดให้ทุกคนที่มีลิงก์และ anon key อ่าน/เขียนได้" เหมือนกับตอนที่ใช้งานบน Claude.ai (การป้องกันหลักคือ PIN ที่ตั้งในแอป) เหมาะกับร้านเล็กๆ ที่ใช้กันเองในทีม ถ้าต้องการปลอดภัยขึ้นในอนาคต (เช่น ล็อกด้วย Supabase Auth จริงๆ) แจ้งได้ จะช่วยปรับให้

---

## ขั้นตอนที่ 2: ใส่ค่า Supabase ลงในโค้ด

เปิดไฟล์ `index.html` หา 2 บรรทัดนี้ใกล้ๆ ด้านบนของ `<script>` (ค้นหาคำว่า `SUPABASE_URL`):

```js
const SUPABASE_URL = 'YOUR_SUPABASE_PROJECT_URL';
const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_PUBLIC_KEY';
```

แก้เป็นค่าจริงที่คัดลอกมาจากขั้นตอนที่ 1 เช่น:

```js
const SUPABASE_URL = 'https://xxxxxxxxxxxx.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJI...(ยาวๆ)...';
```

บันทึกไฟล์

---

## ขั้นตอนที่ 3: ขึ้น GitHub (จำเป็นสำหรับ Vercel)

1. สร้าง repository ใหม่บน GitHub (private หรือ public ก็ได้)
2. อัปโหลดไฟล์ `index.html` (และจะแนบ `supabase-schema.sql`, `README.md` ไปด้วยก็ได้ ไม่จำเป็นต่อการรัน)
   - ถ้าถนัด command line:
     ```bash
     git init
     git add index.html
     git commit -m "ngubcrepe shop app"
     git branch -M main
     git remote add origin https://github.com/<username>/<repo>.git
     git push -u origin main
     ```
   - หรือใช้ปุ่ม "Add file → Upload files" บนหน้าเว็บ GitHub ก็ได้ ไม่ต้องใช้ command line

---

## ขั้นตอนที่ 4: Deploy บน Vercel

1. ไปที่ [vercel.com](https://vercel.com) → ล็อกอินด้วย GitHub
2. กด **Add New… → Project** → เลือก repository ที่เพิ่งอัปโหลด
3. หน้า Configure Project: ไม่ต้องตั้งค่าอะไรเพิ่ม (เป็น static site ธรรมดา ไม่มี build step, Framework Preset เลือก **Other** ได้เลย)
4. กด **Deploy** รอสักครู่ เสร็จแล้วจะได้ลิงก์ เช่น `https://ngubcrepe.vercel.app`
5. เปิดลิงก์ทดสอบ → หน้าจอ login (เลือกพนักงาน/แอดมิน + ใส่ PIN) ควรขึ้นตามปกติ ลองเพิ่มวัตถุดิบ 1 รายการดู ถ้าบันทึกได้แสดงว่าเชื่อม Supabase สำเร็จ

> อัปเดตโค้ดครั้งต่อไป: แก้ `index.html` แล้ว push ขึ้น GitHub อีกครั้ง Vercel จะ deploy เวอร์ชันใหม่ให้อัตโนมัติ

---

## หลังจากขึ้นระบบแล้ว

- **แก้ PIN แอดมิน/พนักงาน**: เข้าแอปด้วย PIN เริ่มต้น (แอดมิน `1234`, พนักงาน `0000`) → ไปหน้า "ตั้งค่า" → เปลี่ยน PIN ทันที
- **ใช้พร้อมกันหลายเครื่อง**: ระบบมี Realtime sync ในตัว ถ้าอุปกรณ์หนึ่งบันทึกข้อมูล อุปกรณ์อื่นที่เปิดแอปค้างอยู่จะเห็นข้อมูลอัปเดตให้อัตโนมัติภายในไม่กี่วินาที ไม่ต้องกดรีเฟรชเอง
- **สำรองข้อมูล**: ในแอปมีปุ่ม Export CSV/JSON อยู่แล้วที่หน้า "ตั้งค่า" หรือจะ export ตรงจาก Supabase (Table Editor → app_kv → Export) ก็ได้เช่นกัน

## โครงสร้างข้อมูลใน Supabase

ทุกอย่างเก็บในตารางเดียวชื่อ `app_kv` แบบ key-value (ง่ายต่อการ deploy และตรงกับโครงสร้างเดิมของแอป 100%):

| key | เก็บอะไร |
|---|---|
| `config` | PIN, รายชื่อหมวดหมู่ |
| `suppliers` | ผู้จัดจำหน่าย |
| `items` | วัตถุดิบ/วัสดุ/อุปกรณ์ (รวมประวัติการซื้อ + สต็อก + สูตรผสมของแต่ละรายการ) |
| `menus` | เมนูและสูตรต้นทุน |
| `income` | ยอดขาย |
| `miscExpenses` | รายจ่ายทั่วไป |
| `stockLogs` | ประวัติการเคลื่อนไหวสต็อกทั้งหมด |

หากในอนาคตอยากทำรายงาน/query แบบ SQL ตรงๆ (เช่น "ยอดขายเดือนนี้ทั้งหมด" ผ่าน SQL) แจ้งได้ จะช่วยปรับโครงสร้างเป็นตารางแยกแบบ relational (items, purchases, income ฯลฯ) ให้ query ง่ายขึ้นในอนาคต — ตอนนี้เลือกแบบ key-value ไว้ก่อนเพราะย้ายจากระบบเดิมได้เร็วและเสี่ยง bug น้อยที่สุด
