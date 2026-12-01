---
name: refactoring
description: "Structure changes, behavior does not: pin the contract, subtract first, move in small proven steps, keep the change only if it lowers reader load. Use when Arch's brief marks a Step as refactoring or cleanup."
disable-model-invocation: true
---

# Refactoring

The structure changes. The behavior does not. If the cleanup reveals a missing feature or a real bug, log it under Known Gaps and ship the structural change first against the pinned contract.

1. **Pin the behavior first.** Write a characterization test, snapshot or equivalence check that captures current behavior before any structure moves. Type check and lint are not a pin. Commit the pin on its own.
2. **Name what is missing.** Say which structure the code lacks. The reshape must delete branches or invalid states, not add indirection. Boring code stays when its shape is already clear and local.
3. **Name the target.** State the module layout, types and call graph you would build today.
4. **Subtract before you add.** Delete dead code, collapse one-caller wrappers, drop redundant validators and orphan references before introducing the new shape. Before deleting something that looks odd, check the commits that introduced it for the reason. A cleanup that "might help" gets reverted.
5. **Move in small steps, pin green after each.** For an internal API reshape, migrate every caller and delete the old API in the same change: no compatibility shim, no parallel old and new paths. This applies to internal APIs only; leave anything with outside consumers to Arch. Check every rename against the actual files: renames miss usages in strings, prose and config.
6. **Prove behavior is unchanged on the real artifact.** "It compiles" is not proof. For a larger reshape, diff old against new output with a script, or replay a recorded baseline.
7. **Confirm it is worth keeping.** The measure is reader load: fewer layers between a question and its answer, less hidden state. If the diff lowers reader load nowhere, revert it.
8. **Order the commits.** The pin, then the subtraction, then the reshape, then follow-on cleanup. Each stays green.

For non-trivial bulk edits, write the script that does them and keep it in the diff, so a reviewer can rerun it.

In REVIEW-REQUEST: the structure that changed, the pin you held it against, the equivalence proof, where reader load dropped, what shipped and what you reverted. No new behavior.
