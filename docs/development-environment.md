# Pinned development environment

From the repository root:

```sh
nix develop
just setup
just frontend-setup
just frontend-build
just test
```

Optional direnv integration: review `.envrc`, then run `direnv allow`.
The shell provides tools without loading credentials, installing packages,
starting services or running migrations. Setup explicitly populates `.venv-nix`
and each frontend's `node_modules`; existing `.venv` and runtime data are separate.

## Tools and locks

The flake lock pins Nixpkgs 26.05 for Apple Silicon macOS and x86-64 Linux.
Python 3.11 matches the Docker baseline; Node 22 supports the four Vite frontends.
The shell also supplies uv, Just, a native compiler, basedpyright, TypeScript's
language server, the JavaScript debug adapter, PostgreSQL 16, Redis 7.2.16,
Docker CLI and Compose. Docker's daemon/VM is an external prerequisite on macOS.
PostgreSQL and Redis binaries are available for local service workflows; entering
the shell does not initialize or start either service. Compose's existing image
tags are independent of these pinned native development tools.

`requirements.lock` is generated from `pyproject.toml` and `requirements-dev.in`
with hashes and Python 3.11 compatibility. This dependency-only lock avoids
relying on the repository's incomplete editable-package discovery metadata.
The shell exposes `backend/` on `PYTHONPATH` and a thin `anno-lab` command that
runs the existing `anno_lab.cli` module. The four existing `package-lock.json`
files govern JavaScript dependencies; `just frontend-setup` uses `npm ci`.

To refresh Python dependencies deliberately:

```sh
uv pip compile --universal --python-version 3.11 --generate-hashes --extra dev pyproject.toml requirements-dev.in --output-file requirements.lock
just setup
uv pip check --python .venv-nix/bin/python
```

Python editor configuration selects `.venv-nix` and `backend/`. Use
`python -m debugpy.adapter` for Python debugging, and the shell's
`typescript-language-server` / `js-debug` for frontend work.

## Validation

Validated on Apple Silicon macOS on 2026-09-27 against source revision
`92964c94d8bf88bb337f5e7e9e1ddc370ff7e741` plus environment changes:

- Python 3.11.16, Node 22.23.3, PostgreSQL 16.15 and Redis 7.2.16 installed.
- Backend lint and **109 tests passed** after building the frontend bundles.
- All four frontends built, linted and type-checked; **41 frontend tests passed**.
- The previously omitted `salient-tbi` frontend is included in every shared
  frontend recipe and the locked setup recipe.
- Knip's unused-export audit passes for `salient-tbi` and reports existing unused
  exports/types in the other three frontends. Those source files were preserved.
- A private PostgreSQL cluster applied all 21 Django migrations and passed a SQL
  probe. Django's system check passed. A private Redis Unix socket passed a
  Python client set/increment/read probe. Both services were stopped afterward.

Backend checks used a disposable checkout and an empty explicit environment
file. No MTurk operation or existing database was used. Linux execution,
Docker service orchestration, interactive browser behavior and cloud integrations
remain separate checks. Detailed evidence is outside Git under
`~/.local/state/nix-migration/devshells/rollout-20260927/anno-lab/`.

The Redis source archive is pinned to the upstream
[Redis release hashes](https://github.com/redis/redis-hashes). It is packaged
separately because the pinned Nixpkgs default is Redis 8, while this project
specifies Redis 7. The small native service probe validates the local integration;
it does not represent the upstream Redis test suite.
