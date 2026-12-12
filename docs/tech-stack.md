# Enpei - Tech stack

## Tech stack

| Choice | Recommendation |
|--------|----------------|
| Language | **C17** |
| Build | CMake target `enpei` (static/lib) + example host binary |
| Containers | Podman (Linux gcc image via `Containerfile`); see [development.md](development.md) |
| SSH | Prefer embedding/bridging a known stack (e.g. host under sshd + ForceCommand, or a vetted C SSH lib) — **decide explicitly in M0 design note** |
| Test | Integration with local sshd/PTY; resize tests |
| Phase gate | After Chakai M1 + Kuchi restore solid; ideally after one real local app exists |
| Platforms | Unix PTY first is often easier; Windows OpenSSH/ConPTY path is a first-class goal if WinTune-family remote matters |

### Hosting strategies (pick one for v1)

| Strategy | Pros | Cons |
|----------|------|------|
| **A. sshd ForceCommand → enpei-host** | Real auth/crypto; least new security surface | Ops depends on OpenSSH |
| **B. Embed SSH server library** | Single binary | You own CVEs / audit burden |
| **C. Local PTY-only “remote shape” first** | Tests the bridge without SSH | Not a product until A/B |

**Best approach:** start with **C** for the bridge, ship **A** for production v1 unless you have a strong reason to embed.
