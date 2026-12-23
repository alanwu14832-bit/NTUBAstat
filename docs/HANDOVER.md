# 維護與交接

平常不用管：網站、資料庫、備份都會自己運作。要改功能或出問題時看這份。

## 帳號一覽

| 東西 | 在哪 | 帳號 |
|---|---|---|
| 程式碼 | GitHub `ntubastat` repo | 維護者（交接時轉給校隊） |
| 資料庫 | supabase.com | 校隊共用 Gmail |
| 網站、網址 | dash.cloudflare.com | 校隊共用 Gmail |
| 帳號（球員、紀錄員、管理者） | 網站「帳號管理」頁 | 管理者 |

## 改功能（用 Claude）

1. 在 Claude（Claude Code）開一個新對話，選這個 repo
2. 用中文說要改什麼，例如「比賽頁加一欄對手先發投手」
3. Claude 改好、跑完測試，推到 `claude/` 開頭的分支
4. GitHub 的「測試通過就自動上線」會合併進 `main`，Cloudflare 約兩分鐘後更新網站

測試沒過就不會上線，網站維持原樣；請 Claude 看 Actions 的錯誤再修。除了網站本身的測試，還會在一個空的資料庫檢查權限（「資料庫權限測試」：沒登入、一般帳號、球員、紀錄員、管理者、快速登入各自能做什麼）。

### 改到資料庫時

Claude 會在 `supabase/migrations/` 多一個檔案並告訴你。到 Supabase → **SQL Editor** 貼上那個檔案執行一次。執行前網站照常可用，只是新功能的資料存不進雲端（網站會提示）。

- `supabase/migrations/2026-10-14_record_fields.sql`：**比賽結束時間、對方投手**。在 `games` 加 `end_time`（結束時間；開賽時間沿用 `time`，比賽時間由兩者算出），在 `batting_pa` 加 `opp_pitcher`（對方投手姓名，選填）、`opp_hand`（L 左投／R 右投），並把 `save_games()` 更新成也存結束時間。沒執行時網站照常運作：結束時間和對方投手只是不會存進雲端，紀錄比賽頁不會問對方投手、會在上方提醒，存檔時也會提醒。重複執行也安全。**系隊、校隊兩個 Supabase 專案都要各執行一次**：Supabase → 選專案 → 左側「SQL Editor」→「New query」→ 貼上整個檔案 →「Run」。
- `supabase/migrations/2026-10-15_opp_runner.sql`：**對方代跑、對方失誤、對方打點**（讓紀錄對方打擊和我隊一樣完整）。加三個欄位：`pitching_pa.runner`（對方代跑的姓名或背號，選填，最多 40 字，記在那位跑者上壘的那一列）、`batting_pa.errors`（我隊打擊時對方守備員的失誤守位，每次一個，`?` 是不知道是誰，最多 20 個）、`pitching_pa.rbi`（對方打者的打點，0–4，預設 0）；`save_games()` 也換成同一版（投球紀錄沒帶打點時當 0，2026-10-13、2026-10-14 檔案裡的是同一版）。沒執行時網站照常運作：紀錄時一樣可以記，只是這三樣不會存進雲端，存檔時會提醒。重複執行也安全。**系隊、校隊兩個 Supabase 專案都要各執行一次**：Supabase → 選專案 → 左側「SQL Editor」→「New query」→ 貼上整個檔案 →「Run」。
- `supabase/migrations/2026-10-16_opp_bats.sql`：**對方打者左打／右打**。在 `pitching_pa` 加 `opp_bats`（L 左打／R 右打，不知道就空白），紀錄比賽時對方打擊會問、同一棒這場自動帶入，用來算我隊投手對左打／對右打。`save_games()` 本來就整列照存，不用改。沒執行時網站照常運作：紀錄比賽頁只是不會問對方打者左右打（上方會提醒），匯入的 Excel 有這一欄時存檔會提醒「對方打者左打／右打沒有存進雲端」。重複執行也安全。**系隊、校隊兩個 Supabase 專案都要各執行一次**：Supabase → 選專案 → 左側「SQL Editor」→「New query」→ 貼上整個檔案 →「Run」。
- `supabase/migrations/2026-10-18_prior_pitchers.sql`：**換投時這個打席已投的球算給誰**。在 `pitching_pa` 加 `prior_pitchers`（jsonb，例如 `[{"name":"林昱丞","pitches":3}]`：一個打席投到一半換投時，換下的投手在這個打席已經投的球數，照順序）。換下的投手那幾球算他自己的用球數、好壞球、揮空，不再全算給接手的投手。`save_games()` 本來就整列照存，不用改。沒執行時網站照常運作：紀錄比賽照常記，只是這幾球存進雲端時算給接手的投手（儲存時會提醒）；已經存在雲端的資料不受影響。

