param(capture: string)
select a.ProcessId, a.ProviderName, a.OperationName, t.TypeName,
    Sum(t.AllocationAmountBytes) as SampledBytes
from dotnet.activities($capture) a
inner join dotnet.allocations($capture) t
    on a.TraceId = t.TraceId and a.ProcessId = t.ProcessId
    and t.TimestampUs >= a.StartUs and t.TimestampUs < a.EndUs
group by a.ProcessId, a.ProviderName, a.OperationName, t.TypeName
order by SampledBytes desc
take 30
