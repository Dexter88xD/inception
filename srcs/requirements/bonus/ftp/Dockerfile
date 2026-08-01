FROM debian:12

RUN apt update && \
    apt install -y vsftpd && \
    rm -rf /var/lib/apt/lists/*

RUN groupadd -f www-data && \
    useradd -m -G www-data ftpuser

COPY conf/vsftpd.conf /etc/vsftpd.conf
COPY tools/setup.sh /setup.sh

RUN chmod +x /setup.sh && \
    mkdir -p /var/run/vsftpd/empty

EXPOSE 21 21000-21010

CMD ["/setup.sh"]