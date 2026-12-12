param(
  root: string = '.',
  needle: string = 'TODO',
  includeGlob: string = 'src/*.cs'
)
SELECT c.Path AS Path, c.OccurrenceCount AS Hits
FROM search.counts($root, $needle, options: (scope: (include: array { $includeGlob }))) c
ORDER BY c.Path
