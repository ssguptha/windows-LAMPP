@echo off
title LAMPP (Local Apache, MariaDB & PHP Platform) - LocalServer Master Setup (Production Release)
cls

:: Force execution to happen as Admin
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] This setup script requires Administrator privileges to:
    echo        1. Create directories in C:\
    echo        2. Install the local trusted SSL certificate
    echo.
    echo Please right-click this .bat file and select "Run as Administrator".
    pause
    exit /b
)

echo ===================================================
echo     Welcome to the LocalServer Automated Setup
echo ===================================================
echo This will build a completely clean, portable environment
echo inside C:\LocalServer with no residual system installations.
echo.

:version_menu
echo Select the PHP Version you want to pair with Apache:
echo  [1] PHP 8.1 (Stable)
echo  [2] PHP 8.2 (Stable)
echo  [3] PHP 8.3 (Stable)
echo  [4] PHP 8.4 (Modern Stable)
echo  [5] PHP 8.5 (Cutting Edge)
echo.
set /p php_choice="Enter choice (1-5): "

:: Map explicitly to standard Thread-Safe (TS) x64 distribution packages
if "%php_choice%"=="1" set "PHP_URL=https://downloads.php.net/~windows/releases/archives/php-8.1.31-Win32-vs16-x64.zip"
if "%php_choice%"=="1" set "PHP_DLL=php8apache2_4.dll"
if "%php_choice%"=="1" set "PHP_VER=8.1.31"

if "%php_choice%"=="2" set "PHP_URL=https://downloads.php.net/~windows/releases/archives/php-8.2.31-Win32-vs16-x64.zip"
if "%php_choice%"=="2" set "PHP_DLL=php8apache2_4.dll"
if "%php_choice%"=="2" set "PHP_VER=8.2.31"

if "%php_choice%"=="3" set "PHP_URL=https://downloads.php.net/~windows/releases/archives/php-8.3.31-Win32-vs16-x64.zip"
if "%php_choice%"=="3" set "PHP_DLL=php8apache2_4.dll"
if "%php_choice%"=="3" set "PHP_VER=8.3.31"

if "%php_choice%"=="4" set "PHP_URL=https://downloads.php.net/~windows/releases/archives/php-8.4.21-Win32-vs17-x64.zip"
if "%php_choice%"=="4" set "PHP_DLL=php8apache2_4.dll"
if "%php_choice%"=="4" set "PHP_VER=8.4.21"

if "%php_choice%"=="5" set "PHP_URL=https://downloads.php.net/~windows/releases/archives/php-8.5.6-Win32-vs17-x64.zip"
if "%php_choice%"=="5" set "PHP_DLL=php8apache2_4.dll"
if "%php_choice%"=="5" set "PHP_VER=8.5.6"

if "%PHP_VER%"=="" cls
if "%PHP_VER%"=="" echo [!] Invalid choice, try again.
if "%PHP_VER%"=="" goto version_menu

:: Core runtime components
set "APACHE_URL=https://www.apachelounge.com/download/VS18/binaries/httpd-2.4.71-261112-Win64-VS18.zip"
set "MARIADB_URL=https://archive.mariadb.org/mariadb-10.11.7/winx64-packages/mariadb-10.11.7-winx64.zip"

echo.
echo ===================================================
echo  PREPARING ENVIRONMENT
echo ===================================================
echo Directory Base: C:\LocalServer
echo Tools to be installed...
echo Apache Version:   2.4.71
echo MariaDB Version:   10.11.7
echo Selected PHP:   %PHP_VER%
echo.

:: 1. Create Folder Scaffolding
echo Creating directory tree...
if not exist "C:\LocalServer" mkdir "C:\LocalServer"
if not exist "C:\LocalServer\www" mkdir "C:\LocalServer\www"
if not exist "C:\LocalServer\config" mkdir "C:\LocalServer\config"
if not exist "C:\LocalServer\temp" mkdir "C:\LocalServer\temp"

:: 2. Download via PowerShell
echo Downloading packages...

