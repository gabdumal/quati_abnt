"""Tests for the artifact runner's expected-diagnostic contracts."""

from __future__ import annotations

import ast
import importlib.util
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUNNER_PATH = ROOT / "scripts" / "test.py"
SPEC = importlib.util.spec_from_file_location("quati_artifact_test_runner", RUNNER_PATH)
if SPEC is None or SPEC.loader is None:
    raise RuntimeError(f"cannot load artifact runner from {RUNNER_PATH}")
RUNNER = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = RUNNER
SPEC.loader.exec_module(RUNNER)


class ExpectedDiagnosticTests(unittest.TestCase):
    def test_academic_work_supplementary_bookmarks_follow_annex_sequence(self) -> None:
        runner = RUNNER_PATH.read_text(encoding="utf-8")
        example = (ROOT / "tests/examples/supplementary_material/academic_work.typ").read_text(
            encoding="utf-8"
        )

        self.assertIn("title: [Documento longo de referência]", example)
        self.assertIn("title: [Documento de referência]", example)
        match = re.search(
            r'"supplementary_material_academic_work": \((.*?)\),',
            runner,
            re.DOTALL,
        )
        self.assertIsNotNone(match)
        expectations = match.group(1)
        self.assertIn('"ANEXO A — Documento longo de referência"', expectations)
        self.assertIn('"ANEXO B — Documento de referência"', expectations)
        self.assertNotIn('"ANEXO A — Documento de referência"', expectations)
        self.assertEqual(example.count(".include_annex("), 2)

    def test_runner_syntax_is_compatible_with_python_39(self) -> None:
        ast.parse(RUNNER_PATH.read_text(encoding="utf-8"), feature_version=(3, 9))

    def test_validation_diagnostic_matches_path_and_message(self) -> None:
        expectation = RUNNER.validation_diagnostic(
            "entries[0].group", "expected a string", "received content"
        )
        diagnostic = (
            "error: panicked with: Invalid argument `entries[0].group`: "
            "expected a string, but received content.\n"
            "  while calling `require_string`"
        )

        actual, failure = RUNNER.inspect_expected_diagnostic(diagnostic, expectation)

        self.assertIsNone(failure)
        self.assertEqual(actual["validation_path"], "entries[0].group")
        self.assertEqual(actual["message"], "expected a string, but received content.")

    def test_validation_diagnostic_rejects_an_outdated_argument_path(self) -> None:
        expectation = RUNNER.validation_diagnostic(
            "entries", "this argument is required; provide an array."
        )
        diagnostic = (
            "error: panicked with: Invalid argument `terms_entries`: "
            "this argument is required; provide an array."
        )

        actual, failure = RUNNER.inspect_expected_diagnostic(diagnostic, expectation)

        self.assertEqual(actual["validation_path"], "terms_entries")
        self.assertIn("expected argument path 'entries'", failure)
        self.assertIn("received 'terms_entries'", failure)

    def test_terms_missing_entries_uses_the_current_public_parameter_name(self) -> None:
        expectation = dict(RUNNER.API_FAILURES)["missing_terms_entries"]
        diagnostic = (
            "error: panicked with: Invalid argument `entries`: "
            "this argument is required; provide an array."
        )

        actual, failure = RUNNER.inspect_expected_diagnostic(diagnostic, expectation)

        self.assertIsNone(failure)
        self.assertEqual(actual["validation_path"], "entries")

    def test_validation_diagnostic_requires_the_public_error_shape(self) -> None:
        expectation = RUNNER.validation_diagnostic("bold", "expected true or false")
        diagnostic = 'error: expected bool, but received "bold"'

        actual, failure = RUNNER.inspect_expected_diagnostic(diagnostic, expectation)

        self.assertIsNone(actual)
        self.assertIn("Quati validation diagnostic", failure)

    def test_validation_paths_support_hyphenated_dictionary_fields(self) -> None:
        expectation = RUNNER.validation_diagnostic(
            "stroke.miter-limit", "expected a number"
        )
        diagnostic = (
            "error: panicked with: Invalid argument `stroke.miter-limit`: "
            "expected a number, but received str."
        )

        actual, failure = RUNNER.inspect_expected_diagnostic(diagnostic, expectation)

        self.assertIsNone(failure)
        self.assertEqual(actual["validation_path"], "stroke.miter-limit")

    def test_native_typst_diagnostic_is_checked_without_quati_path(self) -> None:
        expectation = RUNNER.compiler_diagnostic("unexpected argument")
        diagnostic = "error: unexpected argument: show_notes\n  at main.typ:3:1"

        actual, failure = RUNNER.inspect_expected_diagnostic(diagnostic, expectation)

        self.assertIsNone(failure)
        self.assertEqual(actual["kind"], "compiler")
        self.assertEqual(actual["validation_path"], "")

    def test_native_diagnostic_must_be_a_compiler_error(self) -> None:
        expectation = RUNNER.compiler_diagnostic("unexpected argument")

        actual, failure = RUNNER.inspect_expected_diagnostic(
            "warning: unexpected argument", expectation
        )

        self.assertIsNone(actual)
        self.assertIn("native Typst compiler error", failure)

    def test_expected_failure_registry_covers_every_invalid_fixture(self) -> None:
        for group_name, expectations in RUNNER.EXPECTED_FAILURE_GROUPS:
            expected_names = [name for name, _ in expectations]
            actual_names = sorted(
                path.stem
                for path in (ROOT / "tests" / "fixtures" / f"invalid_{group_name}").glob("*.typ")
            )
            self.assertEqual(len(expected_names), len(set(expected_names)))
            self.assertEqual(sorted(expected_names), actual_names)
            for fixture_name, expectation in expectations:
                with self.subTest(group=group_name, fixture=fixture_name):
                    if expectation.kind == "validation":
                        self.assertIsNotNone(expectation.validation_path)


if __name__ == "__main__":
    unittest.main()
