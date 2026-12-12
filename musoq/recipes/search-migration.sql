-- Question: which files have old-API candidates without replacement candidates?
-- Bind overrides with --params-json. Comments/strings remain candidates; inspect bodies.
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
SELECT old.Path AS Path FROM topics old LEFT OUTER JOIN topics replacement
 ON old.Path = replacement.Path AND replacement.Topic = 'new'
WHERE old.Topic = 'old' AND replacement.Path IS NULL ORDER BY old.Path
