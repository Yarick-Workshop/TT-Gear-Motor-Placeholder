#!/usr/bin/env python3
"""Regex-driven OpenSCAD tests for get_tt_motor_parameter()."""

from __future__ import annotations

import pathlib
import re
import subprocess
import sys
import tempfile

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
LIBRARY_PATH = REPO_ROOT / "TT-Motor-Library.scad"
MOTOR130_LIBRARY_PATH = REPO_ROOT / "Motor-130-Library.scad"

FUNCTION_DEF_RE = re.compile(r"^\s*function\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(", re.MULTILINE)

# Extract the `params = [ ... ]` block inside `function get_tt_motor_parameter(name)`.
PARAMS_BLOCK_RE = re.compile(
    r"""
    function\s+get_tt_motor_parameter\s*\(\s*name\s*\)\s*=
    .*?
    params\s*=\s*\[
    (?P<body>.*?)
    \]\s*,\s*matches\s*=
    """,
    re.DOTALL | re.VERBOSE,
)

# Extract each `["<key>", <expr>]` entry from the `params` list.
PARAM_ENTRY_RE = re.compile(
    r"""
    \[\s*
    "(?P<key>[^"]+)"
    \s*,\s*
    (?P<expr>[^\]\n]+)
    \s*\]
    """,
    re.VERBOSE,
)

# Match Customizer section headers: `/* [Section Name] */`
CUSTOMIZER_SECTION_RE = re.compile(r"^\s*/\*\s*\[(?P<section>[^\]]+)\]\s*\*/\s*$")

# Match top-level variable assignments: `varName = value;`
CUSTOMIZER_VAR_RE = re.compile(
    r"^(?P<name>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?P<value>[^;]+);"
)

# Customizer sections whose variables are passed explicitly to modules or are internal/cosmetic.
IGNORED_CUSTOMIZER_SECTIONS = {
    "Origin",
    "Placeholder",
    "Test Enclosure",
    "Preview",
    "Belt",
    "Hook",
}

# Individual variables in physical motor sections that are explicitly passed to modules or cosmetic/fillet-only.
IGNORED_CUSTOMIZER_VARS = {
    "mountingHole_Diameter",          # Passed explicitly as hole_diameter to placeholder/enclosure modules
    "wheelShaft_Color",               # Visual preview color only
    "gearBox_Corner_Radius",          # Cosmetic fillet radius
    "gearBox_Pin_Top_Round_Radius",   # Cosmetic fillet radius
    "mountingHoleBox_Corner_Radius",  # Cosmetic fillet radius
}


def extract_parameter_entries(source: str) -> list[tuple[str, str]]:
    """Parse all [key, expr] pairs from get_tt_motor_parameter()."""
    block_match = PARAMS_BLOCK_RE.search(source)
    if not block_match:
        raise AssertionError(
            "Could not locate `params = [...]` inside `get_tt_motor_parameter(name)`"
        )

    body_no_comments = re.sub(r"//[^\n]*", "", block_match.group("body"))
    entries = [
        (m.group("key"), m.group("expr").strip())
        for m in PARAM_ENTRY_RE.finditer(body_no_comments)
    ]
    if not entries:
        raise AssertionError("No parameter entries matched inside `params = [...]`")

    seen: set[str] = set()
    for key, _ in entries:
        if key != key.lower():
            raise AssertionError(f"Parameter key '{key}' in params table must be lowercase")
        if key in seen:
            raise AssertionError(f"Duplicate parameter key '{key}' in params table")
        seen.add(key)

    return entries


def extract_customizer_metadata(source: str) -> tuple[dict[str, str], set[str], set[str]]:
    """Extract non-ignored physical Customizer vars, all pre-Hidden sections, and all vars in non-ignored sections."""
    current_section: str | None = None
    physical_vars: dict[str, str] = {}
    all_sections: set[str] = set()
    non_ignored_section_vars: set[str] = set()

    for line in source.splitlines():
        sec_match = CUSTOMIZER_SECTION_RE.match(line)
        if sec_match:
            current_section = sec_match.group("section").strip()
            if current_section == "Hidden":
                break
            all_sections.add(current_section)
            continue

        if current_section is None or current_section in IGNORED_CUSTOMIZER_SECTIONS:
            continue

        var_match = CUSTOMIZER_VAR_RE.match(line)
        if not var_match:
            continue

        var_name = var_match.group("name")
        non_ignored_section_vars.add(var_name)
        if var_name not in IGNORED_CUSTOMIZER_VARS:
            physical_vars[var_name] = current_section

    return physical_vars, all_sections, non_ignored_section_vars


