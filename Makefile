.DEFAULT_GOAL := help
.PHONY: help up down update logs status token builds clean rm

help: ## 명령 목록
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

up: .env ## 빌드하고 백그라운드 실행
	docker compose up -d --build

# 업로드 토큰. 처음 한 번만 만든다.
.env:
	@umask 077 && echo "UPLOAD_TOKEN=$$(python3 -c 'import secrets; print(secrets.token_hex(32))')" > $@

down: ## 중지 (올라온 파일은 남는다)
	docker compose down

update: ## git pull 받고 다시 빌드해서 교체 (올라온 파일은 남는다)
	git pull --ff-only
	$(MAKE) up

logs: ## 로그 보기
	docker compose logs -f

status: ## 상태 보기
	docker compose ps

token: .env ## Jenkins에 등록할 업로드 토큰 보기
	@sed -n 's/^UPLOAD_TOKEN=//p' .env

# 실행 중인 컨테이너 안에서 cleanup.sh를 한 번 돌린다. 값은 셸 변수로 넘겨 특수문자가 명령으로 실행되지 않게 한다.
export KEEP BUILD
CLEANUP := docker compose exec -T fileserver /docker-entrypoint.d/90-cleanup.sh

builds: ## 올라온 빌드 목록과 크기 보기
	@$(CLEANUP) list

clean: ## 오래된 빌드 바로 지우기 (기본 15개 남김, 예: make clean KEEP=5)
	@$(CLEANUP) clean "$$KEEP"

rm: ## 빌드 하나 지우기 (예: make rm BUILD=STM32-Firmware/12)
	@$(CLEANUP) rm "$$BUILD"
