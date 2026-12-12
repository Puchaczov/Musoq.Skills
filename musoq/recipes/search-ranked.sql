-- Question: what are the first two evidence locations per topic?
-- Bind overrides with --params-json. Ordering is deterministic, not relevance scoring.
param(
  root: string = '.',
  oldPattern: string = 'OldApi(',
  newPattern: string = 'NewApi(',
  perTopic: int = 2,
  includeGlob: string = 'src/*.cs',
  nestedGlob: string = 'src/**/*.cs',
  objGlob: string = '**/obj/**',
  binGlob: string = '**/bin/**',
  generatedGlob: string = 'src/generated/**'
)
SELECT m.PatternId AS Topic, m.Path AS Path, m.LineNumber AS Line,
 m.MatchText AS Match, RowNumber() OVER (
  PARTITION BY m.PatternId ORDER BY m.Path, m.LineNumber, m.MatchIndex
 ) AS Position
FROM search.many($root, patterns: array {
 (id: 'old', pattern: $oldPattern), (id: 'new', pattern: $newPattern)
}, options: (scope: (include: array { $includeGlob, $nestedGlob },
 exclude: array { $objGlob, $binGlob, $generatedGlob }))) m
QUALIFY Position <= $perTopic ORDER BY Topic, Position
