param(
  root: string = '.',
  firstPattern: string = 'TODO',
  secondPattern: string = 'FIXME',
  firstLabel: string = 'todo',
  secondLabel: string = 'fixme',
  includeGlob: string = 'src/*.cs'
)
SELECT m.PatternId AS Pattern, Count(*) AS Hits
FROM search.many($root, patterns: array {
  (id: $firstLabel, pattern: $firstPattern), (id: $secondLabel, pattern: $secondPattern)
}, options: (scope: (include: array { $includeGlob }))) m
GROUP BY m.PatternId ORDER BY m.PatternId
