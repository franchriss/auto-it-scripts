$FileShareRoot   = '\\YOUR-FILE-SERVER\Sharing'
$EthernetAdapter = 'Ethernet'
$WifiAdapter     = 'Wi-Fi'
$WifiSsid        = 'YOUR-SSID'

$script:AdminCred = $null
function Get-AdminCredential {
    if (-not $script:AdminCred) {
        $script:AdminCred = Get-Credential -Message 'Enter admin credentials for remote actions'
    }
    return $script:AdminCred
}

function Write-Status {
    param(
        [string]$Message,
        [ValidateSet('Good', 'Bad', 'Info')][string]$Type = 'Info'
    )
    $color = switch ($Type) { 'Good' { 'Green' } 'Bad' { 'Red' } default { 'Cyan' } }
    Write-Host $Message -ForegroundColor $color
}

function Show-Menu {
    Write-Host ''
    Write-Host '==== Auto IT ====' -ForegroundColor White
    Write-Host ' 1) Look up an AD user'
    Write-Host ' 2) Query the logged-on user of a PC'
    Write-Host ' 3) Restart a PC'
    Write-Host ' 4) Unlock an AD account'
    Write-Host ' 5) Reset an AD password'
    Write-Host ' 6) Remote into a PC (RDP)'
    Write-Host ' 7) Open a remote PowerShell session'
    Write-Host ' 8) Send a file to a PC'
    Write-Host ' 9) Send a pop-up message to a PC'
    Write-Host '10) Browse a PC''s C$ share'
    Write-Host '11) Toggle the Ethernet adapter'
    Write-Host '12) Toggle the Wi-Fi adapter'
    Write-Host ' 0) Exit'
}

do {
    Show-Menu
    $choice = Read-Host 'Choose an option'

    switch ($choice) {

        '1' {
            $user = Read-Host 'Username'
            net user $user /domain
        }

        '2' {
            $pc = Read-Host 'Computer name'
            try { query user /server:$pc } catch { Write-Status "Could not query $pc. $_" Bad }
        }

        '3' {
            $pc = Read-Host 'Computer to restart'
            if ((Read-Host "Restart $pc now? (y/n)") -eq 'y') {
                shutdown.exe /r /m "\\$pc" /t 0
                Write-Status "Restart sent to $pc." Good
            }
        }

        '4' {
            $user = Read-Host 'Username to unlock'
            try {
                if (Search-ADAccount -LockedOut | Where-Object SamAccountName -eq $user) {
                    Unlock-ADAccount -Identity $user
                    Write-Status "$user is unlocked." Good
                }
                else {
                    Write-Status "$user is not locked." Info
                }
            }
            catch { Write-Status "Error: $_" Bad }
        }

        '5' {
            $user = Read-Host 'Username'
            $pass = Read-Host 'New password' -AsSecureString
            try {
                Set-ADAccountPassword -Identity $user -Reset -NewPassword $pass
                Write-Status "Password reset for $user." Good
            }
            catch { Write-Status "Error: $_" Bad }
        }

        '6' {
            $pc = Read-Host 'Computer name'
            Start-Process "$env:WINDIR\system32\mstsc.exe" -ArgumentList "/v:$pc"
        }

        '7' {
            $pc = Read-Host 'Computer name'
            $cred = Get-AdminCredential
            try {
                Enter-PSSession -ComputerName $pc -Credential $cred
            }
            catch { Write-Status "Could not start a remote session on $pc. $_" Bad }
        }

        '8' {
            $pc     = Read-Host 'Destination computer'
            $user   = Read-Host 'Destination user profile'
            $file   = Read-Host 'Source file name (in the share)'
            $saveAs = Read-Host 'Save as'
            $src    = Join-Path $FileShareRoot $file
            $dst    = "\\$pc\c$\users\$user\desktop\$saveAs"
            try {
                Copy-Item -Path $src -Destination $dst -ErrorAction Stop
                Write-Status "Copied to $dst." Good
            }
            catch { Write-Status "Copy failed: $_" Bad }
        }

        '9' {
            $pc   = Read-Host 'Computer name'
            $text = Read-Host 'Message'
            $secs = Read-Host 'Seconds to display'
            msg.exe /SERVER:$pc * /TIME:$secs $text
        }

        '10' {
            $pc = Read-Host 'Computer name'
            Invoke-Item "\\$pc\c$"
        }

        '11' {
            $adapter = Get-NetAdapter -Name $EthernetAdapter
            if ($adapter.Status -eq 'Up') {
                Disable-NetAdapter -Name $EthernetAdapter -Confirm:$false
                Write-Status 'Ethernet disabled.' Bad
            }
            else {
                Enable-NetAdapter -Name $EthernetAdapter -Confirm:$false
                Write-Status 'Ethernet enabled.' Good
            }
        }

        '12' {
            $adapter = Get-NetAdapter -Name $WifiAdapter
            if ($adapter.Status -eq 'Up') {
                Disable-NetAdapter -Name $WifiAdapter -Confirm:$false
                Write-Status 'Wi-Fi disabled.' Bad
            }
            else {
                Enable-NetAdapter -Name $WifiAdapter -Confirm:$false
                netsh wlan connect ssid=$WifiSsid name=$WifiSsid
                Write-Status 'Wi-Fi enabled.' Good
            }
        }

        '0' { Write-Status 'Goodbye.' Info }

        default { Write-Status 'Invalid choice - pick a number from the menu.' Bad }
    }

} while ($choice -ne '0')
