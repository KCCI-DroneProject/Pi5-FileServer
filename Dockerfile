FROM nginx:1.30

# 비어 있는 볼륨은 이 폴더의 소유자를 물려받는다. nginx 사용자가 올라온 파일을 쓸 수 있어야 한다.
RUN mkdir -p /data/files /data/tmp && chown -R nginx:nginx /data

COPY nginx.conf.template /etc/nginx/templates/default.conf.template

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -fsS http://127.0.0.1/health