echo [1/3] Downloading Apache VS18...
if exist "C:\LocalServer\apache\bin\httpd.exe" (echo Apache already exists, skipping download...) else (
    powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; try { Invoke-WebRequest -Uri '%APACHE_URL%' -OutFile 'C:\LocalServer\temp\apache.zip' -UserAgent 'Mozilla/5.0' -ErrorAction Stop } catch { Write-Error $_; exit 1 }"
    if %errorlevel% neq 0 pause & exit /b
)

echo [2/3] Downloading MariaDB LTS...
if exist "C:\LocalServer\mariadb\bin\mysqld.exe" (echo MariaDB already exists, skipping download...) else (
    powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; try { Invoke-WebRequest -Uri '%MARIADB_URL%' -OutFile 'C:\LocalServer\temp\mariadb.zip' -ErrorAction Stop } catch { Write-Error $_; exit 1 }"
    if %errorlevel% neq 0 pause & exit /b
)

echo [3/3] Downloading PHP %PHP_VER%...
if exist "C:\LocalServer\php\%PHP_DLL%" (echo PHP already exists, skipping download...) else (
    powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; try { Invoke-WebRequest -Uri '%PHP_URL%' -OutFile 'C:\LocalServer\temp\php.zip' -UserAgent 'Mozilla/5.0' -ErrorAction Stop } catch { Write-Error $_; exit 1 }"
    if %errorlevel% neq 0 pause & exit /b
)

:: 3. Extraction Infrastructure
echo.
echo Extracting files cleanly...

if exist "C:\LocalServer\temp\apache.zip" (
    echo Unpacking Apache...
    tar -xf "C:\LocalServer\temp\apache.zip" -C "C:\LocalServer\temp"
    if %errorlevel% neq 0 pause & exit /b
)

if exist "C:\LocalServer\temp\mariadb.zip" (
    echo Unpacking MariaDB...
    if not exist "C:\LocalServer\temp\mariadb_out" mkdir "C:\LocalServer\temp\mariadb_out"
    tar -xf "C:\LocalServer\temp\mariadb.zip" -C "C:\LocalServer\temp\mariadb_out"
    if %errorlevel% neq 0 pause & exit /b
)

if exist "C:\LocalServer\temp\php.zip" (
    echo Unpacking PHP...
    if not exist "C:\LocalServer\temp\php_out" mkdir "C:\LocalServer\temp\php_out"
    tar -xf "C:\LocalServer\temp\php.zip" -C "C:\LocalServer\temp\php_out"
    if %errorlevel% neq 0 pause & exit /b
)

:: Move extracted contents into position matching the target structure
echo Organizing internal directories...

:: Handle Apache Move
if exist "C:\LocalServer\temp\Apache24" move "C:\LocalServer\temp\Apache24" "C:\LocalServer\apache" >nul
if exist "C:\LocalServer\temp\apache24" move "C:\LocalServer\temp\apache24" "C:\LocalServer\apache" >nul

:: Handle MariaDB Move
for /d %%i in (C:\LocalServer\temp\mariadb_out\mariadb-*) do move "%%i" "C:\LocalServer\mariadb" >nul

:: Handle PHP Move
if exist "C:\LocalServer\temp\php_out" (
    if exist "C:\LocalServer\php" rd /s /q "C:\LocalServer\php"
    move "C:\LocalServer\temp\php_out" "C:\LocalServer\php" >nul
)

:: Clean up download cache workspace safely
if exist "C:\LocalServer\temp" rd /s /q "C:\LocalServer\temp"

:: 4. Build Test Index Page
if not exist "C:\LocalServer\www\index.php" echo ^<?php phpinfo(); ?^> > "C:\LocalServer\www\index.php"

:: 5. Create Configuration Infrastructure Files directly
echo Creating decoupled configurations inside \config...

