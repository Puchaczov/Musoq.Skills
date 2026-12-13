param(capture: string)
select RuntimeId, TypeName, ObjectCount, TotalBytes
from dotnet.types($capture)
order by TotalBytes desc, ObjectCount desc
take 30
