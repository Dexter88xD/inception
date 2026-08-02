# User Documentation

## What The Stack Provides

This project provides a complete WordPress web infrastructure running with Docker.

The main services are:

* **Nginx:** The public entry point of the stack. It handles HTTPS connections and forwards requests to WordPress.
* **WordPress + PHP-FPM:** Runs the website application and processes PHP requests.
* **MariaDB:** Stores all WordPress database information.

Additional bonus services included in the stack:

* **Redis:** Provides object caching support for WordPress.
* **Adminer:** Provides a web interface for managing the database.
* **FTP:** Allows access to the WordPress files through FTP.
* **Uptime Kuma:** Provides service monitoring.

The database and internal services are isolated inside the Docker network. Users access the website through Nginx rather than connecting directly to backend services. Adminer, the static site, and Uptime Kuma are also reachable through dedicated Nginx subdomains instead of direct host-published ports.

---

## Start And Stop The Project

From the repository root, start the project with:

```bash
make
```

This builds the Docker images and starts all services.

To stop the running containers:

```bash
make down
```

Useful management commands:

```bash
make restart   # Restart the stack
make logs      # Display service logs
make ps        # Show running containers
make clean     # Remove containers and images
make fclean    # Full cleanup
```

---

## Access The Website And Administration Panels

The website is available through HTTPS using the configured domain from `srcs/.env`.

Current domain:

```text
https://sohamdan.42.fr
```

The WordPress administration panel can be accessed at:

```text
https://sohamdan.42.fr/wp-admin
```

The database administration interface is available through Adminer:

```text
https://adminer.sohamdan.42.fr
```

The bonus website and monitoring dashboard are available at:

```text
https://static.sohamdan.42.fr
https://uptime.sohamdan.42.fr
```

If the domain does not work, add an entry to your local hosts file:

```text
127.0.0.1 sohamdan.42.fr
```

---

## Locate And Manage Credentials

Credentials are stored outside Docker images.

Configuration values are located in:

```text
srcs/.env
```

The `.env` file should be created as plain `KEY=VALUE` entries next to `srcs/docker-compose.yml`.
It should contain only the non-sensitive values needed by the stack:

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

Use your own domain name, site title, and user details. Keep passwords out of this file.

Sensitive credentials are stored as Docker secrets:

```text
secrets/
```

These files contain values such as:

* MariaDB passwords.
* WordPress administrator credentials.
* FTP credentials.

Credentials should be modified from the host filesystem before rebuilding or restarting the stack.

Do not edit credential files directly inside running containers because changes may be lost when containers are recreated.

---

## Check That The Services Are Running Correctly

To check the running containers:

```bash
make ps
```

All expected services should appear with a running status.

To inspect service logs:

```bash
make logs
```

The stack is working correctly when:

* Nginx responds through HTTPS.
* The WordPress website loads normally.
* The WordPress administration panel is accessible.
* Adminer can connect to the database.
* The static bonus site and Uptime Kuma open through their subdomains.
* Containers remain running without repeated restarts.
* Redis and other bonus services start successfully if enabled.

For additional debugging, individual container logs can be checked with:

```bash
docker logs <container_name>
```
