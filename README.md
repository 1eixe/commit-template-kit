# commit-template-kit

Commit message template with scope hints. `install.sh` points `git config commit.template` at `.gitmessage`, and `lib/template.sh` renders that template with a scope cheat sheet or checks a subject line before you commit.

## Quick start

```sh
git clone https://github.com/1eixe/commit-template-kit.git
cd commit-template-kit
./install.sh --dry-run
./install.sh
```

## Flags

### install.sh

| Flag | Default | Meaning |
| --- | --- | --- |
| `--local` | on | write `commit.template` for this repository |
| `--global` | off | write `commit.template` for the current user |
| `--template PATH` | `./.gitmessage` | template file to install |
| `--dry-run` | off | print the git commands without running them |
| `--uninstall` | off | unset `commit.template` for the chosen scope |
| `-h`, `--help` | | print usage |

### lib/template.sh

| Flag | Default | Meaning |
| --- | --- | --- |
| `-t`, `--template FILE` | `.gitmessage` | template to render |
| `-s`, `--scope NAME` | none | prefill a scope and its summary |
| `-m`, `--subject TEXT` | none | check a subject instead of rendering |
| `-l`, `--list` | | print known scopes |
| `-h`, `--help` | | print usage |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | success |
| `1` | invalid subject, unknown scope, or missing file |
| `2` | bad command line |

## Example

```sh
$ ./lib/template.sh -s template
# <type>(<scope>): <summary>
# Scope: template
# commit template rendering and placeholders

$ ./lib/template.sh -m "feat(template): prefill the scope hint"
ok: feat(template): prefill the scope hint

$ ./lib/template.sh -m "template stuff."
unknown type: template stuff.
```

## Scopes

Scopes live in `config/scopes.txt` as `name|summary|example`. Adding a line updates both the template hint and the validator. Set `SCOPES_FILE` to point at a different list when testing.

## Tests

```sh
./tests/run_tests.sh
```