### 想要系隊版的新功能

在這個 repo 的 Claude 對話裡說：「把 bafinstat 的某某功能搬過來」，並把 bafinstat 加進對話。

## 帳號與身分（球員、紀錄員、管理者）

身分分四層，每一層包含上一層：**一般人**（不用登入：即時比分、比賽、紀錄簿、相簿、使用指南、數據字典，總覽只看戰績和最近比賽）→ **球員、教練**（全部數據，只能看；「教練」要先執行 `supabase/migrations/2026-11-12_coach_role.sql`）→ **紀錄員**（紀錄、修改、資料匯入、先發陣容）→ **管理者**（帳號管理、網站版本）。練習紀錄不用登入也能用（只存在那台裝置）。資料庫：`supabase/migrations/2026-11-05_roles.sql`。

登入後「球員」頁先開自己的頁面：管理者在「帳號管理」每個帳號的「對應球員」選是誰；沒選時看帳號備註裡的名字或「#背號」自動比對（點別的球員或用連結開別人，照樣看得到）。「對應球員」要先執行 `supabase/migrations/2026-12-04_member_player.sql`，沒執行前只靠備註比對。

- **新增**：管理者到「帳號管理」→ 輸入 email、選身分 → 新增 → 畫面出現一組 **10 碼邀請碼**（只顯示這一次，7 天內有效），私下傳給對方；對方點「登入」（手機、iPad：最下面「更多」→「登入」；電腦：左下角）→「第一次使用」輸入 email、邀請碼並設定密碼。**沒有邀請碼，就算有人先用這個 email 註冊也只看得到公開頁面**
- **整批新增**：同一頁選「整批新增」，一行貼一個 email（後面可以加名字、背號，會變成備註；從試算表整欄貼上也可以）→ 選身分 → 新增。每個人各有一組邀請碼，列在下面的表：「複製訊息」是可以直接傳給那個人的說明，「複製全部」可以貼到試算表。邀請碼只顯示這一次，關掉或重新整理網頁前先複製；沒傳到的人按他的「重發邀請碼」。一次最多 100 個。
- **改身分**：在名單上那個人旁邊的選單改（不能改自己，所以一定留著一位管理者）
- **移除**：同一個地方按移除（不能移除自己），立即失去權限
- **忘記密碼**：
  1. 管理者到 Supabase → **Authentication** → **Users** 找到那個 email → 刪除帳號
  2. 管理者在帳號管理按他的「**重發邀請碼**」，把新的邀請碼傳給他
  3. 對方重新用「第一次使用」輸入 email、新邀請碼並設定新密碼
- **懷疑帳號被盜**：在帳號管理按那個人的「重發邀請碼」（被盜的帳號立刻失去權限），再照上面「忘記密碼」重新啟用；到 Supabase → Table Editor → `audit_log` 查被改了什麼，用每日備份還原。完整說明見 [SECURITY.md](SECURITY.md)

- **邀請碼自動寄信**（選用）：設定一次後，「帳號管理」新增帳號或重發邀請碼時，網站自動把邀請碼寄給對方（勾「新增後自動寄邀請信」，預設開著）。
  設定方式在 docs/SETUP.md 的「邀請碼自動寄信」。換屆時如果換了寄件的 Gmail，到 Supabase → Edge Functions → Secrets 改 `GMAIL_USER`、`GMAIL_APP_PASSWORD`。
