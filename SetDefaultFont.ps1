# ===========================
# Logging Setup (timestamped file)
# ===========================
$LogFolder = "C:\Scripts\ExchangeOnline\Logs"
$LogFile = "$LogFolder\SetDefaultFont-$((Get-Date).ToString('yyyyMMdd-HHmmss')).log"

# Ensure log folder exists
if (!(Test-Path $LogFolder)) {
    New-Item -ItemType Directory -Path $LogFolder | Out-Null
}

# ===========================
# Log Retention (Delete older than 7 days)
# ===========================
Get-ChildItem -Path $LogFolder -File -Filter "*.log" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } |
    Remove-Item -Force

# ===========================
# Logging Function
# ===========================
Function Write-Log {
    param([string]$Message)
    $TimeStamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    Add-Content -Path $LogFile -Value "$TimeStamp - $Message"
}

Write-Log "===== Script Started ====="

# ===========================
# Secure Credential Retrieval
# ===========================
try {
    $Cred = Get-Secret -Name EXOCreds -ErrorAction Stop
}
catch {
    Write-Host "ERROR: Could not retrieve EXO credentials from SecretStore." -ForegroundColor Red
    exit 1
}

# ===========================
# Connect to Exchange Online
# ===========================
Write-Log "Connecting to Exchange Online..."

try {
    Connect-ExchangeOnline `
        -Credential $Cred `
		-UserPrincipalName $Cred.UserName `
        -ShowBanner:$false `
        -ErrorAction Stop

    Write-Log "Connected successfully."
}
catch {
    Write-Log "ERROR: Failed to connect — $($_.Exception.Message)"
    exit 1
}

# ===========================
# Process Mailboxes
# ===========================
Write-Log "Retrieving mailboxes..."
$Mailboxes = Get-Mailbox -ResultSize Unlimited

foreach ($Mailbox in $Mailboxes) {
    try {
        Set-MailboxMessageConfiguration -Identity $Mailbox.PrimarySmtpAddress `
            -DefaultFontName 'Arial' `
            -DefaultFontSize '12' `
            -DefaultFontColor '#000000' `
            -ErrorAction Stop

        Write-Log "SUCCESS: Updated $($Mailbox.PrimarySmtpAddress)"
    }
    catch {
        Write-Log "ERROR: Failed on $($Mailbox.PrimarySmtpAddress) — $($_.Exception.Message)"
    }
}

Disconnect-ExchangeOnline -Confirm:$false
Write-Log "Disconnected from Exchange Online."

Write-Log "===== Script Finished ====="