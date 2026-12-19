param(
    [switch]$NonInteractive,
    [switch]$PrintFallbackUrl
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$EnvMssql = Join-Path $Root '.env.mssql'
$EnvMssqlExample = Join-Path $Root '.env.mssql.example'
$EnvPay = Join-Path $Root '.env.payment.sandbox'
$EnvPayExample = Join-Path $Root '.env.payment.sandbox.example'

function Read-DotEnv {
    param([string]$Path)
    $map = @{}
    if (Test-Path $Path) {
        Get-Content -Path $Path -Encoding UTF8 | ForEach-Object {
            $line = $_.Trim()
            if ($line -and -not $line.StartsWith('#') -and $line -match '^([^=]+)=(.*)$') {
                $map[$matches[1].Trim()] = $matches[2].Trim()
            }
        }
    }
    return $map
}

function Test-TcpPort {
    param(
        [string]$HostName,
        [int]$Port = 1433,
        [int]$TimeoutMs = 1500
    )
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($HostName, $Port, $null, $null)
        $connected = $iar.AsyncWaitHandle.WaitOne($TimeoutMs, $false)
        if (-not $connected) {
            $client.Close()
            return $false
        }
        $client.EndConnect($iar)
        $client.Close()
        return $true
    } catch {
        return $false
    }
}

function Get-MssqlHostPort {
    param([string]$JdbcUrl)
    if ($JdbcUrl -match 'jdbc:sqlserver://([^:;\\]+)(?::(\d+))?') {
        $h = $matches[1]
        $p = if ($matches[2]) { [int]$matches[2] } else { 1433 }
        return @{ Host = $h; Port = $p }
    }
    return @{ Host = 'localhost'; Port = 1433 }
}

function Get-DbName {
    param([string]$JdbcUrl)
    if ($JdbcUrl -match 'databaseName=([^;]+)') {
        return $matches[1]
    }
    return 'AresModelShop'
}

if ($PrintFallbackUrl) {
    $cfg = Read-DotEnv -Path $EnvMssql
    $url = $cfg['MSSQL_URL']
    if (-not $url) { exit 0 }
    $hp = Get-MssqlHostPort -JdbcUrl $url
    $isLocal = ($hp.Host -eq 'localhost' -or $hp.Host -eq '127.0.0.1')
    if (-not $isLocal) {
        if (-not (Test-TcpPort -HostName $hp.Host -Port $hp.Port -TimeoutMs 1500)) {
            if (Test-TcpPort -HostName '127.0.0.1' -Port 1433 -TimeoutMs 1500) {
                $dbName = Get-DbName -JdbcUrl $url
                Write-Output "jdbc:sqlserver://localhost:1433;databaseName=$dbName;encrypt=false;trustServerCertificate=true;sendStringParametersAsUnicode=true"
            }
        }
    }
    exit 0
}

# --- 1. Khoi tao .env neu chua co ---
if (-not (Test-Path $EnvMssql) -and (Test-Path $EnvMssqlExample)) {
    Copy-Item -Path $EnvMssqlExample -Destination $EnvMssql -Force
    Write-Host '[LAN DAU] Da tao .env.mssql tu file mau.'
    if (-not $NonInteractive) {
        $saPass = Read-Host 'Nhap mat khau sa cua SQL Server local (Enter de sua file sau)'
        if ($saPass) {
            $lines = Get-Content -Path $EnvMssql -Encoding UTF8 | ForEach-Object {
                if ($_ -match '^MSSQL_PASSWORD=') { 'MSSQL_PASSWORD=' + $saPass } else { $_ }
            }
            Set-Content -Path $EnvMssql -Value $lines -Encoding UTF8
            Write-Host '[OK] Da luu mat khau vao .env.mssql.'
        } else {
            Write-Host '[LUU Y] Hay mo .env.mssql va cap nhat MSSQL_PASSWORD truoc khi dung SQL Server.'
        }
    }
}

if (-not (Test-Path $EnvPay) -and (Test-Path $EnvPayExample)) {
    Copy-Item -Path $EnvPayExample -Destination $EnvPay -Force
    Write-Host '[OK] Da tao .env.payment.sandbox tu file mau.'
}

# --- 2. Kiem tra ket noi SQL Server & tao DB AresModelShop neu dung localhost ---
$cfg = Read-DotEnv -Path $EnvMssql
$url = $cfg['MSSQL_URL']
$user = $cfg['MSSQL_USERNAME']
$pass = $cfg['MSSQL_PASSWORD']

if (-not $url) {
    Write-Host '[LUU Y] Chua co MSSQL_URL trong .env.mssql.'
    exit 0
}

$hp = Get-MssqlHostPort -JdbcUrl $url
$dbName = Get-DbName -JdbcUrl $url
$isLocal = ($hp.Host -eq 'localhost' -or $hp.Host -eq '127.0.0.1')
$effectiveServer = $null

if (Test-TcpPort -HostName $hp.Host -Port $hp.Port -TimeoutMs 1500) {
    $effectiveServer = "$($hp.Host),$($hp.Port)"
} elseif (-not $isLocal -and (Test-TcpPort -HostName '127.0.0.1' -Port 1433 -TimeoutMs 1500)) {
    Write-Host "[CANH BAO] Khong ket noi duoc $($hp.Host):$($hp.Port), se tu dung SQL Server local (localhost:1433)."
    $effectiveServer = 'localhost,1433'
} else {
    Write-Host "[CANH BAO] Khong ket noi duoc SQL Server tai $($hp.Host):$($hp.Port). Kiem tra service SQL Server va .env.mssql."
    exit 0
}

if ($effectiveServer -eq 'localhost,1433' -or $isLocal) {
    if (Get-Command sqlcmd -ErrorAction SilentlyContinue) {
        if ($pass -and $pass -ne 'CHANGE_ME' -and $user) {
            try {
                $q = "IF DB_ID(N'$dbName') IS NULL CREATE DATABASE [$dbName];"
                & sqlcmd -S $effectiveServer -U $user -P $pass -C -Q $q 2>&1 | Out-Null
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "[OK] Da kiem tra/tao database $dbName tren SQL Server ($effectiveServer)."
                } else {
                    Write-Host "[CANH BAO] Khong the tao/kiem tra database $dbName tren $effectiveServer. Kiem tra tai khoan/mat khau trong .env.mssql."
                }
            } catch {
                Write-Host "[CANH BAO] Loi khi goi sqlcmd: $($_.Exception.Message)"
            }
        } else {
            Write-Host '[LUU Y] MSSQL_PASSWORD chua duoc cau hinh trong .env.mssql.'
        }
    } else {
        Write-Host "[LUU Y] Khong tim thay sqlcmd. Hay dam bao database $dbName da ton tai tren SQL Server."
    }
} else {
    Write-Host "[OK] Da ket noi TCP toi SQL Server ($effectiveServer)."
}
