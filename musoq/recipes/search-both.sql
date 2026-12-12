-- Question: which files contain both concepts, regardless of repeated occurrences?
-- Bind overrides with --params-json. Lexical co-occurrence is not a dependency.
param(
  root: string = '.',
  oldPattern: string = 'OldApi(',
  newPattern: string = 'NewApi(',
  includeGlob: string = 'src/*.cs',
  nestedGlob: string = 'src/**/*.cs',
  objGlob: string = '**/obj/**',
  binGlob: string = '**/bin/**',
  generatedGlob: string = 'src/generated/**'
)
WITH topics AS (
 SELECT m.Path AS Path, m.PatternId AS Topic
 FROM search.many($root, patterns: array {
  (id: 'old', pattern: $oldPattern), (id: 'new', pattern: $newPattern)
 }, options: (scope: (include: array { $includeGlob, $nestedGlob },
  exclude: array { $objGlob, $binGlob, $generatedGlob }))) m
 GROUP BY m.Path, m.PatternId
)
SELECT t.Path AS Path, Count(*) AS Topics FROM topics t
GROUP BY t.Path HAVING Count(*) = 2 ORDER BY t.Path
