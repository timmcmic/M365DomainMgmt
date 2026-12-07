function update-groupsPrimarySMTPViaDelete
{
    param 
    (
        [Parameter(Mandatory = $true)]
        $userObjects,
        [Parameter(Mandatory = $true)]
        $domainName,
        [Parameter(Mandatory = $true)]
        $msGraphEnvironmentName,
        [Parameter(Mandatory = $true)]
        $msGraphEnvironments
    )

    out-logfile -string "Entering Update-GroupsPrimarySMTPViaDelete"

    $ProgressDelta = 100/($userObjects.count); $PercentComplete = 0; $MbxNumber = 0

    foreach ($user in $userObjects)
    {
        $functionObject = New-Object PSObject -Property @{
            ID = $user.id
            Name = $user.displayName    
            ObjectType = "Group"
            GroupTypes = $user.groupTypes
            ErrorMessage = "None"
        }

        $MbxNumber++

        write-progress -activity "Processing Recipient" -status $user.Id -PercentComplete $PercentComplete

        $PercentComplete += $ProgressDelta

        out-logfile -string ("Processing ID: "+$user.id)

        try {
            remove-mgGroup -groupID $user.id -confirm:$FALSE -errorAction Stop

            $global:HTMLGroupRemoveSuccess.add($functionObject)
        }
        catch {
                out-logfile -string "Error must be something other than duplicate upn"
                out-logfile -string $_.Exception.Message

                $functionObject.newUPN = $tempUPN
                $functionObject.errorMessage = $_.Exception.Message

                $global:HTMLGroupRemoveErrors.add($functionObject)
        }
    }

    write-progress -activity "Processing Recipient" -completed

    out-logfile -string "Existing Update-GroupsPrimarySMTPViaDelete"
}