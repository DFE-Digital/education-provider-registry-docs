# Capture the successful, possibly lossy BAU projection; never reclassify it.
function Export-SelectedEstablishmentFixture {
    param(
        [Parameter(Mandatory)]$Target,
        [Parameter(Mandatory)][string]$OutputDirectory,
        [int[]]$Urn
    )
    if (-not $Urn) {
        $sanity=Get-FixtureSelection
        $examples=Get-FixtureSelection -Path (Get-SchemaPath 'seed/reorganisation-fixture-selection.json')
        $Urn=@(@($sanity.Urns)+@($examples.Urns) | Sort-Object -Unique)
    }
    $selection=Get-FixtureSelection -Urn $Urn
    $previousEncoding=[Console]::OutputEncoding
    $previousClientEncoding=$env:PGCLIENTENCODING
    try {
        [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
        $env:PGCLIENTENCODING='UTF8'
        $sql=Invoke-Psql -Target $Target -File (Get-SchemaPath 'migration/export-selected-establishment-fixture.sql') `
            -Variables @{urns=($selection.Urns -join ',')} -Output Scalar -FailureMessage 'Selected fixture export failed'
    } finally {
        [Console]::OutputEncoding=$previousEncoding
        $env:PGCLIENTENCODING=$previousClientEncoding
    }
    $header=($sql -split "`r?`n",2)[0]
    if (-not $header.StartsWith('-- fixture-manifest: ')) {throw 'Fixture export returned no manifest.'}
    $manifest=$header.Substring('-- fixture-manifest: '.Length) | ConvertFrom-Json
    if ($manifest.version -ne 1 -or @($selection.Urns | Where-Object {$_ -notin $manifest.urns}).Count) {throw 'Unexpected fixture export scope.'}
    [void](New-Item -ItemType Directory -Path $OutputDirectory -Force)
    $path=Join-Path $OutputDirectory 'seed-selected-establishment-fixture.sql'
    # Publish only a complete successful capture, leaving an earlier fixture intact on failure.
    $temporary=$path+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
    try {
        [IO.File]::WriteAllText($temporary,$sql+"`n",[Text.UTF8Encoding]::new($false))
        Move-Item -LiteralPath $temporary -Destination $path -Force
    } finally {if(Test-Path -LiteralPath $temporary){Remove-Item -LiteralPath $temporary}}
    Write-Host "Exported $($manifest.urns.Count) establishments and their accepted related data to $path"
}

function Get-SelectedEstablishmentFixtureManifest {
    param([Parameter(Mandatory)][string]$Path)
    if(-not (Test-Path -LiteralPath $Path)){throw "Selected establishment fixture missing: $Path"}
    $reader=[IO.File]::OpenText($Path)
    try {$header=$reader.ReadLine()} finally {$reader.Dispose()}
    if(-not $header.StartsWith('-- fixture-manifest: ')){throw 'Invalid selected fixture header.'}
    $manifest=$header.Substring('-- fixture-manifest: '.Length) | ConvertFrom-Json
    if($manifest.version -ne 1 -or -not $manifest.acceptedLossyOutput -or -not $manifest.tables){throw 'Unsupported selected fixture manifest.'}
    $selection=Get-FixtureSelection -Urn @($manifest.urns)
    if($selection.Urns.Count -ne $manifest.urns.Count){throw 'Duplicate fixture URNs.'}
    return $manifest
}

function Import-SelectedEstablishmentFixture {
    param([Parameter(Mandatory)]$Target,[Parameter(Mandatory)][string]$Path)
    $manifest=Get-SelectedEstablishmentFixtureManifest -Path $Path
    Write-Step "Replaying accepted migration snapshot ($($manifest.urns.Count) establishments)"
    $previousClientEncoding=$env:PGCLIENTENCODING
    try {
        $env:PGCLIENTENCODING='UTF8'
        Invoke-Psql -Target $Target -File $Path -FailureMessage 'Selected fixture replay or source-equivalence validation failed'
    } finally {$env:PGCLIENTENCODING=$previousClientEncoding}
    Test-EstablishmentScope -Target $Target -ExpectedUrn @($manifest.urns)
}
