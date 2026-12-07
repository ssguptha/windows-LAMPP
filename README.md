
# (Local)AMPP/LAMPP – Local Apache, MariaDB & PHP Platform
## A Lightweight PHP Development Environment for Windows

A simple, portable local development stack for Windows, built around the essentials: **Apache, MariaDB and PHP.**

No unnecessary services, no complicated setup, and no need to replace your existing development environment.

## Why I Built This

I've been using XAMPP for all my projects for years. However, one thing I always found inconvenient was having to work with a single PHP version at a time.

This becomes a problem when you're maintaining older projects that require a specific PHP version while simultaneously working on newer projects that use a different version.

As a freelancer, I occasionally take on projects that require minor fixes, major changes, or maintenance work across different PHP versions. I prefer to keep the PHP version in my primary development environment consistent for projects I build from scratch. In my case, that's still XAMPP.

However, I wanted the flexibility to work on projects requiring different PHP versions without having to modify or disturb my existing XAMPP installation.

I also realised that I don't really need all the additional tools and services that come bundled with XAMPP most of the time. For my day-to-day PHP development, Apache, MariaDB and PHP are usually all I need.

So, I decided to build something of my own.

## The Idea

The idea behind (Local)AMPP is simple:

- Keep things lightweight, with just Apache, MariaDB and PHP.
- Provide an option to choose between **5 different PHP versions** (with the possibility of adding more).
- Make it possible to start or stop the entire development stack with a single option.
- Keep the installation self-contained in a single directory.
- Make switching between different PHP environments as simple as switching directories.

One of the things I particularly wanted was the ability to maintain multiple independent installations.

For example, you could have:

```text
C:\
├── LocalServer\       # PHP version A
├── LocalServer7.3\    # PHP 7.3 environment
├── LocalServer8.5\    # PHP 8.5 environment
└── xampp\             # Your existing XAMPP installation
```

Each installation can have its own Apache, MariaDB, PHP binaries, configuration and database files.

You can switch between these environments simply by using the corresponding installation directory and its `control.bat` file.

Only one stack needs to be running at a time, but this makes switching between different PHP environments much easier without touching your primary development setup.

## Tech Stack

The project includes only the essential components required for local PHP development.

| Component | Version / Details |
|---|---|
| Operating System | Windows 10 / 11 |
| Apache HTTP Server | 2.4.67 |
| PHP | 5 selectable versions |
| PHP Build | Thread Safe (TS) |
| MariaDB | 10.11.7 LTS |
| Database Manager | Adminer |
| Web Server | HTTP / HTTPS |
| SSL | Locally generated SAN certificate |
| Management | Batch scripts (`.bat`) |

### PHP Extensions

The PHP distribution includes commonly required extensions, including:

- `curl`
- `mysqli`
- `pdo_mysql`
- `openssl`

Additional extensions can be configured through the PHP configuration file.

## Features

- **Multiple PHP versions:** Choose from five available PHP versions, with room to add more.
- **Lightweight:** Only Apache, MariaDB and PHP. No unnecessary services running in the background.
- **Portable directory structure:** Keep the entire installation inside `C:\LocalServer`.
- **Independent environments:** Create multiple installations with different PHP versions and configurations.
- **One-click stack management:** Start or stop Apache and MariaDB together using the control panel.
- **Local HTTPS:** Access your local projects over HTTPS using a locally generated certificate.
- **Adminer included:** A lightweight database management interface without the overhead of phpMyAdmin.
- **Isolated databases:** Each installation maintains its own MariaDB data directory.

## Installation

Open Command Prompt as Administrator and execute:

```cmd
curl -fsSL https://raw.githubusercontent.com/ssguptha/windows-LAMPP/main/win-amp-setup.bat -o "%USERPROFILE%\Desktop\win-amp-setup.bat" && "%USERPROFILE%\Desktop\win-amp-setup.bat"
```

The setup script will download and configure the required components.

The default installation directory is:

```text
C:\LocalServer
```

## Directory Structure

The installation follows a straightforward directory structure:

```text
C:\LocalServer\
│
├── apache\              # Apache HTTP Server binaries
│
├── mariadb\             # MariaDB server
│   └── data\            # Database files and logs
│
├── php\                 # Selected PHP distribution
│
├── config\              # Configuration files
│   ├── httpd.conf
│   └── php.ini
│
├── www\                 # Web document root
│   ├── index.php
│   └── db-manager.php
│
└── control.bat          # Interactive control panel
```

## Using the Control Panel

Once installation is complete, navigate to:

```text
C:\LocalServer\control.bat
```

Double-click the file to open the interactive control panel.

### First-time Initialization

On the first launch, select:

**[1] Launch Stack**

The initialization process will configure MariaDB and prompt you to enter a root password. Password input is masked while typing.

Adminer will also be downloaded and made available through your local server.

### Starting the Development Environment

Run `control.bat` and select:

```text
[1] Launch Stack
```

This starts Apache and MariaDB and opens the local development environment in your browser:

https://localhost

### Stopping the Development Environment

When you're done working, select:

```text
[2] Terminate Stack
```

This stops the Apache and MariaDB processes managed by the stack.

## Database Access

Adminer is included as a lightweight alternative to phpMyAdmin.

Once the stack is running, access it at:

https://localhost/db-manager.php

Database connection details:

| Setting | Value |
|---|---|
| System | MySQL / MariaDB |
| Server | `127.0.0.1` |
| Username | `root` |
| Password | Your custom password configured during initialization |

## Final Thoughts

I wanted something based on the basic engines I've been using for years, organised according to how I prefer to work.

Think of these lightweight installations as somewhat similar to Docker containers (I guess!). You can keep different environments around, spin up the one you need, work on a project, and shut it down when you're done.

The difference is that these are standalone Windows directory-based installations rather than actual containers.

This isn't anything fancy, but it solves a problem I personally faced. I thought other PHP developers, especially freelancers and developers maintaining legacy projects, might find it useful too.

I built it because I needed it. If it makes someone else's development workflow a little easier, that's even better.

**Happy coding!**

---

**Project:** [windows-LAMPP](https://github.com/ssguptha/windows-LAMPP)

**(Local)AMPP – Just the essentials for local PHP development.**
