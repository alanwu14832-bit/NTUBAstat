-- 2026-12-07 球員自己改自己的照片。到 Supabase → SQL Editor 貼上執行一次（重複執行也安全；校隊、霸龍的 Supabase 專案各執行一次。
-- 系隊不用：那裡的球員照片維持只有管理者能改）。要先執行過 2026-12-04_member_player.sql 和 2026-12-05_player_photos.sql。
--
-- 球員卡照片原本只有管理者能放。執行後，登入的球員也能放、改、拿掉「自己」那張卡的照片，別人的不行。
-- 「自己」是誰，跟球員頁一打開就是自己的頁面用同一套規則：管理者在「帳號管理」選的對應球員（要在球員名單上），
-- 沒選時看帳號的備註：備註裡寫到的球員名字（多個時取最長的，同樣長就不算），再不然是備註裡的背號「#18」（只有一位穿這號才算）。
-- 照片檔放在 player-photos 裡這個帳號自己的資料夾（u/<帳號 id>/…），球員只能放進、拿掉自己資料夾的檔案。
-- 沒執行前網站照常運作：球員看不到「照片」按鈕，只有管理者能改。

create or replace function my_photo_player() returns text
language plpgsql stable security definer set search_path = public as $$
declare
  e record;
  v text;
  n int;
  num text;
begin
  if auth.uid() is null then return null; end if;
  select player, note into e from editors where user_id = auth.uid();
  if not found then return null; end if;
  -- the admin's pick, when it is on the roster
  v := nullif(trim(coalesce(e.player, '')), '');
  if v is not null and exists (select 1 from players where name = v) then return v; end if;
  if nullif(trim(coalesce(e.note, '')), '') is null then return null; end if;
  -- a roster name written in the note: the longest one, when only one is that long
  select count(distinct name), min(name) into n, v from players
  where length(name) >= 2 and strpos(e.note, name) > 0
    and length(name) = (select max(length(name)) from players where length(name) >= 2 and strpos(e.note, name) > 0);
  if n = 1 then return v; end if;
  if n > 1 then return null; end if;
  -- a jersey number 「#18」 that one player wears
  num := substring(e.note from '#\s*(\d{1,3})(?!\d)');
  if num is null then return null; end if;
  select count(*), min(name) into n, v from players where trim(coalesce(number, '')) = num;
  if n = 1 then return v; end if;
  return null;
end $$;

-- may this account write this player's photos: an admin any player's, an account its own player's
create or replace function can_edit_player_photo(p text) returns boolean
language sql stable security definer set search_path = public as $$
  select is_admin() or (p is not null and p = my_photo_player())
$$;

revoke all on function my_photo_player() from public, anon;
revoke all on function can_edit_player_photo(text) from public, anon;
grant execute on function my_photo_player() to authenticated;
grant execute on function can_edit_player_photo(text) to authenticated;

drop policy if exists "admins write" on player_photos;
drop policy if exists "admins or the player write" on player_photos;
create policy "admins or the player write" on player_photos for all to authenticated
  using (can_edit_player_photo(player)) with check (can_edit_player_photo(player));

-- the files: an admin anywhere in the bucket, a player in his account's own folder u/<id>/ (skipped where there is no
-- storage schema, as in the permission test's plain Postgres)
do $$
begin
  if exists (select 1 from pg_namespace where nspname = 'storage') then
    execute 'drop policy if exists "player photos admin read" on storage.objects';
    execute 'create policy "player photos admin read" on storage.objects for select to authenticated using (bucket_id = ''player-photos'' and (public.is_admin() or ((storage.foldername(name))[1] = ''u'' and (storage.foldername(name))[2] = auth.uid()::text)))';
    execute 'drop policy if exists "player photos admin add" on storage.objects';
    execute 'create policy "player photos admin add" on storage.objects for insert to authenticated with check (bucket_id = ''player-photos'' and (public.is_admin() or ((storage.foldername(name))[1] = ''u'' and (storage.foldername(name))[2] = auth.uid()::text and public.my_photo_player() is not null)))';
    execute 'drop policy if exists "player photos admin remove" on storage.objects';
    execute 'create policy "player photos admin remove" on storage.objects for delete to authenticated using (bucket_id = ''player-photos'' and (public.is_admin() or ((storage.foldername(name))[1] = ''u'' and (storage.foldername(name))[2] = auth.uid()::text)))';
  end if;
end $$;

notify pgrst, 'reload schema';
