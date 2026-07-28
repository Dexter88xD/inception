# Developer Documentation

## Environment Setup From Scratch
Before launching the project, prepare the local machine with:

- Docker and Docker Compose.
- A domain entry for the project, such as `sohamdan.42.fr` mapped to `127.0.0.1` in the local hosts file.
- The host directories used by the persistent volumes:
  - `/home/sohamdan/data/database`
  - `/home/sohamdan/data/website`

Create the runtime configuration file expected by the compose file at `srcs/.env`. It must provide the database, WordPress, and domain variables used by the containers.

Keep any local secret material outside the image builds. The repository already includes a root `secrets/` directory for this purpose, while the compose file consumes runtime values from `srcs/.env`.

## Build And Launch
The project is managed from the repository root with the Makefile:

```bash
make
```

This runs the equivalent of building the images and starting the stack with Docker Compose.

If you want to build without starting containers:

```bash
make build
```

The Docker Compose configuration used by the project is located at `srcs/docker-compose.yml`.

## Container And Volume Management
Useful commands provided by the Makefile:

```bash
make down
make start
make stop
make restart
make logs
make ps
make clean
make fclean
```

The persistent storage is configured in the compose file through two bind-backed Docker volumes:

- `database-volume` stores MariaDB data at `/home/sohamdan/data/database`.
- `website-volume` stores the WordPress files at `/home/sohamdan/data/website`.

Because the data lives on the host, container recreation does not erase the database or the WordPress installation files.

## Data Storage And Persistence
The project keeps state outside the containers to make rebuilds safe.

- MariaDB data is stored under `/home/sohamdan/data/database`.
- WordPress site files are stored under `/home/sohamdan/data/website`.

The service definitions in `srcs/docker-compose.yml` mount those paths into the containers, so the data persists across `down`, rebuilds, and container replacement as long as the host directories remain intact.

If you need to reset the stack completely, remove the host data directories only after confirming that you no longer need the stored database or website files.