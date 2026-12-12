param(
  root: string = '.',
  needle: string = 'NEVER_PRESENT_7291',
  includeGlob: string = 'src/*.cs'
)
SELECT a.ScopeResolved AS Resolved, a.ScopeExhausted AS Exhausted,
       a.CountsExact AS Exact, a.FilesFailed AS Failed, a.Occurrences AS Hits
FROM search.audit($root, $needle, options: (scope: (include: array { $includeGlob }))) a
