function test-RootDomain {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$domainName
    )

    out-logfile -string "Entering test-RootDomain"

    try {
        $domainInfo = @(get-MGDomain -all -expandProperty RootDomain | where {$_.rootDomain.id -contains $domainName})
    }
    catch {
        out-logfile -string "Error obtaining domain information."
        out-logfile -string $_.Exception.Message -isError:$true
    }

    if ($domainInfo.count -eq 0)
    {
        foreach ($domain in $domainInfo)
        {
            out-logfile -string ("Domain: "+$domain.id+" is a subdomain.")
        }

        out-logfile string "EXCEPTION_DOMAIN_IS_ROOT_DOMAIN:  The domain to be removed is a root domain and cannot be removed." -isError:$TRUE
    }
    else 
    {
        out-logfile -string "No subdomains exist for the domain to be removed."
    }
}