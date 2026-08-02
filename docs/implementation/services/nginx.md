# Nginx Service Guide

## Purpose

Nginx is the public edge of the stack. It terminates TLS, serves the reverse-proxy configuration, and routes requests to WordPress and the bonus services by hostname.

## How It Integrates

- It is built from `srcs/requirements/nginx`.
- It publishes host port `443`.
- It receives the domain name as a build argument so the generated certificate and config match the environment.
- It proxies the main site to WordPress.
- It proxies `adminer.<DOMAIN_NAME>`, `static.<DOMAIN_NAME>`, and `uptime.<DOMAIN_NAME>` to the internal services.

## Dockerfile Line By Line

### `srcs/requirements/nginx/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from the build argument.
3. `ARG DOMAIN_NAME=sohamdan.42.fr` - Allow the domain to be injected at build time, with a fallback default.
4. blank line - Separate the argument from package installation.
5. `RUN apt-get update && \` - Refresh package metadata.
6. `    apt-get install -y \` - Start installing Nginx dependencies.
7. `        nginx \` - Install the web server.
8. `        openssl && \` - Install OpenSSL for the self-signed certificate.
9. `    rm -rf /var/lib/apt/lists/*` - Clean cached package lists to reduce image size.
10. blank line - Separate package installation from certificate preparation.
11. `RUN mkdir -p /etc/nginx/ssl` - Create a directory for the TLS certificate and key.
12. blank line - Separate directory creation from certificate generation.
13. `RUN openssl req -x509 -nodes \` - Generate a self-signed X.509 certificate.
14. `    -days 365 \` - Make the certificate valid for one year.
15. `    -newkey rsa:2048 \` - Create a new 2048-bit RSA key.
16. `    -keyout /etc/nginx/ssl/nginx.key \` - Write the private key file.
17. `    -out /etc/nginx/ssl/nginx.crt \` - Write the certificate file.
18. `    -subj "/C=MA/ST=Rabat/L=Rabat/O=42/CN=${DOMAIN_NAME}"` - Set certificate subject fields using the configured domain.
19. blank line - Separate certificate creation from configuration copy.
20. `COPY conf/default.conf /etc/nginx/sites-available/default` - Install the Nginx server block configuration.
21. blank line - Separate config copy from placeholder replacement.
22. `RUN sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/" /etc/nginx/sites-available/default` - Replace the placeholder with the real domain.
23. blank line - Separate config rewriting from enablement.
24. `RUN rm -f /etc/nginx/sites-enabled/default && \` - Remove the default site link shipped by the base image.
25. `    ln -s /etc/nginx/sites-available/default \` - Link the custom config into the enabled sites directory.
26. `          /etc/nginx/sites-enabled/default` - Complete the symlink creation.
27. blank line - Separate site enablement from port metadata.
28. `EXPOSE 443` - Document the HTTPS port.
29. blank line - Separate the port declaration from the runtime command.
30. `CMD ["nginx", "-g", "daemon off;"]` - Run Nginx in the foreground.

### `srcs/requirements/nginx/conf/default.conf`

1. `server {` - Start the main WordPress server block.
2. `    listen 443 ssl;` - Listen on HTTPS.
3. `    server_name __DOMAIN_NAME__;` - Match the configured root domain.
4. blank line - Separate server identity from TLS settings.
5. `    ssl_certificate /etc/nginx/ssl/nginx.crt;` - Point Nginx at the certificate file.
6. `    ssl_certificate_key /etc/nginx/ssl/nginx.key;` - Point Nginx at the private key.
7. blank line - Separate TLS files from protocol limits.
8. `    ssl_protocols TLSv1.2 TLSv1.3;` - Allow only modern TLS versions.
9. blank line - Separate TLS from site root configuration.
10. `    root /var/www/html;` - Serve the WordPress web root.
11. `    index index.php index.html;` - Prefer PHP and HTML index files.
12. blank line - Separate root settings from the main location block.
13. `    location / {` - Match all root requests.
14. `        try_files $uri $uri/ /index.php?$args;` - Let WordPress handle pretty permalinks and fallback routing.
15. `    }` - End the root location block.
16. blank line - Separate site routing from the Adminer redirect.
17. `    location = /adminer {` - Match the exact `/adminer` path.
18. `        return 301 https://adminer.__DOMAIN_NAME__/;` - Redirect legacy requests to the Adminer subdomain.
19. `    }` - End the exact-match redirect.
20. blank line - Separate exact matching from prefix matching.
21. `    location ^~ /adminer/ {` - Match any `/adminer/...` path before regex handling.
22. `        return 301 https://adminer.__DOMAIN_NAME__/;` - Redirect all old Adminer paths to the subdomain.
23. `    }` - End the prefix redirect.
24. blank line - Separate redirect handling from PHP forwarding.
25. `    location ~ \.php$ {` - Match PHP files.
26. `        include fastcgi_params;` - Load the standard FastCGI parameters.
27. `        fastcgi_pass wordpress:9000;` - Forward PHP execution to the WordPress container.
28. `        fastcgi_index index.php;` - Define the default PHP index file.
29. `        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;` - Tell PHP-FPM which file to execute.
30. `    }` - End the PHP location block.
31. `}` - End the WordPress server block.
32. blank line - Separate the main site from the Adminer subdomain.
33. `server {` - Start the Adminer server block.
34. `    listen 443 ssl;` - Listen on HTTPS.
35. `    server_name adminer.__DOMAIN_NAME__;` - Match the Adminer subdomain.
36. blank line - Separate the hostname from TLS settings.
37. `    ssl_certificate /etc/nginx/ssl/nginx.crt;` - Reuse the shared certificate.
38. `    ssl_certificate_key /etc/nginx/ssl/nginx.key;` - Reuse the shared private key.
39. blank line - Separate certificate files from protocol limits.
40. `    ssl_protocols TLSv1.2 TLSv1.3;` - Allow only modern TLS versions.
41. blank line - Separate TLS from proxy rules.
42. `    location / {` - Match all requests on the Adminer host.
43. `        proxy_pass http://adminer:8080;` - Forward requests to the Adminer container.
44. blank line - Separate the upstream target from proxy headers.
45. `        proxy_set_header Host $host;` - Preserve the requested host name.
46. `        proxy_set_header X-Real-IP $remote_addr;` - Forward the client IP.
47. `        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` - Preserve the proxy chain.
48. `        proxy_set_header X-Forwarded-Proto $scheme;` - Preserve the original protocol.
49. `    }` - End the Adminer proxy location.
50. `}` - End the Adminer server block.
51. blank line - Separate Adminer from the static site.
52. `server {` - Start the static-site server block.
53. `    listen 443 ssl;` - Listen on HTTPS.
54. `    server_name static.__DOMAIN_NAME__;` - Match the static-site subdomain.
55. blank line - Separate the hostname from TLS settings.
56. `    ssl_certificate /etc/nginx/ssl/nginx.crt;` - Reuse the shared certificate.
57. `    ssl_certificate_key /etc/nginx/ssl/nginx.key;` - Reuse the shared private key.
58. blank line - Separate certificate files from protocol limits.
59. `    ssl_protocols TLSv1.2 TLSv1.3;` - Allow only modern TLS versions.
60. blank line - Separate TLS from proxy rules.
61. `    location / {` - Match all static-site requests.
62. `        proxy_pass http://static-site:80;` - Forward requests to the static-site container.
63. blank line - Separate the upstream target from proxy headers.
64. `        proxy_set_header Host $host;` - Preserve the requested host name.
65. `        proxy_set_header X-Real-IP $remote_addr;` - Forward the client IP.
66. `        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` - Preserve the proxy chain.
67. `        proxy_set_header X-Forwarded-Proto $scheme;` - Preserve the original protocol.
68. `    }` - End the static-site proxy location.
69. `}` - End the static-site server block.
70. blank line - Separate the static site from Uptime Kuma.
71. `server {` - Start the Uptime Kuma server block.
72. `    listen 443 ssl;` - Listen on HTTPS.
73. `    server_name uptime.__DOMAIN_NAME__;` - Match the Uptime Kuma subdomain.
74. blank line - Separate the hostname from TLS settings.
75. `    ssl_certificate     /etc/nginx/ssl/nginx.crt;` - Reuse the shared certificate.
76. `    ssl_certificate_key /etc/nginx/ssl/nginx.key;` - Reuse the shared private key.
77. blank line - Separate certificate files from protocol limits.
78. `    ssl_protocols TLSv1.2 TLSv1.3;` - Allow only modern TLS versions.
79. blank line - Separate TLS from proxy rules.
80. `    location / {` - Match all monitoring dashboard requests.
81. `        proxy_pass http://uptime-kuma:3001;` - Forward requests to the Uptime Kuma container.
82. blank line - Separate the upstream target from WebSocket support.
83. `        proxy_http_version 1.1;` - Use HTTP/1.1 for upgrade support.
84. blank line - Separate protocol handling from header forwarding.
85. `        proxy_set_header Host $host;` - Preserve the requested host name.
86. `        proxy_set_header Upgrade $http_upgrade;` - Allow protocol upgrades.
87. `        proxy_set_header Connection "upgrade";` - Keep upgraded connections alive.
88. `        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` - Preserve the proxy chain.
89. `        proxy_set_header X-Forwarded-Proto $scheme;` - Preserve the original protocol.
90. `    }` - End the Uptime Kuma proxy location.
91. `}` - End the Uptime Kuma server block.
