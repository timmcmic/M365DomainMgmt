function update-DefaultDomain
{
    param 
    (
        [Parameter(Mandatory = $false)]
        $newDefaultDomain = $NULL,
        [Parameter(Mandatory = $false)]
        $oldDefaultDomain = $NULL,
        [Parameter(Mandatory = $true)]
        $msGraphEnvironmentName,
        [Parameter(Mandatory = $true)]
        $msGraphEnvironments,
        [Parameter(Mandatory = $true)]
        $exportNames
    )

    out-logfile -string "Entering Update-DefaultDomain"

    if ($newDefaultDomain -ne $NULL)
    {
        try
        {
            out-logfile -string "Updating the specified domain to default."
            update-MGDomain -domainID $newDefaultDomain -isDefault:$TRUE -errorAction STOP
            out-logfile -string "The specified domain was updated successfully."
            $newDefaultDomainInfo = test-DomainName -domainName $newDefaultDomain
        }
        catch
        {
            out-logfile -string "EXCEPTION_UNABLE_TO_UPDATE_DEFAULT_DOMAIN"
            out-logfile -string $_ -isError:$TRUE
        }
    }
    else
    {
        out-logfile -string "Entering Update-UsersPrimarySMTP"

        out-logfile -string "Obtain the onmicrosoft.com domain name"

        $onMicrosoft = get-onMicrosoft -msGraphEnvironmentName $msGraphEnvironmentName -msGraphEnvironments $msGraphEnvironments

        out-logfile -string ("Domain selected: "+$onMicrosoft)

        try
        {
            out-logfile -string "Updating the specified domain to default."
            update-MGDomain -domainID $onMicrosoft -isDefault:$TRUE -errorAction STOP
            out-logfile -string "The specified domain was updated successfully."
            $newDefaultDomainInfo = test-DomainName -domainName $onMicrosoft
        }
        catch
        {
            out-logfile -string "EXCEPTION_UNABLE_TO_UPDATE_DEFAULT_DOMAIN"
            out-logfile -string $_ -isError:$TRUE
        }
    }

    $oldDefaultDomainInfo = test-domainName -domainName $oldDefaultDomain

    $global:htmlData['New Default Domain'] = $newDefaultDomainInfo
    $global:htmlData['Old Default Domain'] = $oldDefaultDomainInfo

    out-xmlFile -itemToExport $newDefaultDomainInfo -itemNameToExport $exportnames.newdefaultdomain
    out-xmlFile -itemToExport $oldDefaultDomainInfo -itemNameToExport $exportnames.olddefaultdomain
}