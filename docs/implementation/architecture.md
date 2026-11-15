# Inception Architecture Guide

This file explains how the full stack works together: which service does what, how traffic flows, which ports are exposed, and where persistence and secrets live.

## High-Level Architecture

The project is a Docker Compose stack built around one private bridge network, `inception-network`.

Public traffic enters only through Nginx on HTTPS. Nginx then proxies requests to the internal services:

- the main WordPress site is served through `wordpress:9000`
- Adminer is proxied to `adminer:8080`
- the bonus static site is proxied to `static-site:80`
- Uptime Kuma is proxied to `uptime-kuma:3001`

MariaDB, Redis, WordPress PHP-FPM, Adminer, the static site, and Uptime Kuma are not published directly to the host. They only listen inside the Docker network.

FTP is the exception: it is exposed directly on the host because the service is meant to be reachable over the FTP protocol, not through the reverse proxy.

## Request Flow

```mermaid
flowchart LR
    U[Browser / Client] -->|443 HTTPS| N[Nginx]
    N --> W[WordPress PHP-FPM :9000]
    N --> A[Adminer :8080]
    N --> S[Static Site :80]
    N --> K[Uptime Kuma :3001]
    W --> M[MariaDB :3306]
    W --> R[Redis :6379]
    F[FTP Client] -->|21 + passive ports| T[vsftpd]
    T --> W
```

The flow is intentionally split by responsibility:

- Nginx handles TLS termination and routing.
- WordPress handles PHP execution and application bootstrap.
- MariaDB stores the WordPress database.
- Redis provides object caching for WordPress.
- Adminer provides database administration through a browser.
- FTP provides file transfer access to the WordPress files.
- The static site is a bonus standalone web page.
- Uptime Kuma monitors services from inside the stack.

## Ports

| Service | Container Port(s) | Host Port(s) | Notes |
| --- | --- | --- | --- |
| Nginx | 443 | 443 | Main public HTTPS entry point |
| WordPress PHP-FPM | 9000 | none | Reached only by Nginx |
| MariaDB | 3306 | none | Database is internal only |
| Adminer | 8080 | none | Reached only through Nginx subdomain |
| Redis | 6379 | none | Internal cache service |
| FTP | 21, 21000-21010 | 21, 21000-21010 | FTP control and passive data ports |
| Static site | 80 | none | Reached only through Nginx subdomain |
| Uptime Kuma | 3001 | none | Reached only through Nginx subdomain |

The host only publishes the ports that are intentionally public. Everything else stays inside the Docker network.

## Persistence

The stack uses Docker volumes with bind-backed storage on the host filesystem:

- `database-volume` -> `/home/sohamdan/data/database`
- `website-volume` -> `/home/sohamdan/data/website`
- `adminer-volume` -> `/home/sohamdan/data/adminer`
- `uptime-volume` -> `/home/sohamdan/data/uptime`

These paths are where the persistent data is stored on the host. Recreating containers does not delete the data as long as those directories remain intact.

## Secrets And Configuration

Non-sensitive settings live in `srcs/.env`, such as:

- `DOMAIN_NAME`
- `DB_NAME`
- `DB_USER`
- `DB_HOST`
- WordPress site and account bootstrap values

Sensitive values live in `secrets/` and are mounted as Docker secrets:

- `db_password`
- `db_root_password`
- `wp_admin_password`
- `wp_user_password`
- `ftp_password`

That split keeps credentials out of the image build context and out of the normal environment file.

## Service Responsibilities

- MariaDB initializes the database and creates the WordPress user.
- WordPress installs the site, creates the admin and subscriber users, and enables Redis caching.
- Nginx creates the TLS certificate, serves the reverse proxy configuration, and routes subdomains.
- Adminer provides a lightweight browser UI for the database.
- Redis supports WordPress cache constants and the Redis plugin.
- FTP exposes the WordPress files through a local FTP account.
- Static site serves a personal portfolio page.
- Uptime Kuma runs a monitoring dashboard inside the same network.

## Running The Stack

The root `Makefile` is the entry point for day-to-day management. It wraps Docker Compose commands for building, starting, stopping, logging, and cleanup.

The build and runtime order is:

1. Compose builds the images.
2. Volumes and secrets are attached.
3. MariaDB starts and initializes storage.
4. WordPress prepares `wp-config.php` and boots the site.
5. Redis starts for cache support.
6. Nginx comes up last as the public edge.

## What To Read Next

- [MariaDB service guide](services/mariadb.md)
- [WordPress service guide](services/wordpress.md)
- [Nginx service guide](services/nginx.md)
- [Adminer service guide](services/adminer.md)
- [Redis service guide](services/redis.md)
- [FTP service guide](services/ftp.md)
- [Static site service guide](services/static-site.md)
- [Uptime Kuma service guide](services/uptime-kuma.md)
