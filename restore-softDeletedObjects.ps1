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
                ObjectType = "User"
                PreStatus = "None"
                PostStatus = "None"
                ErrorMessage = "None"
        }

        $url = get-GraphURL -id $user.id -msGraphEnvironmentName $msGraphEnvironmentName -msGraphEnvironments $msGraphEnvironments -userOrGroup "Remove"

        try {
            $status = run-graphCommand -url $url -disable:$false -get:$false -patch:$false -remove:$true -errorAction STOP    
        }
        catch {
            out-logfile -string "Unable to restore the object."
            out-logfile -string $_.Exception.Message
            $status = "Unknown"
        }

            $functionObject.PreStatus = $status
            out-logfile -string (($user.id) + " " + ($functionObject.prestatus))

            try 
            {
                if ($enableOrDisable -eq "Disable")
                {
                    run-graphCommand -url $url -disable:$TRUE -patch:$TRUE -get:$false -errorAction STOP
                }
                else 
                {
                    run-graphCommand -url $url -disable:$false -patch:$TRUE -get:$false -errorAction STOP
                }

                try {
                    $status = run-graphCommand -url $url -disable:$false -get:$TRUE -patch:$false -errorAction STOP
                }
                catch {
                    out-logfile -string "Unable to get the pre-disablement status."
                    out-logfile -string $_.Exception.Message
                    $functionObject.errorMessage = $_.Exception.Message
                    $status = "Unknown"
                }

                $functionObject.PostStatus = $status

                out-logfile -string (($user.id)+ " " +($functionObject.prestatus)+ " " +($functionObject.postStatus))

                if ($enableOrDisable -eq "Disable")
                {
                    if ($functionObject.postStatus -eq $true)
                    {
                        $global:HTMLDirSyncSuccess.add($functionObject)
                    }
                    else
                    {
                        $global:HTMLDirSyncErrors.add($functionObject)
                    }
                }
                else
                {
                    if ($functionObject.postStatus -eq $false)
                    {
                        $global:HTMLDirSyncSuccess.add($functionObject)
                    }
                    else
                    {
                        $global:HTMLDirSyncErrors.add($functionObject)
                    }
                }
            }
            catch {
                out-logfile -string "Error updating dir sync status."

                $functionObject.errorMessage = $_.Exception.Message

                $global:HTMLDirSyncErrors.add($functionObject)
            }
        }
    }

    if ($userOrGroup -eq "Group")
    {
        $ProgressDelta = 100/($objects.count); $PercentComplete = 0; $MbxNumber = 0

        foreach ($user in $objects)
        {
            $MbxNumber++

            write-progress -activity "Processing Recipient" -status $user.Id -PercentComplete $PercentComplete

            $PercentComplete += $ProgressDelta

            $functionObject = New-Object PSObject -Property @{
                    ID = $user.id
                    Name = $user.displayName    
                    ObjectType = "Group"
                    PreStatus = "None"
                    PostStatus = "None"
                    ErrorMessage = "None"
            }

            $url = get-GraphURL -id $user.id -msGraphEnvironmentName $msGraphEnvironmentName -msGraphEnvironments $msGraphEnvironments -userOrGroup $userOrGroup

            try {
                $status = run-graphCommand -url $url -disable:$false -get:$TRUE -patch:$false -errorAction STOP    
            }
            catch {
                out-logfile -string "Unable to get the pre-disablement status."
                out-logfile -string $_.Exception.Message
                $functionObject.errorMessage = $_.Exception.Message
                $status = "Unknown"
            }
            
            $functionObject.PreStatus = $status
            out-logfile -string (($user.id) + " " + ($functionObject.prestatus))

            try 
            {
                if ($enableOrDisable -eq "Disable")
                {
                    run-graphCommand -url $url -disable:$TRUE -patch:$TRUE -get:$false -errorAction STOP
                }
                else 
                {
                    run-graphCommand -url $url -disable:$false -patch:$TRUE -get:$false -errorAction STOP
                }

                try {
                    $status = run-graphCommand -url $url -disable:$false -get:$TRUE -patch:$false -errorAction STOP
                }
                catch {
                    out-logfile -string "Unable to get the post-disablement status."
                    out-logfile -string $_.Exception.Message
                    $status = "Unknown"
                }

                $functionObject.PostStatus = $status

                out-logfile -string (($user.id)+ " " +($functionObject.prestatus)+ " " +($functionObject.postStatus))

                
                if ($enableOrDisable -eq "Disable")
                {
                    if ($functionObject.postStatus -eq $true)
                    {
                        $global:HTMLDirSyncSuccess.add($functionObject)
                    }
                    else
                    {
                        $global:HTMLDirSyncErrors.add($functionObject)
                    }
                }
                else
                {
                    if ($functionObject.postStatus -eq $false)
                    {
                        $global:HTMLDirSyncSuccess.add($functionObject)
                    }
                    else
                    {
                        $global:HTMLDirSyncErrors.add($functionObject)
                    }
                }
            }
            catch {
                out-logfile -string "Error updating dir sync status."

                $functionObject.errorMessage = $_.Exception.Message

                $global:HTMLDirSyncErrors.add($functionObject)
            }
        }
    }

    write-progress -activity "Processing Recipient" -completed

    out-logfile -string "Exiting Update-UserDirSyncStatus"
}

    out-logfile -string "Existing Restore-SoftDeletedObjects"