# FTP Service Guide

## Purpose

FTP provides file transfer access to the WordPress files. It is a separate public entry point because FTP uses its own protocol and passive data ports.

## How It Integrates

- It is built from `srcs/requirements/bonus/ftp`.
- It mounts `website-volume` at `/var/www/html`.
- It exposes host port `21` plus the passive range `21000-21010`.
- It uses the `ftp_password` Docker secret to set the `ftpuser` password.
- Its FTP root points to the WordPress document root.

## Dockerfile Line By Line

### `srcs/requirements/bonus/ftp/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from package installation.
3. `RUN apt update && \` - Refresh package metadata.
4. `    apt install -y vsftpd && \` - Install the FTP server.
5. `    rm -rf /var/lib/apt/lists/*` - Remove cached package lists to reduce image size.
6. blank line - Separate the package installation from user setup.
7. `RUN groupadd -f www-data && \` - Ensure the `www-data` group exists.
8. `    useradd -m -G www-data ftpuser` - Create the FTP user and add it to the web group.
9. blank line - Separate the user setup from config copy.
10. `COPY conf/vsftpd.conf /etc/vsftpd.conf` - Install the FTP server configuration.
11. `COPY tools/setup.sh /setup.sh` - Copy the startup script into the image.
12. blank line - Separate file copy from permissions and runtime directory creation.
13. `RUN chmod +x /setup.sh && \` - Make the script executable.
14. `    mkdir -p /var/run/vsftpd/empty` - Create the empty chroot helper directory expected by vsftpd.
15. blank line - Separate setup from port metadata.
16. `EXPOSE 21 21000-21010` - Document the control port and passive data range.
17. blank line - Separate the port declaration from the runtime command.
18. `CMD ["/setup.sh"]` - Run the container through the custom bootstrap script.

### `srcs/requirements/bonus/ftp/conf/vsftpd.conf`

1. `listen=YES` - Run vsftpd in standalone mode.
2. `listen_ipv6=NO` - Disable IPv6 listening.
3. blank line - Separate listener settings from authentication settings.
4. `anonymous_enable=NO` - Disallow anonymous FTP logins.
5. blank line - Separate anonymous access from local account access.
6. `local_enable=YES` - Allow local system users to log in.
7. `write_enable=YES` - Permit uploads and file changes.
8. blank line - Separate write access from permission defaults.
9. `local_umask=002` - Make uploaded files group-writable.
10. blank line - Separate permissions from chroot settings.
11. `chroot_local_user=YES` - Jail local users inside their home directory.
12. `allow_writeable_chroot=YES` - Permit writable chroot directories for this setup.
13. blank line - Separate chroot behavior from path mapping.
14. `user_sub_token=$USER` - Expand the user token in the root path.
15. `local_root=/var/www/html` - Point FTP access at the WordPress files.
16. blank line - Separate the root mapping from passive FTP settings.
17. `# Passive FTP` - Mark the passive-mode section.
18. `pasv_enable=YES` - Enable passive FTP mode.
19. `pasv_min_port=21000` - Set the passive port range lower bound.
20. `pasv_max_port=21010` - Set the passive port range upper bound.
21. `pasv_address=sohamdan.42.fr` - Advertise the public host address to clients.
22. blank line - Separate passive settings from logging.
23. `# Logging` - Mark the logging section.
24. `xferlog_enable=YES` - Enable transfer logging.
25. `log_ftp_protocol=YES` - Log FTP protocol commands.
26. blank line - Separate logging from compatibility settings.
27. `# Security compatibility` - Mark the compatibility section.
28. `seccomp_sandbox=NO` - Disable seccomp sandboxing for compatibility in this container.

### `srcs/requirements/bonus/ftp/tools/setup.sh`

1. `#!/bin/bash` - Use Bash to execute the script.
2. `set -e` - Stop if any command fails.
3. blank line - Separate shell setup from password configuration.
4. `echo "ftpuser:$(cat /run/secrets/ftp_password)" | chpasswd` - Set the FTP user password from the secret file.
5. blank line - Separate credential setup from daemon startup.
6. `exec /usr/sbin/vsftpd /etc/vsftpd.conf` - Start the FTP daemon with the custom configuration.
