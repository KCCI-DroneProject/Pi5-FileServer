#!/bin/sh
# 저장소마다 최근 빌드 15개만 남긴다. 컨테이너가 시작할 때 한 번, 그 뒤로 하루에 한 번 돈다.
# Jenkins Job을 다시 만들면 번호가 1부터 시작하므로 번호가 아니라 올라온 시각으로 고른다.
#
# 인자를 주면 한 번만 실행하고 끝난다. (Makefile의 builds, clean, rm이 쓴다)
#   list                     빌드 목록
#   clean [개수]             저장소마다 최근 [개수]개만 남긴다
#   rm <저장소>/<빌드 번호>  빌드 하나를 지운다
KEEP=15
FILES=/data/files

clean() {
    for project in "$FILES"/*/; do
        [ -d "$project" ] || continue
        ls -1t "$project" | tail -n +$(($1 + 1)) | while IFS= read -r build; do
            echo "오래된 빌드 삭제: $project$build"
            rm -rf "$project$build"
        done
    done
}

case "${1:-}" in
    '')
        while :; do
            clean "$KEEP"
            sleep 86400
        done &
        ;;
    list)
        for project in "$FILES"/*/; do
            [ -d "$project" ] || continue
            ls -1t "$project" | while IFS= read -r build; do
                size=$(du -sh "$project$build" | cut -f1)
                echo "$(date -r "$project$build" '+%Y-%m-%d %H:%M')  $size  $(basename "$project")/$build"
            done
        done
        ;;
    clean)
        keep=${2:-$KEEP}
        # 0을 허용하면 모든 빌드가 지워진다. 앞의 0은 8진수로 읽히므로 함께 막는다.
        case "$keep" in
            0* | *[!0-9]*) echo "KEEP은 1 이상의 숫자여야 한다: $keep" >&2; exit 1 ;;
        esac
        clean "$keep"
        echo "정리 끝. 저장소마다 최근 ${keep}개를 남겼다."
        ;;
    rm)
        # <저장소>/<빌드 번호>만 받는다. 저장소 전체나 바깥 경로를 지우지 않게 한다.
        case "${2:-}" in
            /* | */ | .* | */.* | */*/*) valid= ;;
            */*) valid=1 ;;
            *) valid= ;;
        esac
        [ "$valid" ] || { echo "BUILD=<저장소>/<빌드 번호>로 적는다. 예: make rm BUILD=STM32-Firmware/12" >&2; exit 1; }
        [ -e "$FILES/$2" ] || { echo "없는 빌드: $2" >&2; exit 1; }
        rm -rf "$FILES/$2" && echo "삭제: $2"
        ;;
    *)
        echo "모르는 명령: $1" >&2
        exit 1
        ;;
esac
