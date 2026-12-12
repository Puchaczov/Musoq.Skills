# Capture evidence and assess scoped claims

Use `musoq describe manual investigations-capture`, `investigations-reasoning`, or `investigations-saved-evidence` for the current operation contracts. The complete client at `musoq describe manual investigations-automation` demonstrates structured error handling; do not rebuild that entire client for a small task.

## Paths and invocation outcomes

In PowerShell, `Set-Location` changes the provider location without necessarily changing the process directory used by `.NET` relative paths. Resolve filesystem paths before passing them to either native commands or `.NET` file APIs:

```powershell
# Choose this output root outside the investigated inputs. This example starts fresh.
$PSNativeCommandUseErrorActionPreference = $false
if ($PWD.Provider.Name -ne 'FileSystem') { throw 'Choose a filesystem location.' }
$artifactRoot = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath('./amount-review-artifacts')
if (Test-Path -LiteralPath $artifactRoot) { throw 'Choose a new artifact root or open the existing workspace.' }
New-Item -ItemType Directory -Path $artifactRoot | Out-Null
$folder = Join-Path $artifactRoot 'workspace'
$author = 'investigating-agent'
```

Example blocks below form one synthetic session. The exact logging steps apply only to safe fixtures. For real data, follow [confidentiality guidance](confidentiality.md) before constructing requests. Select only permitted fields in the capture itself. For this fixture save exact requests before invoking mutations. Capture native stdout and stderr separately, record `$LASTEXITCODE` immediately, then parse stdout when present. Check process status before using a successful-result shape. For a nonzero outcome, retain any parsed JSON and inspect its execution/retention or validation fields; do not discard it in a generic exception. For repeated calls, use the installed automation walkthrough's recorder or equivalent logging, including both streams and exit codes.

## Create, record the oracle, capture once

This example's independent oracle is one decimal cell, `123.4500`; doubling it should produce `246.9000`. Record such expectations in an attributed note before executing substantive probes.

```powershell
$createdText = musoq investigation create $folder --title 'Amount review' --objective 'Retain and compare an exact decimal' --scope 'One synthetic row' 2> (Join-Path $artifactRoot 'create.stderr')
$createdExit = $LASTEXITCODE
$createdText | Set-Content -LiteralPath (Join-Path $artifactRoot 'create.json') -Encoding utf8
if ($createdExit -ne 0) { throw 'Inspect create.stderr before continuing.' }
$created = ($createdText -join "`n") | ConvertFrom-Json
$investigationId = $created.id
$oraclePath = Join-Path $artifactRoot 'oracle.md'
'One retained decimal should be 123.4500; doubling the saved value should be 246.9000. Synthetic fixture only.' | Set-Content -LiteralPath $oraclePath -Encoding utf8
$noteText = musoq investigation note add $folder --id $investigationId --expected-revision $created.revision --title 'Independent fixture oracle' --content-file $oraclePath --author $author --author-role agent 2> (Join-Path $artifactRoot 'oracle.stderr')
$noteExit = $LASTEXITCODE
$noteText | Set-Content -LiteralPath (Join-Path $artifactRoot 'oracle.json') -Encoding utf8
if ($noteExit -ne 0) { throw 'Inspect the note outcome before capturing.' }
$noted = ($noteText -join "`n") | ConvertFrom-Json
$queryPath = Join-Path $artifactRoot 'amount.sql'
"select 123.4500 as Amount from system.dual()" | Set-Content -LiteralPath $queryPath -Encoding utf8
$operationId = [Guid]::NewGuid().ToString()
# Save these exact argv and operationId if capture might need a retry.
$captureArgs = @('investigation','capture',$folder,'--id',$investigationId,
 '--expected-revision',([string]$noted.revision),'--operation-id',$operationId,
 '--title','Selected amount','--query-file',$queryPath)
$captureArgs | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $artifactRoot 'capture-argv.json') -Encoding utf8
$captureText = & musoq @captureArgs 2> (Join-Path $artifactRoot 'capture.stderr')
$captureExit = $LASTEXITCODE
$captureText | Set-Content -LiteralPath (Join-Path $artifactRoot 'capture.json') -Encoding utf8
$captured = if (($captureText -join "`n").Trim()) { ($captureText -join "`n") | ConvertFrom-Json }
if ($captureExit -ne 0 -or -not $captured -or $captured.pending -or
 $captured.outcome.execution.status -ne 'succeeded' -or $captured.outcome.retention -ne 'full') {
 throw 'Inspect the saved capture outcome and stderr; do not treat partial evidence as complete.'
}
if ($captured.outcome.execution.observedRows -ne 1 -or $captured.outcome.retainedRows -ne 1) {
 throw 'The fixture must retain exactly one observed row.'
}
```

The note publishes a revision before capture; capture uses that returned revision rather than the creation revision. For a real investigation, adapt its authored method/oracle and scope before running the source.

When inputs are not synthetic, consider normal provider side effects before capture. Do not interpret `TAKE` as proof of bounded provider work. Unsupported complex types can prevent retention even if SQL execution succeeds. A failed attempt is evidence about that attempt, not a full result table.

## Pin and query retained rows

```powershell
$opened = musoq investigation observation open $folder --id $investigationId --observation-id $captured.observationId --version $captured.version | ConvertFrom-Json
$pin = @{alias='amount';observationId=$captured.observationId;version=$captured.version;
 captureId=$captured.captureId;artifactSha256=$opened.artifactSha256}
