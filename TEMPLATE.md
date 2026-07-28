# Using this template

Extracted from the common shape shared by `wildintel-trapverify` and `wildintel-publisher`:
a Typer-based `cli.py`, `uv`-managed dependencies, `mkdocs` + `mike` versioned docs, and a
`docs.yml` / `ci.yml` / `release.yml` GitHub Actions trio built around the same
`promote_changelog.py` convention (extended here to also keep `CITATION.cff` in sync via
`update_citation.py`). It intentionally does **not** bake in a web frontend
(React/etc.) -- only one of the two source repos has one deeply integrated, the other treats
it as a loosely-coupled sub-project. If your app needs one, see "Adding a frontend" below.

Delete this file once you're done setting up.

## 1. Replace the placeholders

Every placeholder is `__UPPER_SNAKE_CASE__` so it's easy to find with a single search. From
the repo root, after cloning this template into your new repo's directory:

| Placeholder | Example | Used in |
|---|---|---|
| `__APP_NAME__` | `WildINTEL Publisher` | README, docs, cli.py, setup scripts |
| `__APP_SLUG__` | `wildintel-publisher` | pyproject.toml `[project].name` |
| `__APP_DESCRIPTION__` | `Publishes WildINTEL project products to...` | README, docs, pyproject.toml |
| `__PACKAGE_NAME__` | `wildintel_publisher` (valid Python identifier, underscores) | pyproject.toml, `src/` dir name |
| `__GITHUB_ORG__` | `wildintelproject` | mkdocs.yml, README, docs, CITATION.cff |
| `__REPO_NAME__` | `wildintel-publisher` | mkdocs.yml, README, docs, CITATION.cff |
| `__RELEASE_DATE__` | *(leave as-is)* | `CITATION.cff` only -- auto-filled by `release.yml` on your first tagged release, same as `version`; see "First release" below |

```bash
# Rename the package directory first (the placeholder itself can't be sed'd)
mv src/__PACKAGE_NAME__ src/your_package_name

# Then replace every text placeholder in one pass
grep -rl '__[A-Z_]*__' --include='*' . | xargs sed -i \
  -e 's/__APP_NAME__/Your App Name/g' \
  -e 's/__APP_SLUG__/your-app-slug/g' \
  -e "s/__APP_DESCRIPTION__/Your one-line description/g" \
  -e 's/__PACKAGE_NAME__/your_package_name/g' \
  -e 's/__GITHUB_ORG__/wildintelproject/g' \
  -e 's/__REPO_NAME__/your-repo-name/g'
```

Then double check nothing was missed: `grep -rn '__[A-Z_]*__' --include='*' .`

## 2. Fill in the gaps

- **LICENSE**: pre-filled with GPL-3.0-or-later, matching every other WildINTEL repo's README
  claim (none of them actually ship a real LICENSE file, despite the badge -- this template
  fixes that gap). If this project needs a different license, replace `LICENSE`, `README.md`'s
  License section, `pyproject.toml`'s `license` field, and `CITATION.cff`'s `license` field --
  all four, or they'll disagree with each other.
- **pyproject.toml**: add real runtime `dependencies`; delete the `[tool.uv.sources]` comment
  block entirely unless this app depends on another not-yet-published WildINTEL package.
- **docs/about.md**: already pre-filled with the current WildINTEL funding acknowledgment
  (Biodiversa+ BiodivMon grant + national funding agencies) -- **delete that whole block** if
  this particular app isn't actually covered by that grant, and keep it in sync with the other
  WildINTEL repos' `docs/about.md` if the funding details ever change (don't let copies drift).
- **CITATION.cff**: `authors` defaults to `WildINTEL Consortium` -- change it if this project
  should credit specific people instead. `version`/`date-released` are kept in sync
  automatically by `release.yml` (see "First release" below) -- no manual bumping needed.
- **mkdocs.yml**: uncomment `theme.logo`/`theme.favicon`/`extra.social` once you have a logo
  under `docs/img/` and know the social links.
- **tests/**: delete `tests/unit/test_placeholder.py` once real tests exist.

## 3. Adding a frontend

If the app needs a web UI (see `wildintel-trapverify` for the fullest example: FastAPI backend
+ React frontend in a single repo), you'll need to, at minimum:

- Add a `frontend/` directory with its own `package.json`.
- Uncomment the Node/npm block in `setup.sh` and `setup.ps1`.
- Uncomment the `frontend` job in `.github/workflows/ci.yml`.
- Add a `paths:` entry for frontend docs (if any) to `.github/workflows/docs.yml`'s trigger.

## 4. GitHub repository setup

Once pushed, in the repo's Settings:

- **Pages**: source = `gh-pages` branch (created automatically by `mike`/the docs workflow on
  first run).
- **Actions → General → Workflow permissions**: "Read and write permissions" -- both
  `docs.yml` and `release.yml` push commits/tags and (for docs) to `gh-pages`.
- Branch protection on `main`, if this repo will use the same
  `development` (integration) → `main` (stable) branching model as the other WildINTEL repos.

## 5. First release

Nothing to do manually before tagging: `release.yml` reads whatever is under
`## Upcoming release` in `CHANGELOG.md` at the tagged commit and promotes it automatically, and
also rewrites `CITATION.cff`'s `version`/`date-released` (`__RELEASE_DATE__` gets replaced by
this step the first time) to match the tag -- both get committed back to `development` in the
same commit. Add your changes to `CHANGELOG.md` as you go
(`#### Added` / `#### Changed` / `#### Fixed` subsections under `## Upcoming release`), then:

```bash
git tag v0.1.0
git push origin v0.1.0
```
