-- ============================================================
-- งับเครป (Ngubcrepe) — Supabase schema
-- วิธีใช้: เปิดโปรเจกต์ Supabase ของคุณ -> เมนู "SQL Editor"
-- -> New query -> วางโค้ดทั้งหมดนี้ -> กด Run
-- ============================================================

-- ตารางเดียว เก็บข้อมูลทุกส่วนของแอปแบบ key-value (JSON)
-- key ที่แอปใช้: config, suppliers, items, menus, income, miscExpenses, stockLogs
create table if not exists app_kv (
  key         text primary key,
  value       jsonb not null,
  updated_at  timestamptz not null default now()
);

-- เปิด Row Level Security (บังคับเปิดเพื่อความปลอดภัยขั้นต่ำ)
alter table app_kv enable row level security;

-- อนุญาตให้อ่าน/เขียนได้ทุกคนที่มี anon key (เหมาะกับแอปร้านค้าเล็กๆ ที่ใช้ PIN gate อยู่แล้วในตัวแอป)
-- ถ้าต้องการความปลอดภัยเพิ่มในอนาคต ค่อยเปลี่ยนมาใช้ Supabase Auth + policy ที่รัดกุมกว่านี้ได้
drop policy if exists "Allow full access to anon" on app_kv;
create policy "Allow full access to anon"
  on app_kv
  for all
  using (true)
  with check (true);

-- เปิด Realtime สำหรับตารางนี้ (ให้ทุกอุปกรณ์ที่เปิดแอปอยู่ เห็นข้อมูลอัปเดตกันแบบสด ๆ)
-- ไปที่เมนู Database > Replication ในหน้าเว็บ Supabase แล้วเปิด toggle ให้ตาราง app_kv
-- หรือรันคำสั่งนี้ (ถ้า publication "supabase_realtime" มีอยู่แล้ว):
alter publication supabase_realtime add table app_kv;

-- (ไม่บังคับ) ตั้งค่าเริ่มต้นล่วงหน้าไว้ก็ได้ ถ้าไม่ตั้ง แอปจะสร้างค่าเริ่มต้นให้เองตอนใช้งานครั้งแรก
-- insert into app_kv (key, value) values
--   ('config', '{"adminPin":"1234","staffPin":"0000","categories":["วัตถุดิบ","วัสดุ","อุปกรณ์"]}')
-- on conflict (key) do nothing;
