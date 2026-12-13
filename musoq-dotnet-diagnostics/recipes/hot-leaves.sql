param(capture: string)
select s.ProcessId, s.ModuleName, s.MethodName, Count(1) as Samples
from dotnet.threadSamples($capture) s
group by s.ProcessId, s.ModuleName, s.MethodName
order by Samples desc
take 30
