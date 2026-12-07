function restore-softDeletedObjects {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [array]$userObjects,
        [Parameter(Mandatory=$true)]
        [string]$msGraphEnvironmentName,
        [Parameter(Mandatory=$true)]
        [array]$msGraphEnvironments
    )

    out-logfile -string "Entering Restore-SoftDeletedObjects"

    $ProgressDelta = 100/($userObjects.count); $PercentComplete = 0; $MbxNumber = 0

    foreach ($user in $userObjects)
    {
        $MbxNumber++

        write-progress -activity "Processing Recipient" -status $user.Id -PercentComplete $PercentComplete

        $PercentComplete += $ProgressDelta

        $functionObject = New-Object PSObject -Property @{
                ID = $user.id
                Name = $user.displayName    
                ErrorMessage = "None"
        }

        $url = get-GraphURL -id $user.id -msGraphEnvironmentName $msGraphEnvironmentName -msGraphEnvironments $msGraphEnvironments -userOrGroup "Remove"

        try {
            run-graphCommand -url $url -disable:$false -get:$false -patch:$false -remove:$true -errorAction STOP
            $global:HTMLRestoreSuccess.add($functionObject)    
        }
        catch {
            out-logfile -string "Unable to restore the object."
            out-logfile -string $_.Exception.Message
            $functionObject.ErrorMessage = $_.Exception.Message
            $global:HTMLRestoreErrors.add($functionObject)
        }
    }

    write-progress -activity "Processing Recipient" -completed

    out-logfile -string "Existing Restore-SoftDeletedObjects"
}

