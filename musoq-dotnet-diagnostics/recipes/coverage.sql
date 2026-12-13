param(capture: string)
select d.Relation, Count(1) as Warnings
from dotnet.diagnostics($capture) d
group by d.Relation
order by Warnings desc
