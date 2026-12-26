create extension if not exists pgcrypto;
create type public.app_role as enum ('owner','purchaser','staff');
create type public.transaction_type as enum ('in','out','waste','adjustment','return');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null default '',
 role public.app_role not null default 'staff',
 created_at timestamptz not null default now()
);
create table public.products (
 id uuid primary key default gen_random_uuid(),
 code text unique not null,
 name text not null,
 category text not null default '未分类',
 unit text not null,
 is_active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.inventory_transactions (
 id uuid primary key default gen_random_uuid(),
 product_id uuid not null references public.products(id),
 type public.transaction_type not null,
 quantity numeric(14,4) not null check(quantity > 0),
 note text,
 created_by uuid not null references auth.users(id),
 created_at timestamptz not null default now()
);
create table public.stocktakes (
 id uuid primary key default gen_random_uuid(),
 status text not null default 'pending' check(status in ('pending','approved','rejected')),
 note text,
 created_by uuid not null references auth.users(id),
 reviewed_by uuid references auth.users(id),
 created_at timestamptz not null default now(),
 reviewed_at timestamptz
);
create table public.stocktake_lines (
 id uuid primary key default gen_random_uuid(),
 stocktake_id uuid not null references public.stocktakes(id) on delete cascade,
 product_id uuid not null references public.products(id),
 system_quantity numeric(14,4) not null,
 counted_quantity numeric(14,4) not null check(counted_quantity >= 0),
 unique(stocktake_id,product_id)
);
create or replace function public.current_role() returns public.app_role language sql stable security definer set search_path=public as $$
 select role from public.profiles where id=auth.uid()
$$;
create or replace function public.stock_balance(p_id uuid) returns numeric language sql stable as $$
 select coalesce(sum(case when type in ('out','waste') then -quantity else quantity end),0)
 from public.inventory_transactions where product_id=p_id
$$;
alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.inventory_transactions enable row level security;
alter table public.stocktakes enable row level security;
alter table public.stocktake_lines enable row level security;
create policy "profiles read authenticated" on public.profiles for select to authenticated using (true);
create policy "owner manages profiles" on public.profiles for all to authenticated using (public.current_role()='owner') with check (public.current_role()='owner');
create policy "authenticated read products" on public.products for select to authenticated using (true);
create policy "owner manages products" on public.products for all to authenticated using (public.current_role()='owner') with check (public.current_role()='owner');
create policy "authorized insert transactions" on public.inventory_transactions for insert to authenticated with check (created_by=auth.uid() and public.current_role() in ('owner','purchaser','staff'));
create policy "authenticated read transactions" on public.inventory_transactions for select to authenticated using (true);
create policy "owner reads stocktakes" on public.stocktakes for select to authenticated using (public.current_role()='owner' or created_by=auth.uid());
create policy "staff create stocktakes" on public.stocktakes for insert to authenticated with check (created_by=auth.uid());
create policy "owner updates stocktakes" on public.stocktakes for update to authenticated using (public.current_role()='owner') with check (public.current_role()='owner');
create policy "stocktake lines read" on public.stocktake_lines for select to authenticated using (exists(select 1 from public.stocktakes s where s.id=stocktake_id and (s.created_by=auth.uid() or public.current_role()='owner')));
create policy "stocktake lines insert" on public.stocktake_lines for insert to authenticated with check (exists(select 1 from public.stocktakes s where s.id=stocktake_id and s.created_by=auth.uid()));
-- Seed first admin profile manually after creating the first Auth user:
-- insert into public.profiles(id,display_name,role) values ('AUTH-USER-UUID','老板','owner');
