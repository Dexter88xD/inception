FROM debian:12

RUN apt-get update && \
    apt-get install -y --no-install-recommends git nodejs npm && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN git clone --branch 1.23.16 --depth 1 \
    https://github.com/louislam/uptime-kuma.git /opt/uptime-kuma

WORKDIR /opt/uptime-kuma

RUN npm run setup
# RUN npm install
# RUN npm run build

COPY tools/setup.sh /setup.sh
RUN chmod +x /setup.sh

EXPOSE 3001

ENTRYPOINT ["/setup.sh"]