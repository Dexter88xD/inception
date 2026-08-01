FROM debian:12

RUN apt update && \
    apt install -y nginx && \
    rm -rf /var/lib/apt/lists/*

COPY conf/default.conf /etc/nginx/sites-available/default
COPY tools/ /var/www/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]