# Pi5-FileServer

K-Drone 팀의 Jenkins 빌드 파일을 모아 두는 파일 서버. Raspberry Pi 5에서 Docker(nginx)로 실행한다.

```
Jenkins ──PUT(토큰)──▶ Pi5-FileServer ──브라우저, curl──▶ 팀원
```

## 명령

| 명령 | 설명 |
| --- | --- |
| `make up` | 빌드하고 실행. 처음이면 업로드 토큰(`.env`)도 만든다 |
| `make down` | 중지. 올라온 파일은 남는다 |
| `make update` | `git pull` 받고 다시 빌드해서 교체한다 |
| `make logs` / `make status` | 로그 / 상태 보기 |
| `make token` | 업로드 토큰 보기 |
| `make builds` | 올라온 빌드 목록과 크기 보기 |
| `make clean KEEP=5` | 저장소마다 최근 5개만 남기고 바로 지운다. `KEEP`을 빼면 15개 |
| `make rm BUILD=STM32-Firmware/12` | 빌드 하나를 지운다 |

Docker 권한 오류가 나면 `sudo usermod -aG docker $USER`를 실행하고 다시 로그인한다.

## 받기

브라우저에서 `http://<Pi5 주소>:8082`를 연다. 토큰은 필요 없다.

빌드 폴더의 **ZIP으로 받기**를 누르면 폴더 전체를 ZIP 하나로 받는다. 압축은 브라우저가 하므로 서버의 파일은 그대로다. 메모리를 쓰므로 아주 큰 폴더는 파일을 하나씩 받는다.

## 올리기

폴더는 없으면 만들어지고, 같은 경로에 다시 올리면 덮어쓴다. 파일 하나는 512MB까지다.

```bash
curl -fsS -H "Authorization: Bearer $UPLOAD_TOKEN" \
     -T build/Debug/KCCI-Drone.elf \
     http://<Pi5 주소>:8082/STM32-Firmware/12/build/Debug/KCCI-Drone.elf
```

경로는 `<저장소>/<빌드 번호>/<파일 경로>`로 맞춘다.

## 주의

- 저장소가 공개되어 있으므로 `.env`를 커밋하지 않는다.
- 같은 네트워크에 있으면 누구나 파일을 받을 수 있다. HTTP만 지원하므로 인터넷에 직접 열지 않는다.
- 저장소마다 최근 빌드 15개만 남기고 하루에 한 번 지운다. 개수는 `cleanup.sh`의 `KEEP`에서 바꾸고 `make up`을 실행한다. 오래 둘 파일은 따로 받아 둔다.
- HTTP로는 지울 수 없다. Pi5에서 `make clean`이나 `make rm`으로 지운다. 지운 파일은 되돌릴 수 없다.
- `docker compose down -v`는 올라온 파일을 모두 지운다.
