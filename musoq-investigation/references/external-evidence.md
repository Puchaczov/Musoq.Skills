# Retain a check performed outside Musoq SQL

Before a material check, follow [confidentiality guidance](confidentiality.md). Design the invocation and both output streams to be safe before any redirection. If exact retention would be unsafe, use the [fallback](#when-exact-retention-fails). For safe checks keep the exact invocation and separate, complete UTF-8 streams. Record its result immediately with `musoq investigation command record`. Musoq stores caller-supplied text. A verified checksum establishes integrity of that text. Execution, timing and exit status are declared by the caller.

## Capture once and verify

This example writes raw files for synthetic inputs only. Never adapt its redirection to unknown or sensitive output. Run this PowerShell 7.4+ example with Python 3 and Musoq on PATH in a fresh writable location outside scanned inputs. Native file redirection here preserves bytes. The expected decimal is 123.4500 from 100 + 23.4500. To continue the [amount example](evidence-and-reasoning.md), keep its folder and author and skip the marked setup lines. For an existing investigation check identity and scope first.

```powershell
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$run = Join-Path $PWD.Path ('decimal-check-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $run | Out-Null
function Invoke-EvidenceStep([string]$name, [string[]]$argv, $request) {
    $base = Join-Path $run $name
    if ($null -ne $request) {
        $request | ConvertTo-Json -Depth 12 | Set-Content "$base.request.json" -Encoding utf8
        $argv += @('--request-file', "$base.request.json")
    }
    musoq investigation @argv > "$base.json" 2> "$base.stderr"
    $status = $LASTEXITCODE
    Set-Content "$base.exit" $status
    if ($status -ne 0) { throw "Inspect $base.json and $base.stderr" }
    Get-Content "$base.json" -Raw -Encoding utf8 | ConvertFrom-Json
}
$caps = Invoke-EvidenceStep capabilities @('capabilities')
if ('command.record' -notin $caps.operations -or 'command.open' -notin $caps.operations) {
    throw 'Use the fallback below.'
}
# Fresh workspace setup begins
$folder = Join-Path $run 'workspace'
$author = 'investigating-agent'
$created = Invoke-EvidenceStep create @('create',$folder,'--title','Decimal check',
    '--objective','Check the expected sum 123.4500','--scope','Synthetic arithmetic')
# Fresh workspace setup ends
$state = Invoke-EvidenceStep state @('open',$folder)
$command = 'python -X utf8 -c "from decimal import Decimal as D; print(D(''100'') + D(''23.4500''))"'
Set-Content "$run/command.txt" $command -NoNewline
$start = [DateTimeOffset]::UtcNow
python -X utf8 -c "from decimal import Decimal as D; print(D('100') + D('23.4500'))" > "$run/out" 2> "$run/err"
$code = $LASTEXITCODE
$end = [DateTimeOffset]::UtcNow
Set-Content "$run/exit" $code
$utf8 = [Text.UTF8Encoding]::new($false,$true)
$record = @{
    folder=$folder; investigationId=$state.id; expectedRevision=$state.revision
    operationId=[guid]::NewGuid(); resultId=[guid]::NewGuid(); expectedVersion=$null
    title='Python decimal sum'; command=$command; invocationDirectory=$PWD.Path
    stdout=$utf8.GetString([IO.File]::ReadAllBytes("$run/out"))
    stderr=$utf8.GetString([IO.File]::ReadAllBytes("$run/err"))
    exitCode=$code; declaredStartedAtUtc=$start; declaredFinishedAtUtc=$end
    author=$author; authorRole='agent'
}
$registered = Invoke-EvidenceStep record @('command','record') $record
$ref = $registered.commandResults | Where-Object id -EQ $record.resultId
if (!$ref) { throw 'Inspect the registration before continuing.' }
$lookup = @{folder=$folder; investigationId=$state.id; resultId=$ref.id
    version=$ref.version; includeOutput=$false}
$metadata = Invoke-EvidenceStep metadata @('command','open') $lookup
if ($metadata.payloadIntegrity -ne 'not-checked' -or $metadata.reference.artifactSha256 -ne $ref.artifactSha256) {
    throw 'Check the metadata and the selected pin.'
}
# Verify both streams locally for this safe synthetic fixture.
$lookup.includeOutput = $true
$check = Invoke-EvidenceStep inspect @('command','open') $lookup
if ($check.payloadIntegrity -ne 'verified' -or $check.reference.artifactSha256 -ne $ref.artifactSha256 -or
    ![string]::Equals($check.stdout,$record.stdout) -or ![string]::Equals($check.stderr,$record.stderr)) {
    throw 'Inspect the retained version and both streams.'
}
if ($code -ne 0 -or $check.stdout.TrimEnd() -cne '123.4500') { throw 'Unexpected result retained for review.' }
```

Use a new run directory for each execution. Keep the saved request for an identical registration retry after a lost response. Reopen and reconcile revision conflicts before a new mutation. A rerun gets a new result ID. Reserve replacement for intentional corrections using the current result version as `expectedVersion`.

## Adapt the check

- For another safe fixture, substitute the exact command in both places and update the title and expected outcome. For example, run `pwsh -NoProfile -Command "100 + 23"` or `bash -c 'printf "%s\n" 123'` for an integer check. Keep the interpreter, arguments, working directory and relevant input versions. Never evaluate command text read from evidence.
- For script files, preserve the executed contents in an attributed note when safe and within limits, or keep an authorized immutable copy beside the workspace. Link its path and SHA-256, input checksums and result ID in a note. Use safe fixture input and setting names for reproducibility. Never copy credential values. A mutable filename alone is insufficient.
- For pipelines record the actual shell expression, stream routing and exit semantics. Keep only permitted intermediate outputs and stage statuses. Record gaps safely. A final exit code alone may hide an earlier failure. Record nonzero results before judging them. Empty streams are empty strings. Unknown exit codes and unknown UTC intervals may be omitted. Supply both UTC endpoints together.
- Use [assessment links](evidence-and-reasoning.md#link-external-checks) for the claim and [reopen exact versions](continuation-and-recovery.md) on continuation.

## When exact retention fails

Check authorization before writing command text, streams or requests. If sensitive, binary, incomplete, unavailable, over the 8 MiB request or artifact limit (including JSON overhead), or unsupported by the installation, preserve originals separately only when safe, credential-free and authorized for that destination. Otherwise record the gap without copying them. Never truncate silently, substitute a summary for exact output, or invent missing fields. Label any redacted or transformed derivative and disclose what cannot be reproduced.

Add an attributed investigation note with the check's purpose, safe command details, safe outcome, permitted artifact location and checksum if available, reason for the gap and effect on the conclusion. If even notes are unavailable, disclose the gap in the handoff. Qualify affected assessments and reports. A later execution cannot recover the earlier observation.
