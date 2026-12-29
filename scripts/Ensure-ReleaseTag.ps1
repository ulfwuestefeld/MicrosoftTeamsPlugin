[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Tag,
    [Parameter(Mandatory)]
    [string]$Repository,
    [Parameter(Mandatory)]
    [string]$Commit
)

$ErrorActionPreference = 'Stop'
$creation = gh api --method POST "repos/$Repository/git/refs" -f "ref=refs/tags/$Tag" -f "sha=$Commit" 2>&1
$creationStatus = $LASTEXITCODE
$reference = gh api "repos/$Repository/git/ref/tags/$Tag" 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "Cannot verify release tag '$Tag'. Create result: $creation. Verify result: $reference"
}
$object = ($reference | ConvertFrom-Json).object
for ($depth = 0; $object.type -eq 'tag' -and $depth -lt 16; $depth++) {
    $annotated = gh api "repos/$Repository/git/tags/$($object.sha)" 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Cannot resolve annotated release tag '$Tag': $annotated" }
    $object = ($annotated | ConvertFrom-Json).object
}
if ($object.type -ne 'commit' -or $object.sha -cne $Commit) {
    throw "Release tag '$Tag' must point to the selected commit; it will not be moved."
}
if ($creationStatus -eq 0) {
    Write-Output "Created release tag '$Tag' at $Commit."
}
else {
    Write-Output "Using existing release tag '$Tag' at $Commit."
}
