FROM cloudflare/cloudflared:latest AS cf

FROM ghcr.io/margbug01/mydouyin-web:latest
COPY --from=cf --chmod=755 /usr/local/bin/cloudflared /usr/local/bin/cloudflared
ENTRYPOINT ["/bin/sh", "-c"]
CMD ["if [ -n \"$CF_TUNNEL_TOKEN\" ]; then /usr/local/bin/cloudflared tunnel --no-autoupdate run --token \"$CF_TUNNEL_TOKEN\" & fi; BIN=$(command -v mydouyin-web || ls /usr/local/bin/mydouyin* /app/mydouyin* /mydouyin* 2>/dev/null | head -n 1); exec \"$BIN\""]
