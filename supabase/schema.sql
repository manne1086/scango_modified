-- ScanGo database schema for Supabase.
-- Run this once in the Supabase dashboard: SQL Editor -> New query -> paste -> Run.
-- The tables and columns match what the app code queries:
--   src/services/product.service.ts, src/services/ai.service.ts,
--   src/services/api.ts, scango-guard/services/apiService.ts
-- The seed data matches the local mock in data/sqlDb.ts.

-- ---------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------

create table if not exists public.product_master (
  id         text primary key,
  barcode    text not null unique,
  name       text not null,
  brand      text,
  category   text,
  weight     text,
  base_mrp   numeric(10,2) not null,
  image_url  text
);

create table if not exists public.store_inventory (
  store_id       text not null,
  barcode        text not null references public.product_master(barcode) on delete cascade,
  store_price    numeric(10,2) not null,
  store_discount numeric(5,2) not null default 0,
  in_stock       boolean not null default true,
  aisle          text,
  rack           text,
  shelf          text,
  primary key (store_id, barcode)
);

create table if not exists public.receipts (
  id             bigint generated always as identity primary key,
  receipt_number text not null unique,
  store_id       text not null,
  total_amount   numeric(10,2) not null,
  payment_status text not null default 'PENDING'
                 check (payment_status in ('PENDING', 'PAID', 'VERIFIED')),
  items_json     jsonb,
  created_at     timestamptz not null default now()
);

create table if not exists public.employees (
  employee_id text primary key,
  name        text not null,
  password    text not null  -- plain text, as the app compares it directly; demo only
);

-- ---------------------------------------------------------------
-- Row Level Security
-- The app talks to Supabase straight from the browser with the anon key,
-- so the anon role needs these permissions. They are demo-grade:
-- anyone with the anon key can read and update receipts and read employees.
-- ---------------------------------------------------------------

alter table public.product_master  enable row level security;
alter table public.store_inventory enable row level security;
alter table public.receipts        enable row level security;
alter table public.employees       enable row level security;

drop policy if exists "public read products" on public.product_master;
create policy "public read products" on public.product_master
  for select to anon, authenticated using (true);

drop policy if exists "public read inventory" on public.store_inventory;
create policy "public read inventory" on public.store_inventory
  for select to anon, authenticated using (true);

drop policy if exists "public read receipts" on public.receipts;
create policy "public read receipts" on public.receipts
  for select to anon, authenticated using (true);

drop policy if exists "public insert receipts" on public.receipts;
create policy "public insert receipts" on public.receipts
  for insert to anon, authenticated with check (true);

drop policy if exists "public update receipts" on public.receipts;
create policy "public update receipts" on public.receipts
  for update to anon, authenticated using (true) with check (true);

drop policy if exists "public read employees" on public.employees;
create policy "public read employees" on public.employees
  for select to anon, authenticated using (true);

-- ---------------------------------------------------------------
-- Seed data (same as data/sqlDb.ts)
-- ---------------------------------------------------------------

insert into public.product_master (id, barcode, name, brand, weight, base_mrp, category, image_url) values
  ('prod-001', '8901088136945', 'Tata Salt Vacuum Evaporated',       'Tata Consumer Products', '1kg',   28,  'Staples',       'https://images.unsplash.com/photo-1518110903427-0ac99672692e?auto=format&fit=crop&w=200&h=200'),
  ('prod-002', '8901296038567', 'Bru Instant Coffee Powder',         'Hindustan Unilever',     '100g',  245, 'Beverages',     'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?auto=format&fit=crop&w=200&h=200'),
  ('prod-003', '8904256023283', 'Dabur Red Ayurvedic Paste',         'Dabur India',            '200g',  125, 'Personal Care', 'https://images.unsplash.com/photo-1559591937-e68214c549b2?auto=format&fit=crop&w=200&h=200'),
  ('prod-004', '9556781001107', 'Maggi 2-Minute Masala Noodles',     'Nestle',                 '70g',   14,  'Instant Food',  'https://images.unsplash.com/photo-1612927335702-582178379c2e?auto=format&fit=crop&w=200&h=200'),
  ('prod-005', '8902519002983', 'Parle-G Glucose Biscuits',          'Parle Products',         '800g',  90,  'Biscuits',      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=200&h=200'),
  ('prod-006', '8901725013745', 'Lizol Disinfectant Surface Cleaner', 'Reckitt Benckiser',     '500ml', 115, 'Household',     'https://images.unsplash.com/photo-1584622781564-1d9876a13d00?auto=format&fit=crop&w=200&h=200')
on conflict (id) do nothing;

insert into public.store_inventory (store_id, barcode, store_price, store_discount, in_stock, aisle, rack, shelf) values
  -- store-001: Malad West (standard pricing)
  ('store-001', '8901088136945', 25,  10, true, '1', 'A', '1'),
  ('store-001', '8901296038567', 208, 15, true, '2', 'B', '2'),
  ('store-001', '8904256023283', 110, 12, true, '3', 'C', '3'),
  ('store-001', '9556781001107', 13,  7,  true, '4', 'D', '4'),
  ('store-001', '8902519002983', 85,  5,  true, '5', 'E', '5'),
  ('store-001', '8901725013745', 105, 8,  true, '6', 'F', '6'),
  -- store-002: Powai (premium pricing)
  ('store-002', '8901088136945', 30,  0,  true, '1', 'A', '1'),
  ('store-002', '8901296038567', 240, 2,  true, '2', 'B', '2'),
  ('store-002', '8904256023283', 125, 0,  true, '3', 'C', '3'),
  ('store-002', '9556781001107', 14,  0,  true, '4', 'D', '4'),
  ('store-002', '8902519002983', 90,  0,  true, '5', 'E', '5'),
  ('store-002', '8901725013745', 115, 0,  true, '6', 'F', '6'),
  -- store-003: Thane (wholesale pricing)
  ('store-003', '8901088136945', 22,  20, true, '1', 'A', '1'),
  ('store-003', '8901296038567', 190, 22, true, '2', 'B', '2'),
  ('store-003', '8904256023283', 100, 20, true, '3', 'C', '3'),
  ('store-003', '9556781001107', 12,  14, true, '4', 'D', '4'),
  ('store-003', '8902519002983', 80,  11, true, '5', 'E', '5'),
  ('store-003', '8901725013745', 95,  17, true, '6', 'F', '6')
on conflict (store_id, barcode) do nothing;

insert into public.employees (employee_id, name, password) values
  ('admin', 'Demo Employee', '1234')
on conflict (employee_id) do nothing;
