# Developer Documentation

## Environment Setup From Scratch

Before building the project, prepare the development environment with:

* Docker installed.
* Docker Compose installed.
* A local domain entry pointing the project domain to the machine.

Example hosts file entry:

```text
127.0.0.1 sohamdan.42.fr
```

Create the directories used by the persistent Docker volume storage:

```text
/home/sohamdan/data/database
/home/sohamdan/data/website
/home/sohamdan/data/adminer
/home/sohamdan/data/uptime
```

Create the runtime configuration file:

```text
srcs/.env
```

The `.env` file uses standard `KEY=VALUE` lines and must be placed next to `srcs/docker-compose.yml`.
It contains only non-sensitive configuration values used by Docker Compose and the startup scripts.

Example structure:

```env
DOMAIN_NAME=sohamdan.42.fr
DB_NAME=wordpress
DB_USER=wp_user
DB_HOST=mariadb
WP_SITE_TITLE=Inception
WP_ADMIN_USER=admin
WP_ADMIN_EMAIL=admin@example.com
WP_USER_LOGIN=subscriber
WP_USER_EMAIL=subscriber@example.com
```

Notes:

* `DOMAIN_NAME` is used by Nginx and WordPress.
* `DB_NAME`, `DB_USER`, and `DB_HOST` are used by WordPress and MariaDB.
* `WP_SITE_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER_LOGIN`, and `WP_USER_EMAIL` are used during the WordPress first-time setup.
* Passwords are not stored in `.env`; they are kept in the `secrets/` directory and mounted as Docker secrets.

Sensitive information such as passwords is stored separately in the project's `secrets/` directory and injected into the containers during startup.

The Docker images do not contain credentials or persistent application data.

Public access is intentionally limited to the HTTPS reverse proxy and FTP. Adminer, the static site, and Uptime Kuma are served through Nginx subdomains rather than direct host-published ports.

---

## Build And Launch

The project is managed from the repository root using the Makefile.

Build and start the complete infrastructure:

```bash
make
```

This command builds the required Docker images and launches the services defined in:

```text
srcs/docker-compose.yml
```

Nginx handles the public HTTPS entry points for:

* `sohamdan.42.fr`
* `static.sohamdan.42.fr`
* `uptime.sohamdan.42.fr`
* `adminer.sohamdan.42.fr`

FTP remains exposed directly on the host, while MariaDB, WordPress, Redis, Adminer, static-site, and Uptime Kuma stay on the internal Docker network.

To build the images without starting containers:

```bash
make build
```

The project can also be managed directly with Docker Compose when debugging:

```bash
docker compose -f srcs/docker-compose.yml up --build
```

---

## Container Management

The Makefile provides shortcuts for common operations:

```bash
make start
make stop
make restart
make down
make logs
make ps
make clean
make fclean
```

Useful Docker commands for development and debugging:

```bash
docker ps
docker logs <container_name>
docker exec -it <container_name> bash
docker inspect <container_name>
```

These commands allow developers to check container status, inspect configuration, access running containers, and troubleshoot services.

---

## Volume Management And Persistence

The project uses Docker **named volumes** to store persistent application data.

The volumes are configured in `srcs/docker-compose.yml`:

| Volume            | Purpose                 | Storage location               |
| ----------------- | ----------------------- | ------------------------------ |
| `database-volume` | MariaDB database files  | `/home/sohamdan/data/database` |
| `website-volume`  | WordPress website files | `/home/sohamdan/data/website`  |
| `adminer-volume`  | Adminer data            | `/home/sohamdan/data/adminer`  |
| `uptime-volume`   | Uptime Kuma data        | `/home/sohamdan/data/uptime`   |

These are Docker-managed named volumes using the local volume driver. They allow application data to persist independently from the lifecycle of containers.

Removing and recreating containers does not delete the stored data:

```bash
docker compose down
docker compose up --build
```

The database, WordPress files, and bonus-service data remain available because they are stored in volumes rather than inside containers.

---

## Data Storage And Resetting The Project

Persistent data is kept outside the container filesystem:

* MariaDB stores its database files in `database-volume`.
* WordPress stores website files in `website-volume`.
* Bonus services use their own dedicated volumes.

To completely reset the project, remove the Docker volumes and their stored data only after confirming that backups are not required.

A full cleanup can be performed with:

```bash
make fclean
```

After removing persistent storage, the next project launch will create a fresh installation.
