FROM alpine:3.20
RUN apk add --no-cache nginx ca-certificates curl unzip \
 && curl -fsSL -o /tmp/core.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && unzip -o /tmp/core.zip xray -d /usr/local/bin \
 && chmod +x /usr/local/bin/xray \
 && rm -f /tmp/core.zip \
 && mkdir -p /run/nginx /etc/svc
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
CMD ["/entrypoint.sh"]
