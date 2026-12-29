#!/bin/sh
# 저장소마다 최근 빌드 15개만 남긴다. 컨테이너가 시작할 때 한 번, 그 뒤로 하루에 한 번 돈다.
# Jenkins Job을 다시 만들면 번호가 1부터 시작하므로 번호가 아니라 올라온 시각으로 고른다.
KEEP=15

while :; do
    for project in /data/files/*/; do
        ls -1t "$project" | tail -n +$((KEEP + 1)) | while IFS= read -r build; do
            echo "오래된 빌드 삭제: $project$build"
            rm -rf "$project$build"
        done
    done
    sleep 86400
done &
