FROM nginx:1.30

# 비어 있는 볼륨은 이 폴더의 소유자를 물려받는다. nginx 사용자가 올라온 파일을 쓸 수 있어야 한다.
RUN mkdir -p /data/files /data/tmp && chown -R nginx:nginx /data

COPY index.html /usr/share/nginx/html/index.html
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
# 이 폴더의 스크립트는 nginx가 뜨기 전에 실행된다. 정리는 그 뒤로 백그라운드에서 계속 돈다.
COPY cleanup.sh /docker-entrypoint.d/90-cleanup.sh

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -fsS http://127.0.0.1/health
