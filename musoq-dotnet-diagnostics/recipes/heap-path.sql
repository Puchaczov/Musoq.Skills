param(capture: string, address: long)
select p.RuntimeId, p.Depth, p.TypeName, p.Address, p.ReferenceName
from dotnet.retentionPath($capture, $address) p
order by p.RuntimeId, p.Depth
