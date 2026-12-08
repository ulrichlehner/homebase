# Maintain: holds and drift

Read by the `maintain` skill when an upgrade must wait, and when you touch an area that can rot without a version.

## When an upgrade cannot be done now

For example, a library that the project needs does not support the new version yet.

1. Stop. Do not force it with patches or forks.
2. Write in the PR or issue what blocks it, with a link to the upstream issue.
3. Tell Dependabot to skip only that version (`ignore` with `versions`, and a comment with the reason and the link). Never ignore a whole dependency, unless Dependabot cannot model its release scheme (for example a yearly LTS next to rolling majors): then the comment gives the reason and a link to the vendor's release policy, and the dependency keeps its `## Stack` line, so `due.sh` still watches its end of life. A hold recorded in an ADR needs this entry too; link the ADR in the comment.
4. Add one "Needs you" line only if the user must decide (for example, replace the library). Otherwise put it in `.agents/STATUS.md` FYI and check again at the next maintenance.

## Drift without a version number

Some things rot without a version bump. Recheck them when you touch the area, and at least once a year:

- External scores and validators change their rules (for example how Lighthouse weights its scores, or the schema.org vocabulary for structured data). Aim for "passing", not a fixed score.
- Hosting and service dashboards rename settings and change defaults. If the docs describe setup steps there, compare them with the dashboard.
- Privacy and consent rules change. If the product has a privacy notice, compare it with what the product really stores and sends.
