# Instructions for LLM-assisted changes

These requirements apply to agents modifying this repository. General project
architecture, implementation decisions, source conventions, and developer
workflows belong in `project.md`, `modules/README.md`, and `development.md`.

## Establish the exact baseline

- Treat the most recently supplied project archive or working tree as the sole source of truth.
- Inspect that baseline before editing. Do not start from an older archive, an earlier generated patch, or a remembered version of a file.
- Preserve all manual edits already present in the baseline, including edits that differ from previous assistant-generated patches.
- Make only changes required by the current request and relevant documentation. The maintained working materials are manually compiled examples in `tests/examples` and the direct CSL artifacts produced by `scripts/haya.py`.
- Read the relevant project and module documentation before changing an existing feature. Update the appropriate documentation when an architectural or user-facing decision changes; do not put that material in this file.

## Validate agent changes

Before creating a patch:

1. Review the complete diff and confirm that every changed file is required.
2. Search for obsolete parameter names and call sites.
3. Confirm that manual baseline changes have not been reverted.
4. Generate the patch against the exact baseline supplied for the task.
5. Apply the patch to a clean copy of that baseline with `git apply --check` and, when possible, `git apply`.
6. Report manual example compilation and generated `hayagriva-project-csl.*` artifacts separately. Keep the workflow limited to those deliverables.

## Required LLM delivery format

For implementation tasks that request a patch, deliver only:

1. The Git `.patch` file.
2. The exact application command in the form `git apply ~/Downloads/<name>.patch`.
3. The commands for the user’s manual example compilation and direct CSL rendering.
4. A brief summary of the change and an honest verification report.

Do not deliver a replacement ZIP, a full source tree, unrelated generated artifacts, or multiple alternative patches. Never invent a file path or claim a patch was checked unless that exact file exists and was tested against the current baseline.
