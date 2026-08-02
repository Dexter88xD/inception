# Static Site Service Guide

## Purpose

The static-site service serves a personal portfolio page. It is a bonus service that demonstrates hosting a separate site behind the same reverse proxy.

## How It Integrates

- It is built from `srcs/requirements/bonus/static-site`.
- It listens on port `80` inside the Docker network.
- Nginx proxies `static.<DOMAIN_NAME>` to it.
- It serves files directly from `/var/www/html`.

## Dockerfile Line By Line

### `srcs/requirements/bonus/static-site/Dockerfile`

1. `FROM debian:12` - Use Debian 12 as the base image.
2. blank line - Separate the base image from package installation.
3. `RUN apt update && \` - Refresh package metadata.
4. `    apt install -y nginx && \` - Install Nginx for static file serving.
5. `    rm -rf /var/lib/apt/lists/*` - Remove cached package lists to shrink the image.
6. blank line - Separate package installation from file copy.
7. `COPY conf/default.conf /etc/nginx/sites-available/default` - Install the server block configuration.
8. `COPY tools/ /var/www/html/` - Copy the site content into the web root.
9. blank line - Separate the content copy from port metadata.
10. `EXPOSE 80` - Document the HTTP port.
11. blank line - Separate the port declaration from the runtime command.
12. `CMD ["nginx", "-g", "daemon off;"]` - Run Nginx in the foreground.

### `srcs/requirements/bonus/static-site/conf/default.conf`

1. `server {` - Start the static-site server block.
2. `    listen 80;` - Listen on HTTP.
3. `    server_name _;` - Accept any host name.
4. blank line - Separate the server name from the document root.
5. `    root /var/www/html;` - Serve files from the copied web root.
6. `    index index.html;` - Use `index.html` as the default entry file.
7. blank line - Separate the root from request handling.
8. `    location / {` - Match all requests.
9. `        try_files $uri $uri/ =404;` - Return static files or a 404 if the path does not exist.
10. `    }` - End the location block.
11. `}` - End the server block.

### `srcs/requirements/bonus/static-site/tools/index.html`

1. `<!DOCTYPE html>` - Declare HTML5.
2. `<html lang="en">` - Start the document and declare the language.
3. `<head>` - Open the metadata section.
4. `    <meta charset="UTF-8">` - Set UTF-8 encoding.
5. `    <meta name="viewport" content="width=device-width, initial-scale=1.0">` - Make the page responsive on mobile screens.
6. `    <title>Dexter's Portfolio</title>` - Set the browser tab title.
7. `    <link rel="stylesheet" href="style.css">` - Load the stylesheet.
8. `</head>` - Close the head section.
9. blank line - Separate metadata from visible content.
10. `<body>` - Open the page body.
11. blank line - Separate the body from the header.
12. `    <header>` - Start the top banner.
13. `        <h1>Soulaiman Hamdan</h1>` - Display the page owner’s name.
14. `        <p>42 Student • Software Developer • Tech Enthusiast</p>` - Summarize the profile.
15. `    </header>` - Close the header.
16. blank line - Separate the header from the main content.
17. `    <main>` - Open the main page content.
18. blank line - Separate the main wrapper from the about section.
19. `        <section>` - Start the About Me section.
20. `            <h2>About Me</h2>` - Label the section.
21. `            <p>` - Open the descriptive paragraph.
22. `                I'm a student at 42, passionate about systems programming,` - State the first half of the bio.
23. `                networking, Linux, Docker and web development.` - Complete the bio sentence.
24. `            </p>` - Close the paragraph.
25. `        </section>` - Close the About Me section.
26. blank line - Separate About Me from Skills.
27. `        <section>` - Start the Skills section.
28. `            <h2>Skills</h2>` - Label the section.
29. `            <ul>` - Open the unordered list.
30. `                <li>C</li>` - List C.
31. `                <li>C++</li>` - List C++.
32. `                <li>Python</li>` - List Python.
33. `                <li>SQL</li>` - List SQL.
34. `                <li>Docker</li>` - List Docker.
35. `                <li>Linux</li>` - List Linux.
36. `            </ul>` - Close the skills list.
37. `        </section>` - Close the Skills section.
38. blank line - Separate Skills from Projects.
39. `        <section>` - Start the Projects section.
40. `            <h2>Projects</h2>` - Label the section.
41. blank line - Separate the section title from the first project.
42. `            <article>` - Start the Inception project entry.
43. `                <h3>Inception</h3>` - Name the project.
44. `                <p>Containerised WordPress infrastructure using Docker Compose.</p>` - Describe the project.
45. `            </article>` - Close the project entry.
46. blank line - Separate the first project from the second.
47. `            <article>` - Start the Minishell project entry.
48. `                <h3>Minishell</h3>` - Name the project.
49. `                <p>A Unix shell written in C.</p>` - Describe the project.
50. `            </article>` - Close the project entry.
51. blank line - Separate the second project from the third.
52. `            <article>` - Start the Philosophers project entry.
53. `                <h3>Philosophers</h3>` - Name the project.
54. `                <p>Concurrency and multithreading simulation.</p>` - Describe the project.
55. `            </article>` - Close the project entry.
56. blank line - Separate the articles from the section close.
57. `        </section>` - Close the Projects section.
58. blank line - Separate the main content from the footer.
59. `    </main>` - Close the main wrapper.
60. blank line - Separate the main content from the footer.
61. `    <footer>` - Open the footer.
62. `        <p>© 2026 Soulaiman Hamdan</p>` - Display the copyright line.
63. `    </footer>` - Close the footer.
64. blank line - Separate the footer from the document end.
65. `</body>` - Close the body.
66. `</html>` - End the document.

### `srcs/requirements/bonus/static-site/tools/style.css`

1. `* {` - Start the universal selector.
2. `    margin: 0;` - Remove default margins.
3. `    padding: 0;` - Remove default padding.
4. `    box-sizing: border-box;` - Include borders and padding in element width calculations.
5. `}` - End the universal selector.
6. blank line - Separate the reset from body styling.
7. `body {` - Start the body styling block.
8. `    font-family: Arial, Helvetica, sans-serif;` - Choose a clean sans-serif font stack.
9. `    background: #f4f4f4;` - Set a light gray page background.
10. `    color: #222;` - Set the default text color.
11. `    line-height: 1.6;` - Improve text readability.
12. `}` - End the body block.
13. blank line - Separate the body from the header.
14. `header {` - Start the header styling block.
15. `    background: #222;` - Give the header a dark background.
16. `    color: white;` - Make header text white.
17. `    text-align: center;` - Center the header content.
18. `    padding: 40px;` - Add generous spacing around the header.
19. `}` - End the header block.
20. blank line - Separate the header from the main content.
21. `main {` - Start the main content block.
22. `    width: 80%;` - Keep the content narrower than the full viewport.
23. `    max-width: 900px;` - Prevent the content from becoming too wide.
24. `    margin: 40px auto;` - Center the main column.
25. `}` - End the main block.
26. blank line - Separate the main content from sections.
27. `section {` - Start the section styling block.
28. `    background: white;` - Put sections on white cards.
29. `    padding: 20px;` - Add inner spacing.
30. `    margin-bottom: 20px;` - Separate stacked sections.
31. `    border-radius: 8px;` - Round the section corners.
32. `}` - End the section block.
33. blank line - Separate the section block from heading styles.
34. `h2 {` - Start the level-two heading styling block.
35. `    margin-bottom: 15px;` - Add space below section titles.
36. `    color: #333;` - Set a slightly lighter heading color.
37. `}` - End the heading block.
38. blank line - Separate headings from the list styles.
39. `ul {` - Start the unordered list styling block.
40. `    padding-left: 20px;` - Indent list items.
41. `}` - End the list block.
42. blank line - Separate the list from article spacing.
43. `article {` - Start the article styling block.
44. `    margin-top: 15px;` - Add space above each project entry.
45. `}` - End the article block.
46. blank line - Separate the article block from footer styles.
47. `footer {` - Start the footer styling block.
48. `    text-align: center;` - Center the footer text.
49. `    padding: 20px;` - Add spacing inside the footer.
50. `    color: #777;` - Use a muted footer text color.
51. `}` - End the footer block.
