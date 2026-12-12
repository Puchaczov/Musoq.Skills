param(
  root: string = '.',
  needle: string = 'TODO',
  includeGlob: string = 'src/*.cs',
  objGlob: string = '**/obj/**',
  binGlob: string = '**/bin/**'
)
SELECT f.Path AS Path
FROM search.files($root, $needle, options: (scope: (
  include: array { $includeGlob }, exclude: array { $objGlob, $binGlob }
))) f ORDER BY f.Path