- **比賽推播通知**（選用）：設定一次後，球員、家長在「即時比分」按「比賽通知」，比賽開打、得分、終場時手機會跳通知（紀錄員記比賽時自動送出）。
  設定方式在 docs/SETUP.md 的「比賽推播通知」。金鑰在 Supabase → Edge Functions → Secrets 的 `VAPID_PUBLIC_KEY`、`VAPID_PRIVATE_KEY`，換了金鑰每個人要重新開一次通知。

## 備份與還原

- 每天自動備份：GitHub → **Actions** → **每日備份資料** → 點一次執行 → 下方 **Artifacts** 下載
- 也可以隨時在網站「資料匯入」→ **匯出備份（總表格式）**
- 要還原時把備份檔交給 Claude，說「用這份備份把資料寫回資料庫」

## 換屆交接清單

- [ ] 共用 Gmail 的密碼、備用碼交給下一屆；**Gmail 至少每 2 年要登入一次**，否則 Google 會刪除帳號
- [ ] 新成員的 email 加進「帳號管理」並選好身分，畢業的人移除；交接前把下一屆的負責人改成管理者
- [ ] 維護者不再負責時：GitHub repo → **Settings** → 最下方 **Transfer ownership** → 轉給校隊的 GitHub 帳號；之後到 Cloudflare 專案 **Settings** → **Builds** 重新連結 repo
- [ ] 網址到期日：Cloudflare → **Domain Registration** 查看；買 10 年的話第 9 年記得延長

## 故障排除

| 狀況 | 原因與處理 |
|---|---|
| 網站打得開，但沒有任何資料、一直載入中 | 免費資料庫暫停了（連續 7 天沒人讀）。到 Supabase 專案頁按 **Restore**，資料不會不見。之後到 GitHub Actions 確認「讓資料庫保持清醒」是綠勾 |
| 「讓資料庫保持清醒」紅叉 | 多半是 GitHub Variables 沒設或填錯（見 SETUP.md 第 5 步） |
| 紀錄員登入後還是不能紀錄 | email 不在帳號管理名單、拼字不同，或身分是球員；請管理者重新新增或改身分 |
| 「第一次使用」說需要信箱確認 | Supabase 的 **Confirm email** 沒關（見 SETUP.md 第 1 步） |
| 改了程式但網站沒變 | GitHub Actions 的「測試通過就自動上線」失敗，或 Cloudflare 建置失敗（Cloudflare 專案 → **Deployments** 看紀錄） |
| 網址打不開，但 `xxx.workers.dev` 可以 | 網域到期或 DNS 設定被改；到 Cloudflare **Domain Registration** 與 **Custom domains** 檢查 |

## 費用

- Supabase、Cloudflare、GitHub：免費方案就夠
- 網域：.com 約 NT$350／年（建議一次買 10 年）
- 使用量變很大（資料庫 500 MB、每月流量 5 GB）時，Supabase 可隨時升級 Pro（US$25／月），資料不用搬

## 網站版本（看舊版、退回舊版）
- 網站每次上線，GitHub 會自動另外保存一份「只能瀏覽」的副本（`site-archive` 分支，保留最近 30 版）。網站左邊「網站版本」頁列出每一版的日期與更新內容，點「打開這一版」就能看，頁面上方會有黃色提示「你在看舊版網站」。
- 舊版只能瀏覽：不能登入、紀錄或上傳；顯示的是現在的資料。
- 保存需要 GitHub → Settings → Secrets and variables → Actions → **Variables** 有 `VITE_SUPABASE_URL`、`VITE_SUPABASE_ANON_KEY`（和每日備份用的一樣）；沒有的話 Actions 會出現黃色警告「這一版沒有保存」。
- 剛上線的那一版要到下一次更新後才會出現在清單裡（它就是現在的網站）。
- **真的要把網站退回某一版**（不只是看）：
  1. 最快：Cloudflare → Workers & Pages → ntubtstat → **Deployments** → 找到那個時間的版本 → **Rollback**。之後網站再更新時會自動換成新版。
  2. 或請 Claude「把網站退回某日某時那一版」，它會把程式退回並重新上線。

