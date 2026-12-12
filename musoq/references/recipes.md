# Choose a recipe

**Bind** or **Pipe** recipes run directly with the specified source. Bind an absolute `root` and override defaults in the SQL header through [JSON parameters](execution.md). Check provider availability, authorized projections and globs. Whole-root audits include hidden and ignored files.

**Adapt** examples teach a query shape. Run inline fixtures as written or replace sample values, paths, patterns and schemas in a copy. Their results describe only those inputs.

| Mode | Question or result | SQL | Guidance |
|---|---|---|---|
| Bind | Literal coordinates, lines, paths or per-file counts in the declared scope | [files](../recipes/files.sql), [lines](../recipes/lines.sql), [literal-parameter](../recipes/literal-parameter.sql), [paths](../recipes/paths.sql), [counts](../recipes/counts.sql) | [search](search.md) |
| Bind | Occurrence totals, co-occurrence, migration candidates or ranked locations | [many](../recipes/many.sql), [search-both](../recipes/search-both.sql), [search-migration](../recipes/search-migration.sql), [search-coverage](../recipes/search-coverage.sql), [search-ranked](../recipes/search-ranked.sql) | [search](search.md) |
| Bind | Named regex capture frequencies in logs | [search-captures](../recipes/search-captures.sql) | [search](search.md) |
| Bind | Exactness and hits for scoped or whole-root absence checks | [absence](../recipes/absence.sql), [search-audit-all](../recipes/search-audit-all.sql) | [search](search.md) |
| Bind | Filesystem summary for a directory | [file-stats](../recipes/file-stats.sql) | [data](data.md) |
| Bind | Latest two commits for a Git root | [git-history](../recipes/git-history.sql) | [code](code.md) |
| Pipe | Text lines or flattened JSON from stdin | [apply-lines](../recipes/apply-lines.sql), [json-paths](../recipes/json-paths.sql) | [data](data.md) |
| Adapt | Context, hidden workflows, regex lines or eligible metadata | [context](../recipes/context.sql), [hidden](../recipes/hidden.sql), [regex](../recipes/regex.sql), [search-metadata](../recipes/search-metadata.sql) | [search](search.md) |
| Adapt | Parsed log lines or bounded pairs of nearby or distant matches | [search-logs](../recipes/search-logs.sql), [search-proximity](../recipes/search-proximity.sql), [search-proximity-outside](../recipes/search-proximity-outside.sql) | [search](search.md) |
| Adapt | Binary signatures or multiline matches | [search-bytes](../recipes/search-bytes.sql), [search-multiline](../recipes/search-multiline.sql) | [search-advanced](search-advanced.md) |
| Adapt | C# solution methods using a compile-time solution path | [csharp-methods](../recipes/csharp-methods.sql) | [code](code.md) |
| Adapt | CSV totals using a compile-time path and matching columns | [csv-totals](../recipes/csv-totals.sql) | [data](data.md) |
| Adapt | Combined queries or patterns from a CTE | [composed](../recipes/composed.sql), [cte-patterns](../recipes/cte-patterns.sql) | [composition](composition.md) |
| Adapt | Conditional aggregation, pivots or recursive rows | [conditional](../recipes/conditional.sql), [pivot](../recipes/pivot.sql), [recursive](../recipes/recursive.sql) | [composition](composition.md) |
| Adapt | Comparisons, duplicate groups, totals, missing keys, nulls or top rows | [compare](../recipes/compare.sql), [duplicates](../recipes/duplicates.sql), [join-totals](../recipes/join-totals.sql), [missing](../recipes/missing.sql), [nulls](../recipes/nulls.sql), [rank](../recipes/rank.sql) | [data](data.md) |
| Adapt | Decoded fixture fields or malformed record handling | [parse-binary](../recipes/parse-binary.sql), [parse-text](../recipes/parse-text.sql), [tolerant-text](../recipes/tolerant-text.sql) | [interpret](interpret.md) |
