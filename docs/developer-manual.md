# Developer guide

This guide covers setting up a development environment, running the test suite, and contributing changes.

---

## Prerequisites

| Tool | Minimum version | Install |
|------|----------------|---------|
| Python | 3.11 | [python.org](https://www.python.org/) |
| [uv](https://docs.astral.sh/uv/) | latest | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| Git | any | -- |

---

## Setting up the development environment

```bash
git clone https://github.com/__GITHUB_ORG__/__REPO_NAME__.git
cd __REPO_NAME__

./setup.sh          # Windows (PowerShell): .\setup.ps1
```

---

## Running tests

```bash
uv run cli test              # all tests
uv run cli test unit         # unit tests only
uv run cli test integration  # integration tests only
uv run cli test -v -k "name" # verbose, filter by name
```

---

## Documentation

```bash
uv run cli docs serve    # live reload
uv run cli docs build    # static site -> site/
```

### Animated terminal examples

[Termynal](https://github.com/ines/termynal) is wired in (`docs/javascripts/termynal*.js`,
`docs/stylesheets/termynal.css`, MIT-licensed) so command examples can render as an animated
session instead of a static code block. Wrap a ` ```console ` fence in `<div class="termy">`:

```markdown
<div class="termy">

\`\`\`console
$ some-command --flag
some output

---> 100%
\`\`\`

</div>
```

`$ ` lines type as input, `// ` lines render as italic comments, `---> 100%` renders as a
progress bar, everything else is static output. See `docs/index.md` for a working example.

Source files are in `docs/`. Configuration is `mkdocs.yml`.

---

## Contributing

1. Fork the repository and create a feature branch.
2. Make your changes and add or update tests.
3. Run `uv run cli test` -- everything must pass.
4. Open a pull request with a clear description of what changes and why.

### Commit style

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add X
fix: correct Y
docs: update Z
```

### Reporting issues

Open a [GitHub Issue](https://github.com/__GITHUB_ORG__/__REPO_NAME__/issues) with steps to reproduce and expected vs. actual behaviour.