def test_customizer_drift(source: str, entries: list[tuple[str, str]]) -> None:
    """Verify every non-ignored physical Customizer variable is referenced and no ignored entries are stale."""
    physical_vars, all_sections, non_ignored_section_vars = extract_customizer_metadata(source)
    if not physical_vars:
        raise AssertionError("Customizer regex matched zero physical variables")

    stale_sections = sorted(IGNORED_CUSTOMIZER_SECTIONS - all_sections)
    if stale_sections:
        raise AssertionError(
            "Stale entries in IGNORED_CUSTOMIZER_SECTIONS not found in TT-Motor-Library.scad:\n  - "
            + "\n  - ".join(stale_sections)
        )

    stale_vars = sorted(IGNORED_CUSTOMIZER_VARS - non_ignored_section_vars)
    if stale_vars:
        raise AssertionError(
            "Stale entries in IGNORED_CUSTOMIZER_VARS not found in non-ignored sections of TT-Motor-Library.scad:\n  - "
            + "\n  - ".join(stale_vars)
        )

    referenced_identifiers: set[str] = set()
    for _, expr in entries:
        referenced_identifiers.update(re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", expr))

    missing = sorted(
        f"{name} ({section})"
        for name, section in physical_vars.items()
        if name not in referenced_identifiers
    )
    if missing:
        raise AssertionError(
            "Physical Customizer variables missing from get_tt_motor_parameter() "
            "(expose them or add to IGNORED_CUSTOMIZER_VARS with a reason):\n  - "
            + "\n  - ".join(missing)
        )


def run_openscad(scad_code: str, extra_args: list[str] | None = None) -> tuple[int, str]:
    """Run headless OpenSCAD on a temporary .scad snippet and return (returncode, combined_output)."""
    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_path = pathlib.Path(tmpdir)
        scad_file = tmp_path / "test.scad"
        echo_file = tmp_path / "out.echo"
        scad_file.write_text(scad_code, encoding="utf-8")

        cmd = ["openscad", "-o", str(echo_file), "--hardwarnings"]
        if extra_args:
            cmd.extend(extra_args)
        cmd.append(str(scad_file))

        result = subprocess.run(cmd, capture_output=True, text=True, check=False)
        echo_output = echo_file.read_text(encoding="utf-8") if echo_file.exists() else ""
        combined = "\n".join(
            part for part in (result.stdout, result.stderr, echo_output) if part.strip()
        )
        return result.returncode, combined


def to_mixed_case(key: str) -> str:
    """Turn 'gearbox_height' into 'Gearbox_Height' for case-insensitivity checks."""
    return "_".join(part.capitalize() for part in key.split("_"))


def test_positive_use_and_case_insensitivity(entries: list[tuple[str, str]]) -> None:
    """Verify every extracted key works via `use <>` in lowercase, UPPERCASE, and Mixed_Case."""
    lines = [f"use <{LIBRARY_PATH.as_posix()}>", ""]
    for idx, (key, _) in enumerate(entries):
        upper_key = key.upper()
        mixed_key = to_mixed_case(key)
        lines.extend([
            f'v_lo_{idx} = get_tt_motor_parameter("{key}");',
            f'v_up_{idx} = get_tt_motor_parameter("{upper_key}");',
            f'v_mx_{idx} = get_tt_motor_parameter("{mixed_key}");',
            f'assert(is_num(v_lo_{idx}), "Expected numeric value for {key}");',
            f'assert(v_lo_{idx} == v_up_{idx}, "Uppercase mismatch for {key}");',
            f'assert(v_lo_{idx} == v_mx_{idx}, "Mixed-case mismatch for {key}");',
        ])

    # Also check the remaining parameterized helpers and re-exported Motor-130 getter under `use <>`.
    lines.extend([
        'assert(abs(get_tt_motor_shaft_placeholder_round_length() - 0.65) < 1e-9, "default placeholder round length mismatch");',
        'assert(abs(get_tt_motor_shaft_placeholder_round_length(0) - 1.65) < 1e-9, "zero-clearance placeholder round length mismatch");',
        'assert(get_tt_motor_shaft_placeholder_round_length(1.65) == 0, "exact boundary zero-snap mismatch");',
        'assert(get_tt_motor_shaft_placeholder_round_length(1.65 + 5e-7) == 0, "epsilon zero-snap mismatch");',
        'assert(abs(get_tt_motor_shaft_test_outer_diameter() - 13.7) < 1e-9, "default shaft test outer diameter mismatch");',
        'assert(abs(get_tt_motor_shaft_test_outer_diameter(hub_diameter = 12) - 16) < 1e-9, "custom hub_diameter mismatch");',
        'assert(abs(get_tt_motor_shaft_test_outer_diameter(clearance = 0.5) - 14.5) < 1e-9, "custom clearance mismatch");',
        'assert(abs(get_tt_motor_shaft_test_outer_diameter(hub_diameter = 10, clearance = 0.5) - 14.5) < 1e-9, "custom hub_diameter + clearance mismatch");',
        'assert(get_tt_motor_origin_lengthwise_offset() == -get_tt_motor_parameter("shaft_offset"), "default origin offset mismatch");',
        'assert(get_tt_motor_origin_lengthwise_offset("shaft") == -get_tt_motor_parameter("shaft_offset"), "shaft origin offset mismatch");',
        'assert(get_tt_motor_origin_lengthwise_offset("front") == 0, "front origin offset mismatch");',
        'assert(get_motor130_body_diameter() == 20, "re-exported get_motor130_body_diameter() mismatch");',
    ])

    returncode, combined = run_openscad("\n".join(lines) + "\n")
    if returncode != 0 or "ERROR:" in combined or "WARNING:" in combined:
        raise AssertionError(
            f"Positive `use <>` test failed (exit {returncode}):\n{combined}"
        )

    motor130_scad = "\n".join([
        f"use <{MOTOR130_LIBRARY_PATH.as_posix()}>",
        'assert(get_motor130_body_diameter() == 20, "direct get_motor130_body_diameter() mismatch");',
    ]) + "\n"
    returncode, combined = run_openscad(motor130_scad)
    if returncode != 0 or "ERROR:" in combined or "WARNING:" in combined:
        raise AssertionError(
            f"Direct Motor-130 `use <>` test failed (exit {returncode}):\n{combined}"
        )


def test_positive_expression_parity(entries: list[tuple[str, str]]) -> None:
    """Verify get_tt_motor_parameter(key) equals its declared expression under `include <>`."""
    lines = [f"include <{LIBRARY_PATH.as_posix()}>", ""]
    for key, expr in entries:
        lines.append(
            f'assert(abs(get_tt_motor_parameter("{key}") - ({expr})) < 1e-9, '
            f'"Value mismatch for {key}");'
        )

    returncode, combined = run_openscad(
        "\n".join(lines) + "\n",
        extra_args=[
            '-D', 'preview_Mode="preview"',
            '-D', 'preview_Show_Body=false',
            '-D', 'preview_Show_Shaft=false',
        ],
    )
    if returncode != 0 or "ERROR:" in combined or "WARNING:" in combined:
        raise AssertionError(
            f"Positive expression parity test failed (exit {returncode}):\n{combined}"
        )


def test_negative_cases() -> None:
    """Verify unknown parameter names and non-string inputs trigger OpenSCAD assertions."""
    negative_cases = [
        ('"nonexistent_parameter"', "Unknown TT motor parameter"),
        ('""', "Unknown TT motor parameter"),
        ('"gearbox-height"', "Unknown TT motor parameter"),
        ('"gearbox__height"', "Unknown TT motor parameter"),
        ('"gearbox_height "', "Unknown TT motor parameter"),
        ('" gearbox_height"', "Unknown TT motor parameter"),
        ("123", "Parameter name must be a string"),
        ("true", "Parameter name must be a string"),
        ("undef", "Parameter name must be a string"),
        ("[]", "Parameter name must be a string"),
    ]

    for arg_expr, expected_error in negative_cases:
        scad_code = (
            f"use <{LIBRARY_PATH.as_posix()}>\n"
            f"_val = get_tt_motor_parameter({arg_expr});\n"
            f"echo(_val);\n"
        )
        returncode, combined = run_openscad(scad_code)
        if "ERROR: Assertion" not in combined or expected_error not in combined:
            raise AssertionError(
                f"Negative test get_tt_motor_parameter({arg_expr}) did not fail with "
                f"expected assertion '{expected_error}' (exit {returncode}):\n{combined}"
            )


def test_parameterized_helper_negative_cases() -> None:
    """Verify negative and non-numeric arguments trigger clean assertions in parameterized helpers."""
    cases = [
        ("get_tt_motor_shaft_placeholder_round_length(-0.1)", "gearbox_clearance must be a non-negative number"),
        ("get_tt_motor_shaft_placeholder_round_length(2.0)", "gearbox_clearance leaves negative exposed round shaft length"),
        ('get_tt_motor_shaft_placeholder_round_length("1")', "gearbox_clearance must be a non-negative number"),
        ("get_tt_motor_shaft_placeholder_round_length(undef)", "gearbox_clearance must be a non-negative number"),
        ("get_tt_motor_shaft_placeholder_round_length(true)", "gearbox_clearance must be a non-negative number"),
        ("get_tt_motor_shaft_placeholder_round_length([])", "gearbox_clearance must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(hub_diameter = -1)", "hub_diameter must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(clearance = -0.1)", "clearance must be a non-negative number"),
        ('get_tt_motor_shaft_test_outer_diameter(hub_diameter = "1")', "hub_diameter must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(hub_diameter = undef)", "hub_diameter must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(hub_diameter = true)", "hub_diameter must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(hub_diameter = [])", "hub_diameter must be a non-negative number"),
        ('get_tt_motor_shaft_test_outer_diameter(clearance = "0.1")', "clearance must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(clearance = undef)", "clearance must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(clearance = true)", "clearance must be a non-negative number"),
        ("get_tt_motor_shaft_test_outer_diameter(clearance = [])", "clearance must be a non-negative number"),
    ]

    for call_expr, expected_error in cases:
        scad_code = (
            f"use <{LIBRARY_PATH.as_posix()}>\n"
            f"_val = {call_expr};\n"
            f"echo(_val);\n"
        )
        returncode, combined = run_openscad(scad_code)
        if "ERROR: Assertion" not in combined or expected_error not in combined:
            raise AssertionError(
                f"Negative test {call_expr} did not fail with expected assertion "
                f"'{expected_error}' (exit {returncode}):\n{combined}"
            )


def test_drawing_module_dimension_assertions() -> None:
    """Verify drawing modules validate core gearbox and shaft Customizer dimensions."""
    cases = [
        ("preview", ["-D", "gearBox_Height=0"], "gearBox_Height must be positive"),
        ("preview", ["-D", "gearBox_Width=0"], "gearBox_Width must be positive"),
        ("preview", ["-D", "wheelShaft_Diameter=0"], "wheelShaft_Diameter must be positive"),
        ("preview", ["-D", "wheelShaft_DD_Length=0"], "wheelShaft_DD_Length must be positive"),
        ("preview", ["-D", "wheelShaft_Length=12"], "wheelShaft_Length must be greater than 2 * wheelShaft_DD_Length"),
        ("preview", ["-D", "wheelShaft_DD_Thickness=0"], "wheelShaft_DD_Thickness must be positive"),
        ("preview", ["-D", "wheelShaft_DD_Thickness=6"], "wheelShaft_DD_Thickness must not exceed wheelShaft_Diameter"),
        ("placeholder", ["-D", "gearBox_Height=0"], "gearBox_Height must be positive"),
        ("placeholder", ["-D", "gearBox_Width=0"], "gearBox_Width must be positive"),
        ("placeholder", ["-D", "wheelShaft_Diameter=0"], "wheelShaft_Diameter must be positive"),
        ("shaft_test", ["-D", "wheelShaft_DD_Thickness=6"], "wheelShaft_DD_Thickness must not exceed wheelShaft_Diameter"),
    ]

    for mode, overrides, expected_error in cases:
        scad_code = f"include <{LIBRARY_PATH.as_posix()}>\n"
        extra_args = ["-D", f'preview_Mode="{mode}"', *overrides]
        returncode, combined = run_openscad(scad_code, extra_args=extra_args)
        if "ERROR: Assertion" not in combined or expected_error not in combined:
            raise AssertionError(
                f"Drawing module validation test (mode={mode}, {overrides}) did not fail with "
                f"expected assertion '{expected_error}' (exit {returncode}):\n{combined}"
            )


def test_origin_helpers_and_naming_convention() -> None:
    """Verify function naming rules (get_* or _*), origin helper assertions, and heightwise module usage."""
    for scad_path in (LIBRARY_PATH, MOTOR130_LIBRARY_PATH):
        scad_source = scad_path.read_text(encoding="utf-8")
        bad_functions = [
            name
            for name in FUNCTION_DEF_RE.findall(scad_source)
            if not (name.startswith("get_") or name.startswith("_"))
        ]
        if bad_functions:
            raise AssertionError(
                f"Unprefixed function(s) in {scad_path.name} (must start with 'get_' or '_'): "
                + ", ".join(bad_functions)
            )

    for arg_expr in ('"invalid"', '"SHAFT"', '""', "123", "undef"):
        scad_code = (
            f"use <{LIBRARY_PATH.as_posix()}>\n"
            f"_val = get_tt_motor_origin_lengthwise_offset({arg_expr});\n"
            f"echo(_val);\n"
        )
        returncode, combined = run_openscad(scad_code)
        if "ERROR: Assertion" not in combined or "Unknown origin_Lengthwise mode" not in combined:
            raise AssertionError(
                f"Negative test get_tt_motor_origin_lengthwise_offset({arg_expr}) did not fail with "
                f"expected assertion (exit {returncode}):\n{combined}"
            )

    # Exercise internal _tt_motor_origin_heightwise_offset() through public modules under `use <>`.
    heightwise_scad = "\n".join([
        f"use <{LIBRARY_PATH.as_posix()}>",
        'for (h = ["shaft", "top", "bottom"])',
        '    for (l = ["shaft", "front"])',
        '        tt_motor_placeholder(origin_lengthwise = l, origin_heightwise = h);',
    ]) + "\n"
    returncode, combined = run_openscad(heightwise_scad)
    if returncode != 0 or "ERROR:" in combined or "WARNING:" in combined:
        raise AssertionError(
            f"Origin heightwise/lengthwise module smoke test failed (exit {returncode}):\n{combined}"
        )


def main() -> int:
    source = LIBRARY_PATH.read_text(encoding="utf-8")
    entries = extract_parameter_entries(source)
    print(f"Discovered {len(entries)} parameters in get_tt_motor_parameter().")

    test_customizer_drift(source, entries)
    print("PASS: Customizer drift check")

    test_positive_use_and_case_insensitivity(entries)
    print(f"PASS: Positive `use <>` & case-insensitivity ({len(entries)} keys x 3 cases + helpers)")

    test_positive_expression_parity(entries)
    print(f"PASS: Positive expression parity ({len(entries)} keys)")

    test_negative_cases()
    print("PASS: Negative assertion cases (10 invalid inputs)")

    test_parameterized_helper_negative_cases()
    print("PASS: Parameterized helper negative cases (16 invalid inputs)")

    test_drawing_module_dimension_assertions()
    print("PASS: Drawing module dimension validation (11 invalid dimension cases)")

    test_origin_helpers_and_naming_convention()
    print("PASS: Function naming convention & origin helper tests")

    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except AssertionError as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        sys.exit(1)
