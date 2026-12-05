# Glossary

One term, one meaning. Agents use these words and no synonyms. Add project terms below.

| Term | Meaning | Do not use |
| --- | --- | --- |
| task | One unit of work with a goal, inputs and a done-when condition. | job, ticket, item |
| change | An OpenSpec change in `openspec/changes/<name>/`. | feature request, story |
| check | A command that proves something: test, lint, type check, build. | validation, verification step |
| design token | A named design value (colour, size, duration) kept in one source file. Components use tokens, not raw values. | variable, constant, style value |
| upgrade | A version change of a dependency, runtime or tool that needs work beyond the bump: code, config, codemods (`maintain` skill). | migration (that is a playbook migration) |
| guide | An optional standard a project adopts when it fits (`.agents/guides.md`, `guides` skill). Not adopted, it changes nothing. | module, add-on, plugin |
| migration | A step that brings project content up to a new playbook standard (`.agents/migrations/`). | upgrade |
| blocker | Something that stops a workstream until a person acts. | issue, problem |
| portal | The LINZ NETZ customer portal. Source of the quarter-hour readings, one to two days late. | website, service |
| live meter | The meter's own readings over wM-Bus radio, in Home Assistant. | RF meter, real-time sensor |
| readings file | `<meterId>_readings.csv`: every measured quarter hour from the portal. Irreplaceable. | archive, database |
| reconstruction | 6-hour values read from old chart PNGs, and their split into quarter hours. | OCR data, estimate |
| app | The Home Assistant app in `linznetz_energy/` (HA called these add-ons before 2026.2). | add-on, integration |
| data folder | `DATA_DIR`: where the CSV files and charts live. | export folder |
