# PostgreSQL 自動化安裝與管理系統

## 📋 專案概述

這是一個專為 **單機環境** 設計的 **Production-Ready PostgreSQL** 自動化安裝與管理系統。透過完整的腳本套件，您可以快速部署一個安全、高效、具備 SSL/TLS 加密的 PostgreSQL 資料庫服務。

### 🎯 核心特色

- ✅ **原始碼編譯安裝**：從 PostgreSQL 官方原始碼編譯，確保最佳效能
- ✅ **SSL/TLS 自動化**：整合 Let's Encrypt 免費憑證，自動部署與續期
- ✅ **安全最佳實踐**：預設安全配置，限制管理員連線，強制外部 SSL
- ✅ **模組化配置**：使用 conf.d 目錄結構，便於管理與維護
- ✅ **系統服務整合**：完整的 systemd 服務配置與管理
- ✅ **自動化備份**：配置檔案自動備份機制
- ✅ **完整卸載**：安全徹底的系統清理功能

### 🏗️ 系統架構

```
PostgreSQL 安裝系統
├── 📦 安裝腳本 (16 個步驟)
├── 🔧 管理腳本 (utils + manage)
├── 🗑️ 卸載腳本 (5 個步驟)
├── ⚙️ 配置模板 (SSL + 安全設定)
├── 📚 完整文檔 (README + LICENSE)
└── 🛠️ Makefile (一鍵管理)
```

### 🚀 適用場景

- **生產環境部署**：單機 PostgreSQL 伺服器快速部署
- **開發環境建置**：本地開發與測試環境快速搭建
- **資料庫遷移**：從舊系統遷移到新 PostgreSQL 實例
- **災難恢復**：快速重建 PostgreSQL 服務環境
- **學習與研究**：了解 PostgreSQL 安裝與配置最佳實踐

---
<br/>

## 📖 使用指南

## 第一階段：準備工作

### 步驟 1：設定執行權限
```sh
make setup-permissions
```

### 步驟 2：設定環境變數

```sh
# 複製範例檔案
cp .env.example .env

# 編輯 .env 檔案（一定要修改密碼！）
vim .env
```

__在 .env 中必須修改的項目：__
```sh
SUPER_PASSWORD=你的超級管理員密碼    # 一定要改！
POSTGRES_PASSWORD=postgres密碼      # 可選，建議設定
```

可選調整的項目：
* PG_FULL_VERSION - PostgreSQL 版本
* MAX_CONNECTIONS - 最大連線數
* SHARED_BUFFERS_PERCENT - 共享緩衝區百分比
* STORAGE_TYPE - 儲存類型 (auto/ssd/hdd)


## 第二階段：安裝 PostgreSQL

### 步驟 3：檢查 Makefile 功能
```sh
# 查看所有可用的指令
make help
```
__你會看到：__
```
可用指令:
  make install         - 完整安裝 PostgreSQL
  make uninstall       - 解除安裝 PostgreSQL
  make check-status    - 檢查 PostgreSQL 狀態
  make manage-dirs     - 管理目錄 (check/fix-perms)
  make backup-config   - 備份配置檔案
  make setup-permissions - 設定所有腳本執行權限
  make edit-pg-hba     - 編輯 pg_hba.conf
```

### 步驟 4：開始安裝
```
# 方法一：使用 Makefile（推薦）
sudo make install

# 方法二：直接執行安裝腳本
sudo ./install.sh
```
__安裝過程會依序執行 16 個步驟：__
步驟 | 腳本 | 說明 |
--- | --- | --- |
1	| 01-check-environment.sh | 檢查系統環境、記憶體、磁碟空間
2	| 02-install-dependencies.sh | 安裝編譯所需的套件
3	| 03-create-system-user.sh | 建立 postgres 系統用戶（非登入）
4	| 04-create-directories.sh | 建立必要的目錄結構
5	| 05-download-source.sh | 下載 PostgreSQL 原始碼
6	| 06-compile-postgres.sh | 編譯並安裝 PostgreSQL
7	| 07a-create-sudoers.sh | 建立 sudoers 讓管理員可以管理
8	| 07b-create-profile.sh | 建立環境變數和 alias
9	| 07c-create-systemd-service.sh | 建立 systemd 服務
10	| 08-init-database.sh | 初始化資料庫（只留基本設定）
11	| 09a-create-conf-d.sh | 建立 conf.d 並放入基礎配置檔
12	| 09-start-service.sh | 啟動 PostgreSQL 服務
13	| 10-install-pg_hba.sh | 安裝 pg_hba.conf
14	| 11-execute-sql-scripts.sh | 執行 SQL 安全性腳本
15	| 12-setup-ssl.sh | 設定 SSL/TLS（可選，需要 Let's Encrypt）
16	| 13-verify-installation.sh | 驗證安裝是否成功


