# The example shop. A static web server is enough to show how releases move.
FROM docker.io/library/busybox:1.37
ARG APP
ARG VERSION
ARG BROKEN=no
RUN mkdir -p /www && echo "ok" > /www/healthz && echo "$VERSION" > /www/version \
 && if [ "$BROKEN" = no ]; then echo "{\"$APP\":[{\"id\":1001}]}" > "/www/$APP"; fi
USER 1000
EXPOSE 8080
CMD ["httpd", "-f", "-v", "-p", "8080", "-h", "/www"]
