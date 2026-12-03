# Labs: practice log and emulator gap log

Plan and the emulator-vs-real split: [azure-path.md](../azure-path.md#practice-plan-emulator-first-real-azure-for-the-rest).
One file per lab, `NN-short-title.md`, copied from the template below. A lab counts only when its **proof** works and
**cleanup** is done.

## Lab template
```markdown
# NN: Title
- Domain: containers | data and AI | connect services | secure and monitor (AI-200 study guide area)
- Where: emulator | real Azure | both (emulator first, then replayed on Azure)
- Date / time spent:

## Goal
One sentence: what works at the end.

## Steps
Commands (az CLI / Bicep / code path in OmniCore). Config that differs between emulator and Azure.

## Proof
What you ran and what it printed (paste output, no secrets).

## What broke / what surprised me
Errors and the fix. For "both" labs, every difference between emulator and Azure goes in the gap log below too.

## Cleanup
Resources deleted (real Azure) or containers stopped (emulator). Cost seen: ...

## Quiz (mentor)
5 questions asked, result, what to revisit.
```

## Gap log (emulator vs real Azure)
Add a row whenever something behaved differently on real Azure than on the emulator. This is the evidence for "what an emulator cannot tell me".

| Lab | Service | Emulator behaviour | Real Azure behaviour | Why it matters |
|---|---|---|---|---|
| (none yet) | | | | |

Known from the docs before any lab (confirm in a lab): Azurite uses a fixed dev key and puts the account in the URL path; the Service Bus emulator has one namespace, no Entra ID and a 1 hour TTL cap; the Cosmos vNext emulator does not enforce auth and has no request units.
