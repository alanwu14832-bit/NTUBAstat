# 第一次架設（約 30–60 分鐘）

照順序做完，網站就能用。所有帳號都用**校隊共用 Gmail** 註冊，只有 GitHub repo 在維護者自己的帳號下（交接時再轉給校隊，見 [HANDOVER.md](HANDOVER.md)）。

## 0. 先準備

- 校隊共用 Gmail（復原手機與信箱不要綁個人，備用碼印出來交接用）
- 管理員的 email（第一位紀錄員，之後由他在網站上新增其他人）
- 隊徽：正方形一張、完整 logo 一張（PNG）

## 1. 資料庫（Supabase）

1. 到 [supabase.com](https://supabase.com) 用共用 Gmail 登入 → **New project**
   - Name：`ntubastat`；Region：**Northeast Asia (Tokyo)** 或 **Southeast Asia (Singapore)**
   - Database password：自己產生一組，存在共用 Gmail 的雲端硬碟（平常用不到）
2. 左側 **SQL Editor** → **New query** → 把 `supabase/schema.sql` 全部貼上
   - 把裡面的 `改成管理員的email@gmail.com` 改成管理員的 email（搜尋「改成管理員」）
   - 按 **Run**：下方結果會顯示管理員的 **邀請碼**（10 碼），抄下來，第 7 步會用到（7 天內有效）
3. 左側 **Authentication** → **Sign In / Providers**
   - **Allow new users to sign up**：開啟（紀錄員要自己設定密碼；沒有邀請碼的帳號只能瀏覽，不能寫入）
   - **Email** → **Confirm email**：關閉（免費方案寄信有限制，紀錄員會收不到確認信；安全靠邀請碼，不靠確認信）
   - **Email** → **Minimum password length**：設 **8**
   - **URL Configuration** → Site URL 與 Redirect URLs 只填自己的網址（例如 `https://ntubtstat.mbaw.workers.dev`）
4. 左側 **Project Settings** → **API**（或 **API Keys**），記下兩個值：
   - **Project URL**（`https://xxxx.supabase.co`）
   - **anon public** key（新版介面叫 publishable key，兩者都可以）

## 2. 網站（Cloudflare Workers）

Cloudflare 現在建立網站預設是 Workers（以前叫 Pages），兩者都免費、都允許商業使用；這個 repo 用 Workers（設定在 `web/wrangler.jsonc`）。

1. 到 [dash.cloudflare.com](https://dash.cloudflare.com) 用共用 Gmail 註冊並登入
2. **Workers & Pages** → **Create** → **Import a repository**
   - 授權 GitHub 時用**維護者自己的 GitHub 帳號**登入，只勾選 `ntubastat` 這個 repo
   - Project name 填 `ntubtstat`（要和 `web/wrangler.jsonc` 的 `name` 一樣）
3. 建置設定（建立後也可以在 **Settings** → **Build** → **Build configuration** 修改）：

   | 欄位 | 填 |
   |---|---|
   | Build command | `npm run build` |
   | Deploy command | `npx wrangler deploy` |
   | Root directory（Path） | `web` |
   | Production branch | `main` |

4. **Build variables**（同一頁往下，或 **Settings** → **Build** → **Variables and secrets**；要放在 Build 這一區，網站建置時才讀得到）：

   | 名稱 | 值 |
   |---|---|
   | `VITE_SUPABASE_URL` | 第 1 步的 Project URL |
   | `VITE_SUPABASE_ANON_KEY` | 第 1 步的 anon / publishable key |
   | `NODE_VERSION` | `22` |

   選用：延長賽突破僵局預設從第 10 局起放一、二壘（WBSC 規則）。規則不同時加 `VITE_TEAM_TIEBREAK`：`2` 只放二壘、`123` 滿壘、`off` 不採用；每場在「紀錄比賽」也還能改。

   選用：網站上的「季」（紀錄簿、生涯逐季、逐季戰績、篩選列的年份按鈕）預設是西元年。想改成學年制（8 月到隔年 7 月），加 `VITE_TEAM_SEASON_START`，值填 `8`。

   選用：LINE、FB 貼網址時的連結預覽（圖和一句介紹）：
   - `VITE_TEAM_SITE_URL`：網站的完整網址（`https://` 開頭、結尾不要 `/`）。預設是 `web/src/config/teamDefaults.ts` 的 `siteUrl`（網站目前的網址），換網址或買了網域才要設。
   - `VITE_TEAM_OG_IMAGE`：預覽圖（1200×630），預設 `web/public/og.png`。
   - `VITE_TEAM_HERO_PHOTO`：總覽頁開場形象區的球隊照片，預設 `web/public/hero.jpg`（沒有這個檔案就用畫出來的底圖）；手機用的直式裁切是 `VITE_TEAM_HERO_PHOTO_MOBILE`（預設 `hero-m.jpg`），`VITE_TEAM_HERO_FOCUS` 是裁切時保留的位置（例如 `50% 35%`）。
   - `VITE_TEAM_DESCRIPTION`：預覽下面的一句介紹；不填就自動寫「國立臺灣大學棒球隊（NTUBT）的比賽紀錄、即時比分與球員數據…」。

5. **Deploy**（之後改設定要到 **Deployments** 按 **Retry build**）。約兩分鐘後得到網址 `https://ntubtstat.<你的帳號>.workers.dev`（目前是 `https://ntubtstat.mbaw.workers.dev`）。

> 有收費就是商業用途，Vercel 免費方案不能用；Cloudflare 免費方案沒有這個限制。

## 3. 網址（選用，建議）

1. Cloudflare 左側 **Domain Registration** → **Register Domains**，搜尋想要的名字
2. 購買時年數選 **10 年**（之後不用管續約），自動續約也打開
3. 回到 **Workers & Pages** → 這個專案 → **Settings** → **Domains & Routes** → **Add** → **Custom domain**，填剛買的網址
4. 讓連結預覽改用新網址：同一個專案 → **Settings** → **Build** → **Variables and secrets** → 新增 `VITE_TEAM_SITE_URL`，值填 `https://你的網域`（結尾不要 `/`）→ **Deployments** → 最新一筆 → **Retry build**。LINE、FB 會記住舊預覽幾天，Facebook 可用「分享偵錯工具」（developers.facebook.com/tools/debug）重新抓取。

## 4. 登入轉址（Supabase）

**Authentication** → **URL Configuration**：

- **Site URL**：網站網址（有買網域就填網域，例如 `https://ntubaseball.com`）
- **Redirect URLs** 加上：`https://ntubtstat.<你的帳號>.workers.dev/**`，有網域的話再加 `https://你的網域/**`

## 5. GitHub 自動化

1. GitHub repo → **Settings** → **Secrets and variables** → **Actions** → **Variables** 分頁 → **New repository variable**，新增兩個（和第 2 步一樣的值）：
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
2. **Actions** 分頁：如果顯示要啟用 workflows，按啟用
3. 左側選 **讓資料庫保持清醒** → **Run workflow** 跑一次，綠勾代表設定正確；**每日備份資料** 也可以手動跑一次確認

這三個自動化：

| 名稱 | 做什麼 |
|---|---|
| 測試通過就自動上線 | Claude 把修改推到 `claude/` 開頭的分支 → 跑測試 → 通過就合併進 `main` → Cloudflare 自動更新網站 |
| 讓資料庫保持清醒 | 每 3 天讀一筆資料，免費資料庫才不會因為休賽季沒人用而暫停 |
| 每日備份資料 | 每天把所有比賽資料存成 JSON，放在 Actions 的 Artifacts，保留 30 天 |

## 6. 隊名與隊徽

把隊徽交給 Claude（或自己放到 `web/public/mark.png` 正方形、`web/public/logo.png` 完整版），並確認 `web/src/config/teamDefaults.ts`：

- `name`：**比賽紀錄上「我隊」的寫法**，Excel 匯入時靠它分辨哪一隊是我們
- `org` / `short`：網站側欄與手機主畫面顯示的名稱
- `innings`：幾局制（ERA 換算與新比賽預設）
- `pitchRest`：投手休息表的規則（預設 MLB Pitch Smart 19–22 歲建議，只是提醒，不會擋住換投）

換了隊徽或隊名，請 Claude「重新產生連結預覽圖」（它會跑 `tools/og/make-og.mjs`，產生新的 `web/public/og.png`）。

## 7. 驗收

1. 打開網站 → **登入**（手機、iPad：最下面「更多」→「登入」；電腦：左下角）→ 選 **第一次使用** → 輸入管理員 email、第 1 步拿到的**邀請碼**，設定密碼
2. 登入後側欄出現 **帳號管理** → 新增球員、紀錄員或管理者的 email（選好身分）；每新增一位會出現他的邀請碼，私下傳給他
3. **紀錄比賽** 頁開一場練習賽，記幾個打席 → **即時比分** 頁看得到 → 結束比賽 → **比賽** 頁看得到成績
4. 測完把練習賽刪掉（比賽頁打開那場 → 垃圾桶）

## 邀請碼自動寄信（選用，2026-12-09）

設定好之後，在「帳號管理」新增帳號、整批新增或「重發邀請碼」時，網站會直接把邀請碼寄到對方信箱（寄件人是你設定的 Gmail）。
沒設定前一切照舊，網站會提示「自動寄信還沒設定」，邀請碼照樣可以複製給對方。每個 Supabase 專案要各設定一次。

1. **申請 Gmail 應用程式密碼**（建議用一個球隊專用的 Gmail）：
   打開 https://myaccount.google.com/security → 先開「兩步驟驗證」→ 回到安全性頁搜尋「應用程式密碼」→
   名稱填 `stats` → 建立 → 抄下那 16 個英文字母（只會顯示一次）。
2. **建立寄信的函式**：Supabase 專案 → 左邊「Edge Functions」→「Deploy a new function」→「Via Editor」→
   函式名稱填 `send-invite`（一定要這個名字）→ 把 repo 裡 `supabase/functions/send-invite/index.ts` 的全部內容貼進去 → 「Deploy function」。
3. **放寄件信箱和密碼**：Edge Functions →「Secrets」→ 新增兩筆：
   - `GMAIL_USER`：那個 Gmail 地址
   - `GMAIL_APP_PASSWORD`：第 1 步的 16 個字母
   →「Save」。密碼只存在 Supabase，網站上看不到。
4. **試一次**：「帳號管理」新增一個自己的另一個信箱，邀請碼旁邊出現「已寄出」，信箱收到信就好了。
   如果寫「寄件的 Gmail 登不進去」，代表第 3 步的信箱或應用程式密碼打錯了。

Gmail 一天最多寄約 500 封。函式只讓管理者用，而且只寄給帳號名單上、還沒啟用的 email，信的內容固定。

## 比賽推播通知（選用，2026-12-11）

設定好之後，球員、家長在「即時比分」按「比賽通知」→「開啟通知」，手機或電腦就會在比賽開打、每次得分、比賽終場時跳通知，
點一下直接打開即時比分（終場打開那場比賽）。通知是紀錄員在「紀錄比賽」時自動送出的，不用另外按。
沒設定前一切照舊，「比賽通知」會說還沒設定好。每個 Supabase 專案要各設定一次，三個網站各用各的金鑰。

1. **建立資料表**：Supabase → SQL Editor → New query → 貼上 `supabase/migrations/2026-12-11_push.sql` 的全部內容 → Run。
   如果跳出「這個資料庫已經有一張 push_subscriptions 表，但不是本站建的」，代表資料庫裡有別的程式留下的同名表，這時什麼都還沒改。
   照訊息最後那一行先把它改名（資料都留著），再重新貼上整份執行。
2. **建立送通知的函式**：Supabase → 左邊「Edge Functions」→「Deploy a new function」→「Via Editor」→
   函式名稱填 `send-push`（一定要這個名字）→ 把 repo 裡 `supabase/functions/send-push/index.ts` 的全部內容貼進去 →「Deploy function」。
3. **產生推播金鑰**：用管理者帳號登入網站 →「帳號管理」→「推播金鑰」卡片 →「產生一組」。金鑰是在你的電腦上產生的，不會傳到網站。
4. **放金鑰**：Supabase → Edge Functions →「Secrets」→ 新增兩筆，各按「複製」貼上：
   - `VAPID_PUBLIC_KEY`：公開金鑰
   - `VAPID_PRIVATE_KEY`：私密金鑰（只放在這裡，不要傳給別人）
   →「Save」。回「帳號管理」重新整理，「推播金鑰」寫「已設定好」就完成了。
5. **試一次**：自己的手機打開網站 →「即時比分」→「比賽通知」→「開啟通知」，會先跳一則「比賽通知已開啟」。
   iPhone、iPad 要先在 Safari 按「分享」→「加入主畫面」，從主畫面的圖示打開網站才能開（iOS 16.4 以上）。

只有紀錄員以上能送通知，同一則只會送一次（兩台裝置記同一場也一樣）；練習紀錄和保留中的比賽不送。
資料庫只存瀏覽器給的推播地址，不存名字或 email。之後換了金鑰，每個人要重新按一次「開啟通知」。
