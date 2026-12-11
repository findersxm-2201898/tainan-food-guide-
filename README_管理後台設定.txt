路境行旅台南西門館｜小鹿森林美食導覽＋管理後台
================================================

本版新增「旅館管理人員登入後台」：
- 公開旅客頁面：index.html
- 管理員頁面：admin.html
- Supabase 設定範本：supabase-config.js
- 資料庫／權限 SQL：supabase_setup.sql
- 店家原始資料：shops.json
- 小鹿森林封面：assets/

重要：這份專案尚未連接你的 Supabase 專案，也尚未公開部署。必須完成以下設定，才能真正登入及保存新增的店家。請勿將密碼或 service_role key 放進網站檔案。

A. 建立免費 Supabase 專案
1. 到 https://supabase.com/ 建立帳號及新專案。
2. 在 Project Settings → API 找到 Project URL 與 anon/public key。
3. 將兩個值填入 supabase-config.js：
   window.SUPABASE_URL = "你的 Project URL";
   window.SUPABASE_ANON_KEY = "你的 anon/public key";
   只能放 anon/public key，絕對不要放 service_role key。

B. 建立資料表與照片空間
1. Supabase → SQL Editor → New query。
2. 將 supabase_setup.sql 全部內容貼上並執行。
3. 這會建立 shops 資料表、公開讀取已上架店家的政策、管理員 CRUD 權限，以及 restaurant-photos 圖片儲存桶。
4. SQL 最後會匯入 21 間初始店家。若已執行過，勿重複執行匯入段落，避免重複店家。

C. 建立管理員（僅授權人員）
1. Supabase → Authentication → Providers → Email，確認 Email provider 已啟用。
2. Authentication → Users → Add user，手動建立旅館管理人員帳號並設定密碼。不要開放一般使用者自行註冊。
3. 在該使用者的 User details / Edit user metadata 區域，將「App Metadata」設為：
   {"role":"admin"}
   必須是 App Metadata（受信任、只能由管理端修改），不是 User Metadata。
4. 若介面沒有 App Metadata 編輯欄位，可使用 Supabase SQL Editor 執行（把 email 換成實際管理員 Email）：
   update auth.users
   set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
   where email = '管理員Email';
5. 請使用者登出再登入，讓新的權限寫入登入 token。只有 App Metadata role=admin 的帳號可管理資料。

D. 免費上線到 GitHub Pages
1. 將整個專案資料夾內容上傳到 GitHub Repository 根目錄（index.html、admin.html、supabase-config.js、supabase_setup.sql、shops.json、assets）。
2. Repository → Settings → Pages → Deploy from a branch → main → /(root) → Save。
3. 等待部署，取得公開網址，例如 https://你的帳號.github.io/專案名稱/
4. 旅客網址是公開網址根目錄；管理網址是在後面加 admin.html：
   https://你的帳號.github.io/專案名稱/admin.html
5. 原本 QR Code 指向的旅客網址不變；只要 Supabase 已設定，公開頁面會讀取資料庫最新上架內容。

E. 新增／編輯／刪除店家
1. 管理員開啟 /admin.html 並登入。
2. 填寫店名、分類、地址、招牌介紹、Google Maps 網址，可選擇上傳店家照片。
3. 按「儲存店家」；修改會即時寫入資料庫，旅客頁面重新整理即可看到更新。
4. 刪除前會再次確認。

照片授權提醒
- 店家公開照片不代表可任意下載、複製並重新託管。後台照片上傳請使用旅館自行拍攝、店家授權或可合法使用的圖片。
- Google Maps 店家照片連結仍可讓旅客前往 Google Maps 查看公開照片。
- 本後台圖片上傳至 Supabase Storage 的公開 bucket，圖片網址可被旅客瀏覽；不要上傳私人或不應公開的照片。

安全提醒
- Supabase anon/public key 可放在前端，安全性依賴 RLS policies。
- 絕對不要把 service_role key、管理員密碼或私人憑證放進前端。
- 關閉公開註冊；僅由專案擁有者手動建立管理員並賦予 App Metadata role=admin。
- 免費方案的配額與休眠規則以 Supabase、GitHub Pages 當時官方方案為準。
