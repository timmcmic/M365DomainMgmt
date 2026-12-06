function get-removalApproval
{
    Param
    (
        [Parameter(Mandatory = $false)]
        [boolean]$removeViaDelete=$FALSE
       
    )

    if (!$removeViaDelete)
    {
        write-host "**********************"
        write-host "Removing a domain requires the following actions:"
        write-host "1)  Domain authentication converted from federated to managed if applicable."
        write-host "2)  All user UPNs will be updated to the onmicrosoft.com domain name."
        write-host "3)  All group and user proxy addresses that contain the domain will be removed and the onmicrosoft.com set as primary."
        write-host "4)  Any EntraID app registrations URLs that utilize the domain will be replaced with the onmicrosoft.com domain."
        write-host "**********************"
    }
    else
    {
        write-host "**********************"
        write-host "Removing a domain requires the following actions:"
        write-host "1)  Domain authentication converted from federated to managed if applicable."
        write-host "2)  All user objects with the domain in the UPN suffix will be soft deleted and restored without the domain."
        write-host "3)  All users objects with the domain in a proxy address suffix will be soft deleted and restored without the domain."
        write-host "4)  All mail enabled groups that are not Microsoft 365 / Unified Groups will be HARD DELETED and unrecoverable."
        write-host "5)  All Microsoft 365 / Unified Groups with the domain in a proxy address suffix will be soft deleted and restored without the domain."
        write-host "6)  Users and Groups in a SOFT DELETED STATE will be inaccessible during the duration of the remove operation."
        write-host "7)  Directory synchronization MUST be suspended during this process.."
        write-host "**********************"
    }
    
    
    do {
        $result = Read-Host "Prees Y to continue N to stop"
    } until (
        $result -eq "Y" -or $result -eq "N"
    )

    if ($result -eq "N")
    {
        out-logfile -string "Administrator has choosen not to continue the removal process..." -isError:$TRUE
    }
    else 
    {
        out-logfile -string "Administrator has choosen to continue with the removal process..."
    }

    if (!$removeViaDelete)
    {
        do {
        $result = Read-Host "Directory Synchronization Has Been Suspended"
        } until (
            $result -eq "Y" -or $result -eq "N"
        )

        if ($result -eq "N")
        {
            out-logfile -string "Administrator has choosen not to continue the removal process..." -isError:$TRUE
        }
        else 
        {
            out-logfile -string "Administrator has choosen to continue with the removal process..."
        }
    }
}