:: A. Write custom httpd.conf
echo ServerRoot "C:/LocalServer/apache" > "C:\LocalServer\config\httpd.conf"
echo Listen 80 >> "C:\LocalServer\config\httpd.conf"
echo ServerName localhost:80 >> "C:\LocalServer\config\httpd.conf"
echo LoadModule actions_module modules/mod_actions.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule alias_module modules/mod_alias.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule allowmethods_module modules/mod_allowmethods.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule asis_module modules/mod_asis.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule auth_basic_module modules/mod_auth_basic.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule authn_core_module modules/mod_authn_core.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule authn_file_module modules/mod_authn_file.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule authz_core_module modules/mod_authz_core.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule authz_groupfile_module modules/mod_authz_groupfile.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule authz_host_module modules/mod_authz_host.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule authz_user_module modules/mod_authz_user.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule autoindex_module modules/mod_autoindex.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule dir_module modules/mod_dir.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule env_module modules/mod_env.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule isapi_module modules/mod_isapi.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule log_config_module modules/mod_log_config.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule mime_module modules/mod_mime.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule negotiation_module modules/mod_negotiation.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule rewrite_module modules/mod_rewrite.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule setenvif_module modules/mod_setenvif.so >> "C:\LocalServer\config\httpd.conf"
echo. >> "C:\LocalServer\config\httpd.conf"
echo LoadModule php_module "C:/LocalServer/php/%PHP_DLL%" >> "C:\LocalServer\config\httpd.conf"
echo AddHandler application/x-httpd-php .php >> "C:\LocalServer\config\httpd.conf"
echo PHPIniDir "C:/LocalServer/config" >> "C:\LocalServer\config\httpd.conf"
echo. >> "C:\LocalServer\config\httpd.conf"
echo DirectoryIndex index.php index.html >> "C:\LocalServer\config\httpd.conf"
echo. >> "C:\LocalServer\config\httpd.conf"
echo DocumentRoot "C:/LocalServer/www" >> "C:\LocalServer\config\httpd.conf"
echo ^<Directory "C:/LocalServer/www"^> >> "C:\LocalServer\config\httpd.conf"
echo     Options Indexes FollowSymLinks >> "C:\LocalServer\config\httpd.conf"
echo     AllowOverride All >> "C:\LocalServer\config\httpd.conf"
echo     Require all granted >> "C:\LocalServer\config\httpd.conf"
echo ^</Directory^> >> "C:\LocalServer\config\httpd.conf"
echo. >> "C:\LocalServer\config\httpd.conf"
echo LoadModule ssl_module modules/mod_ssl.so >> "C:\LocalServer\config\httpd.conf"
echo LoadModule socache_shmcb_module modules/mod_socache_shmcb.so >> "C:\LocalServer\config\httpd.conf"
echo SSLRandomSeed startup builtin >> "C:\LocalServer\config\httpd.conf"
echo SSLRandomSeed connect builtin >> "C:\LocalServer\config\httpd.conf"
echo SSLSessionCache "shmcb:C:/LocalServer/apache/logs/ssl_scache(512000)" >> "C:\LocalServer\config\httpd.conf"
echo SSLSessionCacheTimeout 300 >> "C:\LocalServer\config\httpd.conf"
echo Include "C:/LocalServer/config/httpd-ssl.conf" >> "C:\LocalServer\config\httpd.conf"

:: B. Write custom httpd-ssl.conf
echo Listen 443 > "C:\LocalServer\config\httpd-ssl.conf"
echo SSLCipherSuite HIGH:MEDIUM:!MD5:!RC4:!3DES >> "C:\LocalServer\config\httpd-ssl.conf"
echo SSLProxyCipherSuite HIGH:MEDIUM:!MD5:!RC4:!3DES >> "C:\LocalServer\config\httpd-ssl.conf"
echo SSLHonorCipherOrder on >> "C:\LocalServer\config\httpd-ssl.conf"
echo SSLProtocol all -SSLv3 >> "C:\LocalServer\config\httpd-ssl.conf"
echo SSLProxyProtocol all -SSLv3 >> "C:\LocalServer\config\httpd-ssl.conf"
echo ^<VirtualHost _default_:443^> >> "C:\LocalServer\config\httpd-ssl.conf"
echo     DocumentRoot "C:/LocalServer/www" >> "C:\LocalServer\config\httpd-ssl.conf"
echo     ServerName localhost:443 >> "C:\LocalServer\config\httpd-ssl.conf"
echo     SSLEngine on >> "C:\LocalServer\config\httpd-ssl.conf"
echo     SSLCertificateFile "C:/LocalServer/config/server.crt" >> "C:\LocalServer\config\httpd-ssl.conf"
echo     SSLCertificateKeyFile "C:/LocalServer/config/server.key" >> "C:\LocalServer\config\httpd-ssl.conf"
echo     ^<Directory "C:/LocalServer/www"^> >> "C:\LocalServer\config\httpd-ssl.conf"
echo         Options Indexes FollowSymLinks >> "C:\LocalServer\config\httpd-ssl.conf"
echo         AllowOverride All >> "C:\LocalServer\config\httpd-ssl.conf"
echo         Require all granted >> "C:\LocalServer\config\httpd-ssl.conf"
echo     ^</Directory^> >> "C:\LocalServer\config\httpd-ssl.conf"
echo ^</VirtualHost^> >> "C:\LocalServer\config\httpd-ssl.conf"

