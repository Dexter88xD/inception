# Uptime Kuma Service Guide

## Purpose

Uptime Kuma is the monitoring dashboard for the stack. It can be used to track the availability of services from inside the same Docker network.

## How It Integrates

- It is built from `srcs/requirements/bonus/uptime-kuma`.
- It stores its data in `uptime-volume` at `/opt/uptime-kuma/data`.
- Nginx proxies `uptime.<DOMAIN_NAME>` to it on port `3001`.
- It is not published directly to the host.

## Dockerfile Line By Line

### `srcs/requirements/bonus/uptime-kuma/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from package installation.
3. `RUN apt-get update && \` - Refresh package metadata.
4. `    apt-get install -y --no-install-recommends git nodejs npm && \` - Install the tools needed to fetch and run Uptime Kuma.
5. `    apt-get clean && \` - Clean apt caches after installation.
6. `    rm -rf /var/lib/apt/lists/*` - Remove package lists to shrink the image.
7. blank line - Separate package installation from source retrieval.
8. `RUN git clone --branch 1.23.16 --depth 1 \` - Clone a pinned release of Uptime Kuma.
9. `    https://github.com/louislam/uptime-kuma.git /opt/uptime-kuma` - Place the source in `/opt/uptime-kuma`.
10. blank line - Separate the clone from the working directory.
11. `WORKDIR /opt/uptime-kuma` - Set the working directory for later commands.
12. blank line - Separate the workdir from the setup step.
13. `RUN npm run setup` - Install the application dependencies and initialize the project.
14. `# RUN npm install` - Documented but disabled manual install step.
15. `# RUN npm run build` - Documented but disabled build step.
16. blank line - Separate the commented notes from the entry script copy.
17. `COPY tools/setup.sh /setup.sh` - Copy the container entry script.
18. `RUN chmod +x /setup.sh` - Make the script executable.
19. blank line - Separate permissions from port metadata.
20. `EXPOSE 3001` - Document the web UI port.
21. blank line - Separate the port declaration from the entrypoint.
22. `ENTRYPOINT ["/setup.sh"]` - Start the container through the bootstrap script.

### `srcs/requirements/bonus/uptime-kuma/tools/setup.sh`

1. `#!/bin/bash` - Use Bash to execute the script.
2. `set -e` - Stop if any command fails.
3. blank line - Separate shell setup from the final startup commands.
4. `cd /opt/uptime-kuma` - Ensure the process starts from the application directory.
5. blank line - Separate the directory change from the process handoff.
6. `exec npm run start` - Launch Uptime Kuma in the foreground.