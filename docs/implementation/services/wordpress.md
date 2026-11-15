# WordPress Service Guide

## Purpose

WordPress runs the web application, generates the initial site, creates the administrator and subscriber accounts, and enables Redis-backed caching.

## How It Integrates

- It is built from `srcs/requirements/wordpress`.
- It stores application files in `website-volume` at `/var/www/html`.
- It connects to MariaDB through `DB_HOST` on the private Docker network.
- It depends on MariaDB and Redis.
- Nginx forwards PHP requests to it on port `9000`.
- It receives database and account passwords through Docker secrets.

## Dockerfile Line By Line

### `srcs/requirements/wordpress/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from package installation.
3. `RUN apt-get update && \` - Refresh package metadata.
4. `    apt-get install -y \` - Start installing runtime dependencies.
5. `        php8.2-fpm \` - Install the PHP-FPM runtime for WordPress.
6. `        php8.2-cli \` - Install the PHP CLI used by WP-CLI.
7. `        php8.2-mysql \` - Add PHP support for MariaDB.
8. `        php8.2-redis \` - Add Redis support for WordPress.
9. `        unzip \` - Provide archive extraction support.
10. `        wget \` - Download WordPress and WP-CLI.
11. `        tar && \` - Extract the WordPress archive.
12. `    rm -rf /var/lib/apt/lists/*` - Clean package caches to reduce image size.
13. blank line - Separate package installation from config copy.
14. `COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf` - Replace the default PHP-FPM pool configuration.
15. `COPY tools/setup.sh /setup.sh` - Copy the WordPress bootstrap script.
16. blank line - Separate file copy from permission setup.
17. `RUN chmod +x /setup.sh` - Make the bootstrap script executable.
18. blank line - Separate permissions from runtime metadata.
19. `EXPOSE 9000` - Document the PHP-FPM listening port.
20. blank line - Separate port metadata from container startup.
21. `ENTRYPOINT ["/setup.sh"]` - Run the bootstrap script first.
22. `CMD ["php-fpm8.2", "-F"]` - Start PHP-FPM in the foreground after bootstrap.

### `srcs/requirements/wordpress/conf/www.conf`

1. `[www]` - Define the default PHP-FPM pool.
2. blank line - Separate the pool name from account settings.
3. `user = www-data` - Run worker processes as the web user.
4. `group = www-data` - Run worker processes in the web group.
5. blank line - Separate identity settings from socket settings.
6. `listen = 9000` - Listen on TCP port 9000 for Nginx.
7. blank line - Separate the listen port from ownership.
8. `listen.owner = www-data` - Make the socket owner the web user.
9. `listen.group = www-data` - Make the socket group the web group.
10. blank line - Separate socket ownership from process manager settings.
11. `pm = dynamic` - Use dynamic process management.
12. blank line - Separate the manager mode from capacity limits.
13. `pm.max_children = 5` - Allow up to five PHP worker children.
14. `pm.start_servers = 2` - Start with two workers.
15. `pm.min_spare_servers = 1` - Keep at least one idle worker ready.
16. `pm.max_spare_servers = 3` - Keep at most three idle workers.

### `srcs/requirements/wordpress/tools/setup.sh`

1. `#!/bin/bash` - Use Bash for the script.
2. `set -e` - Stop on the first failing command.
3. blank line - Separate shell setup from secret loading.
4. `DB_PASSWORD="$(cat "${DB_PASSWORD_FILE}")"` - Read the database password from the secret file.
5. `WP_ADMIN_PASSWORD="$(cat "${WP_ADMIN_PASSWORD_FILE}")"` - Read the WordPress admin password from the secret file.
6. `WP_USER_PASSWORD="$(cat "${WP_USER_PASSWORD_FILE}")"` - Read the subscriber password from the secret file.
7. blank line - Separate secret loading from WP-CLI setup.
8. `if [ ! -x /usr/local/bin/wp ]; then` - Check whether WP-CLI is already installed.
9. `    wget -q https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp` - Download the WP-CLI phar binary.
10. `    chmod +x /usr/local/bin/wp` - Make WP-CLI executable.
11. `fi` - End the WP-CLI installation block.
12. blank line - Separate tooling setup from WordPress installation.
13. `if [ ! -f "/var/www/html/wp-config.php" ]; then` - Detect a first-time WordPress install.
14. blank line - Keep the install block visually separated.
15. `    echo "Installing WordPress..."` - Log the install phase.
16. blank line - Separate logging from directory setup.
17. `    mkdir -p /var/www/html` - Ensure the web root exists.
18. blank line - Separate directory creation from download work.
19. `    cd /var/www` - Move to the parent directory for extraction.
20. blank line - Separate location change from download.
21. `    wget -q https://wordpress.org/latest.tar.gz` - Download the latest WordPress archive.
22. blank line - Separate download from extraction.
23. `    tar -xzf latest.tar.gz` - Extract the WordPress archive.
24. blank line - Separate extraction from file copy.
25. `    cp -r wordpress/. /var/www/html/` - Copy the WordPress files into the web root.
26. blank line - Separate the copy from cleanup.
27. `    rm -rf wordpress latest.tar.gz` - Remove the temporary archive and extracted folder.
28. blank line - Separate cleanup from config creation.
29. `    cp /var/www/html/wp-config-sample.php \` - Start creating `wp-config.php` from the sample file.
30. `       /var/www/html/wp-config.php` - Write the new config file.
31. blank line - Separate config creation from database substitution.
32. `    echo "Configuring WordPress database..."` - Log the database config step.
33. blank line - Separate logging from config edits.
34. `    sed -i "s/database_name_here/${DB_NAME}/" \` - Replace the sample database name.
35. `        /var/www/html/wp-config.php` - Apply the edit to `wp-config.php`.
36. blank line - Separate the database name replacement from the username replacement.
37. `    sed -i "s/username_here/${DB_USER}/" \` - Replace the sample database username.
38. `        /var/www/html/wp-config.php` - Apply the username edit.
39. blank line - Separate the username replacement from the password replacement.
40. `    sed -i "s/password_here/${DB_PASSWORD}/" \` - Replace the sample database password.
41. `        /var/www/html/wp-config.php` - Apply the password edit.
42. blank line - Separate the password replacement from the host replacement.
43. `    sed -i "s/localhost/${DB_HOST}/" \` - Replace the local host placeholder with the MariaDB service name.
44. `        /var/www/html/wp-config.php` - Apply the host edit.
45. blank line - Close the first-install block.
46. `fi` - End the `wp-config.php` creation block.
47. blank line - Separate file creation from WordPress site installation.
48. `if ! wp core is-installed --path=/var/www/html --allow-root >/dev/null 2>&1; then` - Check whether WordPress is already installed.
49. `    echo "Installing WordPress site..."` - Log the site installation step.
50. `    wp core install \` - Run the WordPress core installer.
51. `        --path=/var/www/html \` - Point WP-CLI at the site directory.
52. `        --allow-root \` - Allow the command to run as root inside the container.
53. `        --url="https://${DOMAIN_NAME}" \` - Set the public site URL.
54. `        --title="${WP_SITE_TITLE}" \` - Set the site title.
55. `        --admin_user="${WP_ADMIN_USER}" \` - Create the admin account login.
56. `        --admin_password="${WP_ADMIN_PASSWORD}" \` - Set the admin password.
57. `        --admin_email="${WP_ADMIN_EMAIL}"` - Set the admin email address.
58. blank line - Separate the core install from subscriber creation.
59. `    echo "Creating additional WordPress user..."` - Log the subscriber creation step.
60. `    wp user create \` - Create a normal WordPress user.
61. `        --path=/var/www/html \` - Target the site directory.
62. `        --allow-root \` - Allow root execution.
63. `        "${WP_USER_LOGIN}" \` - Set the subscriber username.
64. `        "${WP_USER_EMAIL}" \` - Set the subscriber email.
65. `        --user_pass="${WP_USER_PASSWORD}" \` - Set the subscriber password.
66. `        --role=subscriber` - Give the user the subscriber role.
67. `fi` - End the first-run installation block.
68. blank line - Separate install logic from Redis configuration.
69. `echo "Configuring Redis cache..."` - Log the cache setup step.
70. blank line - Separate logging from WordPress config changes.
71. `wp config set WP_CACHE true \` - Enable WordPress caching.
72. `    --path=/var/www/html \` - Target the site directory.
73. `    --allow-root \` - Allow root execution.
74. `    --raw \` - Write the value as a literal constant.
75. `    --type=constant` - Store the setting as a PHP constant.
76. blank line - Separate the cache flag from the Redis host setting.
77. `wp config set WP_REDIS_HOST "'redis'" \` - Point WordPress to the Redis container by service name.
78. `    --path=/var/www/html \` - Target the site directory.
79. `    --allow-root \` - Allow root execution.
80. `    --raw \` - Write the literal constant value.
81. `    --type=constant` - Store it as a PHP constant.
82. blank line - Separate the host setting from the port setting.
83. `wp config set WP_REDIS_PORT 6379 \` - Set the Redis port.
84. `    --path=/var/www/html \` - Target the site directory.
85. `    --allow-root \` - Allow root execution.
86. `    --raw \` - Write the literal numeric value.
87. `    --type=constant` - Store it as a PHP constant.
88. blank line - Separate the port from the graceful fallback flag.
89. `wp config set WP_REDIS_GRACEFUL true \` - Tell the plugin to fail gracefully if Redis is unavailable.
90. `    --path=/var/www/html \` - Target the site directory.
91. `    --allow-root \` - Allow root execution.
92. `    --raw \` - Write the literal boolean value.
93. `    --type=constant` - Store it as a PHP constant.
94. blank line - Separate config constants from plugin handling.
95. `if ! wp plugin is-installed redis-cache --path=/var/www/html --allow-root >/dev/null 2>&1; then` - Check whether the Redis plugin is already installed.
96. `    wp plugin install redis-cache \` - Install the Redis Object Cache plugin.
97. `        --path=/var/www/html \` - Target the site directory.
98. `        --allow-root \` - Allow root execution.
99. `        --activate` - Activate the plugin immediately.
100. `else` - Handle the already-installed case.
101. `    wp plugin activate redis-cache \` - Ensure the plugin is active.
102. `        --path=/var/www/html \` - Target the site directory.
103. `        --allow-root` - Allow root execution.
104. `fi` - End the plugin install/activate block.
105. blank line - Separate plugin handling from cache enabling.
106. `wp redis enable \` - Enable the Redis Object Cache integration.
107. `    --path=/var/www/html \` - Target the site directory.
108. `    --allow-root` - Allow root execution.
109. blank line - Separate Redis activation from filesystem permissions.
110. `echo "Setting permissions..."` - Log the permission fix-up step.
111. blank line - Separate logging from ownership changes.
112. `chown -R www-data:www-data /var/www/html` - Give the web server ownership of the WordPress files.
113. blank line - Separate ownership from mode adjustments.
114. `find /var/www/html -type d -exec chmod 775 {} \;` - Give directories group write access.
115. `find /var/www/html -type f -exec chmod 664 {} \;` - Give files group read/write access.
116. blank line - Separate permissions from final startup.
117. `echo "Starting PHP-FPM..."` - Log the service startup.
118. blank line - Separate logging from the final process handoff.
119. `exec "$@"` - Replace the shell with the PHP-FPM command passed by Docker.
