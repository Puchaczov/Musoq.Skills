# Choose an input and verify coverage

Use an EventPipe `.nettrace` for events and intervals, a managed Heap or Full process dump for reachability, or a `.midx` built from the corresponding input. A `.gcdump` cannot supply this reader's process heap graph. A dump requires a compatible runtime diagnostic component (DAC), operating system and process architecture. A matching environment can produce a portable index.

`musoq dotnet inspect capture.midx` writes JSON directly. Inspect counts, trace metadata, heaps and diagnostics locally. Inspecting a raw artifact can decode the whole capture, including expensive heap analysis. Skip a redundant raw inspection if a requested index will be built first.

```powershell
musoq dotnet index capture.nettrace --output capture.midx
musoq dotnet inspect capture.midx
```

Use an explicit new private destination. Avoid overwriting an existing index without authorization. Compare the source SHA-256 with the index fingerprint locally when both are available. Rebuild stale or incompatible indexes from the original capture. Direct reads can repeat decoding for each source in a join.

[Coverage](../recipes/coverage.sql) groups warning counts by relation for either artifact kind. Empty results mean no recorded warnings. Also check the relevant row counts, `traces.EventsLost`, `traces.HasStacks` and `heaps.CanWalkHeap` as applicable. Missing events can reflect provider configuration, event loss, unmatched start/stop pairs or an incorrect process or interval.

When event identity matters, inspect `providers` and `eventTypes` locally. Generic `events` omits payload values. Only with explicit field authorization use the exact case-sensitive provider, event and field in `eventPayloads(path, provider, eventName, field)`. To retain that one field when indexing, add `--payload provider:event:field`. An existing index cannot recover omitted fields. Join payloads to events by TraceId and EventIndex.
