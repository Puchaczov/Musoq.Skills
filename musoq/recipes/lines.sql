param(
  root: string = '.',
  needle: string = 'FIXME',
  includeGlob: string = 'src/*.cs'
)
SELECT s.Path AS Path, s.LineNumber AS Line, s.LineText AS Text
FROM search.lines($root, $needle, options: (scope: (include: array { $includeGlob }))) s
ORDER BY s.Path, s.LineNumber
