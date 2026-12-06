function get-domainName
{
    param 
    (
        [Parameter(Mandatory = $true)]
        $domainName,
        [Parameter(Mandatory = $false)]
        $newDefaultDomain=$FALSE
    )

    $noDomainName = "None"

    out-logfile -string "Entering get-DomainName"

    if ($newDefaultDomain -eq $FALSE)
    {
        if ($domainName -eq $noDomainName)
        {
            out-logfile -string "No domain name specified - obtain."
            write-host "Enter domain name for operations:"

            $domainName = Read-Host
        }
        else 
        {
            out-logfile -string "Domain name specified - return."
        }
    }
    else
    {
        if ($domainName -eq $noDomainName)
        {
            write-host "Enter domain name for new default domain:"

            $domainName = Read-Host
        }
    }
    
    out-logfile -string "Exiting get-DomainName"

    return $domainName
}