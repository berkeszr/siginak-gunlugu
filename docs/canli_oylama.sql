-- Canlı izleyici oyu (site/live ve site/vote). Supabase > SQL Editor'de bir kez çalıştırılır (tekrar çalıştırmak zararsız).
-- Mevcut tablolara dokunmaz.
--
-- Oturum açma YOK: Supabase'de anonim giriş ağ (IP) başına saatlik sınıra takılır, sınıfta herkes aynı Wi-Fi'da olur.
-- Bunun yerine her telefon kendi rastgele kimliğini saklar. Tarayıcı verisini silen biri yeniden oy verebilir (sınıf demosu için kabul edildi).
create table if not exists public.live_shows (
  code       text primary key,
  secret     uuid not null default gen_random_uuid(),
  round      int not null default 0,
  day_no     smallint not null default 0 check (day_no between 0 and 20),
  alt        boolean not null default false, -- Gün 17'de B seçeneğinin ikinci metni
  is_open    boolean not null default false,
  winner     text check (winner in ('A', 'B')),
  created_at timestamptz not null default now()
);
create table if not exists public.live_votes (
  code       text not null references public.live_shows (code) on delete cascade,
  round      int not null,
  voter      uuid not null,
  option_key text not null check (option_key in ('A', 'B')),
  primary key (code, round, voter)
);

-- Tablolara doğrudan erişim yok; yalnızca aşağıdaki fonksiyonlar okur ve yazar.
alter table public.live_shows enable row level security;
alter table public.live_votes enable row level security;
revoke all on public.live_shows, public.live_votes from anon, authenticated;

-- Herkes: gösterinin durumu ve bu turun oyları. Kod yoksa null.
create or replace function public.live_state(p_code text)
returns json language sql stable security definer set search_path = '' as $$
  select json_build_object(
    'round', s.round, 'day', s.day_no, 'alt', s.alt, 'open', s.is_open, 'winner', s.winner,
    'A', (select count(*) from public.live_votes v where v.code = s.code and v.round = s.round and v.option_key = 'A'),
    'B', (select count(*) from public.live_votes v where v.code = s.code and v.round = s.round and v.option_key = 'B'))
  from public.live_shows s where s.code = upper(p_code);
$$;

-- Sunan: yeni gösteri. Karışan harfler (0/O, 1/I/L) kullanılmaz.
create or replace function public.live_start()
returns json language plpgsql volatile security definer set search_path = '' as $$
declare
  abc constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  c text;
  s uuid;
begin
  delete from public.live_shows where created_at < now() - interval '2 days';
  if (select count(*) from public.live_shows where created_at > now() - interval '1 hour') >= 200 then
    raise exception 'too many shows';
  end if;
  loop
    select string_agg(substr(abc, 1 + floor(random() * length(abc))::int, 1), '') into c from generate_series(1, 4);
    insert into public.live_shows (code) values (c) on conflict do nothing returning secret into s;
    exit when s is not null;
  end loop;
  return json_build_object('code', c, 'secret', s);
end $$;

-- Sunan: yeni oylama turu açar.
create or replace function public.live_open(p_code text, p_secret uuid, p_day int, p_alt boolean default false)
returns json language plpgsql volatile security definer set search_path = '' as $$
begin
  update public.live_shows set round = round + 1, day_no = p_day, alt = p_alt, is_open = true, winner = null
   where code = p_code and secret = p_secret;
  if not found then raise exception 'not the host'; end if;
  return public.live_state(p_code);
end $$;

-- Sunan: oylamayı kapatır. Kazananı sunucu sayar. Eşitlikte ya da hiç oy yokken açık kalır ("tie": true);
-- sunan p_pick ile elle karar verebilir.
create or replace function public.live_close(p_code text, p_secret uuid, p_pick text default null)
returns json language plpgsql volatile security definer set search_path = '' as $$
declare
  r int;
  a int;
  b int;
  w text;
begin
  select round into r from public.live_shows where code = p_code and secret = p_secret for update;
  if not found then raise exception 'not the host'; end if;
  select count(*) filter (where option_key = 'A'), count(*) filter (where option_key = 'B')
    into a, b from public.live_votes where code = p_code and round = r;
  w := coalesce(p_pick, case when a > b then 'A' when b > a then 'B' end);
  if w is null then return json_build_object('tie', true, 'A', a, 'B', b); end if;
  update public.live_shows set is_open = false, winner = w where code = p_code;
  return public.live_state(p_code);
end $$;

-- İzleyici: oy. Tur açıkken fikrini değiştirebilir, son oyu sayılır. Tur kapandıysa "ok": false.
create or replace function public.live_vote(p_code text, p_round int, p_voter uuid, p_key text)
returns json language plpgsql volatile security definer set search_path = '' as $$
declare
  c text := upper(p_code);
begin
  -- for share: sunan tam o anda kapatıyorsa oy ya sayıma girer ya da reddedilir, arada kalmaz.
  perform 1 from public.live_shows where code = c and round = p_round and is_open for share;
  if not found then return json_build_object('ok', false); end if;
  if (select count(*) from public.live_votes where code = c and round = p_round) >= 2000 then
    return json_build_object('ok', false);
  end if;
  insert into public.live_votes (code, round, voter, option_key) values (c, p_round, p_voter, p_key)
  on conflict (code, round, voter) do update set option_key = excluded.option_key;
  return json_build_object('ok', true);
end $$;

revoke all on function public.live_state(text), public.live_start(), public.live_open(text, uuid, int, boolean),
  public.live_close(text, uuid, text), public.live_vote(text, int, uuid, text) from public;
grant execute on function public.live_state(text), public.live_start(), public.live_open(text, uuid, int, boolean),
  public.live_close(text, uuid, text), public.live_vote(text, int, uuid, text) to anon, authenticated;
notify pgrst, 'reload schema';
