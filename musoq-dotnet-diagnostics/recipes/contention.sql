param(capture: string)
select c.ProcessId, c.ThreadId, Count(1) as Occurrences, Sum(c.DurationUs) as ContentionUs
from dotnet.contentions($capture) c
group by c.ProcessId, c.ThreadId
order by ContentionUs desc
take 30
