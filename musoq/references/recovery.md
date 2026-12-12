# Recover from failures or contradictory results

Keep commands, SQL, diagnostics and failure logs exact only for safe inputs. Otherwise use a synthetic reproducer or a labeled template with placeholders, the exit code and sanitized diagnostic IDs. Distinguish intentional negative tests from regressions. Never include credentials. Correct one evidenced cause and retry the smallest relevant query.

| Observed diagnostic | Narrow next command/action | Correction |
|---|---|---|
| Unknown CLI option/subcommand | `musoq <exact-command> --help` or `musoq describe command <static-path>` | Use the reported grammar; dynamic Watch providers use their own --help |
| Unknown source / missing provider | `musoq describe schema --filter <name>` | Use [datasource discovery](datasources.md) for installed alternatives, registry candidates or specialized providers; install only within authorized scope |
| Wrong source argument/record field | `musoq describe arguments <schema.method> --filter <field>` | Match the reported scalar/record/array type |
| Unknown column | `musoq describe source "<exact-source-call>" --top-level-only` | Project available columns; expand nested collections with APPLY |
| Unknown function/overload | `musoq describe functions <schema> --filter <name>` | Use the observed signature and argument types |
| Parser error | Read its location and nearest SQL statement | Fix quoting, declaration order, alias or syntax; read only the named spec section if needed |
| Filesystem path diagnostic reports a control character (for example, U+000D) | Inspect the original SQL literal and bound path value; see [execution and quoting](execution.md#windows-paths-sql-shell-and-json) | Correct the literal with raw SQL or forward slashes for a drive path, or bind the original path through serialized JSON, then retry the same small query |
| Search read/encoding/queue failure | Narrow to exact paths or a smaller subtree | Retry a small source once; use a direct file reader/search fallback if progress stops |
| Connection/instance error | `musoq get instance` and the returned help action | Use the intended existing instance; diagnose before changing state |
| MQ9001/internal compiler failure | Save minimal reproducer and correlation ID | Use a validated equivalent form or fall back; retain the failure for repair |
| Successful exit but rows contradict known evidence | Minimize the query and inspect its planning with the same inputs | Compare expected/actual rows and pushed/residual predicates; preserve a reproducer |
| Malformed CSV/JSON/text/bytes | Read the source-level diagnostic as well as the wrapper | Correct the input or explicitly account for rejected rows |

## When the query succeeds but the answer looks wrong

Read warnings alongside the result. Pick one check for the observed symptom.

| Symptom | Smallest check | Correction and confirmation |
|---|---|---|
| Unexpectedly empty search | Check the absolute root and enumerate [paths](../recipes/paths.sql) with exactly the original scope | Correct the specific glob, ignore or case setting. Confirm a known eligible file and match before interpreting zero hits. |
| Nested file missing | Compare the expected path with `src/*.cs` | Include `src/**/*.cs` alongside the direct glob when both are intended. Verify one example from each level. |
| Zero hits with a warning | Inspect the [audit flags](search.md#absence-and-recovery) | A missing root can return exit 0, zero failed files and zero hits with `Resolved=false`. Correct the root and repeat the scoped audit. If incomplete, report the gap. |
| Unexpected duplicates | Compare counts by key on each side before joining, or by path and label before grouping | Choose the intended unit. Two hits for one label still represent one topic. Verify per-key multiplicity and totals after correction. See [data analysis](data.md). |
| Slow scan | Check globs and repeated source references before inspecting plans | Narrow authorized inputs or combine related patterns in `search.many`. Compare grouped results on the same small fixture. Disclose reduced coverage. |
| Excessive output | Check projected fields, context expansion and row width | Return counts or ranked coordinates. Confirm totals remain available independently of the preview and suppress raw fields. |
| Contradictory results | Compare source identity, read time, parameters and scope | Align inputs and test a minimal case against an independent expectation. If still inconsistent use the planning check below. |

After two informed corrections without progress, switch to an available, permitted tool such as direct file reads, Git, rg or a data parser. If restricted to Musoq, report the unresolved limitation when no supported route remains. State the fallback and any lost completeness. Do not repeatedly widen scans or repeat an unchanged failure.

A generic datasource failure alone does not establish a path-escaping problem; use the reported details before changing path syntax.

For contradictory results, record the permitted query shape, binding names, scope and independent expectations. Keep exact values only when safe. Reduce to the smallest fixture before inspecting:

```powershell
musoq inspect $query --from-file --stage planning --format json --params-json (@{root=$root} | ConvertTo-Json -Compress)
```

```bash
musoq inspect "$query" --from-file --stage planning --format json --params-json "$params_json"
```

Reuse only safe JSON bindings locally. Resolve protected settings through the approved runtime profile. Review plans locally for embedded literals before sharing. Planning distinguishes predicates pushed toward a source from work retained for runtime evaluation; unsupported source work must remain residual. Compare the plan with the expected relationship, then verify rows independently. Inspection is diagnostic evidence, not proof of correctness, and ordinary queries need no inspection preflight. Preserve suspicious plans and results rather than changing provider state.

Prefer the validated regex recipe's explicit record framing, CSV recipe's compile-time path and comparison recipe's two left joins when those operations match the task. Compatibility evidence and reproduction commands belong in maintainer validation records, not a setup ritual.

Do not restart services, purge state or install packages merely because a query failed. Preserve live work and choose a correction justified by the diagnostic.
