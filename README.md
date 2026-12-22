---
license: apache-2.0
pretty_name: Threefold Memory
tags:
  - agent-memory
  - provenance
  - ai-agents
---

# threefold-memory

Public **AI_MEMORY_ROOT** for [LAWLESS1987/threefold](https://github.com/LAWLESS1987/threefold).

This repo holds covenant-style agent memories written by the triad:

- `task-<task_id>.md` — what was done / decided
- `jlens-<task_id>.md` — full Jacobian-lens snapshot (`type:jlens` in body/description)
- `audit.jsonl` — hash-chained write ledger from covenant `ai_memory_system`
- `.trash/` — tombstoned memories (not silent deletes)

Code lives in **threefold**. Data lives here. Clone this repo and point:

```bash
export AI_MEMORY_ROOT=/path/to/threefold-memory
```

In the published threefold code, a put only writes; the commit and push happen after the triad verifies.


## Known state of the ledger (2026-11-18)

`audit.jsonl` does not verify as one unbroken chain. Lines 1007 and 1008 both name line 1006 as their predecessor,
so the chain forks at line 1008 ([issue #1](https://github.com/LAWLESS1987/threefold-memory/issues/1); recorded in
covenant as A419). The cause, narrowed 2026-11-22: one writer built on a stale copy of the ledger. Every other link, before and after, holds: 1,102 entries, one break.

Since 2026-11-18 a check runs on every push (`.github/verify_ledger.py`). It lists that one break by line and hash
in `.github/ledger_known_breaks.json`, fails on any other break, and fails if the ledger no longer extends the one
at the branch's previous tip, which is what catches an old line rewritten and re-chained. It does not show that each memory file still matches its ledger line; covenant's `verify_integrity` does
that; run on 2026-11-18 at commit `89ad290` it found 1,043 of 1,047 matching, 1 drifted and 0 missing.
On 2026-12-22, at `a8b6590`: 1,418 entries, the same one break; 1,360 files checked, 1 drifted, 3 unverifiable, 0 missing.

---

## Part of one system — each piece usable on its own

These repositories are independent instruments that also compose into a single apparatus for **building and honestly auditing trustworthy multi-intelligence systems**. Any one can be used standalone; together they form the stack:

- **Governed core** — [covenant](https://huggingface.co/Lawless1987/covenant), with its run records [signed-run-records](https://github.com/LAWLESS1987/signed-run-records): a self-governing multi-agent system with an ethics gate inside the transaction path; the run records are our own runs of its signed-RUN packet, a cleaned copy, not outside reproductions.
- **Observability & provenance** — [threefold](https://huggingface.co/Lawless1987/threefold) (the L-lens layer over Jacobian Lens) and [threefold-memory](https://huggingface.co/Lawless1987/threefold-memory) (its persistent, provenance-tracked memory): every action measured and recorded under one task identity.
- **Measurement instruments** — [contradiction-probe](https://huggingface.co/Lawless1987/contradiction-probe) and [flinch-observability](https://huggingface.co/Lawless1987/flinch-observability), with the session records [flinch-record](https://huggingface.co/Lawless1987/flinch-record) and [grokflinch](https://huggingface.co/Lawless1987/grokflinch): preregistered, blind-scored tests of AI behaviour that embody the covenant's rule — *investigate a signal, never convict on one*.
- **Neuromorphic research** — [spiking-experiments](https://huggingface.co/Lawless1987/spiking-experiments): from-scratch spiking-network experiments, each learning experiment with its bar set before it ran.
- **Ledger surface** — [Sentinel-Witness](https://huggingface.co/Lawless1987/Sentinel-Witness): the trading / ledger dashboard.

**This repository's place in it:** the persistent, provenance-tracked memory for that observability layer.
