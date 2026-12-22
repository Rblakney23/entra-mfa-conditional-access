$domain = "iamnexusoutlook.onmicrosoft.com"

Connect-MgGraph -Scopes "User.ReadWrite.All","Group.ReadWrite.All" -UseDeviceAuthentication

$pilotUsers = @("david.kim", "grace.liu")

# Usage location is required before a license can be assigned
foreach ($name in $pilotUsers) {
    Update-MgUser -UserId "$name@$domain" -UsageLocation "US"
    Write-Host "Set usage location for $name"
}

# Pilot group: the first people to get the new policies
$pilot = New-MgGroup -DisplayName "GRP-MFA-Pilot" `
    -Description "Pilot users for MFA and Conditional Access rollout" `
    -MailEnabled:$false -MailNickname "GRP-MFA-Pilot" -SecurityEnabled:$true

foreach ($name in $pilotUsers) {
    $user = Get-MgUser -UserId "$name@$domain"
    New-MgGroupMember -GroupId $pilot.Id -DirectoryObjectId $user.Id
    Write-Host "Added $name to GRP-MFA-Pilot"
}

# Emergency access exclusion group (the account is added in Step 4)
New-MgGroup -DisplayName "GRP-CA-BreakGlass-Exclusion" `
    -Description "Emergency access accounts excluded from all Conditional Access policies" `
    -MailEnabled:$false -MailNickname "GRP-CA-BreakGlass-Exclusion" -SecurityEnabled:$true | Out-Null
Write-Host "Created GRP-CA-BreakGlass-Exclusion"
