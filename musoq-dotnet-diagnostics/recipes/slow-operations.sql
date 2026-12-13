param(capture: string)
select ProcessId, ProviderName, OperationName, StartUs, EndUs, DurationUs
from dotnet.activities($capture)
order by DurationUs desc, StartUs asc
take 30
