*This project has been created as part of the 42 curriculum by sohamdan.*

# Inception

## Description
Inception is a system administration project that builds a small but complete web infrastructure with Docker. The goal is to deploy a WordPress site backed by MariaDB and served securely through Nginx, while understanding how containers, networking, persistent storage, and service orchestration work together.

This repository is organized around three services:

- MariaDB for the database layer.
- WordPress with PHP-FPM for the application layer.
- Nginx as the reverse proxy and TLS endpoint.

## Project Description
The project uses Docker to split the infrastructure into isolated services that communicate through a dedicated bridge network. Each service is built from its own Dockerfile and configured through the files under `srcs/requirements/`. The compose file is located at `srcs/docker-compose.yml`, and the build workflow is driven from the root `Makefile`.

The sources included in the project are the Dockerfiles, service configuration files, setup scripts, the compose file, the Makefile, and the `secrets/` directory for sensitive values. WordPress and WP-CLI are fetched from their official upstream sources during container setup, while MariaDB, Nginx, PHP-FPM, and OpenSSL come from Debian 12 packages.

Main design choices:

- One service per container to keep responsibilities separated.
- A dedicated Docker network so Nginx can reach WordPress and WordPress can reach MariaDB without exposing internal services directly.
- Persistent storage for the database and website data so containers can be recreated without losing state.
- HTTPS on port 443 only, with Nginx acting as the public entry point.
- Credentials kept out of the images and handled separately from non-sensitive runtime configuration.

Comparison of the main choices:

| Topic | Choice in this project | Why |
| --- | --- | --- |
| Virtual Machines vs Docker | Docker containers | Lighter weight, faster to rebuild, and better suited to a small service-based stack. |
| Secrets vs Environment Variables | Secrets for sensitive data, environment variables for non-sensitive settings | Credentials should stay out of images and logs, while configuration values such as hostnames or site names are convenient as environment variables. |
| Docker Network vs Host Network | Docker bridge network | Keeps services isolated, gives predictable service names, and avoids exposing internal ports unnecessarily. |
| Docker Volumes vs Bind Mounts | Persistent host-backed storage for database and website data | Data survives container recreation and can be inspected or backed up from the host. |

## Instructions
Requirements before running the project:

1. Install Docker and Docker Compose.
2. Create the host directories used for persistent storage:
	- `/home/sohamdan/data/database`
	- `/home/sohamdan/data/website`
3. Create the runtime configuration file expected by the compose file at `srcs/.env`.
4. Set the domain name to `sohamdan.42.fr` or another value that matches your local DNS or `/etc/hosts` entry.
5. Add a local hosts entry such as `127.0.0.1 sohamdan.42.fr` if you want to access the site by domain.

Run the stack from the repository root:

```bash
make
```

Useful maintenance commands:

```bash
make down
make restart
make logs
make fclean
```

After startup, open the site with HTTPS in your browser using the configured domain.

## Resources
Classic references used to understand and build this project:

- Docker documentation: https://docs.docker.com/
- Docker Compose documentation: https://docs.docker.com/compose/
- WordPress documentation: https://wordpress.org/documentation/
- WP-CLI documentation: https://wp-cli.org/
- MariaDB documentation: https://mariadb.com/kb/en/documentation/
- Nginx documentation: https://nginx.org/en/docs/
- Debian documentation: https://www.debian.org/doc/

AI usage in this project:

- AI was used to draft and polish this README based on the repository contents.
- AI helped organize the project description, installation steps, and comparison sections into a format that satisfies the 42 requirements.
- No project source code or container logic was generated or changed by AI in this step; the content was written to document the existing implementation.