$savedQuery = @{folder=$folder;investigationId=$investigationId;
 query="select e.c0 * 2 as Amount from evidence.rows('amount') e";bindings=@($pin)}
$requestPath = Join-Path $artifactRoot 'saved-query.json'
$savedQuery | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $requestPath -Encoding utf8
musoq investigation evidence query --request-file $requestPath --format jsonl
```

For reading minimized, permitted results in the conversation, use `--format markdown` when supported. With an unfamiliar CLI, check `musoq run --help` once before executing queries. Older evidence commands support `--format table` for display. Use the typed JSONL shown above for durable evidence, verification and machine consumers.

For this fixture preserve the JSONL stream and verify process success and its final completion outcome, not merely the presence of row frames. Here the exact row value should be `246.9000`. Saved queries read only explicitly bound observations; ordinary source providers and ambient clock/random/UUID functions are unavailable.

`rows` exposes `c0`, `c1`, etc., and zero-based `__captured_row`, preserving duplicate/unnamed original columns. Inspect original names/types through observation metadata. For heterogeneous values, use `evidence.cells('amount')`: `CapturedRow`, `ColumnOrdinal`, `Kind`, `ClrType`, `NullableValueType`, `ValueText`, and `ExactJson` expose the retained representation without coercion.

To retain the calculation, read current state and derive explicitly:

```powershell
$state = musoq investigation open $folder | ConvertFrom-Json
$derive = @{evidence=$savedQuery;expectedRevision=$state.revision;
 operationId=[Guid]::NewGuid().ToString();title='Doubled saved amount'}
$derivePath = Join-Path $artifactRoot 'derive.json'
$derive | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $derivePath -Encoding utf8
musoq investigation observation derive --request-file $derivePath
```

Check the same execution/retention conditions as capture. Retry with the unchanged saved request; a successful derivation retains exact parent pins and lineage without a new original-source read. Replacement or applicability changes can mark dependent derived observations and assessments for review; never clear those warnings merely because the old calculation remains readable.

## Claims and assessments

Observations are results; claims and assessments are attributed interpretations. A new claim request has:

```powershell
$state = musoq investigation open $folder | ConvertFrom-Json
$claimId = [Guid]::NewGuid().ToString()
$claim = @{folder=$folder;investigationId=$investigationId;expectedRevision=$state.revision;
 operationId=[Guid]::NewGuid().ToString();claimId=$claimId;expectedVersion=$null;
 title='The selected amount is retained';scope='One synthetic captured row';
 markdown='The capture retained the selected decimal amount.';author=$author;authorRole='agent'}
```

Write the request as UTF-8 JSON and invoke `musoq investigation claim write --request-file <path>`. Read the returned/current workspace revision before assessing. Response item metadata uses `id`; do not assume it contains `claimId` or `assessmentId`.

```powershell
$state = musoq investigation open $folder | ConvertFrom-Json
$assessment = @{folder=$folder;investigationId=$investigationId;expectedRevision=$state.revision;
 operationId=[Guid]::NewGuid().ToString();assessmentId=[Guid]::NewGuid().ToString();expectedVersion=$null;
 claimId=$claimId;claimVersion=1;title='Selected capture supports the scoped claim';
 disposition='supported';confidence='high';limitations='One synthetic row; no external source coverage established.';
 markdown='The pinned full observation supplies the selected result.';author=$author;authorRole='agent';
 evidence=@(@{observationId=$captured.observationId;version=$captured.version;captureId=$captured.captureId;
 artifactSha256=$opened.artifactSha256;relation='supports';firstCapturedRow=0;capturedRowCount=1})}
