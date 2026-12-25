-- "Diğer oyuncular ne seçti" yüzdeleri. Supabase > SQL Editor'de bir kez çalıştırılır (tekrar çalıştırmak zararsız).
-- Mevcut tablolara dokunmaz.
-- Oturum açma YOK: anonim giriş ağ (IP) başına saatlik sınıra takılır, sınıfta herkes aynı Wi-Fi'da olur.
-- Her cihaz kendi rastgele kimliğini saklar (tarayıcı verisini silen biri yeniden sayılabilir).
create table if not exists public.story_votes (
  voter      uuid not null,
  day_no     smallint not null check (day_no between 1 and 20),
  option_key text not null check (option_key in ('A', 'B')),
  created_at timestamptz not null default now(),
  primary key (voter, day_no)
);
create index if not exists story_votes_day on public.story_votes (day_no, option_key);

-- Tabloya doğrudan erişim yok; yalnızca aşağıdaki fonksiyon yazar ve toplamı döndürür.
alter table public.story_votes enable row level security;
revoke all on public.story_votes from anon, authenticated;

create or replace function public.story_vote(p_day int, p_key text, p_voter uuid)
returns json
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Cihazın o gün için ilk seçimi sayılır.
  insert into public.story_votes (voter, day_no, option_key)
  values (p_voter, p_day, p_key)
  on conflict (voter, day_no) do nothing;
  return (
    select json_build_object(
      'A', count(*) filter (where option_key = 'A'),
      'B', count(*) filter (where option_key = 'B'))
    from public.story_votes where day_no = p_day
  );
end $$;

revoke all on function public.story_vote(int, text, uuid) from public;
grant execute on function public.story_vote(int, text, uuid) to anon, authenticated;
notify pgrst, 'reload schema';
