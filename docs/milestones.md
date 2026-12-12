# Enpei - Milestones

## Milestones

### M0 — Design lock
- [ ] Choose hosting strategy A/B/C
- [ ] Write `docs/threat-model.md` (short)
- [ ] Define session state machine

### M1 — PTY bridge (local)
- [ ] PTY input → events
- [ ] Present → PTY
- [ ] Resize → Chakai
- [ ] `remote_counter` demo without SSH

### M2 — OpenSSH host path
- [ ] ForceCommand (or chosen strategy) runs enpei-host
- [ ] Real SSH client connects; resize works
- [ ] Disconnect frees cleanly

### M3 — Production readiness
- [ ] Idle timeout / max sessions policy
- [ ] Logging without leaking secrets
- [ ] CI integration test where feasible
- [ ] Document deploy on Windows OpenSSH if in scope

---

## Success metrics

1. One Chakai demo runs identically local and over SSH (modulo motion).
2. Resize updates layout correctly.
3. Abort/disconnect does not require killing sshd.
4. No widget code includes Enpei headers.