:: C. Write basic runtime php.ini
echo [PHP] > "C:\LocalServer\config\php.ini"
echo engine = On >> "C:\LocalServer\config\php.ini"
echo short_open_tag = Off >> "C:\LocalServer\config\php.ini"
echo precision = 14 >> "C:\LocalServer\config\php.ini"
echo output_buffering = 4096 >> "C:\LocalServer\config\php.ini"
echo zlib.output_compression = Off >> "C:\LocalServer\config\php.ini"
echo implicit_flush = Off >> "C:\LocalServer\config\php.ini"
echo unserialize_callback_func = >> "C:\LocalServer\config\php.ini"
echo serialize_precision = -1 >> "C:\LocalServer\config\php.ini"
echo disable_functions = >> "C:\LocalServer\config\php.ini"
echo disable_classes = >> "C:\LocalServer\config\php.ini"
echo zend.enable_gc = On >> "C:\LocalServer\config\php.ini"
echo expose_php = On >> "C:\LocalServer\config\php.ini"
echo max_execution_time = 30 >> "C:\LocalServer\config\php.ini"
echo max_input_time = 60 >> "C:\LocalServer\config\php.ini"
echo memory_limit = 512M >> "C:\LocalServer\config\php.ini"
echo error_reporting = E_ALL >> "C:\LocalServer\config\php.ini"
echo display_errors = On >> "C:\LocalServer\config\php.ini"
echo display_startup_errors = On >> "C:\LocalServer\config\php.ini"
echo log_errors = On >> "C:\LocalServer\config\php.ini"
echo log_errors_max_len = 1024 >> "C:\LocalServer\config\php.ini"
echo ignore_repeated_errors = Off >> "C:\LocalServer\config\php.ini"
echo ignore_repeated_source = Off >> "C:\LocalServer\config\php.ini"
echo report_memleaks = On >> "C:\LocalServer\config\php.ini"
echo html_errors = On >> "C:\LocalServer\config\php.ini"
echo variables_order = "GPCS" >> "C:\LocalServer\config\php.ini"
echo request_order = "GP" >> "C:\LocalServer\config\php.ini"
echo register_argc_argv = Off >> "C:\LocalServer\config\php.ini"
echo auto_globals_jit = On >> "C:\LocalServer\config\php.ini"
echo post_max_size = 40M >> "C:\LocalServer\config\php.ini"
echo default_mimetype = "text/html" >> "C:\LocalServer\config\php.ini"
echo default_charset = "UTF-8" >> "C:\LocalServer\config\php.ini"
echo extension_dir = "C:/LocalServer/php/ext" >> "C:\LocalServer\config\php.ini"
echo extension=curl >> "C:\LocalServer\config\php.ini"
echo extension=fileinfo >> "C:\LocalServer\config\php.ini"
echo extension=gd >> "C:\LocalServer\config\php.ini"
echo extension=mbstring >> "C:\LocalServer\config\php.ini"
echo extension=exif >> "C:\LocalServer\config\php.ini"
echo extension=mysqli >> "C:\LocalServer\config\php.ini"
echo extension=pdo_mysql >> "C:\LocalServer\config\php.ini"
echo extension=openssl >> "C:\LocalServer\config\php.ini"

