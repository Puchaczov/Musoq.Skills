param(capture: string, baseline: string)
with prior as (
    select a.ProviderName, a.OperationName, Count(1) as Calls, Avg(a.DurationUs) as MeanUs
    from dotnet.activities($baseline) a
    group by a.ProviderName, a.OperationName
), candidate as (
    select a.ProviderName, a.OperationName, Count(1) as Calls, Avg(a.DurationUs) as MeanUs
    from dotnet.activities($capture) a
    group by a.ProviderName, a.OperationName
)
select b.ProviderName, b.OperationName, b.Calls as BaselineCalls, c.Calls as CandidateCalls,
    b.MeanUs as BaselineUs, c.MeanUs as CandidateUs, c.MeanUs - b.MeanUs as DeltaUs
from prior b
inner join candidate c on b.ProviderName = c.ProviderName and b.OperationName = c.OperationName
order by DeltaUs desc
