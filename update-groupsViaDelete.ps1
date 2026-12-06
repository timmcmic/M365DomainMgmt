function update-groupsViaDelete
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

    out-logfile -string "Entering Update-GroupsViaDelete"

    $errorArray=@()

    $ProgressDelta = 100/($userObjects.count); $PercentComplete = 0; $MbxNumber = 0

    foreach ($user in $userObjects)
    {
        $functionObject = New-Object PSObject -Property @{
            ID = $user.id
            Name = $user.displayName    
            ObjectType = "Group"
            GroupType = $user.GroupTypes[0]
            ErrorMessage = "None"
        }

        $MbxNumber++

        write-progress -activity "Processing Recipient" -status $user.Id -PercentComplete $PercentComplete

        $PercentComplete += $ProgressDelta

        out-logfile -string ("Processing ID: "+$user.id)

        try {
            remove-mgGroup -groupID $user.id -confirm:$FALSE -errorAction Stop

            out-logfile -string "User soft deleted successfully."

            $global:HTMLGroupSoftDeleteSuccess.add($functionObject)
        }
        catch {
            out-logfile -string "Error soft deleting user."
            out-logfile -string $_.Exception.Message

            $functionObject.errorMessage = $_.Exception.Message

            $global:HTMLGroupSoftDeleteErrors.add($functionObject)
        }
    }

    write-progress -activity "Processing Recipient" -completed

    out-logfile -string "Existing Update-GroupsViaDelete"
}