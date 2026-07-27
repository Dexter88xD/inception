FROM debian:12

ARG DOMAIN_NAME=sohamdan.42.fr

RUN apt-get update && \
    apt-get install -y \
        nginx \
        openssl && \
    rm -rf /var/lib/apt/lists/*


RUN mkdir -p /etc/nginx/ssl


RUN openssl req -x509 -nodes \
    -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/nginx.key \
    -out /etc/nginx/ssl/nginx.crt \
    -subj "/C=MA/ST=Rabat/L=Rabat/O=42/CN=${DOMAIN_NAME}"


COPY conf/default.conf /etc/nginx/sites-available/default

RUN sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/" /etc/nginx/sites-available/default


RUN rm -f /etc/nginx/sites-enabled/default && \
    ln -s /etc/nginx/sites-available/default \
          /etc/nginx/sites-enabled/default


EXPOSE 443


CMD ["nginx", "-g", "daemon off;"]