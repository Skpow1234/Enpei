# Enpei - Contract

What Enpei promises to consumers: public headers, versioning and API stability.
Nothing here is implemented yet; it is derived from the layout and API sketch in
[architecture.md](architecture.md).

## Public headers

| Header | Purpose | Stability |
|--------|---------|-----------|
| `include/enpei/enpei.h` | Session type, host config, `enpei_session_run`, version macros | experimental |

Everything under `src/` (`enpei_session.c`, `enpei_pty_bridge.c`, `enpei_resize.c`) is
internal. `src/enpei_host_main.c` is an example host (see Open items).

---

## Versioning

- Release tags follow the same scheme in every repo: M0 -> `v0.1.0`, M1 -> `v0.2.0`,
  M2 -> `v0.3.0`, M3 -> `v0.4.0`.
- `v1.0.0` = success metrics met (see [milestones.md](milestones.md)) and this contract
  declared stable.
- All `0.x`: a minor bump MAY break the API.
- Version macros in `include/enpei/enpei.h`: `ENPEI_VERSION_MAJOR`, `ENPEI_VERSION_MINOR`,
  `ENPEI_VERSION_PATCH`.
- Exported CMake targets: `Enpei::enpei` (the plain target `enpei` is also created).
- Consumers pin an exact tag (`ENPEI_TAG` in their `cmake/Dependencies.cmake`).
- Upgrade flow: tag upstream first, then bump the consumer's `<DEP>_TAG`.

---

## API stability

| API group | Status | Notes |
|-----------|--------|-------|
| `EnpeiSession`, `enpei_session_run` | experimental | Core of the sketch; closest to stable, but unproven until M1 |
| `EnpeiHostConfig` (program, hooks) | experimental | Hook set (`on_connect`, `on_disconnect`, logging) not final |
| Resize propagation | experimental | Behavior (resize reaches the hosted program) is core; function surface not yet in the sketch |
| `ENPEI_VERSION_*` macros | experimental | Exist from v0.1.0 |
| PTY bridge internals | internal | `enpei_pty_bridge.c`, `enpei_resize.c`; not part of the contract |
| Example host (`enpei-host`) | internal | Example/daemon; see Open items |

Everything is `experimental` until v1.0.0.

---

## Conventions

- Symbol prefix `enpei_` for functions; types use `Enpei` (e.g. `EnpeiSession`,
  `EnpeiHostConfig`), as in the API sketch.
- Ownership/lifetime: the host config references a Chakai program owned by the caller; the
  session owns its PTY bridge state and frees it on disconnect (details to be fixed in M0).
- Error handling: `int` return codes (0 = success), as in the sketch; no `exit()`/`abort()`
  in library code.
- Thread safety: one session per `enpei_session_run` call; sharing a session across threads
  is not supported unless documented later.
- No hidden global state; the library does not write to the console. The example host owns
  stdout/stderr and logging.
- Static library only: source compatibility, no ABI promise.
- Apps stay Chakai-pure: no Enpei headers in widget code.

---

## Compatibility

Mirrors the Requires table in [relations.md](relations.md#requires). Current version: none
released yet.

| Enpei | Chakai | Kuchi |
|-------|--------|-------|
| v0.1.0 (M0) | none | none |
| v0.2.0 (M1) | >= v0.2.0 | TBD (stream backend) |
| v0.3.0 (M2) | >= v0.2.0 | TBD (stream backend) |
| v0.4.0 (M3) | >= v0.2.0 | >= v0.4.0, plus stream backend TBD |

Release notes: see [CHANGELOG.md](../CHANGELOG.md).

---

## Open items

Contract-level things not yet decided.

- **Kuchi stream/fd backend (cross-repo dependency; decide BEFORE Enpei M1).** Kuchi has no
  stream/fd backend extension point yet. Undecided: feed PTY bytes into Kuchi-shaped
  events, or add a Kuchi remote/stream backend. The second option would require a Kuchi
  release (probably after Kuchi v0.4.0). Until decided, the Kuchi min version stays `TBD` in
  the Requires table.
- Hosting strategy A/B/C (M0); it determines whether `enpei-host` is part of the contract.
- Whether `src/enpei_host_main.c` / `enpei-host` is a supported binary or only an example.
- Exact signatures, error codes and the final hook set of `EnpeiHostConfig`.
- Whether `enpei_session_run` blocks for the whole session, and the threading model.
- How resize is exposed (internal only vs a public function).
- Whether a dedicated public header for the PTY bridge is needed.
