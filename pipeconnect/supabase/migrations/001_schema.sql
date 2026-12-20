-- PipeConnect schema. Money is integer paise. Nothing is hard-deleted.
create table profiles (
  id uuid primary key references auth.users on delete cascade,
  role text not null default 'vendor' check (role in ('admin','vendor')),
  login_id text unique, name text not null, phone text, address text,
  approved boolean not null default false,       -- admin approves vendor
  face_verified boolean not null default false,  -- admin approves selfie
  face_path text,                                -- Supabase Storage path of the selfie
  created_at timestamptz not null default now()
);
create table shop_settings (
  id int primary key default 1 check (id = 1),
  name text, phone text, upi_id text
);
create table products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null check (category in
    ('UPVC','CPVC','SWR','TAP_FITTING','AGRICULTURE','ELECTRICAL','SINK','NON_AGRICULTURE')),
  size text, hsn_code text,
  mrp_paise bigint not null check (mrp_paise >= 0),
  discount_percent numeric not null default 0,
  gst_percent numeric not null default 18,
  stock int not null default 0 check (stock >= 0),
  dispatch_info text, active boolean not null default true
);
create table orders (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references profiles,
  status text not null default 'placed' check (status in ('placed','confirmed','dispatched','delivered','cancelled')),
  total_paise bigint not null,
  payment_status text not null default 'unpaid' check (payment_status in ('unpaid','submitted','paid')),
  created_at timestamptz not null default now()
);
create table order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders, product_id uuid not null references products,
  qty int not null check (qty > 0), unit_price_paise bigint not null
);
create table order_events (
  id bigserial primary key, order_id uuid not null references orders,
  actor uuid references profiles, event text not null, created_at timestamptz not null default now()
);
create table payments (            -- payment history / ledger
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders, vendor_id uuid not null references profiles,
  amount_paise bigint not null, upi_reference text not null,
  status text not null default 'submitted' check (status in ('submitted','confirmed','rejected')),
  created_at timestamptz not null default now()
);
create table stock_requests (      -- "notify me" when out of stock
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references profiles, product_id uuid not null references products,
  expected_date date, created_at timestamptz not null default now()
);
create table notices (id uuid primary key default gen_random_uuid(), title text not null, body text, created_at timestamptz not null default now());
create table messages (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references profiles, sender text not null check (sender in ('admin','vendor')),
  body text, product_id uuid references products, qty int, created_at timestamptz not null default now()
);
create table agent_log (           -- everything the AI agent suggests or does
  id bigserial primary key, kind text not null, order_id uuid, detail jsonb, created_at timestamptz not null default now()
);
