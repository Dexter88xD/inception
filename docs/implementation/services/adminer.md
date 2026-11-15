# Adminer Service Guide

## Purpose

Adminer is the lightweight database UI. It lets you inspect and manage MariaDB through a browser instead of using the CLI.

## How It Integrates

- It is built from `srcs/requirements/bonus/adminer`.
- It is reachable only through Nginx at `adminer.<DOMAIN_NAME>`.
- It talks to MariaDB over the private Docker network.
- It stores its downloaded PHP front-end in `adminer-volume`.

## Dockerfile Line By Line

### `srcs/requirements/bonus/adminer/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from package installation.
3. `RUN apt-get update && \` - Refresh package metadata.
4. `    apt-get install -y \` - Start installing packages.
5. `        php8.2-cli \` - Install the PHP command-line runtime used to run the built-in server.
6. `        php-mysql \` - Add MySQL/MariaDB extension support.
7. `        wget && \` - Install the downloader used to fetch Adminer.
8. `    rm -rf /var/lib/apt/lists/*` - Clean package caches to reduce image size.
9. blank line - Separate package installation from filesystem setup.
10. `RUN mkdir -p /var/www/adminer` - Create the directory that will host Adminer.
11. blank line - Separate directory creation from download work.
12. `RUN wget -O /var/www/adminer/index.php \` - Download the latest Adminer PHP file directly into the web root.
13. `    https://www.adminer.org/latest.php` - Fetch the upstream Adminer entry point.
14. blank line - Separate the download from the startup script copy.
15. `COPY tools/setup.sh /setup.sh` - Copy the entry script into the image.
16. blank line - Separate file copy from permissions.
17. `RUN chmod +x /setup.sh` - Make the script executable.
18. blank line - Separate permissions from port metadata.
19. `EXPOSE 8080` - Document the HTTP port used by the built-in PHP server.
20. blank line - Separate the port declaration from the runtime entrypoint.
21. `ENTRYPOINT ["/setup.sh"]` - Start the container through the custom setup script.

### `srcs/requirements/bonus/adminer/tools/setup.sh`

1. `#!/bin/bash` - Use Bash to execute the script.
2. `set -e` - Stop on the first failing command.
3. blank line - Separate shell setup from the final command.
4. `exec php -S 0.0.0.0:8080 -t /var/www/adminer` - Run Adminer with PHP’s built-in web server on all interfaces.
