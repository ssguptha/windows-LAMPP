# LocalServer Stack (Portable AMP + MariaDB Engine)

A completely clean, zero-bloat, fully decoupled development environment for Windows 10/11. This repository provisions a local web server stack containing Apache (HTTP/HTTPS), PHP, and MariaDB (LTS) directly inside a modular filesystem (`C:\LocalServer`) with zero persistent OS modifications, registries, or background services.

---

## 🚀 Instant Deployment (Command Prompt)

You can spin up this entire server environment from scratch without downloading files through a browser. Open **Command Prompt (cmd) as an Administrator** and execute this single-line orchestration command:

```cmd
curl -sL https://raw.githubusercontent.com/ssguptha/windows-LocalServer-Stack/main/win-amp-setup.bat -o "%userprofile%\Desktop\win-amp-setup.bat" && "%userprofile%\Desktop\win-amp-setup.bat"

```

---

## 📦 What Gets Installed

* **Apache HTTPD (v2.4.67):** Bound to custom local port routings.
* **PHP Engine:** Explicit Thread-Safe (TS) binary packages mapping to extensions like `curl`, `mysqli`, `pdo_mysql`, and `openssl`.
* **MariaDB Server (v10.11.7 LTS):** Automated security mapping requiring a masked root user password on first execution.
* **Cryptographic SSL Handshake:** Generates a local, fully trusted SAN Certificate Authority (CA) registration to host secure loopback environments out of the box (`https://localhost`).
* **Adminer Database Manager:** Lightweight single-file database engine manager automatically provisioned to replace heavy architectures like phpMyAdmin.

---

## 🛠️ Folder Architecture Workspace

The architecture stays confined inside a standalone, portable directory tree:

```text
C:\LocalServer\
├── apache\              # Pure Apache Core Binaries
├── mariadb\             # MariaDB Engine Engine Assets
│   └── data\            # Local Isolated Databases & Logs
├── php\                 # Active PHP Thread-Safe Distribution
├── config\              # Decoupled Configuration Hub (httpd.conf, php.ini)
├── www\                 # Project Document Root Workspace
│   ├── index.php        # Default Landing Diagnostic Info
│   └── db-manager.php   # Active Adminer DB UI Component
└── control.bat          # Interactive Server Management Panel

```

---

## 🎛️ Using the Interactive Control Panel

Once installation is complete, running your server is managed entirely by double-clicking `C:\LocalServer\control.bat`.

### 1. First Boot (Initialization)

On your very first execution, selecting option `[1] Launch Stack` will trigger the secure MariaDB layout configuration.

* The terminal will prompt you to type a mandatory password.
* The input will be completely masked (invisible) as you type using an integrated secure background pipeline.
* Adminer will automatically download directly to `https://localhost/db-manager.php`.

### 2. Routine Daily Work

* Run `control.bat` -> Select `[1]` to launch the entire engine stack. The console will instantly hook your background processing jobs and auto-open `https://localhost` in your browser.
* Select `[2] Terminate Stack` to safely kill active engine routing processes (`httpd.exe` & `mysqld.exe`) and close down ports cleanly when you are done coding.

---

## 🔐 Database Core Authentication

* **Database System:** MySQL / MariaDB
* **Local Connection Address:** `127.0.0.1` (or `localhost`)
* **Default Username:** `root`
* **Password:** *Your custom masked password entered on first boot*

```

```
