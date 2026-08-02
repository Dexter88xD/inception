*This project has been created as part of the 42 curriculum by sohamdan.*

# Inception

## Description

Inception is a system administration project that builds a small but complete web infrastructure using Docker. The goal is to deploy a secure WordPress website backed by MariaDB and served through Nginx, while learning how containerisation, service isolation, networking, persistence, and infrastructure management work together.

## Project Description

This repository implements the infrastructure as a collection of independent Docker services. Each service has its own Dockerfile and configuration files located under `srcs/requirements/`.

The Docker Compose configuration located at `srcs/docker-compose.yml` defines the services, networks, volumes, and secrets required by the stack. The root `Makefile` provides simple commands to build, start, stop, and manage the complete infrastructure.

The public HTTPS entry points are handled by Nginx and include the main site plus the bonus subdomains `adminer.sohamdan.42.fr`, `static.sohamdan.42.fr`, and `uptime.sohamdan.42.fr`. FTP remains exposed directly on the host because it is a separate service endpoint.

The project sources include:

* Dockerfiles used to create each service image.
* Configuration files for Nginx, MariaDB, WordPress, PHP-FPM, and additional services.
* Startup scripts used to initialise containers.
* Docker Compose configuration.
* Makefile commands.
* Secret files used to store sensitive credentials separately from the images.

The stack uses Debian-based images and includes software components such as Nginx, WordPress, WP-CLI, MariaDB, PHP-FPM, OpenSSL, and the required system packages.

### Main Design Choices

* **One service per container:** Each container has a single responsibility, making the architecture easier to understand, maintain, and debug.
* **Dedicated Docker network:** Services communicate through an isolated bridge network instead of exposing unnecessary ports to the host.
* **Named Docker volumes:** Persistent data is stored separately from containers so database contents and website files survive container recreation.
* **Nginx as the main public entry point:** External HTTPS traffic reaches the Nginx container, which proxies the main WordPress site and the bonus subdomains to their internal services.
* **Docker secrets:** Sensitive information such as passwords is stored outside images and managed separately from normal configuration values.

### Comparison of Main Choices

| Topic                            | Choice in this project                                                | Explanation                                                                                                                                                                                                                                         |
| -------------------------------- | --------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Virtual Machines vs Docker       | Docker containers                                                     | Virtual machines include a complete guest operating system for every instance, making them heavier in terms of resources. Docker containers share the host kernel, start faster, and are better suited for lightweight service-based architectures. |
| Secrets vs Environment Variables | Secrets for sensitive values, environment variables for configuration | Passwords and private credentials should not be stored directly in environment variables or images. Environment variables are appropriate for non-sensitive values such as domain names or service configuration.                                   |
| Docker Network vs Host Network   | Docker bridge network                                                 | A Docker bridge network provides service isolation and internal DNS resolution between containers. Host networking removes this isolation by placing containers directly on the host network.                                                       |
| Docker Volumes vs Bind Mounts    | Named Docker volumes                                                  | Named volumes are managed by Docker and are designed for persistent application data. Bind mounts directly link containers to specific host filesystem paths and are more dependent on the host structure.                                          |

## Instructions

### Prerequisites

Before running the project, ensure that:

1. Docker and Docker Compose are installed.
2. The required persistent data directories exist:

```
/home/sohamdan/data/database
/home/sohamdan/data/website
/home/sohamdan/data/adminer
/home/sohamdan/data/uptime
```

3. The environment configuration file exists:

```
srcs/.env
```

The file should contain plain `KEY=VALUE` pairs for non-sensitive settings only, for example:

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

Passwords are stored separately under `secrets/` and are not part of `.env`.

4. The domain name configured in the environment file is correctly mapped to your machine.

Example hosts file entry:

```
127.0.0.1 sohamdan.42.fr
```

### Running the Project

From the repository root, run:

```bash
make
```

The Makefile will build the required images and start all containers.

Useful management commands:

```bash
make build      # Build images
make start      # Start containers
make stop       # Stop containers
make restart    # Restart containers
make down       # Stop and remove containers
make logs       # Display container logs
make ps         # Show running containers
make clean      # Remove containers and images
make fclean     # Full cleanup including volumes
```

Once the stack is running, access the website through HTTPS using the configured domain name.

Bonus services are also available through their dedicated HTTPS subdomains:

* `https://static.sohamdan.42.fr`
* `https://uptime.sohamdan.42.fr`
* `https://adminer.sohamdan.42.fr`

## Resources

Documentation and references used for this project:

* Docker documentation: https://docs.docker.com/
* Docker Compose documentation: https://docs.docker.com/compose/
* WordPress documentation: https://wordpress.org/documentation/
* WP-CLI documentation: https://wp-cli.org/
* MariaDB documentation: https://mariadb.com/kb/en/documentation/
* Nginx documentation: https://nginx.org/en/docs/
* Debian documentation: https://www.debian.org/doc/

### AI Usage

AI was used during the documentation process to:

* Help structure and improve this README according to the Inception subject requirements.
* Organise explanations about Docker concepts, architecture choices, and comparisons.
* Review documentation clarity and completeness.

AI was not used to replace understanding of the project implementation. The infrastructure design, Dockerfiles, configuration files, and service setup were developed and tested as part of the project work.
