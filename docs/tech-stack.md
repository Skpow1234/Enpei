# Enpei - Tech stack

## Tech stack

| Choice | Recommendation |
|--------|----------------|
| Language | **C17** |
| Build | CMake target `enpei` (exported as `Enpei::enpei`, static lib) + example host binary |
| Deps | Fetched by git tag via CMake FetchContent (`CHAKAI_TAG`, `KUCHI_TAG`); see [development.md](development.md) and [relations.md](relations.md#requires) |
| Containers | Podman (Linux gcc image via `Containerfile`); see [development.md](development.md) |
| SSH | Prefer embedding/bridging a known stack (e.g. host under sshd + ForceCommand, or a vetted C SSH lib) — **decide explicitly in M0 design note** |
| Test | Unit tests with fakes (`ctest -L unit`); integration with local sshd/PTY and resize tests (`ctest -L integration`, Linux) |
| Requires | See [relations.md](relations.md#requires) (and the suggested start in [milestones.md](milestones.md#suggested-start)) |
| Platforms | Linux/Unix first (PTY is easier); the Windows OpenSSH/ConPTY path is a possible later goal, not a target for the PTY path (test via the Podman image or WSL) |

### Hosting strategies (pick one for v1)

| Strategy | Pros | Cons |
|----------|------|------|
| **A. sshd ForceCommand → enpei-host** | Real auth/crypto; least new security surface | Ops depends on OpenSSH |
| **B. Embed SSH server library** | Single binary | You own CVEs / audit burden |
| **C. Local PTY-only “remote shape” first** | Tests the bridge without SSH | Not a product until A/B |

**Best approach:** start with **C** for the bridge, ship **A** for production v1 unless you have a strong reason to embed.

These strategies describe the **system-sshd path first** (A: the daemon authenticates and runs the forced command; Enpei only
receives the finished PTY stream); B is the embedded alternative and only applies if Enpei ever hosts the SSH layer itself.
Informational, not a promise: Kura 0.x also uses the system `sshd` directly and needs nothing from Enpei's library.
