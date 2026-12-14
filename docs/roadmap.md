# Enpei - Roadmap

Backlog of features planned **beyond** the current milestones (M0-M3, tags v0.1.0-v0.4.0, see [milestones.md](milestones.md)). Nothing here is a promise: no order, no dates, and no tag is assigned. Existing milestone tags are not renumbered; items that graduate get picked into a milestone (or a later tag) in [milestones.md](milestones.md) first. Enpei has no code yet: every row is a design intent.

How to read the tables:

- **Needs**: the upstream repo and the minimum tag the item relies on, or `none`. "(new)" means the upstream feature does not exist yet. The Kuchi stream backend is an open cross-repo item ([contract.md](contract.md#open-items)); rows that depend on it say "stream backend (TBD)".
- **Priority**: P1 = needed for a safe, usable host (target: before v1.0.0), P2 = clearly useful, P3 = nice to have.
- **Status**: `Planned` = we intend to do it, shape mostly clear; `Idea` = worth keeping, shape or scope not decided.
- **Hosting strategy** ([tech-stack.md](tech-stack.md#hosting-strategies-pick-one-for-v1)): rows under "Embedded SSH server" only apply if Enpei embeds an SSH server (strategy B). If the system SSH daemon hosts the session (strategy A), it already provides those parts and Enpei only receives the finished PTY stream.
- Hosting strategies in these docs describe the system-sshd path (A) first. Kura (informational, not a promise) uses the system `sshd` in 0.x and is not a driver for any row below, including the embedded SSH server.
- Items marked "(M1)" / "(M2)" / "(M3)" are already listed as milestone deliverables; they appear here only so the backlog is complete.
- "(found in review)" = added while reviewing the docs, not part of the original seed list.
- Out of scope stays out: Enpei does not implement SSH cryptography itself ([overview.md](overview.md#out-of-scope-early)).

---

## Hosting and session model

| Feature | What it is / why | Needs | Priority | Status |
|---------|------------------|-------|----------|--------|
| One Chakai program per session | Host config holds a **program factory callback** (`session info -> ChakaiProgram`); each SSH session gets its own program, model and teardown | Chakai >= v0.2.0; stream backend (TBD) | P1 | Planned |
| Session context | User name, key fingerprint, remote address, term type and size passed to the factory and the program, read-only | Chakai >= v0.2.0 | P1 | Planned |
| Session isolation model (found in review) | One thread, one process or one forked child per session: decides crash containment, resource limits and whether Chakai's global state is safe | Kuchi (one open terminal per session; stream backend TBD) | P1 | Idea |
| Stream backend contract | Settle how PTY / stream bytes reach Kuchi events and frames (feed Kuchi-shaped events vs a Kuchi stream backend); blocks M1 | Kuchi (new: stream backend, probably after v0.4.0) | P1 | Planned |
| PTY-backed process hosting | Run an arbitrary program (not a Chakai program) in a PTY per session and relay bytes; shares the PTY layer, none of the Chakai path | none | P2 | Idea |
| Launcher / menu app | A hosted menu that lists the served programs (a directory) and starts the chosen one; lives in examples, never linked into the library | Chakai >= v0.2.0; Ishidatami >= v0.1.0 (List) | P2 | Planned |
| Local transport for tests | Local-socket or stdin / stdout transport that skips the SSH layer, to test sessions without a daemon (extends M1's local PTY bridge) | none | P1 | Planned |
| Reduced motion over the network (found in review) | Default animations off or jump-to-end over SSH; optional frame-rate cap for high-latency links | Todomari >= v0.3.0 (reduced motion) | P2 | Planned |

---

## Embedded SSH server (strategy B only)

| Feature | What it is / why | Needs | Priority | Status |
|---------|------------------|-------|----------|--------|
| SSH server hosting | Accept connections, negotiate, open session channels and hand each to the session layer | An SSH library (decision pending) | P1 | Idea |
| Public-key auth | Allow-list of keys or an `authorized_keys`-style file; fingerprint recorded in the session context | An SSH library | P1 | Planned |
| Password hook | App callback `(user, password) -> allow / deny`; never logged; wiped after use | An SSH library | P2 | Idea |
| Keyboard-interactive hook | App callback driving prompts (second factor, one-time codes) | An SSH library | P3 | Idea |
| No authentication (explicit opt-in) | Allowed only with a named config flag and a startup warning; for demos and private networks | An SSH library | P2 | Idea |
| Certificate auth | Accept user certificates signed by a configured authority key, with principal and validity checks | An SSH library | P3 | Idea |
| Host keys | Generate on first start, load from a file with strict permissions, support several algorithms, rotate with overlap | An SSH library | P1 | Planned |
| Algorithm policy (found in review) | Allowed key exchange, cipher and signature sets; weak ones off by default | An SSH library | P2 | Planned |
| Authentication limits (found in review) | Login grace time, attempts per connection, back-off and temporary bans after repeated failures | An SSH library | P1 | Planned |
| Allow-list reload (found in review) | Re-read keys and access rules on a signal without dropping sessions | none | P3 | Idea |
| Connection behind a proxy (found in review) | Take the real client address from a trusted proxy header instead of the socket peer | An SSH library | P3 | Idea |

---

## Channel and PTY handling

| Feature | What it is / why | Needs | Priority | Status |
|---------|------------------|-------|----------|--------|
| PTY request | Accept term type, columns, rows and pixel size; reject sessions that ask for a shell without a PTY | none | P1 | Planned |
| Window change | `window-change` requests become Chakai resize messages (M1 for the local PTY, M2 for SSH) | Chakai >= v0.2.0 | P1 | Planned |
| Environment policy | Allow-list of client variables (`TERM`, `COLORTERM`, `LANG`); everything else dropped; documented defaults | none | P2 | Planned |
| `exec` / subsystem requests | Rejected by default; optional routing table for named commands or subsystems | none | P2 | Idea |
| Forwarding requests (found in review) | Reject agent, X11 and port forwarding and any other channel type, always | none | P1 | Planned |
| Terminal capability mapping (found in review) | Map `TERM` / `COLORTERM` to Kuchi's color level for that session, not the server's | Kuchi (stream backend, TBD) | P2 | Planned |
| Channel state machine (found in review) | Defined order and error handling for pty-req, shell, window-change, signal, EOF and close; no leaks on half-closed channels | none | P1 | Planned |
| Backpressure (found in review) | A slow client must not block the server or other sessions: bounded output queue, drop or disconnect policy | none | P1 | Planned |
| Input rate cap (found in review) | Limit key and paste storms before they reach the program (see [security.md](security.md)) | none | P2 | Planned |
| Keepalive / dead peer detection (found in review) | Detect vanished clients and free the session; interacts with idle timeout | none | P2 | Planned |
| Signal and break requests (found in review) | Define what a client signal does (cancel the program, ignore); default maps to disconnect hygiene | Chakai >= v0.2.0 | P3 | Idea |

---

## Limits and middleware

| Feature | What it is / why | Needs | Priority | Status |
|---------|------------------|-------|----------|--------|
| Session limits | Max sessions total, per key and per IP; idle timeout; maximum duration (idle and max-session policy are M3) | none | P1 | Planned |
| Middleware chain | Ordered hooks around session start and end that can allow, deny or wrap; the base for the items below | none | P1 | Planned |
| Logging middleware | One structured record per connect, auth result, disconnect; no input data, no secrets (M3) | none | P1 | Planned |
| Access control middleware | Rules on user, key, address; deny before any program starts | none | P1 | Planned |
| Rate limiting middleware | Connection and authentication attempts per address and per key | none | P2 | Planned |
| Crash isolation | A crashing or hanging hosted program ends only its own session and is reported; depends on the isolation model | Kuchi (restore hardening >= v0.4.0) | P1 | Idea |
| Active-terminal check | Refuse sessions that are not interactive (no PTY, zero size, dumb terminal) with a short message | none | P2 | Planned |
| Banner / MOTD | Pre-auth banner and post-auth message of the day, from a file or callback; text is sanitized | none | P3 | Planned |
| Graceful shutdown / draining | Stop accepting, tell sessions, wait up to a deadline, then close; restart without dropping everyone at once | none | P1 | Planned |
| Multiple listeners | Several addresses and ports (for example one internal, one public) with their own policy | none | P2 | Planned |
| Safe defaults (found in review) | Bind to loopback unless configured; refuse to start with no auth configured unless the opt-in flag is set | none | P1 | Planned |

---

## Observability and testing

| Feature | What it is / why | Needs | Priority | Status |
|---------|------------------|-------|----------|--------|
| Per-session log sink | App callback receives session events (connect, resize, end, error) so logs can go anywhere | none | P2 | Planned |
| Metrics hooks | Counters and gauges (active sessions, bytes, auth failures, session duration) exposed through callbacks | none | P2 | Planned |
| Structured logs | Key / value or JSON lines from the example host, with a stable field list | none | P2 | Planned |
| Audit log (found in review) | Separate, append-only record of auth and policy decisions for operators | none | P2 | Idea |
| Test client harness | Scripted client (keys, resize, disconnect) driving a session over the local transport or a real SSH connection | none | P1 | Planned |
| Golden session transcripts | Recorded byte transcripts (input, output, resize) compared in tests; stable across runs | none | P1 | Planned |
| Protocol and input fuzzing (found in review) | Malformed requests, oversize packets and hostile terminal input must not crash or leak | none | P2 | Planned |
| Client compatibility matrix (found in review) | Which common SSH clients and terminals were tried, with results | none | P3 | Idea |

---

## Hardening, platforms and deployment

| Feature | What it is / why | Needs | Priority | Status |
|---------|------------------|-------|----------|--------|
| Sandboxing | Run the hosted program with reduced rights (separate user, namespaces or a restricted container); document the options | none | P1 | Idea |
| Resource limits | Per-session CPU, memory, file-descriptor and process limits | none | P1 | Planned |
| Drop privileges | Bind as root only when needed, then run sessions as an unprivileged user | none | P1 | Planned |
| Syscall filtering notes | Documented seccomp-style profile for the session process; shipped as an optional recipe, not a requirement | none | P3 | Idea |
| Threat model | Short `docs/threat-model.md` before any public exposure (M0 deliverable); extended by every item in this section | none | P1 | Planned |
| File transfer policy | Explicitly **out of scope** unless a decision says otherwise: subsystems for copy / transfer are rejected | none | P3 | Idea |
| Linux first, other platforms | Linux is the supported host; other Unix systems best effort; the Windows ConPTY path is a later goal | none | P3 | Idea |
| Dependency decision | Library vs own code for the SSH protocol (strategy A, B or C); records license, audit and maintenance cost | none | P1 | Planned |
| Deployment docs | systemd unit, container image, port and firewall guidance, log locations | none | P2 | Planned |
| Configuration for the example host (found in review) | Config file plus flags for listeners, keys, limits and the served program list; validated at startup | none | P2 | Planned |
| Release artifacts (found in review) | Container image and archives with checksums; signed tags | none | P3 | Idea |

---

## Open questions

1. **Hosting strategy (A / B / C):** the system SSH daemon with a forced command, an embedded server, or PTY-only first. Everything under "Embedded SSH server" depends on it.
2. **SSH protocol implementation:** an existing SSH library or own code? Own code means owning the audit burden; the working assumption is "do not write SSH cryptography".
3. **Kuchi stream backend:** feed PTY bytes into Kuchi-shaped events, or add a stream backend to Kuchi? Which Kuchi tag carries it?
4. **Isolation model:** thread per session (cheap, shared fate) vs process per session (contained, heavier). Chakai's and Kuchi's global state decide whether threads are even possible.
5. **Who owns accounts:** are users OS accounts, a key allow-list file, or an app callback? Drives access control and the session context.
6. **`enpei-host` status:** supported binary or example only? Which config format?
7. **File transfer and forwarding:** confirm they stay out of scope permanently, or define a narrow, opt-in policy.
8. **Windows:** is hosting from Windows ever a goal, or only deploying the Linux host and connecting from Windows clients?
9. **Backpressure policy:** drop frames, coalesce them, or disconnect slow clients?
