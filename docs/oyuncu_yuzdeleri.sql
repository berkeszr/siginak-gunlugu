-- "Diğer oyuncular ne seçti" yüzdeleri. Supabase > SQL Editor'de bir kez çalıştırılır (tekrar çalıştırmak zararsız).
-- Mevcut tablolara dokunmaz.
create table if not exists public.story_choices (
  user_id    uuid not null references auth.users (id) on delete cascade,
  day_no     smallint not null check (day_no between 1 and 20),
  option_key text not null check (option_key in ('A', 'B')),
  created_at timestamptz not null default now(),
  primary key (user_id, day_no)
);
create index if not exists story_choices_day on public.story_choices (day_no, option_key);

-- Tabloya doğrudan erişim yok; yalnızca aşağıdaki fonksiyon yazar ve toplamı döndürür.
alter table public.story_choices enable row level security;
revoke all on public.story_choices from anon, authenticated;

create or replace function public.vote_story(p_day int, p_key text)
returns json
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in';
  end if;
  -- Oyuncunun o gün için ilk seçimi sayılır.
  insert into public.story_choices (user_id, day_no, option_key)
  values (auth.uid(), p_day, p_key)
  on conflict (user_id, day_no) do nothing;
  return (
    select json_build_object(
      'A', count(*) filter (where option_key = 'A'),
      'B', count(*) filter (where option_key = 'B'))
    from public.story_choices where day_no = p_day
  );
end $$;

revoke all on function public.vote_story(int, text) from public, anon;
grant execute on function public.vote_story(int, text) to authenticated;
notify pgrst, 'reload schema';