## 照片與比賽影片
- 照片和影片都只存連結，網站不放檔案。照片放攝影師的 Google Drive 資料夾（共用 → 一般存取權「知道連結的使用者：檢視者」），紀錄員到「相簿」頁「新增相簿連結」選那場比賽貼上。相簿頁依杯賽分組，每組可以收合。想讓攝影師或某位隊員自己貼：管理者在「帳號管理」替他的球員／教練帳號勾「可編輯相簿」（要先在 Supabase → SQL Editor 執行 `supabase/migrations/2026-12-05_album_editors.sql`），他就能新增、修改相簿連結，比賽紀錄還是不能改。
- 比賽影片也一樣：整場影片上傳到 YouTube 設成「不公開」（或放 Google Drive 設「知道連結的使用者：檢視者」），紀錄員在比賽頁「照片與影片」按「＋ 比賽影片」貼上；它存在同一張相簿表（標成「比賽影片」），不用改資料庫，網站也不嵌入播放器，點了在新分頁打開。
- 例外：**球員卡照片**（2026-12-05）。管理者在「球員」頁球員卡右上按「照片」，放一張背景照片和一張球員照片（網站會在這台裝置上自動去背，可以再「手動修邊」），調好位置按「儲存」。檔案存在 Supabase 的 Storage（`player-photos`，公開讀取、只有管理者能上傳，一張約 0.2～1 MB，免費方案 1 GB 夠放幾百位球員）。要先在 Supabase → SQL Editor 執行 `supabase/migrations/2026-12-05_player_photos.sql`。
  - 球員也能改**自己**的照片（2026-12-07）：球員用自己的帳號登入、打開自己那張卡，右下角就有「照片」按鈕；別人的卡沒有。「自己」是誰看「帳號管理」裡那個帳號的「對應球員」（沒選時看備註裡的名字或「#背號」，跟球員頁一打開就是自己的頁面同一套）。對不上的話，管理者在帳號管理把對應球員選好就行。要先在 SQL Editor 執行 `supabase/migrations/2026-12-07_player_photo_owner.sql`（沒執行前只有管理者能改）。

## 連結預覽（LINE、FB 貼網址時出現的圖和介紹）
- 在 LINE、Facebook、Messenger、Discord 貼本站任何網址，都會出現同一張預覽圖（`web/public/og.png`，深色記分板底、隊徽、隊名、網址）、標題「NTUBT Stats — 國立臺灣大學棒球隊數據平台」和一句介紹。網站畫面本身沒有任何變化。
- **LINE、FB 會把預覽記住好幾天**：之前貼過的連結不會馬上換新圖。Facebook 可以到「分享偵錯工具」（developers.facebook.com/tools/debug）貼上網址 → 按「再次抓取」；LINE 通常幾天後自己更新。
- **換了隊徽或隊名**：請 Claude「重新產生連結預覽圖」（它會跑 `tools/og/make-og.mjs`，產生新的 `web/public/og.png` 再上線）。
- **總覽頁的球隊照片（開場形象區）**：把照片存成 `hero.jpg`（橫式，約 2000 × 1100，400 KB 以內），放進 `web/public/`（GitHub 網頁 → `web/public` 資料夾 → Add file → Upload files → Commit），或直接把照片傳給 Claude 請它放。手機想用另一張直式的，檔名用 `hero-m.jpg`（約 1100 × 1300）。沒有照片時，開場區會用隊徽和棒球縫線的底圖，網站照常運作。
- **換了網址或買了網域**：照 [SETUP.md](SETUP.md) 第 3 步設 `VITE_TEAM_SITE_URL`。沒設的話預覽圖用 `web/src/config/teamDefaults.ts` 裡的 `siteUrl`（網站目前的網址）。
- 舊版網站（`/v/…`）的預覽也指向正式網站的那張圖，不另外保存。

