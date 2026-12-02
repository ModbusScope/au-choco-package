import-module Chocolatey-AU
. $PSScriptRoot\..\_scripts\all.ps1

$releasesUrl = 'https://modbusscope.com/downloads/'
$GitHubRepositoryUrl = 'https://github.com/ModbusScope/ModbusScope'

function global:au_SearchReplace {
    @{

        "$($Latest.PackageName).nuspec" = @{
            "(\<releaseNotes\>).*?(\</releaseNotes\>)" = "`${1}$($Latest.ReleaseNotes)`$2"
        }

        ".\legal\VERIFICATION.txt"      = @{
            "(?i)(\s+url:).*"   = "`${1} $($Latest.URL64)"
            "(?i)(checksum:).*" = "`${1} $($Latest.Checksum64)"
        }
    }
}

function global:au_BeforeUpdate { Get-RemoteFiles -Purge -NoSuffix }
function global:au_GetLatest {
    $page = Invoke-WebRequest -Uri $releasesUrl -UseBasicParsing
    $url = $page.Links | Where-Object href -match 'ModbusScope_setup\.exe$' | Select-Object -First 1 -ExpandProperty href
    if (!$url) { throw "Installer link not found on $releasesUrl" }
    if ($url -notmatch '^https?://') { $url = 'https://modbusscope.com' + $url }
    $version = $url -split '/' | select -Last 1 -Skip 1

    return @{
        Version      = $version -replace '^v'
        URL64        = $url
        ReleaseNotes = "$GitHubRepositoryUrl/releases/tag/$version"
    }
}

Update-Package -ChecksumFor none
