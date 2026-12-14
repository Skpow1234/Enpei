# Enpei - Relations

## Requires

| Dependency | Kind | Min version | Linked in | Used for |
|------------|------|-------------|-----------|----------|
| Chakai | hard | v0.2.0 (M1: commands/second demo) | core | The hosted program runtime (`chakai_run`) |
| Kuchi | hard | TBD (at least v0.4.0 (M2 hardening) for restore hardening; stream/fd backend undecided, see [contract.md](contract.md#open-items)) | core | PTY/stream-backed I/O |
| Ishidatami / Toi | examples-only | latest compatible | examples + integration tests | The hosted demo app (remote counter/menu); NOT linked into the library |

Requires: Chakai >= v0.2.0, Kuchi TBD (stream backend undecided); Ishidatami / Toi for examples only.

This table is the only place dependencies are stated authoritatively; other docs point here.

---

## Layering rules

| May depend on | Must not |
|---------------|----------|
| **Chakai** and **Kuchi** (both in the Requires table); Ishidatami / Toi only in examples and integration tests | Reimplement the tea loop; bypass the Kuchi present path; link Ishidatami / Toi (or any widget library) into the `enpei` library; embed hosted-app code in the core |

---

## Place in the stack

```text
SSH client (external)
    │
  Enpei   ← you are here
    │
    │  requires (upstream)
    ├── Chakai   (hosted program runtime: chakai_run)
    └── Kuchi    (PTY/stream-backed present/input; backend TBD)

Examples / integration tests only (not linked into the library):
  Ishidatami / Toi  →  hosted demo app (remote counter/menu)

Consumers (informational, not a promise):
  future external apps
  (Kura: not a consumer in 0.x, see the table below)
```

---

## Relation to other packages

| Package | Relationship |
|---------|----------------|
| **Chakai** | Upstream. Program being hosted |
| **Kuchi** | Upstream. PTY/stream-backed I/O backend (design TBD) |
| **Ishidatami / Toi** | Examples and integration tests only. UI of the hosted demo app |
| **Todomari** | Informational: prefer disabled/reduced motion over SSH |
| **Kogatana** | Informational: local one-shot helpers - different product |
| **Kura** | Informational consumer note, **not a promise**: Kura 0.x uses the system OpenSSH `sshd` (`AuthorizedKeysCommand` plus a forced command) and needs nothing from Enpei. An embedded-server option for Kura is later and TBD; if it is ever pursued, the capabilities it would need are listed in Kura/docs/relations.md and do not constrain Enpei. Enpei's own role is unchanged |
| **Future external apps** | Informational: potential Enpei consumers later |