## 列印（記分表、累計成績表、陣容卡）
- 比賽頁標題列的「列印」→ 傳統記分表（A4 橫式，一隊一頁）；打擊頁、投球頁的「列印」→ 照目前篩選印一頁累計成績表（A4 直式）；先發陣容頁的「列印陣容卡」→ 先發名單（可一張印 2 份，中間虛線裁開）。
- 列印頁上方按「列印／存成 PDF」：列印視窗裡選「另存為 PDF」就能存檔。手機若印成直的，請在列印設定選「橫向」。
- 在 LINE 裡打開網站時，LINE 的瀏覽器可能叫不出列印：先點右上角 ⋯ →「用瀏覽器開啟」，再按列印。
- 深色模式印出來也是白紙黑字；側邊欄、上方列不會印出來。

## 總控台（集中看所有網站的狀況）

維護者另外有一個私人的「總控台」，把每個網站的狀況放在同一頁：網站通不通、跑哪一版、自動上線和備份有沒有成功、
資料庫缺哪些更新、容量用了多少。這個網站只提供兩樣東西給它：

- 網站上的 `version.json`（每次上線自動產生）：這一版是哪個 commit、資料庫應該有哪些更新。裡面沒有祕密。
- 資料庫的「狀況回報」：只回報更新跑了沒、容量，以及比賽、帳號的**數量**，讀不到名單、Email 或比賽內容，
  而且只回答持有權杖的人。

接上的步驟（做一次）：

1. Supabase → **SQL Editor** → **New query** → 貼上 `supabase/migrations/2026-12-11_site_health.sql` 的全部內容 → **Run**。
2. 到總控台的「設定」→ 這個網站的 **產生權杖** → **複製** 那一行 → 回到 SQL Editor 貼上 → **Run**。
3. 總控台「總覽」按 **重新檢查**。

要讓總控台不能再讀：在 SQL Editor 執行 `delete from hub_tokens where true;`。沒接上之前，網站一切照舊。

**每一頁的瀏覽次數**（2026-12-12）：網站每被打開一頁，就在自己的資料庫記一筆「哪一天、哪一頁、幾次」，不記是誰
（沒有帳號、IP 或裝置），總控台的「流量」分頁讀得到。開始記的步驟（做一次）：Supabase → **SQL Editor** → **New query** →
貼上 `supabase/migrations/2026-12-12_page_views.sql` 的全部內容 → **Run**。沒跑之前網站一切照舊，只是不記。

**維護與數據**（2026-12-12，接在上一個之後跑）：再記每個時段的瀏覽次數、網站自己發生的程式錯誤（哪一天、哪一頁、哪種錯誤，
不記是誰），並讓總控台讀到哪幾天有比賽和紀錄完整度（落點、球速、勝敗投有沒有填）。步驟一樣：SQL Editor 貼上
`supabase/migrations/2026-12-12_insights.sql` → **Run**。

## 把 GitHub repo 改成私人（不公開）
1. GitHub → repo → **Settings** → 最下面 **Danger Zone** → **Change repository visibility** → **Make private**。
2. 網站本身（Cloudflare）照常更新，不用改。
3. 「網站版本」要能讀到私人 repo 的舊版：
   - GitHub 右上頭像 → **Settings** → **Developer settings** → **Personal access tokens** → **Fine-grained tokens** → **Generate new token**：
     Repository access 選 **Only select repositories** → 這個 repo；Permissions → Repository permissions → **Contents: Read-only**；到期日選最長，記下到期日。
   - Cloudflare → Workers & Pages → ntubtstat → **Settings** → **Build** → **Variables and secrets** → 新增 `ARCHIVE_TOKEN`（Secret），值貼上那串 token → 重新部署一次。
   - token 到期前重新產生一個換上去（沒換的話網站照常，只是「網站版本」暫時列不出舊版）。
4. 私人 repo 的 GitHub Actions 每月免費 2,000 分鐘：每次上線約 1–2 分鐘，用量在 GitHub → Settings → Billing 看。

