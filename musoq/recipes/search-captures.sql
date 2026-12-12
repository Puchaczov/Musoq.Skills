-- Question: how often does each event code appear in matching records?
-- Bind overrides with --params-json. Capture expansion can emit multiple rows per match.
param(
  root: string = '.',
  expression: string = 'code=(?<code>[A-Z][0-9]+)',
  groupName: string = 'code',
  includeGlob: string = 'logs/*.log',
  nestedGlob: string = 'logs/**/*.log'
)
SELECT c.Text AS Code, Count(*) AS Occurrences
FROM search.matches($root, $expression, options: (
 text: (mode: 'regex'), records: (mode: 'physical-line', maxBytes: 1048576),
 scope: (include: array { $includeGlob, $nestedGlob })
)) m CROSS APPLY m.Captures c
WHERE c.GroupName = $groupName AND c.Success = true
GROUP BY c.Text ORDER BY c.Text
