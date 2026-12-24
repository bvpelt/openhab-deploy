FROM alpine:3.22
RUN apk add --no-cache openvpn easy-rsa iptables
COPY entrypoint.sh client.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/client.sh
ENTRYPOINT ["entrypoint.sh"]
