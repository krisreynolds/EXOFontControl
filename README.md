# EXOFontControl

This can be used to set the default font for all mailboxes within an Exchange Online - ideal for organisations where brand guidelines specify what should be used. This can be run via Task Scheduler to run regularly to catch new users or those who have changed their defaults.

## Windows Server 2025
Because Windows Server 2025 pushes WAM/MSAL system identity into all authentication flows, which breaks credential‑based EXO connections unless you're logged in as a local account (not domain, not AAD). This means that this script _will not_ work if it's run as a domain user. It should instead be run by a local user on the machine.

## Pre-Requisites
- User with "Exchange Administrator" role - should be excluded from MFA policies
- Exchange Online Powershell module (this version avoids forced WAM behaviour which is introduced in later versions and causes problems with connections.)
```Powershell
Install-Module ExchangeOnlineManagement -RequiredVersion 3.6.0 -Force
```
- SecretManagement and SecretStore modules
```Powershell
Install-Module Microsoft.PowerShell.SecretManagement -Force
Install-Module Microsoft.PowerShell.SecretStore -Force
```
## Set-up & Config
1. Make sure you've installed the pre-requisites above
2. Log onto the machine that'll be running this job as a _local user_.
3. Create a local credential vault
```Powershell
Register-SecretVault -Name LocalVault -ModuleName Microsoft.PowerShell.SecretStore -DefaultVault
Set-SecretStoreConfiguration -Authentication None -Interaction None -Confirm:$false
```
4. Add the credentials for the user with "Exchange Administrator" role to the vault
```Powershell
$Cred = Get-Credential
Set-Secret -Name EXOCreds -Secret $Cred
```
5. Ensure the $LogFolder variable in the .ps1 file matches your folder structure (change if required).
6. Run the script as the _local user_, either from a Powershell window or as a scheduled task. Depending on the number of mailboxes, this could take some time (for me, 1700 mailboxes took around 35 minutes).

## Scheduled Task Note
When creating a scheduled task, the application should just be `powershell.exe`. In the arguments, enter `-ExecutionPolicy Bypass -File "C:\Scripts\ExchangeOnline\SetDefaultFont.ps1"`.