# User Documentation

## What The Stack Provides
This project deploys a simple web stack made of three services:

- MariaDB stores the WordPress database.
- WordPress runs the application layer through PHP-FPM.
- Nginx acts as the public HTTPS reverse proxy.

The stack is intended to expose a single website over HTTPS while keeping the database and PHP service private inside the Docker network.

## Start And Stop The Project
From the repository root, use the Makefile:

```bash
make
```

This builds the images and starts the containers in the background.

To stop the stack:

```bash
make down
```

Other useful commands:

```bash
make restart
make logs
make ps
make fclean
```

## Access The Website And Administration Panel
The website is served over HTTPS on the domain configured in `srcs/.env`. In the current setup, the expected domain is `sohamdan.42.fr`.

After starting the stack, open the website in your browser with:

```text
https://sohamdan.42.fr
```

The WordPress administration panel is available at:

```text
https://sohamdan.42.fr/wp-admin
```

If the domain does not resolve on your machine, add it to your local hosts file so it points to `127.0.0.1`.

## Locate And Manage Credentials
The stack reads runtime credentials and configuration values from `srcs/.env`.

That file contains the values used by MariaDB, WordPress, and Nginx, including database credentials, the WordPress admin account, the regular WordPress user, and the domain name.

If you keep additional local secret material, store it under `secrets/` and avoid committing it to the repository.

## Check That The Services Are Running Correctly
Use the following checks after startup:

```bash
make ps
```

This should show running containers for `mariadb`, `wordpress`, and `nginx`.

You can also inspect the logs:

```bash
make logs
```

The stack is healthy when:

- Nginx is reachable over HTTPS.
- WordPress loads in the browser.
- The admin page accepts the configured credentials.
- The MariaDB and WordPress containers stay up without restart loops.
