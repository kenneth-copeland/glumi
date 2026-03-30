# glumi

**G**it + Pu**lumi** state management wrapper.

glumi is an opinionated framework for managing infrastructure with
[Pulumi](https://www.pulumi.com/) where state lives in your Git repository
as SOPS-encrypted files — no remote backend required. Instead of a single
monolithic stack that stands up everything at once, glumi encourages small,
isolated units of infrastructure, each managed independently and composed
through familiar build tools like Make. It is fully polyglot: TypeScript,
Go, Python, and YAML Pulumi programs can coexist in the same project and
be orchestrated together through dependency graphs.

Treats Pulumi as a pure function: source file + config → encrypted state
artifact stored in Git. Language-agnostic, Make-compatible, stateless
between runs.

## Usage

```
glumi [OPTIONS] <source-file>
```

```bash
glumi tunnel.ts                 # apply, output tunnel.yaml.enc
glumi -p tunnel.ts              # preview only
glumi -d tunnel.ts              # preview with diffs
glumi -s prod tunnel.ts         # target prod stack
glumi --destroy tunnel.ts       # tear down resources
glumi -c config.json tunnel.ts  # pass config file
```

### Options

| Short | Long | Env var | Description |
|-------|------|---------|-------------|
| `-s` | `--stack NAME` | `GLUMI_STACK` | Stack name (default: `dev`) |
| `-c` | `--config FILE` | `GLUMI_CONFIG` | Config JSON/YAML |
| `-p` | `--preview` | `GLUMI_PREVIEW=1` | Dry-run, don't apply |
| `-d` | `--diff` | `GLUMI_DIFF=1` | Preview with property diffs |
| | `--destroy` | `GLUMI_DESTROY=1` | Tear down resources |
| | `--sops-config FILE` | `GLUMI_SOPS_CONFIG` | Path to `.sops.yaml` |
| `-h` | `--help` | | Show help |

### Language support

glumi detects the Pulumi runtime from the file extension:

| Extension | Runtime |
|-----------|---------|
| `.ts`, `.js` | nodejs |
| `.py` | python |
| `.go` | go |
| `.yaml`, `.yml` | yaml |

## How it works

1. Ensure `.gitignore` rules exist in the output directory
2. Create temp workspace in `$TMPDIR` (encrypted RAM if using cryptmp)
3. Write sentinel lockfile for crash recovery
4. Generate `Pulumi.yaml` from file extension (if none exists)
5. If `<name>.yaml.enc` exists, decrypt via SOPS and import into Pulumi
6. Run `pulumi up` (or `preview` / `destroy`)
7. Export state → convert to YAML → encrypt with SOPS → `<name>.yaml.enc`
8. Remove sentinel, clean up temp workspace

The only persistent artifact is the encrypted `.yaml.enc` file. All
intermediates (Pulumi state, decrypted YAML, JSON) live in a temp directory
and are cleaned up on exit.

## SOPS setup

glumi uses [SOPS](https://github.com/getsops/sops) to encrypt state files.
You need a `.sops.yaml` configuration that tells SOPS which encryption key
to use. Example with [age](https://github.com/FiloSottile/age):

```bash
# Generate an age key
age-keygen -o ~/.config/sops/age/keys.txt

# Create .sops.yaml in your project root
cat > .sops.yaml <<EOF
creation_rules:
  - age: 'age1yourpublickeyhere'
EOF
```

If your `.sops.yaml` isn't in the source file's directory tree (e.g., due
to symlinked volumes), use `--sops-config` or `GLUMI_SOPS_CONFIG` to point
to it explicitly.

## Using with cryptmp

When wrapped with [cryptmp](https://github.com/kenneth-copeland/cryptmp),
all intermediate files (decrypted state, Pulumi backend) land on an
encrypted RAM disk instead of the regular filesystem:

```bash
cryptmp glumi tunnel.ts
```

glumi writes intermediates to `$TMPDIR`, which cryptmp sets to the
encrypted mount. No configuration needed — it just works.

## Make integration

glumi ships a `glumi.mk` include file for Make-based orchestration:

```makefile
include glumi.mk

networking.yaml.enc: networking.ts config.json
compute.yaml.enc: compute.py config.json networking.yaml.enc
```

```bash
make                                  # apply all
make PREVIEW=1                        # pulumi preview on all targets
make DIFF=1                           # preview with property diffs
make STACK=prod                       # target production stack
make DESTROY=1 networking.yaml.enc    # tear down one unit
make -n                               # auto-switches to preview mode
```

`make -n` automatically triggers `glumi --preview` instead of doing nothing.

### Hierarchical Makefiles

```makefile
SUBDIRS := networking compute storage

.PHONY: $(SUBDIRS)
$(SUBDIRS):
    $(MAKE) -C $@

# make STACK=prod propagates to all subdirs
```

## .gitignore

On first run in a directory, glumi adds rules to `.gitignore`:

```gitignore
# glumi intermediates
*.yaml
!*.yaml.enc
```

This ignores decrypted YAML files while tracking encrypted `.yaml.enc`
artifacts. The `.gitignore` is created in the same directory as the
output file, not at the project root, to avoid interfering with other
YAML files elsewhere in your project.

## Crash recovery

If glumi is interrupted mid-run, a sentinel file remains in the temp
workspace with the Pulumi backend path. On next run, you can recover
state from it manually if needed.

## Install

```bash
make install                    # /usr/local/bin + glumi.mk (may need sudo)
make install PREFIX=~/.local    # ~/.local/bin (no sudo)
```

This installs the `glumi` script and `glumi.mk` to `PREFIX/share/glumi/`.

## Testing

```bash
make test                       # run test suite
```

Tests use a mock Pulumi CLI (via `GLUMI_PULUMI` env var) with real SOPS
encryption using throwaway age keys. No actual infrastructure is created.

## Advanced: executable overrides

For testing or custom setups, the executables glumi calls can be overridden:

| Env var | Default | Description |
|---------|---------|-------------|
| `GLUMI_PULUMI` | `pulumi` | Pulumi CLI executable |
| `GLUMI_SOPS` | `sops` | SOPS executable |
| `GLUMI_YQ` | `yq` | yq executable |

## Dependencies

- [Pulumi](https://www.pulumi.com/) — infrastructure engine
- [SOPS](https://github.com/getsops/sops) — encryption for Git storage
- [yq](https://github.com/mikefarah/yq) — JSON/YAML conversion
- [cryptmp](https://github.com/kenneth-copeland/cryptmp) — encrypted temp directory (optional, recommended)

Written in POSIX `sh`.
