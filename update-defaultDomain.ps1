function update-DefaultDomain
{
    param 
    (
        [Parameter(Mandatory = $TRUE)]
        $domainName,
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
            $newDefaultDomainInfo = test-DomainName -domainName $domainName
            $global:htmlData['New Default Domain - Post Change'] = $newDefaultDomainInfo
            out-xmlFile -itemToExport $newDefaultDomainInfo -itemNameToExport $exportnames.newDefaultDomainPostChange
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
            $newDefaultDomainInfo = test-DomainName -domainName $onMicrosoft\
            out-xmlFile -itemToExport $newDefaultDomainInfo -itemNameToExport $exportnames.newDefaultDomainPreChange
            $global:htmlData['New Default Domain - Pre Change'] = $newDefaultDomainInfo
            out-logfile -string "Updating the specified domain to default."
            update-MGDomain -domainID $onMicrosoft -isDefault:$TRUE -errorAction STOP
            out-logfile -string "The specified domain was updated successfully."
            $newDefaultDomainInfo = test-DomainName -domainName $onMicrosoft
            $oldDefaultDomainInfo = test-domainName -domainName $domainname
            $global:htmlData['Old Default Domain - Post Change'] = $oldDefaultDomainInfo
            $global:htmlData['New Default Domain - Post Change'] = $newDefaultDomainInfo
            out-xmlFile -itemToExport $newDefaultDomainInfo -itemNameToExport $exportnames.newDefaultDomainPostChange
            out-xmlFile -itemToExport $oldDefaultDomainInfo -itemNameToExport $exportnames.OldDefaultDomainPostChange
        }
        catch
        {
            out-logfile -string "EXCEPTION_UNABLE_TO_UPDATE_DEFAULT_DOMAIN"
            out-logfile -string $_ -isError:$TRUE
        }
    }



    out-xmlFile -itemToExport $newDefaultDomainInfo -itemNameToExport $exportnames.newdefaultdomain
    out-xmlFile -itemToExport $oldDefaultDomainInfo -itemNameToExport $exportnames.olddefaultdomain

    out-logfile -string "Exiting update-DefaultDomain"
}