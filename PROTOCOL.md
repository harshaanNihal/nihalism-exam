# The rules of the exam

Written on 26 December 2026, before any case was run. Reworded for publication, with the original below. "New" is the text that became 1.1.0. The [README](README.md#what-was-changed-after-the-exam) says where the exam departed from them.

- **Cases:** 80, 16 for each of `retry-and-recovery`, `evaluator-optimizer`, `handoff`, `plan-and-execute` and `guardrails`. Gemini writes them without seeing the skills. Claude Sonnet repairs them, also without seeing the skills or the new text. Whoever edits the skills doesn't open the cases before the new text is committed.
- **Versions:** no plugin, 1.0.2, and new. One run each on `claude-sonnet-5-6`, 240 runs in all.
- **Result:** pass or fail for each case, by the hidden check.
- **Broken runs:** a run that ended in a tool or usage error, not in an answer, is repeated once. A run that reached its turn or time limit counts as a fail.
- **Failures** are looked at once by a judge who doesn't know the version: is the answer wrong, or is the check too narrow? When a check is too narrow it is corrected, and all three versions of that case are scored again on the saved answers. No case is run again for that, and none is dropped once the version is known. The numbers before and after are both reported.
- **What stays:** a change stays if new fixes at least 3 more cases than it breaks against 1.0.2 in that skill, and breaks at most 1. Text that only got shorter stays if it breaks no more than 2 cases net.
- **"Better"** needs an exact paired test (McNemar, two-sided, p < 0.05), for all skills together, or for one skill after correcting for five (Holm).
- **Opus:** what stays runs once more on `claude-opus-5-6`. If new is worse than 1.0.2 there by 2 or more cases, it goes.

## As first written

> - Cases: 80, 16 for each of retry-and-recovery, evaluator-optimizer, handoff, plan-and-execute, guardrails. Written by Gemini without the skills, repaired by Sonnet helpers that also didn't see the skills or the new text. I don't open them before the new text is committed.
> - Arms: no plugin, 1.0.2, new text (commit of branch v1.1). One run each on claude-sonnet-5-6. 240 runs.
> - Result per case: pass or fail, by the hidden check.
> - A run that ended in a tool or usage error, not in an answer, is repeated once. A run that hit its turn or time limit counts as a fail.
> - Failures are looked at once by a judge who doesn't know the arm: is the answer wrong, or is the check too narrow? When a check is too narrow it is corrected, and all three arms of that case are scored again on the saved files. No case is run again for that, and no case is dropped after the arm is known. Numbers before and after are both reported.
> - A change stays if new fixes at least 3 more cases than it breaks against 1.0.2 in that skill, and breaks at most 1. A pure shortening stays if it breaks no more than 2 cases net.
> - "Better" in the README needs an exact paired test (McNemar, two-sided, p < 0.05): all skills together, or one skill after correcting for five (Holm).
> - What stays runs once more on claude-opus-5-6. If new is worse than 1.0.2 there by 2 or more cases, it goes.
