# Redis Service Guide

## Purpose

Redis provides in-memory caching for WordPress. The WordPress bootstrap enables the Redis Object Cache plugin and points it at this service.

## How It Integrates

- It is built from `srcs/requirements/bonus/redis`.
- It listens on port `6379` inside the Docker network.
- WordPress uses it through the service name `redis`.
- It is not published to the host.

## Dockerfile Line By Line

### `srcs/requirements/bonus/redis/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from package installation.
3. `RUN apt update && \` - Refresh the package metadata.
4. `    apt install -y redis-server && \` - Install Redis Server.
5. `    rm -rf /var/lib/apt/lists/*` - Remove cached package lists to keep the image smaller.
6. blank line - Separate package installation from config copy.
7. `COPY conf/redit.conf /etc/redis/redis.conf` - Install the Redis configuration file.
8. blank line - Separate the config copy from port metadata.
9. `EXPOSE 6379` - Document the Redis port.
10. blank line - Separate the port declaration from the runtime command.
11. `CMD ["redis-server", "/etc/redis/redis.conf"]` - Start Redis with the custom config file.

### `srcs/requirements/bonus/redis/conf/redit.conf`

1. `bind 0.0.0.0` - Allow connections from the Docker network.
2. `protected-mode no` - Disable Redis protected mode because the service is network-isolated already.
3. `port 6379` - Use the standard Redis port.
4. `daemonize no` - Keep Redis in the foreground.
5. `save ""` - Disable snapshot saves.
6. `appendonly no` - Disable append-only file persistence.
