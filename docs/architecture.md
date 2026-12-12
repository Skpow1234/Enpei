# Enpei - Architecture

## Suggested layout

```text
enpei/
  include/enpei/enpei.h
  src/
    enpei_session.c
    enpei_pty_bridge.c
    enpei_resize.c
    enpei_host_main.c      /* example */
  cmake/Dependencies.cmake   /* FetchContent: Chakai, Kuchi by tag */
  docs/
    threat-model.md
    deploy-openssh.md
  tests/
    fakes/                   /* pty_fake, chakai_fake */
  examples/remote_counter.c
  CMakeLists.txt
  CHANGELOG.md
  Containerfile
  .gitignore
  README.md
```

Dependencies and test tiers: [relations.md](relations.md#requires),
[development.md](development.md#standalone-mode). Public surface: [contract.md](contract.md).

---

## API sketch

```c
typedef struct EnpeiSession EnpeiSession;

typedef struct {
    ChakaiProgram *program;
    /* hooks: on_connect, on_disconnect, logging */
} EnpeiHostConfig;

int enpei_session_run(EnpeiSession *s, const EnpeiHostConfig *cfg);
/* Bridge fills Kuchi events from PTY; chakai_run or internal loop drives UI
   (how bytes reach Kuchi is undecided: see contract.md Open items) */
```

Apps remain Chakai-pure: no `#ifdef ENPEI` inside widgets.

---

## Best approaches

1. **Chakai-pure apps** — Enpei adapts transport; UI code stays local-capable.
2. **OpenSSH for auth** — do not invent cryptography.
3. **Resize is mandatory** — broken cols/rows make every Irodori layout lie.
4. **Disconnect hygiene** — cancel ticks, free model, no zombie sessions.
5. **Reduced motion default** — Todomari off or jump-to-end over high-latency links.
6. **Threat model doc** — before public internet exposure.
7. **One demo** — remote counter or menu before commerce-scale hosts.

---

## Tradeoffs

| Topic | Tradeoff |
|-------|----------|
| ForceCommand vs embedded SSH | Safety vs distribution convenience |
| Windows vs Unix first | Windows OpenSSH/ConPTY reach vs easier PTY on Unix (Unix first) |
| Shared Kuchi backend vs fork | One present path vs special cases |
| Session multiplexing | Power vs complexity / security |
