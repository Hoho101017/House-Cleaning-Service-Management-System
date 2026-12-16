-- Run this in Supabase Dashboard -> SQL Editor (or via `supabase db push`).
-- Matches BUSINESS_EXPENSES in the SRS data dictionary (section 3.5.3).

create table if not exists public.business_expenses (
  expense_id     uuid primary key default gen_random_uuid(),
  entry_method   text not null check (entry_method in ('manual', 'ai_scan')),
  expense_date   date not null,
  expense_type   text not null check (expense_type in (
                   'salary', 'petrol', 'rental', 'water_bill',
                   'electricity_bill', 'transportation_fee', 'team_building')),
  expense_amount numeric(12, 2) not null check (expense_amount > 0),
  receipt_num    text,
  receipt_image  text,                      -- path inside the 'receipts' bucket
  created_by     uuid not null default auth.uid() references auth.users (id),
  created_at     timestamptz not null default now()
);

create index if not exists business_expenses_date_idx
  on public.business_expenses (expense_date desc);

alter table public.business_expenses enable row level security;

-- BR-01: only signed-in users may touch business records.
create policy "expenses_select_authenticated" on public.business_expenses
  for select to authenticated using (true);
create policy "expenses_insert_authenticated" on public.business_expenses
  for insert to authenticated with check (true);

-- ---------- private bucket for receipt images ----------
insert into storage.buckets (id, name, public)
values ('receipts', 'receipts', false)
on conflict (id) do nothing;

create policy "receipts_select_authenticated" on storage.objects
  for select to authenticated using (bucket_id = 'receipts');
create policy "receipts_insert_authenticated" on storage.objects
  for insert to authenticated with check (bucket_id = 'receipts');
create policy "receipts_delete_authenticated" on storage.objects
  for delete to authenticated using (bucket_id = 'receipts');
