function Restart-PnpDevice {
    param (
        [Parameter(Mandatory = $true)]
        [string]$FriendlyName
    )

    $device = Get-PnpDevice -FriendlyName $FriendlyName -ErrorAction SilentlyContinue

    if ($null -eq $device) {
        Write-Error "device with name '$FriendlyName' not found."
        return
    }

    Write-Host "restarting: $($device.FriendlyName)..." -ForegroundColor Cyan
    
    try {
        Write-Host "disabling $device.InstanceId" -ForegroundColor Cyan
        Disable-PnpDevice -InstanceId $device.InstanceId -Confirm:$false -ErrorAction Stop
        
        Write-Host "sleeping 5 seconds" -ForegroundColor Cyan
        Start-Sleep -Seconds 5
        
        Enable-PnpDevice -InstanceId $device.InstanceId -Confirm:$false -ErrorAction Stop

        Start-Sleep -Seconds 5

        $finalStatus = (Get-PnpDevice -InstanceId $device.InstanceId).Status

        if ($finalStatus -eq "Error") {
            Write-Host "success! Current Status: $finalStatus" -ForegroundColor Green  
        }
    }
    catch {
        Write-Error "Action failed. Make sure you are running PowerShell as Administrator."
    }
}
