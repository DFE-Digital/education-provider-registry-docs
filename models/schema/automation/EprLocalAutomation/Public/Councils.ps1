function Assert-LocalAuthorityCouncilSeed {
    $jsonPath = Get-SchemaPath 'seed/local-authority-area-councils.json'
    $templatePath = Get-SchemaPath 'education-provider/load/load-local-authority-area-councils.sql'
    $seedPath = Get-SchemaPath 'seed/seed-local-authority-area-councils.sql'
    Assert-FileExists -Path @($jsonPath,$templatePath,$seedPath)
    $json = [IO.File]::ReadAllText($jsonPath)
    # The seed records the mapping file's hash. A checkout can store the file with CRLF or LF line
    # endings, so accept the hash of the file as checked out, or of either line-ending form.
    $raw = [IO.File]::ReadAllBytes($jsonPath)
    $lf = [Text.Encoding]::UTF8.GetString($raw).Replace("`r`n","`n")
    $bom = if ($raw.Length -ge 3 -and $raw[0] -eq 0xEF -and $raw[1] -eq 0xBB -and $raw[2] -eq 0xBF) { [byte[]](0xEF,0xBB,0xBF) } else { [byte[]]@() }
    $sha = [Security.Cryptography.SHA256]::Create()
    $template = [IO.File]::ReadAllText($templatePath).Replace('__MAPPING_JSON__',$json.Replace("'","''"))
    $seed = [IO.File]::ReadAllText($seedPath)
    $matched = $false
    foreach ($bytes in @($raw, ($bom + [Text.Encoding]::UTF8.GetBytes($lf.TrimStart([char]0xFEFF))), ($bom + [Text.Encoding]::UTF8.GetBytes($lf.TrimStart([char]0xFEFF).Replace("`n","`r`n"))))) {
        $hash = ([BitConverter]::ToString($sha.ComputeHash([byte[]]$bytes))).Replace('-','').ToLowerInvariant()
        if ($seed -ceq $template.Replace('__MAPPING_SHA256__',$hash)) { $matched = $true; break }
    }
    if (-not $matched) {
        throw 'Council seed differs from its mapping/template. Review changes and regenerate seed/seed-local-authority-area-councils.sql from the mapping JSON and SQL template.'
    }
}

function Assert-CouncilEventResetAllowed {
    param([Parameter(Mandatory)]$Target)
    Invoke-Psql -Target $Target -Command @'
DO $$ BEGIN
    IF to_regclass('migration.council_reorganisation') IS NOT NULL THEN
        IF EXISTS(SELECT 1 FROM migration.council_reorganisation) THEN
            RAISE EXCEPTION 'Council event ledger is present. Export it and use additive source replay; destructive rebuild would erase reviewed history.';
        END IF;
    END IF;
END $$;
'@ -FailureMessage 'Could not complete the council-history reset check'
}

function Import-LocalAuthorityCouncilFixture {
    param([Parameter(Mandatory)]$Target)
    Assert-LocalAuthorityCouncilSeed
    Write-Step 'Loading evidence-checked council identities and area periods'
    Invoke-Psql -Target $Target -File (Get-SchemaPath 'seed/seed-local-authority-area-councils.sql') -FailureMessage 'Council mapping import failed'
}