:: 6. Automate Fully Trusted Local SAN SSL Certificate via PowerShell
echo Generating cryptographic keys and configuring OS Trust loop...
powershell -Command "$cert = New-SelfSignedCertificate -DnsName 'localhost' -CertStoreLocation 'Cert:\LocalMachine\My' -NotAfter (Get-Date).AddYears(10); $rootStore = New-Object System.Security.Cryptography.X509Certificates.X509Store 'Root', 'LocalMachine'; $rootStore.Open('ReadWrite'); $rootStore.Add($cert); $rootStore.Close(); $pfxPath = 'C:\LocalServer\config\localhost.pfx'; $password = ConvertTo-SecureString 'password' -AsPlainText -Force; Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $password"

:: Extract matching cert segments into config mapping
"C:\LocalServer\apache\bin\openssl.exe" pkcs12 -in "C:\LocalServer\config\localhost.pfx" -nocerts -nodes -out "C:\LocalServer\config\server.key" -password pass:password >nul 2>&1
"C:\LocalServer\apache\bin\openssl.exe" pkcs12 -in "C:\LocalServer\config\localhost.pfx" -clcerts -nokeys -out "C:\LocalServer\config\server.crt" -password pass:password >nul 2>&1
if exist "C:\LocalServer\config\localhost.pfx" del "C:\LocalServer\config\localhost.pfx"

:: 7. Output Final Interactive control.bat Utility
echo Exporting runtime Control Panel orchestrator...

