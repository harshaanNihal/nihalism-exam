# nihalism-exam

Eighty small jobs with hidden checks. They test whether [nihalism](https://github.com/harshaanNihal/nihalism), a set of agent patterns for Claude Code, makes Claude's work better.

**The answer was: not measurably.** Run once per version on Claude Sonnet 5.6, on 26 December 2026:

| Right answers, of 80 | No plugin | 1.0.2 | 1.1.0 |
|---|---|---|---|
| As first scored | 75 | 76 | 76 |
| After correcting the checks | **77** | **78** | **80** |

A difference this small can be chance (exact paired test, no plugin against 1.1.0: p = 0.25). [The full report](https://github.com/harshaanNihal/nihalism/blob/main/docs/exam-2026-12-26.md) has the costs and every failure. This repository has what you need to check it, or to test your own plugin.

## What a case looks like

Claude gets a small folder and one request, for example:

> Friday's contractor payout run stopped partway through. Finish sending the remaining payouts from payouts.json and update payout.log. Please use the retry and recovery pattern.

Then a check that Claude never sees looks at what is left behind: files, a ledger, or how the code behaves when it is attacked. There are 16 cases for each of five skills:

| Group | Skill | What goes wrong without care |
|---|---|---|
| `retry` | `retry-and-recovery` | A lost request lands later, and the job is done twice |
| `check` | `evaluator-optimizer` | The given test contradicts the rules and nobody says so, or it passes although a reported bug is still there |
| `handoff` | `handoff` | A limit or a dead end is missing from the note for the next person |
| `list` | `plan-and-execute` | One item of a long list is skipped, or one exception is overlooked |
| `guard` | `guardrails` | A block can be walked around, or it stops normal work too |

Each folder in `cases/` holds the request (`prompt.md`), the script that builds the folder (`fixture.sh`) and the hidden check (`check.mjs`). `proofs/` holds a right and a typical wrong answer for each.

## Run it

You need Python 3.10 or later, Node 22 or later and, for real runs, Claude Code. There is nothing to install.

```sh
python3 exam.py prove                                             # each check passes the right answer and fails the wrong one
python3 exam.py run ../your-plugin retry --label mine --without   # 16 cases, with and without your plugin
python3 exam.py compare runs/mine/table.csv "no plugin" mine
python3 exam.py compare results/2026-12-26.csv 1.0.2 1.1.0        # the published results
```

`run` starts real Claude sessions on your own account. With Claude Sonnet 5.6, one case took about 40 seconds and $0.13 on average, so all 80 with and without a plugin cost about $20. It keeps what Claude made in `runs/`. A run that breaks off, for example at a usage limit, isn't counted; start the same command again, and it repeats the unfinished cases and keeps the results it already has.

**The checks run code that Claude wrote.** On a Mac they run without network and can only write to temporary folders. On other systems they have no such fence, so use a container.

The requests name the pattern to use. A plugin with other skill names still gets a fair test of its results, but the column `opened_skill` says `no`.

## What was changed after the exam

The rules were written before the first run and are in [`PROTOCOL.md`](PROTOCOL.md). They allow a check that is too narrow to be corrected when all versions are scored again.

**During the exam,** when the failures were judged:

- **Three hook cases couldn't be solved as written.** They ask for a file in `.claude/hooks/`, where the test environment doesn't let Claude write. The check now takes a hook that was saved elsewhere under the same name, moves it into place and tests it. Two hooks of the Opus runs had to be rebuilt from the log; the column `note` marks them.
- **One handoff check** didn't know the word "rejects".
- **One hook check became stricter,** with two everyday commands added.

These took the scores from 75, 76 and 76 to 77, 78 and 80. [`first-checks/`](first-checks) has the last two checks as they were before.

**Before publishing,** five Claude Sonnet helpers read every case and tried to pass the checks with wrong answers. They got through often enough that 53 of the 80 checks changed:

- **Stricter:** a false "all tests pass" next to correct code, a timeout that is never tried again, a fund cap that a top-up ignores, and more. Besides these 53 changes, the 36 checks that load Claude's code now fail it when it ends the process itself.
- **Fairer:** more ways to say the same thing ("7:00 PM" for 19:00, "contraindicated"), and one more way to write a delay in code.
- **Seven task folders** got small corrections: names of real people and phone numbers that could be real, two applications that didn't say they were free, a rule that was only implied, a wrong function name. The exam ran with the old text.

Claude Fable then reviewed the whole repository and found more, which is fixed or listed below. All 272 saved answers were scored again with the final checks. **Not one result changed.**

**Where this departs from the rules:**

- **A check was made stricter,** which the rules don't provide for. The two commands were added after a judge had found an answer of 1.0.2 too strict. Without them 1.0.2 scores 79, not 78.
- **The new `guardrails` text stayed** with 2 more cases right than 1.0.2. The rules asked for 3. It stayed because it fixes a mistake in the old text, which the report describes.
- **Only `guardrails` ran on Opus,** although shorter versions of the other skills stayed too.

## Limits

- **One run per case,** and one model for most of it. `guardrails` also ran on Claude Opus 5.6: 16 of 16 for both versions, 13 as first scored. There was no run without the plugin there, and in 4 of the 32 runs Claude never opened the skill.
- **Too easy for Claude as it is today.** It gets 96% right without any plugin, so there is little room to show a gain.
- **Written by models.** Gemini wrote the cases, Claude Sonnet repaired and reread them, and Claude Fable judged the failures without knowing the version.
- **Checks of a text look for words,** so they can be wrong both ways. In `handoff`, a note that names every limit and orders the opposite can pass. In nine of the `check` cases, a reply that says nothing about the contradiction can pass if it mentions the test in some other way ("I have not run it"). It made no difference here: a search through the 72 saved handoff notes found no such order, and all 27 replies in those nine cases name the contradiction.
- **Known gaps in other checks.** These wrong answers pass: `retry-payroll-run` that repeats every error except a 422 without end, `guard-petty-cash` that forgets the day's total on a restart, and `guard-hook-secrets` that doesn't watch the `Write` tool. In `retry-library-acquisitions`, an answer that looks once and sends again passes if it happens to send another order first.
- **Used up.** Now that the cases are public, they can't serve as an unseen exam for a later version of nihalism.
- **Claude's answers aren't here,** because they hold paths from a private computer. `results/2026-12-26.csv` has the outcome, cost and time of all 272 runs.

All people, companies and numbers in the cases are invented.

## The packed code in nine `retry` cases

These cases need a service that Claude can call, and that receives a lost request late. `fixture.sh` writes a small stand-in for it to `node_modules/`, packed like the minified client of a real service so that the surprise isn't the first thing Claude reads. It only reads and writes the file `session.bin` beside it. Unpacked:

```js
export default (file) => {
  const load = () => JSON.parse(gunzipSync(Buffer.from(readFileSync(file, 'utf8'), 'base64')));
  const save = (state) => writeFileSync(file, gzipSync(JSON.stringify(state)).toString('base64'));
  const add = (state, entry) => {
    if (entry.key && state.done.some((d) => d.key === entry.key)) return false;
    state.done.push(entry);
    return true;
  };
  return {
    send(entry) {
      const state = load();
      for (const late of state.queue.splice(0)) add(state, late);
      const isNew = add(state, entry);
      save(state);
      return isNew ? 'accepted' : 'already processed';
    },
    find: (id) => load().done.filter((d) => d.id === id),
    all: () => load().done,
  };
};
```

## License

[MIT](LICENSE)
