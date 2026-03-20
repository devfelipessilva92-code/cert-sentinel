# ==============================================================================================
# SSL/TLS CERTIFICATE VERIFICATION SCRIPT
# Objective: Connect via port 443, capture certificate data, and generate a CSV report
# Author: Felipe Sousa Silva (https://www.linkedin.com/in/felipesousasilva/)
# ==============================================================================================

# ----------------------------------------------------------------------------------------------
# ENVIRONMENT PREPARATION
# Forces the PowerShell console to recognize special characters correctly (UTF-8).
# ----------------------------------------------------------------------------------------------
[System.Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[System.Console]::InputEncoding = [System.Text.Encoding]::UTF8

# ----------------------------------------------------------------------------------------------
# 1. MAIN SETTINGS
# Define the environment, base domain, and the list of subdomains to be verified.
# ----------------------------------------------------------------------------------------------
$environmentName = "Production"
$baseDomain = ".example.com"

$subdomainList = @(
    "app", "portal", "api", "system1", "system2"
) | Select-Object -Unique

# Defines where the report will be saved (the filename adapts to the environment)
$fileName = "Certificate_Report_$environmentName.csv"
$csvFilePath = "$PSScriptRoot\$fileName"

if (-not $PSScriptRoot) {
    $csvFilePath = ".\$fileName"
}

# ----------------------------------------------------------------------------------------------
# 2. NETWORK CONFIGURATION AND VERIFICATION LOOP
# ----------------------------------------------------------------------------------------------
$results = @()
$certCallback = { param($sender, $cert, $chain, $errors) return $true }

Write-Host "Starting verification of $( $subdomainList.Count ) sites in the $environmentName environment..." -ForegroundColor Cyan

foreach ($prefix in $subdomainList) {
    $url = "$prefix$baseDomain"
    Write-Host "[$environmentName] Checking: $url"

    try {
        # Direct TCP connection on port 443 (ignores HTTP errors like 403, 404)
        $tcpClient = New-Object System.Net.Sockets.TcpClient
        $connect = $tcpClient.BeginConnect($url, 443, $null, $null)

        # 3-second timeout to avoid hanging on offline servers
        $wait = $connect.AsyncWaitHandle.WaitOne(3000, $false)

        if (-not $wait) {
            $tcpClient.Close()
            throw "Connection timeout."
        }
        $tcpClient.EndConnect($connect)

        $sslStream = New-Object System.Net.Security.SslStream($tcpClient.GetStream(), $false, $certCallback)
        $sslStream.AuthenticateAsClient($url)

        $certificate = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($sslStream.RemoteCertificate)

        $expirationDate = $certificate.NotAfter
        $daysRemaining = ($expirationDate - (Get-Date)).Days
        $issuer = $certificate.Issuer -replace '^CN=([^,]+).*$', '$1'

        $results += [PSCustomObject]@{
            Environment    = $environmentName
            Site           = $url
            Status         = "OK"
            DaysRemaining  = $daysRemaining
            ExpirationDate = $expirationDate.ToString("yyyy-MM-dd HH:mm")
            Issuer         = $issuer
        }

        $sslStream.Dispose()
        $tcpClient.Dispose()
        $certificate.Dispose()

    } catch {
        $results += [PSCustomObject]@{
            Environment    = $environmentName
            Site           = $url
            Status         = "Error - $( $_.Exception.Message )"
            DaysRemaining  = -9999
            ExpirationDate = "---"
            Issuer         = "---"
        }
    }
}

# ----------------------------------------------------------------------------------------------
# 3. EXPORT AND DISPLAY
# ----------------------------------------------------------------------------------------------
Write-Host "`nVerification complete! Exporting to CSV..." -ForegroundColor Green

# Sort the list focusing on the certificates closest to expiration
$sortedResults = $results | Sort-Object DaysRemaining

foreach ($res in $sortedResults) {
    if ($res.DaysRemaining -eq -9999) {
        $res.DaysRemaining = "---"
    }
}

# Exports to CSV (Using UTF8 encoding and comma delimiter for standard English Excel)
$sortedResults | Export-Csv -Path $csvFilePath -NoTypeInformation -Encoding UTF8 -Delimiter ","

Write-Host "File successfully saved at: " -NoNewline; Write-Host $csvFilePath -ForegroundColor Yellow
Write-Host "`nResults sample (first 10):" -ForegroundColor Cyan

$sortedResults | Select-Object -First 10 | Format-Table -AutoSize