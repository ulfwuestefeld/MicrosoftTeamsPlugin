$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot '../scripts/Ensure-ReleaseTag.ps1'
$commit = '1111111111111111111111111111111111111111'
$global:ReleaseTagTestOtherCommit = '2222222222222222222222222222222222222222'
$global:ReleaseTagTestTagObject = '3333333333333333333333333333333333333333'

function gh {
    if ($args -contains '--method') {
        if ($args[3] -cne 'repos/owner/repo/git/refs' -or
            $args -cnotcontains 'ref=refs/tags/0.2' -or
            $args -cnotcontains "sha=$commit") {
            throw 'Unexpected tag creation request.'
        }
        $global:ReleaseTagTestCreateCalls++
        $global:LASTEXITCODE = if ($global:ReleaseTagTestScenario -eq 'new') { 0 } else { 1 }
        return 'create response'
    }
    if ($global:ReleaseTagTestScenario -eq 'unavailable') {
        $global:LASTEXITCODE = 1
        return 'API unavailable'
    }
    $global:LASTEXITCODE = 0
    if ($args[1] -like '*/git/tags/*') {
        return (@{ object = @{ type = 'commit'; sha = $commit } } | ConvertTo-Json -Compress)
    }
    if ($global:ReleaseTagTestScenario -eq 'annotated') {
        return (@{ object = @{ type = 'tag'; sha = $global:ReleaseTagTestTagObject } } | ConvertTo-Json -Compress)
    }
    $sha = if ($global:ReleaseTagTestScenario -eq 'different') { $global:ReleaseTagTestOtherCommit } else { $commit }
    return (@{ object = @{ type = 'commit'; sha = $sha } } | ConvertTo-Json -Compress)
}

foreach ($scenario in @('new', 'existing', 'annotated')) {
    $global:ReleaseTagTestScenario = $scenario
    $global:ReleaseTagTestCreateCalls = 0
    $result = & $script -Tag '0.2' -Repository 'owner/repo' -Commit $commit
    $action = if ($scenario -eq 'new') { 'Created' } else { 'Using existing' }
    if ($result -cne "$action release tag '0.2' at $commit." -or $global:ReleaseTagTestCreateCalls -ne 1) {
        throw "Unexpected result for $scenario."
    }
}
foreach ($case in @(@('different', 'must point to the selected commit'), @('unavailable', 'Cannot verify release tag'))) {
    $global:ReleaseTagTestScenario = $case[0]
    try { & $script -Tag '0.2' -Repository 'owner/repo' -Commit $commit }
    catch {
        if ($_.Exception.Message -like "*$($case[1])*") { continue }
        throw
    }
    throw "Expected $($case[0]) to fail."
}
$global:LASTEXITCODE = 0
Write-Output 'Release tag creation checks passed.'
