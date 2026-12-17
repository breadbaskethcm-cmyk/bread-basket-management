-- BREAD BASKET OMS: initial relational schema (Supabase / PostgreSQL)
create extension if not exists pgcrypto;

create type order_channel as enum ('grabfood','shopeefood','delivery_k','facebook','instagram','zalo','phone','walk_in');
create type order_status as enum ('new','confirmed','preparing','packed','awaiting_delivery','in_delivery','completed','cancelled');
create type delivery_provider as enum ('green_sm','grab','pickup','other');

create table if not exists orders (
  id uuid primary key default gen_random_uuid(),
  order_number text unique not null,
  channel order_channel not null,
  status order_status not null default 'new',
  customer_name text not null,
  customer_phone text,
  delivery_address text,
  product_subtotal numeric(14,0) not null default 0 check (product_subtotal >= 0),
  discount_amount numeric(14,0) not null default 0 check (discount_amount >= 0),
  promotion_code text,
  promotion_note text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists deliveries (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders(id) on delete cascade,
  provider delivery_provider not null default 'green_sm',
  actual_delivery_fee numeric(14,0) not null default 0 check (actual_delivery_fee >= 0),
  customer_delivery_fee numeric(14,0) not null default 0 check (customer_delivery_fee >= 0),
  driver_name text,
  driver_phone text,
  provider_reference text,
  requested_at timestamptz,
  assigned_at timestamptz,
  picked_up_at timestamptz,
  delivered_at timestamptz,
  delivery_status text not null default 'not_requested',
  failure_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Positive: store subsidy. Negative: customer charge exceeds actual provider fee.
  store_delivery_burden numeric(14,0) generated always as
    (actual_delivery_fee - customer_delivery_fee) stored
);

create table if not exists order_status_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders(id) on delete cascade,
  old_status order_status,
  new_status order_status not null,
  changed_by uuid,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists delivery_fee_rules (
  id uuid primary key default gen_random_uuid(),
  rule_name text not null,
  min_order_amount numeric(14,0) not null default 0,
  max_order_amount numeric(14,0),
  promotion_code text,
  customer_delivery_fee numeric(14,0) not null default 0,
  provider delivery_provider,
  active boolean not null default true,
  valid_from timestamptz,
  valid_until timestamptz,
  created_at timestamptz not null default now(),
  check (max_order_amount is null or max_order_amount >= min_order_amount),
  check (customer_delivery_fee >= 0)
);

create index if not exists idx_orders_created_at on orders(created_at desc);
create index if not exists idx_orders_status on orders(status);
create index if not exists idx_orders_channel on orders(channel);
create index if not exists idx_deliveries_order_id on deliveries(order_id);
create index if not exists idx_delivery_fee_rules_active on delivery_fee_rules(active, min_order_amount);

-- Production rollout must add Supabase Auth-based RLS policies before real customer data is entered.
