-- 강의 자료 공유 앱: Supabase SQL Editor에 전체를 붙여넣고 Run 하세요.
-- 여러 번 실행해도 안전합니다.

-- 1) 테이블 -------------------------------------------------------------
create table if not exists public.rooms (
  id          uuid primary key default gen_random_uuid(),
  slug        text not null unique check (char_length(slug) >= 12),
  title       text not null,
  is_open     boolean not null default true,
  owner       uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now()
);

create table if not exists public.items (
  id          uuid primary key default gen_random_uuid(),
  room_id     uuid not null references public.rooms(id) on delete cascade,
  kind        text not null check (kind in ('text', 'file')),
  title       text,
  body        text,
  file_path   text,
  file_name   text,
  mime        text,
  size        bigint,
  owner       uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now()
);

create index if not exists items_room_idx on public.items(room_id, created_at);

-- 2) 보안 규칙 (RLS) ----------------------------------------------------
-- 강사(로그인 사용자)는 자기 방과 자료만 읽기/쓰기 가능.
-- 학생(로그인 안 함)은 테이블에 직접 접근 불가, 아래 get_room() 함수로만 열린 방을 조회.
alter table public.rooms enable row level security;
alter table public.items enable row level security;

drop policy if exists rooms_owner_all on public.rooms;
create policy rooms_owner_all on public.rooms
  for all to authenticated
  using (owner = auth.uid()) with check (owner = auth.uid());

drop policy if exists items_owner_all on public.items;
create policy items_owner_all on public.items
  for all to authenticated
  using (owner = auth.uid())
  with check (
    owner = auth.uid()
    and exists (select 1 from public.rooms r where r.id = room_id and r.owner = auth.uid())
  );

-- 2-1) 테이블 권한 (2026년부터 Supabase는 새 테이블을 API에 자동으로 열어 주지 않습니다)
-- 강사(로그인한 사용자)만 테이블을 다룰 수 있고, 어떤 행을 다룰지는 위 RLS 규칙이 정합니다.
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.rooms, public.items to authenticated;

-- 3) 학생용 조회 함수: QR 주소의 slug를 알아야만 조회 가능 -----------------
create or replace function public.get_room(p_slug text)
returns json
language sql
stable
security definer
set search_path = public
as $$
  select case
    when r.id is null then json_build_object('status', 'not_found')
    when not r.is_open then json_build_object('status', 'closed', 'title', r.title)
    else json_build_object(
      'status', 'open',
      'title', r.title,
      'items', coalesce((
        select json_agg(json_build_object(
          'id', i.id, 'kind', i.kind, 'title', i.title, 'body', i.body,
          'file_path', i.file_path, 'file_name', i.file_name,
          'mime', i.mime, 'size', i.size, 'created_at', i.created_at
        ) order by i.created_at desc)
        from public.items i where i.room_id = r.id
      ), '[]'::json)
    )
  end
  from (select 1) dummy
  left join public.rooms r on r.slug = p_slug;
$$;

revoke all on function public.get_room(text) from public;
grant execute on function public.get_room(text) to anon, authenticated;

-- 4) 파일 저장소 --------------------------------------------------------
-- 공개 버킷이지만 파일 경로가 무작위라 주소를 모르면 접근 불가.
-- 학생은 목록 조회 권한이 없어 다른 파일을 찾아볼 수 없음.
insert into storage.buckets (id, name, public, file_size_limit)
values ('materials', 'materials', true, 20971520)  -- 20MB
on conflict (id) do update set public = true, file_size_limit = 20971520;

drop policy if exists materials_owner_insert on storage.objects;
create policy materials_owner_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'materials' and owner_id = (auth.uid())::text);

drop policy if exists materials_owner_select on storage.objects;
create policy materials_owner_select on storage.objects
  for select to authenticated
  using (bucket_id = 'materials' and owner_id = (auth.uid())::text);

drop policy if exists materials_owner_delete on storage.objects;
create policy materials_owner_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'materials' and owner_id = (auth.uid())::text);
