FROM nginx:alpine

LABEL org.opencontainers.image.title="Codyssey Developer Workshop"
LABEL org.opencontainers.image.description="A reproducible static web server for the E1 developer workstation mission"
LABEL org.opencontainers.image.source="https://github.com/Zero-error123/codyssey"

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY site/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=10s --timeout=3s --start-period=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1/health || exit 1
