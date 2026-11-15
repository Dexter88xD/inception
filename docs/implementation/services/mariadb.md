# MariaDB Service Guide

## Purpose

MariaDB is the database backend for WordPress. It stores the WordPress schema, application data, and user records in persistent storage.

## How It Integrates

- It is built from `srcs/requirements/mariadb`.
- It uses the `database-volume` volume for `/var/lib/mysql`.
- It receives `db_password` and `db_root_password` as Docker secrets.
- WordPress connects to it over the private Docker network on port `3306`.
- Adminer also connects to it internally.

## Dockerfile Line By Line

### `srcs/requirements/mariadb/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from the install step.
3. `RUN apt-get update && \` - Refresh the package index before installing software.
4. `    apt-get install -y mariadb-server && \` - Install the MariaDB server package.
5. `    rm -rf /var/lib/apt/lists/*` - Remove cached package lists to keep the image small.
6. blank line - Separate package installation from file copy steps.
7. `COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf` - Replace the default MariaDB server config.
8. `COPY tools/setup.sh /setup.sh` - Copy the startup script into the image.
9. blank line - Separate file copy from permission setup.
10. `RUN chmod +x /setup.sh && \` - Make the startup script executable.
11. `    mkdir -p /run/mysqld && \` - Create the runtime socket directory.
12. `    chown mysql:mysql /run/mysqld` - Give MariaDB ownership of the runtime directory.
13. blank line - Separate build setup from runtime metadata.
14. `EXPOSE 3306` - Document the MariaDB listening port.
15. blank line - Separate port metadata from the entrypoint.
16. `ENTRYPOINT ["/setup.sh"]` - Run the bootstrap script when the container starts.

### `srcs/requirements/mariadb/conf/50-server.cnf`

1. `[mysqld]` - Start the MariaDB server configuration section.
2. `user = mysql` - Run the server as the `mysql` user.
3. `bind-address = 0.0.0.0` - Listen on all container interfaces so other containers can connect.
4. `port=3306` - Use the standard MariaDB port.
5. `datadir = /var/lib/mysql` - Keep database files in the persistent data directory.

### `srcs/requirements/mariadb/tools/setup.sh`

1. `#!/bin/bash` - Use Bash to execute the script.
2. `set -e` - Stop immediately if any command fails.
3. blank line - Separate shell setup from secret loading.
4. `DB_PASSWORD="$(cat "${DB_PASSWORD_FILE}")"` - Read the application database password from the mounted secret file.
5. `MARIADB_ROOT_PASSWORD="$(cat "${MARIADB_ROOT_PASSWORD_FILE}")"` - Read the root password from the mounted secret file.
6. blank line - Separate secret loading from initialization checks.
7. `# Initialise MariaDB data directory if empty` - Explain the next bootstrap block.
8. `if [ ! -d "/var/lib/mysql/mysql" ]; then` - Detect a first-time database initialization.
9. `    echo "Initializing MariaDB system tables..."` - Print a bootstrap message.
10. `    mariadb-install-db \` - Create the system tables for a fresh database directory.
11. `        --user=mysql \` - Run the initialization as the MariaDB user.
12. `        --datadir=/var/lib/mysql` - Initialize the persistent data directory.
13. `fi` - End the first-run initialization block.
14. blank line - Separate initialization from the temporary server startup.
15. `# Start temporary server only for configuration` - Explain why a short-lived server is started.
16. `echo "Starting temporary MariaDB..."` - Log the temporary startup phase.
17. `mariadbd \` - Start the server process.
18. `    --user=mysql \` - Run the temporary server under the MariaDB user.
19. `    --skip-networking &` - Start without external networking so the script can configure it safely in the background.
20. `pid="$!"` - Store the background process ID for later shutdown.
21. blank line - Separate process startup from readiness polling.
22. `until mariadb-admin ping --silent >/dev/null 2>&1; do` - Wait until the temporary server responds.
23. `    sleep 1` - Poll once per second.
24. `done` - Exit the wait loop when the server is ready.
25. blank line - Separate readiness polling from database creation.
26. `# Create application database only if it doesn't exist` - Explain the next idempotent bootstrap block.
27. `if [ ! -d "/var/lib/mysql/${DB_NAME}" ]; then` - Check whether the application database already exists on disk.
28. `    echo "Creating database and user..."` - Log the creation step.
29. `mariadb <<EOF` - Open a SQL heredoc session against the temporary server.
30. `CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;` - Create the WordPress database if needed.
31. blank line - Separate SQL statements for readability.
32. `CREATE USER IF NOT EXISTS '${DB_USER}'@'%'` - Create the WordPress database user for remote container access.
33. `IDENTIFIED BY '${DB_PASSWORD}';` - Set the application user password.
34. blank line - Separate user creation from privilege assignment.
35. `GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.*` - Grant access to the WordPress database.
36. `TO '${DB_USER}'@'%';` - Allow the WordPress user to connect from any container host.
37. blank line - Separate privileges from root password setup.
38. `ALTER USER 'root'@'localhost'` - Update the MariaDB root account.
39. `IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';` - Set the root password from the secret.
40. blank line - Separate password changes from privilege refresh.
41. `FLUSH PRIVILEGES;` - Make MariaDB reload the changed account permissions.
42. `EOF` - End the SQL heredoc.
43. `else` - Handle the already-initialized case.
44. `    echo "Database ${DB_NAME} already exists. Skipping setup."` - Avoid recreating an existing installation.
45. `fi` - End the idempotent database creation block.
46. blank line - Separate database setup from shutdown.
47. `echo "Stopping temporary MariaDB..."` - Log the temporary shutdown.
48. `mariadb-admin \` - Ask MariaDB to stop cleanly.
49. `    -u root \` - Authenticate as root.
50. `    -p"${MARIADB_ROOT_PASSWORD}" \` - Provide the root password from the secret.
51. `    shutdown` - Stop the temporary server.
52. blank line - Separate shutdown from process synchronization.
53. `wait "$pid"` - Wait for the temporary background process to exit.
54. blank line - Separate bootstrap work from the final daemon start.
55. `# Start server` - Introduce the final long-running process.
56. `echo "Starting MariaDB..."` - Log the real service startup.
57. blank line - Separate logging from the final exec.
58. `exec su mysql -s /bin/bash -c "mariadbd"` - Replace the shell with the MariaDB server running as the `mysql` user.
