function update-DefaultDomain
{
    param 
    (
        [Parameter(Mandatory = $TRUE)]
        $domainName = $NULL,
        [Parameter(Mandatory = $false)]
        $isRemove = $false,
        [Parameter(Mandatory = $true)]
        $msGraphEnvironmentName,
        [Parameter(Mandatory = $true)]
        $msGraphEnvironments,
        [Parameter(Mandatory = $true)]
        $exportNames
    )

    out-logfile -string "Entering Update-DefaultDomain"

    if ($isRemove -eq $False)
    {
        try
        {
            out-logfile -string "Updating the specified domain to default."
            update-MGDomain -domainID $domainName -isDefault:$TRUE -errorAction STOP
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

    $oldDefaultDomainInfo = test-domainName -domainName $domainname

    $global:htmlData['New Default Domain'] = $newDefaultDomainInfo
    $global:htmlData['Old Default Domain'] = $oldDefaultDomainInfo

    out-xmlFile -itemToExport $newDefaultDomainInfo -itemNameToExport $exportnames.newdefaultdomain
    out-xmlFile -itemToExport $oldDefaultDomainInfo -itemNameToExport $exportnames.olddefaultdomain

    out-logfile -string "Exiting update-DefaultDomain"
}