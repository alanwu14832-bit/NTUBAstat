-- 2026-12-05 補：讓帳號管理讀得到「對應球員」欄位
-- 2026-12-04_member_player.sql 新增了 editors.player，但帳號表是逐欄開放讀取的（2026-10-08 起），
-- 漏了開放這一欄，所以帳號管理看不到「對應球員」選單。已經跑過 2026-12-04 的專案再執行這一份（執行一次即可，重跑也沒關係）。
alter table editors add column if not exists player text;
grant select (player) on editors to authenticated;
notify pgrst, 'reload schema';
