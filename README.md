# Enpei

**遠征** — *expedition*  
SSH / remote session host for Chakai programs. C17 library (+ optional daemon).

Requires: Chakai >= v0.2.0, Kuchi TBD (stream backend undecided); Ishidatami / Toi for examples only. See [docs/relations.md](docs/relations.md#requires).

## Documentation

All project documentation lives in [`docs/`](docs/).

| Doc | What it covers |
|-----|----------------|
| [docs/overview.md](docs/overview.md) | What the project is, in/out of scope, summary |
| [docs/architecture.md](docs/architecture.md) | Suggested layout, API sketch, best approaches, tradeoffs |
| [docs/relations.md](docs/relations.md) | Requires table, place in the stack and relation to other packages |
| [docs/contract.md](docs/contract.md) | Public headers, versioning, API stability |
| [docs/tech-stack.md](docs/tech-stack.md) | Language (C17), build, platform and library choices |
| [docs/milestones.md](docs/milestones.md) | Milestones M0-M3 and success metrics |
| [docs/roadmap.md](docs/roadmap.md) | Backlog of features beyond M3 (not a promise) |
| [docs/security.md](docs/security.md) | Security considerations and threat notes |
| [docs/development.md](docs/development.md) | Build, test and run locally (Podman and native gcc), dependencies, fakes |

## Root files

- [CHANGELOG.md](CHANGELOG.md) - release notes
- [Containerfile](Containerfile) - Linux build/test image (Podman or Docker)
- `CONTRIBUTING.md` - rules: compile and test before pushing; at least 5 unit tests per feature (read it before contributing)

## How to reference these docs

- **Inside this repo:** use relative links, e.g. `[architecture](docs/architecture.md)` from the root, or `[relations](relations.md)` between docs.
- **To a section:** append the heading anchor, e.g. `docs/milestones.md#milestones`.
- **From another project:** use plain text `Enpei/docs/<doc>.md` or the GitHub URL `https://github.com/Skpow1234/Enpei/blob/main/docs/<doc>.md`. Repos are independent; the sibling-folder layout under `Foundation/` is only a local convenience.
- **In chat or commits:** use the short form `Enpei/docs/<doc>.md` (for example `Enpei/docs/tech-stack.md`).

## Tech stack at a glance

C17. See [docs/tech-stack.md](docs/tech-stack.md) for details.

Build and run: [docs/development.md](docs/development.md) (Podman `Containerfile` included).