### 步驟 5：安裝完成後
```sh
# 立即載入環境變數（不用重新登入）
source /etc/profile.d/pgsql.sh

# 查看可用的管理指令
pg-status
```
__你會看到類似：__
```
=== PostgreSQL 服務狀態 ===
● postgresql.service - PostgreSQL Database Server
   Loaded: loaded (/etc/systemd/system/postgresql.service; enabled; vendor preset: disabled)
   Active: active (running)

=== 連線資訊 ===
  數據目錄: /var/lib/pgsql/data
  監聽埠: 5432
  超級管理員: doadmin
```


## 第三階段：日常管理

### 功能 1：檢查 PostgreSQL 狀態
```sh
# 方法一：使用 Makefile
make check-status

# 方法二：直接執行腳本
./scripts/manage/check-status.sh

# 方法三：使用 alias（安裝後可用）
pg-status
```
__輸出範例：__
```
PostgreSQL 狀態檢查

1. 服務狀態:
   ✅ 運行中

2. 監聽埠:
   ✅ 埠 5432 監聽中
   tcp   LISTEN 0      128          0.0.0.0:5432      0.0.0.0:*

3. 資料庫連線:
   ✅ 可以連線
   版本: 18.2
   目前連線數: 1
```

### 功能 2：管理目錄
```sh
# 檢查目錄狀態
make check-dirs
# 或
./scripts/manage/manage-dirs.sh check

# 修正目錄權限（如果權限跑掉）
sudo make fix-perms
# 或
sudo ./scripts/manage/manage-dirs.sh fix-perms
```

### 功能 3：備份配置檔案
```sh
# 備份所有配置檔
make backup-config
# 或
sudo ./scripts/manage/backup-config.sh
```
__輸出範例：__
```
備份 PostgreSQL 配置檔案
備份目錄: /tmp/postgres-backup-20250307_143022

  ✅ postgresql.conf
  ✅ conf.d/ (完整目錄)
      • 01-pg_base.conf
      • 02-log.conf
  ✅ pg_hba.conf
  ✅ .env

✅ 備份完成！
   壓縮檔: /tmp/postgres-backup-20250307_143022.tar.gz
```

### 功能 4：查看即時日誌
```sh
# 使用 alias（安裝後可用）
pg-log

# 或直接查看
sudo tail -f /var/log/pgsql/postgresql-*.log
```

### 功能 5：管理服務
```sh
# 啟動服務
sudo systemctl start postgresql
# 或使用 alias
pg-start

# 停止服務
sudo systemctl stop postgresql
pg-stop

# 重新載入配置（修改設定後）
sudo systemctl reload postgresql
pg-reload

# 重啟服務
sudo systemctl restart postgresql
pg-restart
```

### 功能 6：SSL 狀態管理
```sh
# 檢查 SSL 狀態
make ssl-status
# 或
./scripts/manage/ssl-status.sh

# 手動更新憑證
make cert-renew
# 或
sudo certbot renew

# 測試 SSL 連線
make ssl-test
```

### 功能 7：編輯 pg_hba.conf
```sh
# 安全編輯客戶端認證配置
make edit-pg-hba
```

<br/>

## 管理腳本詳細講解

### **utils/common.sh - 通用函數庫**

**目的：** 提供所有腳本共用的通用函數和顏色輸出

**具體操作：**
- 顏色輸出函數（print_info, print_success, print_warning, print_error, print_header）
- 環境變數載入
- 統一錯誤處理

**為什麼需要：** 確保所有腳本輸出格式一致，提供統一的使用者體驗

---

### **utils/certbot-hook.sh - Certbot 部署腳本**

**目的：** Let's Encrypt 憑證申請/更新後自動部署到 PostgreSQL

**具體操作：**
- 環境變數取得（域名、路徑）
- 憑證部署（複製、權限設定）
- PostgreSQL 重啟和 SSL 驗證

**為什麼需要：** 自動化 SSL 憑證部署，確保憑證更新後 PostgreSQL 能立即使用新的憑證

---

### **manage/check-status.sh - 狀態檢查**

**目的：** 全面檢查 PostgreSQL 服務狀態

**具體操作：**
- 服務狀態、監聽埠、資料庫連線
- 連線數統計、SSL 狀態檢查

**為什麼需要：** 快速診斷 PostgreSQL 服務問題，提供一目了然的狀態報告

---

### **manage/manage-dirs.sh - 目錄管理**

**目的：** 管理 PostgreSQL 相關目錄的權限和狀態

**具體操作：**
- 檢查模式：目錄存在性、權限、磁碟空間
- 修正模式：權限修正、目錄建立、擁有者設定

**為什麼需要：** 確保 PostgreSQL 目錄結構和權限正確，避免因權限問題導致服務無法啟動

---

### **manage/backup-config.sh - 配置備份**