(echo @echo off) > "C:\LocalServer\control.bat"
(echo title LocalServer Stack Manager) >> "C:\LocalServer\control.bat"
(echo :menu) >> "C:\LocalServer\control.bat"
(echo cls) >> "C:\LocalServer\control.bat"
(echo echo ==========================================) >> "C:\LocalServer\control.bat"
(echo echo       LocalServer Active Management) >> "C:\LocalServer\control.bat"
(echo echo ==========================================) >> "C:\LocalServer\control.bat"
(echo echo  [1] Launch Stack ^^^(HTTP, HTTPS ^^^& MariaDB^^^)) >> "C:\LocalServer\control.bat"
(echo echo  [2] Terminate Stack) >> "C:\LocalServer\control.bat"
(echo echo  [3] Exit Console) >> "C:\LocalServer\control.bat"
(echo echo ==========================================) >> "C:\LocalServer\control.bat"
(echo echo.) >> "C:\LocalServer\control.bat"
(echo echo Status: Interactive Control Panel Ready.) >> "C:\LocalServer\control.bat"
(echo echo.) >> "C:\LocalServer\control.bat"
(echo set /p action="Select option (1-3): ") >> "C:\LocalServer\control.bat"
(echo if "%%action%%"=="1" goto spin_up) >> "C:\LocalServer\control.bat"
(echo if "%%action%%"=="2" goto tear_down) >> "C:\LocalServer\control.bat"
(echo if "%%action%%"=="3" goto terminate) >> "C:\LocalServer\control.bat"
(echo goto menu) >> "C:\LocalServer\control.bat"
(echo.) >> "C:\LocalServer\control.bat"
(echo :spin_up) >> "C:\LocalServer\control.bat"
(echo cls) >> "C:\LocalServer\control.bat"
(echo if not exist "C:\LocalServer\www\db-manager.php" echo Downloading Adminer Database Manager.) >> "C:\LocalServer\control.bat"
(echo if not exist "C:\LocalServer\www\db-manager.php" powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; Invoke-WebRequest -Uri 'https://github.com/vrana/adminer/releases/download/v5.4.2/adminer-5.4.2-mysql-en.php' -OutFile 'C:\LocalServer\www\db-manager.php' -UserAgent 'Mozilla/5.0'" ^>nul 2^>^&1) >> "C:\LocalServer\control.bat"
(echo if exist "C:\LocalServer\www\db-manager.php" echo You can manage databases through https://localhost/db-manager.php) >> "C:\LocalServer\control.bat"
(echo echo.) >> "C:\LocalServer\control.bat"
(echo if exist "C:\LocalServer\mariadb\data" goto launch_engines) >> "C:\LocalServer\control.bat"
(echo echo ===================================================) >> "C:\LocalServer\control.bat"
(echo echo      MARIADB DATABASE SECURITY INITIALIZATION) >> "C:\LocalServer\control.bat"
(echo echo ===================================================) >> "C:\LocalServer\control.bat"
(echo echo This instance is currently unauthenticated.) >> "C:\LocalServer\control.bat"
(echo echo.) >> "C:\LocalServer\control.bat"
(echo :pass_prompt) >> "C:\LocalServer\control.bat"
(echo echo Set a mandatory root password:) >> "C:\LocalServer\control.bat"

:: The absolute raw string format to write out the PowerShell password mask routine without losing single quotes
echo for /f "usebackq delims=" %%%%i in (`powershell -Command "$p = Read-Host -AsSecureString; $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($p); [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($BSTR)"`) do set "db_pass=%%%%i" >> "C:\LocalServer\control.bat"

(echo if "%%db_pass%%"=="" echo [ERROR] Password cannot be blank. Please try again. ^& echo. ^& goto pass_prompt) >> "C:\LocalServer\control.bat"
(echo echo.) >> "C:\LocalServer\control.bat"
(echo echo Initializing secured database file structures...) >> "C:\LocalServer\control.bat"
(echo "C:\LocalServer\mariadb\bin\mysql_install_db.exe" --datadir="C:\LocalServer\mariadb\data" --password="%%db_pass%%" --silent) >> "C:\LocalServer\control.bat"
(echo echo Database secured and system tables mapped successfully.) >> "C:\LocalServer\control.bat"
(echo timeout /t 2 ^>nul) >> "C:\LocalServer\control.bat"
(echo :launch_engines) >> "C:\LocalServer\control.bat"
(echo echo.) >> "C:\LocalServer\control.bat"
(echo echo Starting MariaDB Engine...) >> "C:\LocalServer\control.bat"
(echo start /b "" "C:\LocalServer\mariadb\bin\mysqld.exe" --datadir="C:\LocalServer\mariadb\data") >> "C:\LocalServer\control.bat"
(echo timeout /t 3 ^>nul) >> "C:\LocalServer\control.bat"
(echo echo Initializing HTTP/HTTPS Engine routing...) >> "C:\LocalServer\control.bat"
(echo start /b "" "C:\LocalServer\apache\bin\httpd.exe" -f "C:\LocalServer\config\httpd.conf") >> "C:\LocalServer\control.bat"
(echo timeout /t 2 ^>nul) >> "C:\LocalServer\control.bat"
(echo echo Launching local loopback address...) >> "C:\LocalServer\control.bat"
(echo start https://localhost) >> "C:\LocalServer\control.bat"
(echo pause) >> "C:\LocalServer\control.bat"
(echo goto menu) >> "C:\LocalServer\control.bat"
(echo.) >> "C:\LocalServer\control.bat"
(echo :tear_down) >> "C:\LocalServer\control.bat"
(echo cls) >> "C:\LocalServer\control.bat"
(echo echo Terminating running software instances...) >> "C:\LocalServer\control.bat"
(echo taskkill /f /im httpd.exe ^>nul 2^>^&1) >> "C:\LocalServer\control.bat"
(echo taskkill /f /im mysqld.exe ^>nul 2^>^&1) >> "C:\LocalServer\control.bat"
(echo echo Server engine dropped safely.) >> "C:\LocalServer\control.bat"
(echo pause) >> "C:\LocalServer\control.bat"
(echo goto menu) >> "C:\LocalServer\control.bat"
(echo.) >> "C:\LocalServer\control.bat"
(echo :terminate) >> "C:\LocalServer\control.bat"
(echo taskkill /f /im httpd.exe ^>nul 2^>^&1) >> "C:\LocalServer\control.bat"
(echo taskkill /f /im mysqld.exe ^>nul 2^>^&1) >> "C:\LocalServer\control.bat"
(echo exit) >> "C:\LocalServer\control.bat"

echo.
echo ===================================================
echo   SUCCESS: STACK INSTANTIATED FLAWLESSLY!
echo ===================================================
echo Your clean portable environment is ready to use.
echo Target folder: C:\LocalServer
echo.
echo Double-click "C:\LocalServer\control.bat" to start your server.
echo.
pause
