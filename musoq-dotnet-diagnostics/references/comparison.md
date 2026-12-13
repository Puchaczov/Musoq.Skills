# Compare matched runs

Define the same unit of work in both runs. Check runtime, provider configuration, process scope, input size, concurrency, warm-up, sampling interval and loss. If these differ, identify which comparisons remain defensible. Use independent repeated runs for timing claims.

[Compare activities](../recipes/compare.sql) binds `baseline` and `capture` to two distinct trace artifacts. Use one comparable target process per artifact or filter each input independently. Process IDs can change. In PowerShell, from the skill folder:

```powershell
$bindings = @{
    baseline=(Resolve-Path -LiteralPath $baselinePath).Path
    capture=(Resolve-Path -LiteralPath $candidatePath).Path
} | ConvertTo-Json -Compress
musoq run (Resolve-Path './recipes/compare.sql').Path --from-file --params-json $bindings --format json
```

The query groups by provider and operation. Positive DeltaUs means a higher candidate mean. Check both call counts. The inner join omits unmatched operations. Inspect those separately before treating an empty comparison as evidence. Compare distributions when a mean might hide a slow tail. Never join relative timestamps across captures.

## Musoq workloads

- Reuse the same SQL, input cardinality, result materialization and execution count. Compare outputs including duplicates and nulls before attributing a speedup.
- Separate cold compilation and warm execution only when the benchmark or application records those boundaries. A module name cannot recover a phase.
- Use [Musoq and compiler frames](../recipes/musoq-stacks.sql) alongside all-process leaf counts. Recursive frames can contribute several occurrences per sample. Check unresolved frames and other modules before drawing conclusions.
- For a suspected regression, vary one factor such as projection width, join shape or input size. Compare elapsed time, managed allocations per execution, GC overlap and contention. Keep hypotheses separate from measured deltas. Profiling a query and reading the resulting artifact are separate workloads.
