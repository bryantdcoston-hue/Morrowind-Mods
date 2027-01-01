# Local validation and review worker

The worker is optional development tooling for [Identify Magic](../mods/identify-magic/README.md). Players do not need Python, Ollama or the worker. Keep development tools out of game data and release archives.

This page records the local setup and test history. Worker source, machine-specific paths, prompts, job databases, logs, game files, models and binary dependencies stay outside this repository. Cloning this repository alone does not install the worker.

## What runs locally

The coordinator prepares a task, checks its inputs and reviews the result. A Windows Python 3.14 supervisor processes a SQLite queue one job at a time. The two supported tasks are:

- **Validate** checks the clean pinned Git revision, file inventory, Lua syntax and script contexts. It runs the [Cod3x validator](../mods/identify-magic/tooling/validate_cod3x.py) with the documented temporary annotation correction and LuaLS 3.19.4. Invalid controls must trigger diagnostics and valid controls and the project must pass. The [standalone mock](../mods/identify-magic/tests/smoke.lua) then runs through OpenMW 0.52.0's LuaJIT 2.1.1767980792 library.
- **Review** supplies Qwen2.5-Coder 7B through a temporary loopback Ollama process with the workspace, [repository](../AGENTS.md), [mod](../mods/identify-magic/AGENTS.md) and Cod3x contracts. The coordinator supplies design, references, task instructions and check statuses. The bridge rejects incomplete output and changed statuses. Model prose is advisory. The model has no tools for applying edits or approving a release.

A successful job ends in `needs_review`. The coordinator checks the underlying evidence. A clean log alone cannot establish runtime success. Test a disposable vanilla save before a separate NEMAS 5.2 save. See [validation evidence](../mods/identify-magic/docs/VALIDATION.md) and [integration notes](../docs/compatibility/README.md).

## Operating a supervised batch

Use the separately provisioned local worker directory in the restricted Windows workspace. These commands do not run from a fresh Git checkout.

1. Check `python -B worker.py status`. Queue a validation with `python -B worker.py validate` or an advisory task with `python -B worker.py review job.json`.
2. Run `python -B worker.py inspect`. Review the task, evidence, scope and exact input. A ticket binds the job ID, kind, stored input, creation time and pinned revision. It does not authenticate the operator.
3. Run `python -B worker.py serve --allow ID:DIGEST` with the reviewed ticket. Repeat the flag for selected jobs only. The supervisor claims matching jobs in queue order and exits after the batch. Added or changed jobs need separate review.
4. Use `python -B worker.py show ID` and inspect the diagnostic reports. A failure pauses dispatch. Interrupted jobs need inspection before resubmission. There are no automatic retries.

The local panel can display and cancel work. Pause and stop allow the active task to finish. Halt requests cancellation of the active task and blocks restart. After checking the results offline, reset leaves the worker paused. Resume before starting another reviewed batch.

## Phase 4 batch reports

The local batch coordinator makes one summary for selected assignments. It can run without another prompt between those jobs while the restricted host remains available. Use validation alone for repeatable checks. Reserve model review for a specific question that needs judgment.

1. Queue the work using the commands above. Run `python -B batch.py preview 7 8` with the actual IDs. Check every input and the queue order. A review uses the evidence supplied at preview time. To review newly generated results, finish validation and verify the evidence before preparing the next assignment.
2. Use `python -B batch.py run 7 8 --approve FINGERPRINT` with the exact preview fingerprint. It covers the selected tickets and the local inventory file. A changed selection requires a fresh preview. No blanket queue approvals.
3. Read the Markdown summary in `worker-state/reports`. Run `python -B batch.py report 7 8` to recheck stored evidence without inference or rerunning the game. Keep local reports out of Git.

A validation checks the LuaLS version, the expected errors in both negative controls, both positive controls, the two project scripts and the LuaJIT mock output. A failed assignment pauses dispatch. Missing or inconsistent evidence requires inspection. Reports omit raw prompts and model text. No batch approves a build or runs game tests.

## Checkpoints

| Stage | Evidence and decisions |
| --- | --- |
| Model bridge | An early review missed required checks. The coordinator now owns the check statuses and the bridge validates structured output. |
| Desktop validation | Verified the Cod3x archive and Windows LuaLS release, then tested the context and draft controls, project diagnostics and LuaJIT mock. |
| Queue and recovery | SQLite retained jobs across restarts. An interrupted session showed why a completed assignment must never be replayed automatically. |
| Resource limits | Added single-worker locking, process-tree cleanup, deadlines, a 20-job cap, disk checks, AC and GPU checks for inference, game detection and cancellation. |
| Restricted batches, January 1, 2027 | 35 automated checks passed, including 1,000 simulated dispatches across 100 queue reopenings. A separate 196-second run completed six validations and three reviews. An extra unapproved job stayed queued until cancelled. All three reviews retained the runtime hold. |
| Phase 4, January 1, 2027 | 44 tests passed. One 65-second live batch completed a validation and a separate Qwen review of prior evidence. The 1,448-file inventory now includes the batch coordinator. Both game checks remain open. |

The Phase 3.5B Windows checkpoint used commit `49aa60e7e012f39aab8bb381033a0ef8e9ba8fbe` and a local inventory of 1,447 files. Review changes before deliberately updating a baseline, even for a documentation-only commit. Do not automatically trust a new checkout.

## Limits

The supervisor and task interpreter require an existing restricted, non-elevated Windows AppContainer. Ordinary sign-in launchers were disabled. Windows job objects help clean up child processes. File inventory checks cannot protect against someone able to replace both code and inventory. The worker does not expose a phone endpoint. Remote access depends on a connected desktop session.

The short run did not establish overnight reliability, continued execution after disconnection, automatic sign-in operation, in-game compatibility or a measured reduction in ChatGPT usage.
