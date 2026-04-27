# Makefile for PostgreSQL Installation and Management
# 使用方法: make [command]

.PHONY: help install uninstall check-status manage-dirs backup-config setup-permissions edit-pg-hba deploy

# 顏色定義
RED = \033[0;31m
GREEN = \033[0;32m
YELLOW = \033[1;33m
BLUE = \033[0;34m
CYAN = \033[0;36m
NC = \033[0m

# 預設目標
.DEFAULT_GOAL := help

## 顯示這個幫助訊息
help:
	@echo -e "$(BLUE)════════════════════════════════════════════════════════════$(NC)"
	@echo -e "$(BLUE) PostgreSQL 安裝與管理 Makefile$(NC)"
	@echo -e "$(BLUE)════════════════════════════════════════════════════════════$(NC)"
	@echo -e "$(CYAN)可用指令:$(NC)"
	@echo -e "  $(GREEN)make install$(NC)              - 完整安裝 PostgreSQL"
	@echo -e "  $(GREEN)make uninstall$(NC)            - 解除安裝 PostgreSQL"
	@echo -e "  $(GREEN)make check-status$(NC)         - 檢查 PostgreSQL 狀態"
	@echo -e "  $(GREEN)make manage-dirs$(NC)          - 管理目錄 (check/fix-perms)"
	@echo -e "  $(GREEN)make backup-config$(NC)        - 備份配置檔案"
	@echo -e "  $(GREEN)make setup-permissions$(NC)    - 設定所有腳本執行權限"
	@echo -e "  $(GREEN)make edit-pg-hba$(NC)          - 編輯 pg_hba.conf"
	@echo -e ""
	@echo -e "$(YELLOW)⚠️  重要提醒:$(NC)"
	@echo -e "  $(GREEN)make deploy$(NC)               - 部署專案到遠端伺服器 (在工作電腦上執行)"
	@echo -e ""
	@echo -e "$(YELLOW)使用前準備:$(NC)"
	@echo -e "  1. $(CYAN)cp .env.example .env$(NC)           - 複製環境變數範例"
	@echo -e "  2. $(CYAN)vim .env$(NC)                       - 修改密碼等設定"
	@echo -e "  3. $(CYAN)make setup-permissions$(NC)        - 設定腳本執行權限"
	@echo -e "  4. $(CYAN)sudo make install$(NC)              - 開始安裝"
	@echo -e ""
	@echo -e "$(YELLOW)注意:$(NC) 安裝需要 root 權限"
	@echo -e "$(BLUE)════════════════════════════════════════════════════════════$(NC)"

## 設定所有腳本執行權限
setup-permissions:
	@echo -e "$(BLUE)▶ 設定腳本執行權限$(NC)"
	@if [ -f "install.sh" ]; then \
		chmod +x install.sh; \
		echo -e "  $(GREEN)✅$(NC) install.sh"; \
	fi
	@if [ -f "uninstall.sh" ]; then \
		chmod +x uninstall.sh; \
		echo -e "  $(GREEN)✅$(NC) uninstall.sh"; \
	fi
	@if [ -d "scripts/install" ]; then \
		chmod +x scripts/install/*.sh 2>/dev/null || true; \
		echo -e "  $(GREEN)✅$(NC) scripts/install/*.sh"; \
	fi
	@if [ -d "scripts/uninstall" ]; then \
		chmod +x scripts/uninstall/*.sh 2>/dev/null || true; \
		echo -e "  $(GREEN)✅$(NC) scripts/uninstall/*.sh"; \
	fi
	@if [ -d "scripts/manage" ]; then \
		chmod +x scripts/manage/*.sh 2>/dev/null || true; \
		echo -e "  $(GREEN)✅$(NC) scripts/manage/*.sh"; \
	fi
	@if [ -f "scripts/utils/common.sh" ]; then \
		chmod +x scripts/utils/common.sh; \
		echo -e "  $(GREEN)✅$(NC) scripts/utils/common.sh"; \
	fi
	@echo -e "$(GREEN)✅ 所有腳本權限設定完成$(NC)"

## 完整安裝 PostgreSQL
install: setup-permissions
	@echo -e "$(BLUE)▶ 開始安裝 PostgreSQL$(NC)"
	@if [ ! -f .env ]; then \
		echo -e "$(RED)❌ 找不到 .env 檔案$(NC)"; \
		echo -e "$(YELLOW)請先執行: cp .env.example .env$(NC)"; \
		exit 1; \
	fi
	@sudo ./install.sh

## 解除安裝 PostgreSQL
uninstall:
	@echo -e "$(RED)⚠️  警告: 這個動作會移除 PostgreSQL 及其所有資料！$(NC)"
	@printf "確定要繼續嗎？ (y/N) "; \
	read REPLY; \
	if [ "$$REPLY" = "y" ] || [ "$$REPLY" = "Y" ]; then \
		sudo ./uninstall.sh; \
	else \
		echo -e "$(GREEN)取消解除安裝$(NC)"; \
	fi

## 檢查 PostgreSQL 狀態
check-status:
	@echo -e "$(BLUE)▶ PostgreSQL 狀態檢查$(NC)"
	@./scripts/manage/check-status.sh

## 管理目錄 (check/fix-perms)
manage-dirs:
	@echo -e "$(BLUE)▶ 目錄管理$(NC)"
	@./scripts/manage/manage-dirs.sh

## 快速檢查目錄
check-dirs:
	@./scripts/manage/manage-dirs.sh check

## 修正目錄權限
fix-perms:
	@sudo ./scripts/manage/manage-dirs.sh fix-perms

## 備份配置檔案
backup-config:
	@echo -e "$(BLUE)▶ 備份配置檔案$(NC)"
	@sudo ./scripts/manage/backup-config.sh

## 快速卸載（保留數據）
uninstall-keep-data:
	@echo -e "$(YELLOW)▶ 卸載 PostgreSQL（保留數據）$(NC)"
	@export KEEP_DATA=true && sudo ./uninstall.sh

## 快速卸載（保留配置）
uninstall-keep-config:
	@echo -e "$(YELLOW)▶ 卸載 PostgreSQL（保留配置）$(NC)"
	@export KEEP_CONFIG=true && sudo ./uninstall.sh

## 顯示環境資訊
show-env:
	@echo -e "$(BLUE)▶ 環境資訊$(NC)"
	@echo -e "  $(CYAN)系統記憶體:$(NC) $$(grep MemTotal /proc/meminfo | awk '{print $$2/1024/1024 " GB"}')"
	@echo -e "  $(CYAN)CPU 核心數:$(NC) $$(nproc)"
	@echo -e "  $(CYAN)磁碟空間:$(NC) $$(df -h / | awk 'NR==2 {print $$4 " 可用"}')"
	@if [ -f .env ]; then \
		echo -e "  $(CYAN)PostgreSQL 版本:$(NC) $$(grep PG_FULL_VERSION .env | cut -d'=' -f2)"; \
	fi

## 檢查 SSL 狀態
ssl-status:
	@echo -e "$(BLUE)▶ SSL 狀態檢查$(NC)"
	@./scripts/manage/ssl-status.sh

## 手動更新憑證
cert-renew:
	@echo -e "$(BLUE)▶ 手動更新 SSL 憑證$(NC)"
	@if command -v certbot >/dev/null 2>&1; then \
		sudo certbot renew; \
	else \
		echo -e "$(RED)❌ certbot 未安裝$(NC)"; \
	fi

## 測試 SSL 連線
ssl-test:
	@echo -e "$(BLUE)▶ 測試 SSL 連線$(NC)"
	@if [ -f .env ] && grep -q "SSL_ENABLED=true" .env; then \
		DOMAIN=$$(grep SSL_DOMAIN .env | cut -d'=' -f2); \
		if [ -n "$$DOMAIN" ]; then \
			echo -e "測試連線到: $$DOMAIN"; \
			if psql "host=$$DOMAIN dbname=postgres user=postgres sslmode=require" -c "SELECT 1" >/dev/null 2>&1; then \
				echo -e "$(GREEN)✅ SSL 連線測試成功$(NC)"; \
			else \
				echo -e "$(RED)❌ SSL 連線測試失敗$(NC)"; \
			fi; \
		else \
			echo -e "$(RED)❌ SSL_DOMAIN 未設定$(NC)"; \
		fi; \
	else \
		echo -e "$(RED)❌ SSL 未啟用$(NC)"; \
	fi

## 部署專案到遠端伺服器 (⚠️ 在工作電腦上執行，不是在伺服器上)
deploy:
	@./deploy.sh

## 編輯 pg_hba.conf
edit-pg-hba:
	@echo -e "$(BLUE)▶ 編輯 pg_hba.conf$(NC)"
	@if [ -f /var/lib/pgsql/data/pg_hba.conf ]; then \
		echo -e "$(YELLOW)⚠️  警告: 編輯 pg_hba.conf 會影響連線安全性$(NC)"; \
		printf "確定要繼續嗎？ (y/N) "; \
		read REPLY; \
		if [ "$$REPLY" = "y" ] || [ "$$REPLY" = "Y" ]; then \
			echo -e "$(CYAN)正在開啟編輯器...$(NC)"; \
			if command -v vim >/dev/null 2>&1; then \
				sudo vim /var/lib/pgsql/data/pg_hba.conf; \
			elif command -v nano >/dev/null 2>&1; then \
				sudo nano /var/lib/pgsql/data/pg_hba.conf; \
			else \
				sudo $${EDITOR:-vi} /var/lib/pgsql/data/pg_hba.conf; \
			fi; \
			echo -e "$(YELLOW)編輯完成，需要重新載入配置嗎？$(NC)"; \
			printf "重新載入 PostgreSQL 配置？ (y/N) "; \
			read RELOAD; \
			if [ "$$RELOAD" = "y" ] || [ "$$RELOAD" = "Y" ]; then \
				echo -e "$(BLUE)正在重新載入 PostgreSQL 配置...$(NC)"; \
				if sudo -u postgres /usr/local/pgsql/bin/pg_ctl reload -D /var/lib/pgsql/data; then \
					echo -e "$(GREEN)✅ 配置重新載入成功$(NC)"; \
				else \
					echo -e "$(RED)❌ 配置重新載入失敗，可能需要完全重啟$(NC)"; \
					echo -e "$(YELLOW)建議執行: sudo systemctl restart postgresql$(NC)"; \
				fi; \
			fi; \
		else \
			echo -e "$(GREEN)取消編輯$(NC)"; \
		fi; \
	else \
		echo -e "$(RED)❌ 找不到 pg_hba.conf 檔案$(NC)"; \
		echo -e "$(YELLOW)請確認 PostgreSQL 已正確安裝$(NC)"; \
	fi

.PHONY: help install setup-permissions uninstall check-status manage-dirs check-dirs fix-perms backup-config uninstall-keep-data uninstall-keep-config show-env ssl-status cert-renew ssl-test