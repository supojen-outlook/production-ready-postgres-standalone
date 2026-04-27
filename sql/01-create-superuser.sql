-- 02-create-superuser.sql
-- 建立自定義管理員（具備建立角色和資料庫權限）

-- 檢查是否已存在
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '${SUPER_USER}') THEN
        -- 建立管理員（具備 CREATEROLE 和 CREATEDB 權限）
        EXECUTE format('CREATE USER %I WITH CREATEROLE CREATEDB PASSWORD %L', '${SUPER_USER}', '${SUPER_PASSWORD}');
        RAISE NOTICE '✅ 管理員 % 建立完成', '${SUPER_USER}';
    ELSE
        RAISE NOTICE 'ℹ️ 管理員 % 已存在，跳過建立', '${SUPER_USER}';
    END IF;
END
$$;

-- 顯示建立結果
\du ${SUPER_USER}