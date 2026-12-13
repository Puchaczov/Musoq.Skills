# Test a retention hypothesis

Use a heap-capable dump or its index. Check each runtime's CanWalkHeap and diagnostics first. An incomplete graph can make retention results unavailable even if shallow sizes are present.

1. Rank [heap types](../recipes/heap-types.sql) by summed shallow bytes and count. Compare snapshots at equivalent workload and GC boundaries. Normalize by completed work or expected cache size.
2. Use [heap owners](../recipes/heap-owners.sql) locally to identify large retained subtrees. Join objects and dominators by RuntimeId and Address in one artifact. RetainedBytes includes the owner. Nested subtrees overlap, so summing a ranking overstates total memory.
3. For an authorized object, run [heap path](../recipes/heap-path.sql) with `capture` and the numeric decimal `address` from that artifact. Preserve the integer exactly. Check RuntimeId before following edges. The query shows one shortest path with at most 1,024 nodes closest to the target. A first depth above zero indicates truncation.
4. Check roots, handles and references for another explanation, including dependent edges and shared ownership. A shortest path establishes reachability, while a dominator identifies an unavoidable owner in the modeled graph.

A single snapshot can show retention. To argue for a leak, demonstrate unexpected growth across matched observations after the expected release point. Compare by type and owner pattern across dumps. Addresses can change between collections. Keep addresses and private type names out of shared findings.
