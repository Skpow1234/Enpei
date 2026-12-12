# Enpei - Security notes

## Security notes

- **Auth is SSH’s job** — Enpei assumes an authenticated session.
- Cap input rates (paste storms over the network are worse).
- Do not run session apps as root without a strong reason.
- Log carefully; never log passwords or payment flows if hosted apps have them.
- Threat-model before binding to `0.0.0.0` on the public internet.
- Admin tools hosted remotely stay **read-only** unless a confirmed apply path exists elsewhere.
