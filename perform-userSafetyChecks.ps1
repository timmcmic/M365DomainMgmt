function perform-UserSafetyChecks
{
    param 
    (
        [Parameter(Mandatory = $true)]
        $msGraphContext,
        [Parameter(Mandatory = $true)]
        $domainName
    )

    $functionDomainName = "@"+$domainName

    out-logfile -string "Entering perform-userSafetyChecks"

    out-logfile -string "Determine if interactive authentication is being used."

    if ($msGraphContext.AuthType -eq "Delegated")
    {
        out-logfile -string "Authentication type is interactive - perform safety check."

        if ($msGraphContext.account.contains($functionDomainName))
        {
            out-logfile -string "EXCEPTION_ADMIN_AT_DOMAIN_TO_BE_REMOVED:  The account used to perform the domain removal is associated with the domain to be removed - use a different account." -isError:$TRUE    
        }
        else
        {
            out-logfile -string "The account used to perform the domain removal is not associated with the domain to be removed - proceed."
        }
    }

    out-logfile -string "Exiting perform-userSafetyChecks"
}