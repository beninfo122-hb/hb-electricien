-- HB Électricien Services: جداول Supabase مع حماية RLS
-- شغّله مرة واحدة من: Supabase > SQL Editor > New query > Run

-- 1) جدول البيانات (الإعدادات، الأعمال، العروض، الحضور...)
create table if not exists public.app_docs (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id         text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

-- 2) جدول النسخ الاحتياطية اليومية
create table if not exists public.app_backups (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id         text not null,
  created_at timestamptz not null default now(),
  q          int  default 0,
  w          int  default 0,
  data       jsonb not null,
  primary key (user_id, id)
);

-- 3) تفعيل حماية الصفوف: كل مستخدم يصل إلى صفوفه فقط
alter table public.app_docs    enable row level security;
alter table public.app_backups enable row level security;

drop policy if exists "docs_select_own"   on public.app_docs;
drop policy if exists "docs_insert_own"   on public.app_docs;
drop policy if exists "docs_update_own"   on public.app_docs;
drop policy if exists "docs_delete_own"   on public.app_docs;
create policy "docs_select_own" on public.app_docs for select to authenticated using (user_id = (select auth.uid()));
create policy "docs_insert_own" on public.app_docs for insert to authenticated with check (user_id = (select auth.uid()));
create policy "docs_update_own" on public.app_docs for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "docs_delete_own" on public.app_docs for delete to authenticated using (user_id = (select auth.uid()));

drop policy if exists "bk_select_own" on public.app_backups;
drop policy if exists "bk_insert_own" on public.app_backups;
drop policy if exists "bk_update_own" on public.app_backups;
drop policy if exists "bk_delete_own" on public.app_backups;
create policy "bk_select_own" on public.app_backups for select to authenticated using (user_id = (select auth.uid()));
create policy "bk_insert_own" on public.app_backups for insert to authenticated with check (user_id = (select auth.uid()));
create policy "bk_update_own" on public.app_backups for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "bk_delete_own" on public.app_backups for delete to authenticated using (user_id = (select auth.uid()));

-- 4) صلاحيات الجداول للمستخدمين المسجلين فقط (لا وصول للزوار)
revoke all on public.app_docs, public.app_backups from anon;
grant select, insert, update, delete on public.app_docs, public.app_backups to authenticated;

-- 5) المزامنة الفورية بين الأجهزة
do $$
begin
  alter publication supabase_realtime add table public.app_docs;
exception when duplicate_object then null;
end $$;
