$failcount = 2

$endTime = Get-Date
$startTime = $endTime.AddHours(-24)

$failures = @(Get-WinEvent -FilterHashtable @{

    LogName = 'Security'
    Id = 4625
    StartTime = $startTime
    EndTime = $endTime
} -ErrorAction SilentlyContinue)

Write-Host "Failed logins detected: $($failures.Count)"

$usernames = foreach ($failure in $failures) 
{
    $failure.Properties[5].Value
}

if ($failures.Count -eq 0) {
    Write-Host "No failed logins since: $startTime"

    "Name,Count" | Set-Content "C:\LabScripts\FailedLoginReport.csv"
    "Time,Username,LogonType,Status,SubStatus,Process" | Set-Content "C:\LabScripts\FailedLoginDetails.csv"

    return
}

$accounts = @($usernames | Group-Object)

$accounts | Select-Object Name, Count | Format-Table -AutoSize
$accounts | Select-Object Name, Count | Export-Csv -Path "C:\LabScripts\FailedLoginReport.csv" -NoTypeInformation

foreach ($account in $accounts) 
{
    if ($account.Count -ge $failcount) 
	{
        Write-Host "ALERT: $($account.Name) has $($account.Count) failed logins!"
    	}
}

$details = foreach ($failure in $failures) 
{
    [PSCustomObject]@{

        Time = $failure.TimeCreated
        Username = $failure.Properties[5].Value
        LogonType = $failure.Properties[10].Value
        Status = $failure.Properties[7].Value
        SubStatus = $failure.Properties[9].Value
        Process = $failure.Properties[18].Value
    }
}

$details | Export-Csv -Path "C:\LabScripts\FailedLoginDetails.csv" -NoTypeInformation











