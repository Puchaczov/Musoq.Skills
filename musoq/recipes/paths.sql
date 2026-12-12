param(
  root: string = '.',
  includeGlob: string = 'src/*.cs',
  nestedGlob: string = 'src/**/*.cs',
  objGlob: string = '**/obj/**',
  binGlob: string = '**/bin/**',
  generatedGlob: string = 'src/generated/**'
)
SELECT p.Path AS Path
FROM search.paths($root, options: (scope: (
  include: array { $includeGlob, $nestedGlob },
  exclude: array { $objGlob, $binGlob, $generatedGlob }
))) p ORDER BY p.Path