```

Serialize and invoke `musoq investigation assess --request-file <path>`. Dispositions are supported, contradicted, inconclusive, and rejected; confidence is unrated, low, medium, or high. Supported assessments need supporting links. Evidence relationships are supports, contradicts, or context. Row ranges refer to original captured order, not a sorted display.

For replacement, use the current positive authored version instead of null, a new operation ID and current workspace revision. Preserve earlier versions and counterevidence. Replacing a claim flags dependent assessments for review; re-assess intentionally against the chosen version rather than rewriting history.

## Link external checks

Run the [external decimal example](external-evidence.md) in the same workspace before building the assessment above. For this comparison, write the claim as “The selected amount equals the expected decimal sum” and identify both operands in its scope. Verify the actual saved cell and both streams. After recording the command, refresh the workspace revision. Add this to the unsent assessment before serialization:

```powershell
$commandPin = @{resultId=$check.reference.id; version=$check.reference.version;
    artifactSha256=$check.reference.artifactSha256; relation='supports'}
$assessment.commandEvidence = @($commandPin)
$assessment.title = 'Selected decimal agrees with the Python sum'
$assessment.markdown = 'The captured cell and Python decimal addition both yield 123.4500.'
```

For a command-only claim such as “Python emitted the expected sum”, use the same command pin with `evidence=@()` (required empty SQL array). Set the title, scope, limitations and justification to match that check. Each new assessment needs fresh assessment and operation IDs and the current revision.

If a second check disagrees, open its exact version and append its own pin with `relation='contradicts'`. Use `context` for relevant method details or failures that establish neither side. For example, with verified results in `$different` and `$diagnostic`:

```powershell
$assessment.commandEvidence += @(
    @{resultId=$different.reference.id; version=$different.reference.version;
      artifactSha256=$different.reference.artifactSha256; relation='contradicts'}
    @{resultId=$diagnostic.reference.id; version=$diagnostic.reference.version;
      artifactSha256=$diagnostic.reference.artifactSha256; relation='context'})
$assessment.title = 'Decimal checks disagree'
$assessment.disposition = 'inconclusive'
$assessment.confidence = 'unrated'
$assessment.markdown = 'The checks disagree. The diagnostic alone cannot establish why.'
```

Compare inputs, parsing and precision before resolving a discrepancy. Retain the original pins and explain any resolution in a new assessment version. A failed command can support a claim about failure. Python recalculating from Musoq rows checks the calculation but shares source lineage. Explain what each independent check actually establishes.

SQL and command links share a limit of 16 per assessment. Split larger arguments into scoped assessments while keeping counterevidence visible.

## Qualification boundaries

For repository analysis inspect code and assertions locally and retain only the necessary permitted excerpts and coordinates. `search.lines` can include line terminators; normalize framing only for comparisons with APIs that remove terminators, and preserve original evidence. Lexical hit counts do not establish semantic behavior or complete coverage.

Preserve safe test output and artifacts when tests run, documenting any omissions; label any CSV/JSON projection with its transformation and source checksum. Focused test passes are not full-suite, release, arbitrary-provider, performance, or concurrency qualification. Source capture fingerprints identify inputs, not a cryptographic proof of source authenticity. Source coverage and applicability need separate evidence and scope.

For a complete runnable client example, read `musoq describe manual investigations-automation`. Treat installed documentation as the version authority; this skill supplies workflow decisions rather than a copy of every contract. If using MCP or REST, discover their advertised schemas instead of mechanically translating CLI flags. REST/MCP folder addresses are absolute.

## Keep evidence and interpretation separate

- Require successful execution, completed capture, and full retention before relying on a table. Process success alone is insufficient. Metadata inspection reports `payloadIntegrity: not-checked`; query retained evidence to validate the chunks it consumes.
- A retained result establishes what that execution emitted. Source coverage and current applicability remain unknown unless independently established. A summary, imported copy, or shared execution lineage is not independent corroboration.
- Use scoped claims and assessments with explicit author/role, pinned evidence relationships, limitations, and unknowns. Preserve competing and rejected interpretations. Store concise authored justifications, not private chain-of-thought. Confidence labels are judgments, not probabilities or human approval.
- Keep authorized evidence in the workspace and show minimized summaries. Text-search matches locate candidate code; inspect the necessary implementation and assertions locally before interpreting behavior.
- Keep exact SQL separately for replay only when safe. Otherwise retain a labeled template with placeholders. Safe query displays withhold literals and parameters; request files and response logs may contain sensitive inputs even when safe displays do not.

## Finish at the requested boundary

Before finishing, compare the checks behind each conclusion with its pinned SQL and command evidence. Include contrary results and failures. Account for missing checks in attributed notes, qualify affected claims and disclose gaps in the handoff and any report.

For a completed investigation, record an attributed outcome and explicit remaining unknowns, including an inconclusive outcome when appropriate. Do not finish work that is still ongoing solely to produce a report. Resume through `reopen` when further investigation is needed.

Reports are appropriate when requested or needed for the deliverable; they are not mandatory. Local publication creates files, not an upload. Return the result, qualification limits, workspace location, and any requested exports. Report which checks actually ran; never imply human approval or full-suite qualification from focused tests.
