# Skill test cases

Cases for the two skills in [plugins/blueprint-skills](../../plugins/blueprint-skills/README.md). `claude plugin eval` runs each one with and without the plugin and compares the answers. They live here, not in the plugin, so that the plugin holds no scripts.

Run them by hand. They call a model on your own account, so CI does not run them: all 17 cases with three runs per side cost about 9 US dollars at list price in January 2027.

```bash
mkdir /tmp/skill-evals
cp -R plugins/blueprint-skills /tmp/skill-evals/plugin
cp -R tests/skill-evals /tmp/skill-evals/plugin/evals
claude plugin eval /tmp/skill-evals/plugin --scaffold --model sonnet --judge-model sonnet --runs 3 --max-cost-usd 10 --no-publish
```

- Start with one case: add `--case diagnose-blocking-guard`.
- The first run asks whether you trust the folder, because each case runs a small `setup.sh`. Read those first, or pass `--trust-plugin` when there is no terminal to ask in.
- `--scaffold` is needed. Each case copies its `project/` folder into the empty workspace, and without it Claude has no code to read.
- Keep `--judge-model sonnet`. The default judge gave opposite verdicts on nearly the same answer.
- The `quiet-on` cases check that a skill does not start when it has nothing to add.

Write a new case before you change the wording it tests, and keep the cases that make a skill look bad.
