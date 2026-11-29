# Instructions for coding agents (Codex and others)

This repository is a skill: a method plus an engine for turning a research paper into an academic talk.

When the user asks for slides, a deck or a talk for a paper, thesis, seminar, conference or defence,
or asks to restyle or fix academic slides, follow `SKILL.md` exactly. It is written for any agent, not only Claude.

- `LIB` in `SKILL.md` is the root of this repository.
- Follow `SKILL.md` for the per-machine runtime and upstream source snapshot.
- Establish the task from the conversation and latest files. Reuse accepted style/structure choices and ask only for consequential missing information. Let the scientific argument determine the structure.
- Read `PRESENTER.md` before the first deck, then `styles/README.md` and the `STYLE.md` of the style in use.
- Never edit `engine/` or a style's CSS to make `engine/lint.py` pass. Fix the deck instead.
- Explicitly authorized skill/engine improvements require regression checks across styles and affected export behavior.
- Notes, navigation, page roles and timing follow `references/delivery.md`. Reopen the final PPTX to check notes/states; inspect native rendering separately.
- Each talk lives in its own project folder outside this repository (copy the shape of `examples/resume/`).
- To check your setup: run the commands under "Try the example" in `README.md`; all 17 styles must print PASS.