**目的：** 備份所有 PostgreSQL 配置檔案

**具體操作：**
- 時間戳記備份目錄
- 完整配置檔案備份
- 壓縮和清理舊備份

**為什麼需要：** 在修改配置前提供備份，確保可以快速回復到之前的配置

---

### **manage/ssl-status.sh - SSL 狀態檢查**

**目的：** 全面檢查 PostgreSQL SSL/TLS 配置狀態

**具體操作：**
- SSL 配置檢查
- 憑證檔案和有效性檢查
- Let's Encrypt 檢查
- SSL 連線測試

**為什麼需要：** 全面監控 SSL 配置，確保加密連線正常運行，提前發現憑證到期問題

---

<br/>

## 第四階段：解除安裝

### 功能 8：完全卸載 PostgreSQL
```sh
# 方法一：使用 Makefile（會先確認）
make uninstall

# 方法二：直接執行卸載腳本
sudo ./uninstall.sh
```

<br/><br/><br/><br/><br/>

## 安裝詳細講解

### **步驟 1：01-check-environment.sh - 檢查系統環境**

**目的：** 確保系統環境符合安裝 PostgreSQL 的基本要求

**具體操作：**
- 檢查是否以 root 權限執行（安裝需要 root 權限）
- 檢查必要指令是否存在：gcc、make、wget、tar、sed、awk、grep
- 檢查系統記憶體是否至少 2GB（不足會警告但不中斷）
- 檢查根目錄可用空間是否至少 5GB（不足會直接失敗）

**為什麼需要：** 提前發現環境問題，避免安裝到一半失敗浪費時間

---

### **步驟 2：02-install-dependencies.sh - 安裝編譯相依套件**

**目的：** 安裝編譯 PostgreSQL 所需的所有開發套件

**具體操作：**
- 自動偵測作業系統（Ubuntu/Debian 或 RHEL/CentOS/Rocky）
- 根據系統類型安裝對應套件：
  - **編譯工具：** gcc、make、bison、flex
  - **加密支援：** libssl-dev / openssl-devel
  - **壓縮支援：** zlib1g-dev / zlib-devel
  - **國際化：** libicu-dev / icu-devel
  - **其他語言支援：** perl、python3、tcl 的開發檔案
  - **XML/XSLT：** libxml2-dev、libxslt1-dev
  - **systemd 整合：** libsystemd-dev
- 驗證 bison 和 flex 是否安裝成功

**為什麼需要：** PostgreSQL 是從原始碼編譯，需要這些開發套件才能編譯成功

---

### **步驟 3：03-create-system-user.sh - 建立 postgres 系統用戶**

**目的：** 建立專門運行 PostgreSQL 的系統用戶（非登入用戶）

