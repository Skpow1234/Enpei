# Enpei - Relations

## Place in the stack

```text
SSH client
    │
  Enpei   ← you are here
    │
 Chakai program (Ishidatami / Toi / …)
    │
 Kuchi (PTY-backed present/input)
```

| May depend on | Must not |
|---------------|----------|
| **Kuchi**, **Chakai**; Ishidatami as needed by hosted apps | Reimplement the tea loop; bypass Kuchi present path |

---

## Relation to other packages

| Package | Relationship |
|---------|----------------|
| **Chakai** | Program being hosted |
| **Kuchi** | PTY-backed I/O backend |
| **Ishidatami / Toi** | UI of hosted apps |
| **Todomari** | Prefer disabled/reduced over SSH |
| **Kogatana** | Local one-shot helpers — different product |
| **Sip-Happens–class apps** | Potential Enpei consumers later |
