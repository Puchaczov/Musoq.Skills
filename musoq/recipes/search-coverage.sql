-- Question: where do declaration, call, test and configuration candidates occur?
-- Bind overrides with --params-json. Counts are occurrences, not resolved symbols.
param(
  root: string = '.',
  declarationPattern: string = 'class Worker',
  callPattern: string = 'RunJob(',
  testPattern: string = 'RunJob_Should',
  configurationPattern: string = 'JobsEnabled',
  includeGlob: string = 'src/*.cs',
  nestedGlob: string = 'src/**/*.cs',
  testGlob: string = 'tests/*.cs',
  nestedTestGlob: string = 'tests/**/*.cs',
  configGlob: string = 'config/*.json',
  objGlob: string = '**/obj/**',
  binGlob: string = '**/bin/**',
  generatedGlob: string = 'src/generated/**'
)
SELECT m.PatternId AS Topic, m.Path AS Path, Count(*) AS Occurrences
FROM search.many($root, patterns: array {
 (id: 'declaration', pattern: $declarationPattern),
 (id: 'call', pattern: $callPattern),
 (id: 'test', pattern: $testPattern),
 (id: 'configuration', pattern: $configurationPattern)
}, options: (scope: (include: array { $includeGlob, $nestedGlob, $testGlob, $nestedTestGlob, $configGlob },
 exclude: array { $objGlob, $binGlob, $generatedGlob }))) m
GROUP BY m.PatternId, m.Path ORDER BY m.PatternId, m.Path