**具體操作：**
- 建立 `postgres` 系統群組（GID 從 .env 設定）
- 建立 `postgres` 系統用戶（UID 從 .env 設定）
- 設定登入 shell 為 [/sbin/nologin](cci:7://file:///sbin/nologin:0:0-0:0)（禁止直接登入）
- 不建立家目錄（home-dir 設為 /nonexistent）
- 如果 .env 有設定 POSTGRES_PASSWORD，就設定密碼
- 驗證可以 `sudo -u postgres` 執行命令
- 驗證無法直接 `su - postgres` 登入（安全檢查）

**為什麼需要：** PostgreSQL 需要專用系統用戶運行，不能直接登入是為了安全

---

### **步驟 4：04-create-directories.sh - 建立目錄結構**

**目的：** 建立所有 PostgreSQL 需要的目錄

**具體操作：**
- 建立 `/usr/local/pgsql` 安裝目錄（包含 bin、lib、share、include 子目錄）
- 建立 `/var/lib/pgsql/data` 數據目錄（存放資料庫檔案）
- 建立 `/var/log/pgsql` 日誌目錄（存放 PostgreSQL 日誌）
- 建立 `/usr/local/src/postgresql` 原始碼目錄
- 設定目錄擁有者為 postgres:postgres
- 設定數據目錄權限為 700（只有 postgres 可讀寫）
- 設定日誌目錄權限為 750

**為什麼需要：** PostgreSQL 需要特定的目錄結構來存放執行檔、數據和日誌

---

### **步驟 5：05-download-source.sh - 下載 PostgreSQL 原始碼**

**目的：** 從官方 FTP 下載 PostgreSQL 原始碼

**具體操作：**
- 從 PostgreSQL 官方 FTP 下載對應版本的 tar.gz 檔案
- 下載網址：`https://ftp.postgresql.org/pub/source/v{版本}/postgresql-{版本}.tar.gz`
- 如果已下載過，檢查檔案大小是否完整（小於 1MB 會重新下載）
- 顯示下載進度和檔案大小

**為什麼需要：** 需要原始碼才能編譯安裝 PostgreSQL

---

### **步驟 6：06-compile-postgres.sh - 編譯安裝 PostgreSQL**

**目的：** 編譯並安裝 PostgreSQL

**具體操作：**
- 檢查是否已安裝相同版本（避免重複編譯）
- 解壓縮原始碼 tar.gz
- 執行 `./configure` 設定編譯選項：
  - `--prefix`：安裝路徑
  - `--with-openssl`：啟用 SSL 加密
  - `--with-icu`：啟用國際化支援
  - `--with-readline`：啟用命令列編輯
  - `--with-zlib`：啟用壓縮
  - `--with-libxml`、`--with-libxslt`：啟用 XML/XSLT
  - `--with-systemd`：啟用 systemd 整合
  - `--with-perl`、`--with-python`、`--with-tcl`：啟用程序語言
- 執行 `make -j$(nproc)` 使用所有 CPU 核心編譯
- 執行 `make install` 安裝到系統
- 編譯並安裝 contrib 模組（額外擴充功能）
- 驗證安裝是否成功

**為什麼需要：** 從原始碼編譯可以自訂功能，確保安裝最新版本

---

### **步驟 7a：07a-create-sudoers.sh - 建立 sudoers 配置**

**目的：** 讓管理員用戶可以不輸入密碼就切換到 postgres 執行命令

**具體操作：**
- 偵測當前執行安裝腳本的用戶（管理員）
- 建立 `/etc/sudoers.d/90_admin_postgres` 檔案
- 設定 sudo 權限：
  - 保留環境變數（PGDATA、PGHOST、PGPORT、PGUSER）
  - 設定安全路徑包含 PostgreSQL bin 目錄
  - 允許管理員以 postgres 身份執行所有 PostgreSQL 指令（不需密碼）
  - 允許管理員執行 systemctl 指令管理 postgresql 服務
- 設定檔案權限為 440（sudoers 檔案必須嚴格權限）
- 使用 `visudo -cf` 驗證語法正確性

**為什麼需要：** 讓你日常管理 PostgreSQL 時可以方便地執行命令，不用每次都輸入密碼

---

### **步驟 7b：07b-create-profile.sh - 建立環境變數設定檔**

**目的：** 建立全域環境變數和方便的管理指令別名

**具體操作：**
- 建立 `/etc/profile.d/pgsql.sh` 檔案（系統登入時自動載入）
- 設定環境變數：
  - `PG_PREFIX`：PostgreSQL 安裝路徑
  - `PGDATA`：數據目錄
  - `PGHOST`：預設連線主機（/tmp）
  - `PGPORT`：預設連線埠
  - 將 `$PG_PREFIX/bin` 加入 PATH
- 建立方便的 alias：
  - `pg-status`：查看 PostgreSQL 狀態
  - `pg-start`、`pg-stop`、`pg-reload`、`pg-restart`：管理服務
  - `pg-log`：查看即時日誌
  - `pg-psql`：以 postgres 身份連線
  - `pg-super`：以超級管理員身份連線
- 建立 `pg_status()` 函數顯示詳細狀態

**為什麼需要：** 讓你登入系統後就可以直接使用 PostgreSQL 指令，不用手動設定環境變數

---

### **步驟 7c：07c-create-systemd-service.sh - 建立 systemd service**

**目的：** 建立 systemd 服務檔案，讓 PostgreSQL 可以用 systemctl 管理

**具體操作：**
- 檢查並建立日誌目錄 `/var/log/pgsql`（權限 750）
- 建立 PID 目錄 `/var/run/postgresql`（權限 775）
- 建立 `/etc/systemd/system/postgresql.service` 檔案：
  - 使用 `Type=forking` 模式（最穩定）
  - 以 postgres 用戶身份運行
  - 設定環境變數（PGDATA、PATH）
  - 定義啟動、停止、重新載入指令
  - 設定自動重啟策略（失敗時 5 秒後重啟）
  - 設定超時時間（啟動 5 分鐘、停止 60 秒）
  - 設定資源限制（最大檔案數、程序數）
- 如果啟用資源限制，加入 CPU、記憶體、I/O 限制
- 設定開機啟動（WantedBy=multi-user.target）
- 執行 `systemctl daemon-reload` 讓 systemd 讀取新服務

**為什麼需要：** systemd 是 Linux 標準服務管理器，讓 PostgreSQL 可以開機自動啟動、自動重啟

---

### **步驟 8：08-init-database.sh - 初始化資料庫**

**目的：** 建立空的 PostgreSQL 資料庫叢集

**具體操作：**
- 檢查是否已初始化（避免重複初始化）
- 確保數據目錄權限正確（700，postgres:postgres）
- 執行 `initdb` 指令：
  - `-D`：指定數據目錄
  - `--encoding=UTF8`：使用 UTF-8 編碼
  - `--locale=C`：使用 C locale（最相容）
- 建立 `$PGDATA/log` 內部日誌目錄
- 建立簡潔的 `postgresql.conf` 主配置檔：
  - 只保留一行 `include_dir = 'conf.d'`
  - 所有自定義設定都放在 conf.d 目錄下（模組化管理）

**為什麼需要：** initdb 會建立資料庫系統表、配置檔案等必要結構

---

### **步驟 9：09-start-service.sh - 啟動服務**

**目的：** 啟動 PostgreSQL 服務並驗證運行正常

**具體操作：**
- 檢查並建立外部日誌目錄 `/var/log/pgsql`
- 檢查並建立內部日誌目錄 `$PGDATA/log`
- 執行 `systemctl enable postgresql` 啟用開機啟動
- 執行 `systemctl start postgresql` 啟動服務
- 顯示動態進度（最多等待 30 秒）
- 檢查服務是否啟動成功
- 檢查是否監聽設定埠（預設 5432）
- 測試資料庫連線（執行 `SELECT 1`）
- 顯示當前服務狀態

**為什麼需要：** 確保 PostgreSQL 可以正常啟動並接受連線

---

### **步驟 9a：09a-create-conf-d.sh - 建立 conf.d 目錄並放置配置檔案**

**目的：** 將自定義配置檔案安裝到 conf.d 目錄

**具體操作：**
- 建立 `$PGDATA/conf.d` 目錄
- 備份現有配置（如果有）
- 安裝 `config/pg_base.conf` → `01-pg_base.conf`：
  - 替換變數：LISTEN_ADDRESSES、PORT、MAX_CONNECTIONS
  - 替換記憶體設定：SHARED_BUFFERS、EFFECTIVE_CACHE_SIZE
  - 根據儲存類型自動調整：RANDOM_PAGE_COST（SSD=1.1、HDD=2.0）
  - 根據儲存類型自動調整：EFFECTIVE_IO_CONCURRENCY（SSD=200、HDD=2）
- 安裝 `config/log.conf` → `02-log.conf`：
  - 替換日誌目錄路徑
- 設定所有配置檔權限為 600
- 顯示安裝的配置檔清單和設定摘要

**為什麼需要：** 模組化管理配置，不同類型的設定分開檔案，方便維護

---

### **步驟 10：10-install-pg-hba.sh - 安裝 pg_hba.conf**

**目的：** 安裝用戶端認證配置檔案

**具體操作：**
- 複製 `config/pg_hba.conf.template` → `$PGDATA/pg_hba.conf`
- 替換變數 `${SUPER_USER}` 為實際超級管理員名稱
- 設定檔案權限為 600（只有 postgres 可讀寫）
- 如果服務正在運行，執行 `systemctl reload postgresql` 重新載入配置
- 顯示 pg_hba.conf 摘要（前 5 行規則）

**為什麼需要：** pg_hba.conf 控制誰可以連線資料庫、使用什麼認證方式，是安全關鍵檔案

---

### **步驟 11：11-execute-sql-scripts.sh - 執行 SQL 安全性腳本**

**目的：** 執行初始化 SQL 腳本建立用戶和設定安全性

**具體操作：**
- 讀取 [sql/](cci:9://file:///Users/supojen/2026/save/pg-install/sql:0:0-0:0) 目錄下的所有 .sql 檔案（依序執行）
- 對每個 SQL 檔案：
  - 建立暫存檔案
  - 替換變數 `${SUPER_USER}` 和 `${SUPER_PASSWORD}`
  - 使用 `psql -f` 執行 SQL
  - 檢查執行是否成功
  - 刪除暫存檔案
- 通常會建立超級管理員用戶、設定密碼等

**為什麼需要：** 建立自定義的超級管理員用戶和安全性設定

---

### **步驟 12：12-setup-ssl.sh - 設定 SSL/TLS**

**目的：** 設定 PostgreSQL 的 SSL/TLS 加密連線，使用 Let's Encrypt 免費憑證

**具體操作：**
- 檢查 SSL 是否啟用（`SSL_ENABLED=true`）
- 安裝 certbot 工具（用於申請 Let's Encrypt 憑證）
- 建立 certbot 部署腳本（`/usr/local/bin/certbot-pg-hook.sh`）
- 申請 Let's Encrypt 憑證（使用 `SSL_DOMAIN` 域名）
- 部署 SSL 配置檔案到 PostgreSQL（`03-ssl.conf`）
- 複製憑證檔案到 PostgreSQL 數據目錄
- 設定憑證檔案權限（憑證 644，私鑰 600）
- 重新啟動 PostgreSQL 以載入 SSL 配置
- 驗證 SSL 狀態（`SHOW ssl` 必須顯示 `on`）
- 設定自動續期（每日 3:00 檢查憑證更新）

**重要檔案：**
- `config/ssl.conf` - SSL 配置模板
- `scripts/utils/certbot-hook.sh` - certbot 部署腳本模板
- `/var/lib/pgsql/data/server.crt` - SSL 憑證檔案
- `/var/lib/pgsql/data/server.key` - SSL 私鑰檔案
- `/var/lib/pgsql/data/conf.d/03-ssl.conf` - PostgreSQL SSL 配置

**環境變數需求：**
```sh
SSL_ENABLED=true                    # 啟用 SSL
SSL_DOMAIN="your-domain.com"        # 憑證域名
SSL_CERT_PATH="${PGDATA}/server.crt" # 憑證路徑
SSL_KEY_PATH="${PGDATA}/server.key"  # 私鑰路徑
CERTBOT_EMAIL="admin@your-domain.com" # Let's Encrypt 聯絡信箱
CERTBOT_MODE="staging"               # 測試模式 (改為 production 取正式憑證)
```

**為什麼需要：**
- **資料傳輸加密**：防止中間人攻擊，保護敏感資料
- **合規要求**：許多行業法規要求資料庫連線必須加密
- **安全最佳實踐**：現代資料庫安全標準要求使用 SSL/TLS
- **自動化管理**：Let's Encrypt 提供免費、自動更新的憑證

**注意事項：**
- 需要域名指向伺服器 IP（DNS A 記錄）
- 80 和 443 埠需要開放（用於憑證驗證）
- 測試時使用 `staging` 模式避免申請次數限制
- PostgreSQL 需要完全重啟才能載入 SSL 配置

---

### **步驟 13：13-verify-installation.sh - 驗證安裝結果**

**目的：** 全面檢查安裝是否成功

**具體操作：**
- 檢查 PostgreSQL 服務是否運行中
- 檢查資料庫版本
- 檢查超級管理員用戶是否存在
- 檢查配置檔案是否已安裝
- 檢查是否監聽正確的埠
- 檢查數據目錄權限是否為 700
- 統計失敗項目數量
- 顯示最終結果

**為什麼需要：** 確保所有步驟都成功完成，沒有遺漏或錯誤

---

### **總結**

這 15 個步驟的順序是精心設計的：

1. **環境檢查**（步驟 1-2）：確保系統準備好
2. **基礎設定**（步驟 3-4）：建立用戶和目錄
3. **編譯安裝**（步驟 5-6）：下載並編譯 PostgreSQL
4. **管理設定**（步驟 7a-7c）：sudoers、環境變數、systemd
5. **初始化**（步驟 8）：建立資料庫叢集
6. **啟動與配置**（步驟 9-10）：啟動服務、安裝配置
7. **安全性與驗證**（步驟 11-12）：執行 SQL、驗證安裝

已完成所有 15 個安裝步驟的詳細講解。每個步驟都包含了：
- **目的**：這個步驟要做什麼
- **具體操作**：腳本執行的詳細動作
- **為什麼需要**：這個步驟的重要性

這個安裝腳本的設計非常完整，從環境檢查到最終驗證，每個環節都考慮到了安全性和可維護性。特別是：
- 使用非登入系統用戶提高安全性
- 模組化配置管理（conf.d）
- 自動根據儲存類型調整效能參數
- 完整的 systemd 整合
- 便捷的管理指令別名


--- 
<br/>

## 解除安裝詳細講解


我已經讀取了所有 4 個卸載腳本，現在為你詳細講解每個步驟：

---

## **步驟 1：01-stop-service.sh - 停止服務**

**目的：** 停止 PostgreSQL 服務並取消開機自動啟動

**具體操作：**
- 檢查 PostgreSQL 服務是否正在運行
- 如果正在運行：
  - 執行 `systemctl stop postgresql` 停止服務
  - 執行 `systemctl disable postgresql` 取消開機啟動
- 如果未運行，顯示警告訊息

**為什麼需要：** 卸載前必須先停止服務，否則檔案會被鎖定無法刪除，同時取消開機啟動避免系統重啟後嘗試啟動已不存在的服務

---

## **步驟 2：02-remove-config.sh - 移除配置**

**目的：** 處理配置檔案（備份或刪除）

**具體操作：**
- **備份配置**（除非設定 `SKIP_BACKUP=true`）：
  - 建立備份目錄 `/tmp/postgres-config-backup-{時間戳記}`
  - 備份 `postgresql.conf` 主配置檔
  - 備份 `conf.d/` 目錄（所有自定義配置）
  - 備份 `pg_hba.conf` 認證配置檔
- **刪除配置**（除非設定 `KEEP_CONFIG=true`）：
  - 刪除 `conf.d/` 目錄
  - 註解掉 `postgresql.conf` 中的 `include_dir` 行（避免找不到目錄報錯）
- 如果 `KEEP_CONFIG=true`，保留所有配置檔案

**為什麼需要：** 預設會備份配置以防需要回溯，如果確定不需要可以刪除。註解 `include_dir` 是為了避免主配置檔引用不存在的目錄

---

## **步驟 3：03-uninstall-postgres.sh - 卸載 PostgreSQL**

**目的：** 刪除 PostgreSQL 安裝檔案和 systemd 服務

**具體操作：**
- **刪除 systemd service**：
  - 刪除 `/etc/systemd/system/postgresql.service` 檔案
  - 執行 `systemctl daemon-reload` 讓 systemd 重新載入配置
- **刪除安裝目錄**（除非 `KEEP_CONFIG=true`）：
  - 刪除 `/usr/local/pgsql` 整個目錄（包含 bin、lib、share、include）
- **刪除原始碼**：
  - 刪除解壓縮後的原始碼目錄
  - 刪除下載的 tar.gz 壓縮檔

**為什麼需要：** 移除所有 PostgreSQL 程式檔案和服務定義，清理系統資源

---

## **步驟 4：05-cleanup-ssl.sh - 清理 SSL/TLS**

**目的：** 清理 SSL/TLS 相關的配置和憑證檔案

**具體操作：**
- **檢查 SSL 是否已安裝**：
  - 檢查 `/var/lib/pgsql/data/conf.d/03-ssl.conf` 是否存在
  - 如果不存在，跳過清理步驟
- **移除 SSL 配置檔案**：
  - 刪除 `/var/lib/pgsql/data/conf.d/03-ssl.conf`
  - 刪除 PostgreSQL 數據目錄中的憑證檔案：
    - `/var/lib/pgsql/data/server.crt`
    - `/var/lib/pgsql/data/server.key`
- **清理 Let's Encrypt 相關**：
  - 刪除 certbot 部署腳本 `/usr/local/bin/certbot-pg-hook.sh`
  - 顯示 Let's Encrypt 憑證目錄位置（供手動清理參考）
- **移除自動續期設定**：
  - 從 crontab 中移除 certbot 自動續期任務
  - 顯示被移除的 crontab 項目

**重要檔案清理：**
- `03-ssl.conf` - PostgreSQL SSL 配置檔案
- `server.crt` 和 `server.key` - SSL 憑證和私鑰
- `certbot-pg-hook.sh` - certbot 部署腳本
- crontab 中的 certbot 自動續期任務

**為什麼需要：**
- **完整清理**：確保所有 SSL 相關檔案都被移除
- **避免衝突**：防止重新安裝時的配置衝突
- **安全考量**：移除不再使用的憑證檔案
- **系統清理**：清理自動任務和系統腳本

**注意事項：**
- Let's Encrypt 憑證目錄（`/etc/letsencrypt/`）不會自動刪除
- 如需完全移除 Let's Encrypt，請手動執行 `sudo apt remove certbot`
- 建議在移除前備份重要的憑證檔案

---

## **步驟 5：04-cleanup-environment.sh - 清理環境**

**目的：** 清理系統配置、數據目錄和系統用戶

**具體操作：**
- **刪除 sudoers 配置**（除非 `KEEP_SYSTEM_CONFIG=true`）：
  - 刪除 `/etc/sudoers.d/90_admin_postgres` 檔案
- **刪除 profile 配置**（除非 `KEEP_SYSTEM_CONFIG=true`）：
  - 刪除 `/etc/profile.d/pgsql.sh` 檔案
- **刪除數據目錄**（除非 `KEEP_DATA=true`）：
  - 刪除 `/var/lib/pgsql/data` 數據目錄（所有資料庫資料）
  - 刪除 `/var/log/pgsql` 日誌目錄
- **刪除系統用戶**（除非 `KEEP_SYSTEM_CONFIG=true`）：
  - 檢查 postgres 用戶是否還有程序在運行
  - 如果沒有程序，執行 `userdel postgres` 刪除用戶
  - 執行 `groupdel postgres` 刪除群組

**為什麼需要：** 完全清理 PostgreSQL 在系統中的所有痕跡，包括用戶、配置、數據

---

## **總結**

卸載腳本支援多種保留選項（透過 .env 設定）：

- **SKIP_BACKUP=true**：跳過配置備份
- **KEEP_CONFIG=true**：保留安裝目錄和配置檔案
- **KEEP_DATA=true**：保留數據目錄（資料庫資料）
- **KEEP_SYSTEM_CONFIG=true**：保留系統配置（sudoers、profile、系統用戶）

這 4 個步驟的順序是：
1. **停止服務**：確保沒有程序運行
2. **處理配置**：備份或刪除配置檔案
3. **卸載程式**：刪除 PostgreSQL 安裝檔案和服務
4. **清理環境**：刪除系統配置、數據和用戶

這個設計讓你可以選擇性保留某些部分（例如只卸載程式但保留數據），或者完全清理所有痕跡。

已完成卸載腳本的 4 個步驟詳細講解。每個步驟都包含了目的、具體操作和為什麼需要。

---
<br/>

## SSL/TLS 連線指南

當您在 `.env` 檔案中設定 `SSL_ENABLED=true` 並完成安裝後，PostgreSQL 將會啟用 SSL/TLS 加密連線。以下是各種客戶端的連線方式：

### 本地連線（不受 SSL 影響）

本地 Unix socket 連線仍然可以直接使用，不需要 SSL：

```bash
# 本地連線（Unix socket）
psql -U postgres

# 本地連線（TCP，但不需要 SSL）
psql -U postgres -h localhost
```

### 外部連線（需要 SSL）

所有外部 TCP 連線都需要指定 SSL 模式：

#### psql 命令列

```bash
# 基本 SSL 連線
psql "host=your-domain.com dbname=your_db user=your_user sslmode=require"

# 最安全的 SSL 連線（驗證憑證）
psql "host=your-domain.com dbname=your_db user=your_user sslmode=verify-full"

# 允許自簽憑證
psql "host=your-domain.com dbname=your_db user=your_user sslmode=allow"
```

#### .NET Mini API 連線字串

```csharp
// 基本 SSL 連線
"Host=your-domain.com;Database=your_db;Username=your_user;Password=your_password;SSL Mode=Require"

// 最安全的 SSL 連線
"Host=your-domain.com;Database=your_db;Username=your_user;Password=your_password;SSL Mode=VerifyFull"

// 連線字串範例
var connectionString = "Host=staging-db1.supojen.com;Database=myapp;Username=app_user;Password=mypassword;SSL Mode=Require;";
```

#### Node.js (pg)

```javascript
const { Pool } = require('pg');

const pool = new Pool({
  host: 'your-domain.com',
  database: 'your_db',
  user: 'your_user',
  password: 'your_password',
  ssl: {
    rejectUnauthorized: true  // 設為 false 允許自簽憑證
  }
});
```

#### Python (psycopg2)

```python
import psycopg2

conn = psycopg2.connect(
    host="your-domain.com",
    database="your_db",
    user="your_user",
    password="your_password",
    sslmode="require"
)
```

### SSL 模式說明

| 模式 | 說明 | 安全性 |
|------|------|--------|
| `disable` | 不使用 SSL | ❌ 不安全 |
| `allow` | 優先使用 SSL，但允許非 SSL | ⚠️ 中等 |
| `prefer` | 優先使用 SSL，但允許非 SSL | ⚠️ 中等 |
| `require` | 必須使用 SSL | ✅ 安全 |
| `verify-ca` | 必須使用 SSL 且驗證 CA | ✅ 更安全 |
| `verify-full` | 必須使用 SSL 且驗證主機名 | ✅ 最安全 |

### 檢查 SSL 狀態

使用提供的腳本檢查 SSL 狀態：

```bash
# 檢查 SSL 狀態
./scripts/manage/ssl-status.sh

# 或使用 Makefile
make ssl-status
```

### 常見問題

**Q: 為什麼本地連線不需要 SSL？**
A: 本地 Unix socket 連線在系統內部，不需要網路傳輸，所以不受 SSL 設定影響。

**Q: 如何強制所有連線都使用 SSL？**
A: 修改 `pg_hba.conf`，將所有 `host` 規則改為 `hostssl`。

**Q: 憑證即將到期怎麼辦？**
A: Let's Encrypt 憑證會自動更新，也可以手動執行：
```bash
sudo certbot renew
```

---

## 授權條款

本專案採用 **GNU General Public License v3.0** 授權。

### 📄 授權重點

- ✅ **自由使用**：您可以自由運行、研究、修改和散布此軟體
- ✅ **開放原始碼**：您有權取得完整的原始碼
- ✅ **商業使用**：允許商業環境中使用
- ✅ **修改權利**：您可以修改軟體以符合您的需求
- ✅ **散布權利**：您可以散布您的修改版本

### 🔒 使用限制

- 📋 **保留版權宣告**：您必須在散布時保留原始版權宣告
- 📋 **提供原始碼**：如果您散布修改版本，必須提供原始碼
- 📋 **相同授權**：修改版本必須使用相同的 GPL v3.0 授權
- 📋 **說明修改**：如果您修改軟體，必須標示修改內容

### 📜 完整授權條款

完整的授權條款請參考專案根目錄的 `LICENSE` 檔案。

---

**這是一個完全自由、開源的 PostgreSQL 安裝和管理系統，歡迎使用、修改和貢獻！**

**Q: 連線時出現憑證錯誤怎麼辦？**
A: 檢查域名是否正確解析到伺服器 IP，或暫時使用 `sslmode=allow` 進行測試。