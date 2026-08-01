#!/bin/bash
set -e

echo "ftpuser:$(cat /run/secrets/ftp_password)" | chpasswd

exec /usr/sbin/vsftpd /etc/vsftpd.conf