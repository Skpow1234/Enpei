# Enpei - Milestones

## Milestones

| Milestone | Release tag | Requires (upstream) |
|-----------|-------------|---------------------|
| M0 - Design lock | v0.1.0 | none |
| M1 - PTY bridge (local) | v0.2.0 | Chakai >= v0.2.0; Kuchi TBD (stream backend) |
| M2 - OpenSSH host path | v0.3.0 | Chakai >= v0.2.0; Kuchi TBD (stream backend) |
| M3 - Production readiness | v0.4.0 | Chakai >= v0.2.0; Kuchi >= v0.4.0 (M2 hardening) plus stream backend TBD |

Dependency details: [relations.md](relations.md#requires). The Kuchi stream backend is an
open cross-repo item, see [contract.md](contract.md#open-items); it must be decided before M1.

Enpei's M1 role for hosts is unchanged (a Chakai program over a PTY bridge, then the OpenSSH host path in M2).
Informational, not a promise: Kura 0.x does not use Enpei (it runs behind the system `sshd`), so no Enpei
milestone waits on or is shaped by Kura.

### M0 — Design lock (release: v0.1.0)
**Goal:** Fix the hosting strategy, threat model and session state machine on paper.

**Deliverables:**
- [ ] Choose hosting strategy A/B/C
- [ ] Write `docs/threat-model.md` (short)
- [ ] Define session state machine

**Verify:** The three documents/decisions exist and are reviewed; the Kuchi stream backend question is resolved or explicitly deferred.

**Requires:** none (design only; no upstream code is used).

### M1 — PTY bridge (local) (release: v0.2.0)
**Goal:** Run a Chakai program over a local PTY with input, present and resize working, without SSH.

**Deliverables:**
- [ ] PTY input → events
- [ ] Present → PTY
- [ ] Resize → Chakai
- [ ] `remote_counter` demo without SSH

**Verify:** `ctest -L unit` passes (fake PTY, scripted fake program); on Linux `ctest -L integration` runs `remote_counter` over a real PTY and a resize changes its layout.

**Requires:** Chakai >= v0.2.0 (M1: commands/second demo, for `chakai_run`); Kuchi TBD (stream/fd backend, undecided).

### M2 — OpenSSH host path (release: v0.3.0)
**Goal:** Serve the demo over real SSH via sshd (ForceCommand or the chosen strategy).

**Deliverables:**
- [ ] ForceCommand (or chosen strategy) runs enpei-host
- [ ] Real SSH client connects; resize works
- [ ] Disconnect frees cleanly

**Verify:** In the Podman image, `ctest -L integration` connects a real SSH client to sshd, resizes, disconnects, and sshd keeps running with no leaked session.

**Requires:** Chakai >= v0.2.0; Kuchi TBD (same stream backend as M1). No new upstream feature is needed for the SSH path itself, since auth stays in OpenSSH.

### M3 — Production readiness (release: v0.4.0)
**Goal:** Make long-running hosting safe: limits, logging, CI and deploy docs.

**Deliverables:**
- [ ] Idle timeout / max sessions policy
- [ ] Logging without leaking secrets
- [ ] CI integration test where feasible
- [ ] Document deploy on Windows OpenSSH if in scope

**Verify:** Idle and max-session limits are exercised by tests; logs contain no input data; CI runs `ctest -L unit` and, where feasible, `-L integration`.

**Requires:** Chakai >= v0.2.0; Kuchi >= v0.4.0 (M2 hardening) plus the stream backend (TBD). Why Kuchi v0.4.0: long-lived, many-session hosting depends on terminal restore hardening (clean teardown after disconnects), which is Kuchi's M2 hardening milestone. Chakai stays at v0.2.0 unless M3 needs more.

---

## Suggested start

Guidance, not a requirement: start Enpei ideally after one real local Chakai app exists,
so the hosted program is not invented only for the demo. Starting the PTY bridge (M1) once
Kuchi restore is solid (Kuchi v0.4.0, M2 hardening) avoids chasing teardown bugs that live
upstream.

---

## Success metrics

1. One Chakai demo runs identically local and over SSH (modulo motion).
2. Resize updates layout correctly.
3. Abort/disconnect does not require killing sshd.
4. No widget code includes Enpei headers.

Features beyond M3: see [roadmap.md](roadmap.md).
