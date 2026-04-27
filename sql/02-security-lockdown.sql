-- 02-security-lockdown.sql
-- 資料庫安全性收緊設定

-- 切換到 template1 進行「基因修改」
\c template1

-- 所有新的數據庫預設情況下都是從 template1 數據庫複製過來的
-- 因此，修改 template1 的權限會影響所有將來從它創建的數據庫
REVOKE CONNECT, TEMPORARY, CREATE ON DATABASE template1 FROM public;

-- 讓新建立的 user 都只能讀取和使用現有 DB 內的物件而不能建立新的物件
REVOKE CREATE ON SCHEMA public FROM public;
GRANT USAGE ON SCHEMA public TO public;

-- 未來 ${SUPER_USER} 建立的任何表，public 都會自動獲得部分權限。
ALTER DEFAULT PRIVILEGES FOR ROLE ${SUPER_USER} IN SCHEMA public REVOKE ALL ON TABLES FROM public;

ALTER DEFAULT PRIVILEGES FOR ROLE ${SUPER_USER} IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO public;

-- 記錄執行結果
\echo '✅ 安全性收緊設定完成'