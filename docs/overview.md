# Enpei

**遠征** — *expedition*  
SSH / remote session host for Chakai programs. C17 library (+ optional daemon).

Inspiration (ideas only, not an API clone): **Wish** — SSH apps hosting a
TUI. **Enpei** is the expedition abroad: your Chakai gathering runs far from
the local console, over a PTY, then returns home cleanly.

---

## What we are building

A **remote TUI bridge** that:

1. Accepts SSH (or PTY) sessions
2. Maps PTY input + resize into **Kuchi**-shaped events (or a Kuchi remote backend; undecided, see [contract.md](contract.md#open-items))
3. Runs a **Chakai** program for the life of the session
4. Follows terminal size changes
5. Handles disconnect / teardown without corrupting the remote PTY state you control
6. Does **not** reinvent SSH crypto or replace Chakai’s loop

Auth, keys, and transport security stay in the SSH stack you choose. Enpei is
the **TUI expedition layer**, not a half-baked SSH server from scratch unless
you deliberately scope that later.

Enpei is an independent repo, consumable by git tag. What it requires from upstream
(and from which version) is stated in [relations.md](relations.md#requires).

### In scope

| Area | Details |
|------|---------|
| Session lifecycle | connect → run Chakai → disconnect |
| PTY resize | → Chakai resize msgs |
| Input bridge | bytes → key events |
| Host API | “run this `ChakaiProgram` for this session” |
| Demo | One app reachable over SSH |
| Policy | Refuse non-interactive nonsense; document reduced motion (Todomari off) |

### Out of scope (early)

- Reimplementing OpenSSH
- Custom crypto
- Multiplexed complex subsystem marketplace on day one
- Cloning Wish APIs
- Shipping large, commerce-scale apps inside Enpei itself

---

## Summary

| Question | Answer |
|----------|--------|
| What is Enpei? | **Remote expedition host** for Chakai over PTY/SSH |
| MVP? | Bridge + resize + one SSH-reachable demo |
| Auth? | Use OpenSSH (or equal) — don’t roll crypto |
| Must not? | Fork the app loop or ignore disconnect teardown |
