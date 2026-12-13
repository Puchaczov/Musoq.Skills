# Follow the symptom

Use one process per investigation where possible. Scope event joins to TraceId and ProcessId, plus RuntimeId for runtime-local identifiers when available. Resolve stacks by TraceId and StackId. Depth zero is the leaf. An unavailable stack drops out of an inner join, so quantify missing stacks before generalizing.

| Question | Start here | Cross-check |
|---|---|---|
| Where was thread time sampled? | [Hot leaves](../recipes/hot-leaves.sql) | Compare with total samples per process. Blocked threads can appear. Only use cpuSamples for captured kernel profile data. |
| Which operations were slow? | [Slow operations](../recipes/slow-operations.sql) | Check complete activity pairs and the number of comparable calls. Cross-thread operations can include off-thread waits. |
| What allocated during a slow call? | [Allocation windows](../recipes/allocation-windows.sql) | Amounts estimate allocation tick bytes. Include only relevant calls. Concurrent operations can include the same tick. |
| Did a pause coincide with latency? | [GC overlap](../recipes/gc-overlap.sql) | Inspect individual overlaps. gcCollections includes concurrent work. Do not equate collection duration with pause time. |
| Were threads waiting for a lock? | [Contention](../recipes/contention.sql) | Inspect waits, threadPool and tasks in the same window. Summed thread durations may exceed elapsed time. |

Timestamps ending in Us are microseconds from capture start. Match points with `TimestampUs >= StartUs and TimestampUs < EndUs`. Keep interval joins within one capture. A temporal match on the same process does not prove which operation caused an event. Use ActivityId or thread identity only where the provider supports that attribution.

For cold starts, inspect jit intervals with modules and assemblies. For repeated errors, group exceptions by process and exception type, then inspect depth-zero frames where available. Throws include handled exceptions. For counters, distinguish interval increments from means and check Units and IntervalSeconds before converting to rates.
