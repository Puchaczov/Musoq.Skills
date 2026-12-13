param(capture: string)
select s.ProcessId, f.ModuleName, f.MethodName, Count(1) as FrameOccurrences
from dotnet.threadSamples($capture) s
inner join dotnet.stackFrames($capture) f
    on s.TraceId = f.TraceId and s.StackId = f.StackId
where f.ModuleName like '%Musoq%' or f.ModuleName like '%CodeAnalysis%'
group by s.ProcessId, f.ModuleName, f.MethodName
order by FrameOccurrences desc
take 30
