param(
    [string]$MySqlBin = 'C:\Program Files\MySQL\MySQL Server 8.4\bin',
    [int]$Port = 3307
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$local = Join-Path $root '.local'
$data = Join-Path $local 'mysql-data'
$ini = Join-Path $local 'my.ini'
$admin = Join-Path $local 'mysql-admin.cnf'
$reader = Join-Path $local 'mysql-reader.cnf'
$mysql = Join-Path $MySqlBin 'mysql.exe'
$mysqld = Join-Path $MySqlBin 'mysqld.exe'
$mysqladmin = Join-Path $MySqlBin 'mysqladmin.exe'

if (!(Test-Path -LiteralPath $mysql) -or !(Test-Path -LiteralPath $mysqld)) {
    throw 'Install MySQL Server 8.4 and provide its bin directory.'
}

$csvFiles = @(
    'olist_customers_dataset.csv',
    'olist_orders_dataset.csv',
    'olist_order_items_dataset.csv',
    'olist_order_payments_dataset.csv',
    'olist_products_dataset.csv',
    'product_category_name_translation.csv'
)
foreach ($file in $csvFiles) {
    if (!(Test-Path -LiteralPath (Join-Path $root "Dataset/raw/$file"))) {
        throw "Missing source CSV: Dataset/raw/$file"
    }
}

New-Item -ItemType Directory -Path $local -Force | Out-Null
$fresh = !(Test-Path -LiteralPath $data)
if ($fresh -and ((Test-Path -LiteralPath $admin) -or (Test-Path -LiteralPath $reader))) {
    throw 'Existing local credentials without a database. Check .local before continuing.'
}
if (!$fresh -and (!(Test-Path -LiteralPath $admin) -or !(Test-Path -LiteralPath $reader))) {
    throw 'An existing database is missing its local credentials.'
}

$dataPath = $data.Replace('\', '/')
$basePath = (Split-Path -Parent $MySqlBin).Replace('\', '/')
$logPath = (Join-Path $local 'mysql-error.log').Replace('\', '/')
@"
[mysqld]
basedir="$basePath"
datadir="$dataPath"
port=$Port
bind-address=127.0.0.1
mysqlx=OFF
local-infile=ON
log-error="$logPath"
character-set-server=utf8mb4
"@ | Set-Content -LiteralPath $ini -Encoding ascii

if ($fresh) {
    New-Item -ItemType Directory -Path $data | Out-Null
    & $mysqld "--defaults-file=$ini" --initialize-insecure
    if ($LASTEXITCODE -ne 0) { throw 'MySQL initialization failed. Check .local/mysql-error.log.' }
}

function Test-OlistServer {
    if (Test-Path -LiteralPath $admin) {
        & $mysqladmin "--defaults-extra-file=$admin" ping --silent 2>$null | Out-Null
    } else {
        & $mysqladmin --protocol=tcp --host=127.0.0.1 "--port=$Port" --user=root ping --silent 2>$null | Out-Null
    }
    return $LASTEXITCODE -eq 0
}

if (!(Test-OlistServer)) {
    Start-Process -FilePath $mysqld -ArgumentList @("--defaults-file=`"$ini`"") -WindowStyle Hidden
    for ($attempt = 0; $attempt -lt 45; $attempt++) {
        if (Test-OlistServer) { break }
        Start-Sleep -Seconds 1
    }
    if (!(Test-OlistServer)) { throw 'MySQL failed to start. Check .local/mysql-error.log.' }
}

if ($fresh) {
    $adminPassword = [Convert]::ToHexString([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
    $readerPassword = [Convert]::ToHexString([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
    $setup = @"
ALTER USER 'root'@'localhost' IDENTIFIED BY '$adminPassword';
CREATE DATABASE IF NOT EXISTS olist_project CHARACTER SET utf8mb4;
CREATE USER 'olist_reader'@'127.0.0.1' IDENTIFIED BY '$readerPassword';
GRANT SELECT ON olist_project.* TO 'olist_reader'@'127.0.0.1';
"@
    $setup | & $mysql --protocol=tcp --host=127.0.0.1 "--port=$Port" --user=root
    if ($LASTEXITCODE -ne 0) { throw 'MySQL account configuration failed.' }

    @"
[client]
user=root
password=$adminPassword
host=127.0.0.1
port=$Port
protocol=tcp
local-infile=1
"@ | Set-Content -LiteralPath $admin -Encoding ascii
    @"
[client]
user=olist_reader
password=$readerPassword
host=127.0.0.1
port=$Port
protocol=tcp
database=olist_project
"@ | Set-Content -LiteralPath $reader -Encoding ascii
}

Push-Location $root
try {
    & $mysql "--defaults-extra-file=$admin" --default-character-set=utf8mb4 "--execute=source SQL/olist_analysis.sql" |
        Set-Content -LiteralPath (Join-Path $local 'sql-refresh.log') -Encoding utf8
    if ($LASTEXITCODE -ne 0) { throw 'SQL import failed.' }
    & $mysql "--defaults-extra-file=$reader" --execute='SELECT COUNT(*) AS orders FROM olist_orders_dataset;'
    if ($LASTEXITCODE -ne 0) { throw 'The Power BI reader connection failed.' }
} finally {
    Pop-Location
}

$driver = Get-OdbcDriver -Platform '64-bit' |
    Where-Object { $_.Name -match 'MySQL.*Unicode' } |
    Select-Object -First 1
if (!$driver) { throw 'Install the 64-bit MySQL Connector/ODBC Unicode driver.' }

$dsn = Get-OdbcDsn -Name Olist_MySQL -DsnType User -Platform '64-bit' -ErrorAction SilentlyContinue
$properties = @('SERVER=127.0.0.1', "PORT=$Port", 'DATABASE=olist_project')
if (!$dsn) {
    Add-OdbcDsn -Name Olist_MySQL -DsnType User -Platform '64-bit' -DriverName $driver.Name -SetPropertyValue $properties -ErrorAction Stop
} else {
    Set-OdbcDsn -Name Olist_MySQL -DsnType User -Platform '64-bit' -SetPropertyValue $properties -ErrorAction Stop
}
Write-Host 'MySQL reporting views and Olist_MySQL DSN are ready.'
Write-Host 'Power BI username: olist_reader. The local password is in .local/mysql-reader.cnf.'
