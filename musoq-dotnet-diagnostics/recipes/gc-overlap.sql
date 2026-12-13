param(capture: string)
select a.ProcessId, a.OperationName, a.StartUs, p.StartUs as PauseStartUs,
    OverlapDuration(a.StartUs, a.EndUs, p.StartUs, p.EndUs) as PauseOverlapUs
from dotnet.activities($capture) a
inner join dotnet.gcPauses($capture) p
    on a.TraceId = p.TraceId and a.ProcessId = p.ProcessId
    and (a.StartUs, a.EndUs) overlaps (p.StartUs, p.EndUs)
order by PauseOverlapUs desc
take 30
