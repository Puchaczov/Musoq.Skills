param(capture: string)
select o.RuntimeId, o.TypeName, o.Address, o.SizeBytes, d.RetainedBytes, d.DominatedObjectCount
from dotnet.objects($capture) o
inner join dotnet.dominators($capture) d
    on o.RuntimeId = d.RuntimeId and o.Address = d.Address
order by d.RetainedBytes desc
take 30
