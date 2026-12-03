#!/usr/bin/env python3
"""Verify the curated public portfolio snapshot using only the standard library."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

TEXT_SUFFIXES = {
    ".csv",
    ".json",
    ".md",
    ".py",
    ".sbatch",
    ".sh",
    ".toml",
    ".txt",
    ".yml",
    ".yaml",
}
FORBIDDEN_TEXT = (
    "/" + "Users" + "/",
    "/" + "workspace" + "/",
    "yli" + "2955",
    "xyang" + "666",
    "@" + "wisc.edu",
)
REQUIRED = (
    "README.md",
    "PROVENANCE.md",
    "docs/METHODOLOGY.md",
    "docs/REPRODUCIBILITY.md",
    "docs/LIMITATIONS.md",
    "docs/RESULTS.md",
    "reports/portfolio_summary.json",
    "reports/audits/full_clean_2022_2025.json",
    "reports/group_a/fit_summary.json",
    "reports/group_a/predictions_check.json",
    "reports/group_b/b2/candidate_comparison_population.json",
    "reports/group_b/bq2/main_effects_population.json",
    "reports/group_b/diagnostics/diagnostics_population.json",
    "reports/viz/figures/map_tip_rate_vs_ratio.png",
    "scripts/full_data/audit_full_clean.py",
    "scripts/group_a_full/fit_models.py",
    "src/group_b/population_pipeline.py",
    "tests/group_b/test_population_pipeline.py",
)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def report_files(root: Path) -> list[Path]:
    reports = root / "reports"
    return sorted(
        path for path in reports.rglob("*") if path.is_file() and path.name != "checksums.sha256"
    )


def write_checksums(root: Path) -> None:
    output = root / "reports/checksums.sha256"
    lines = [f"{sha256(path)}  {path.relative_to(root)}" for path in report_files(root)]
    output.write_text("\n".join(lines) + "\n", encoding="utf-8")


def verify_checksums(root: Path) -> None:
    checksum_file = root / "reports/checksums.sha256"
    if not checksum_file.is_file():
        raise AssertionError("Missing reports/checksums.sha256")
    expected: dict[str, str] = {}
    for line in checksum_file.read_text(encoding="utf-8").splitlines():
        digest, relative = line.split("  ", maxsplit=1)
        expected[relative] = digest
    observed = {str(path.relative_to(root)): sha256(path) for path in report_files(root)}
    if expected != observed:
        missing = sorted(set(expected) - set(observed))
        extra = sorted(set(observed) - set(expected))
        changed = sorted(
            key for key in expected.keys() & observed if expected[key] != observed[key]
        )
        raise AssertionError(
            f"Report checksum mismatch; missing={missing}, extra={extra}, changed={changed}"
        )


def verify(root: Path) -> None:
    missing = [relative for relative in REQUIRED if not (root / relative).is_file()]
    if missing:
        raise AssertionError(f"Missing required release files: {missing}")

    leaks: list[str] = []
    for path in sorted(root.rglob("*")):
        if not path.is_file() or ".git" in path.parts or path.suffix.lower() not in TEXT_SUFFIXES:
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        matched = [token for token in FORBIDDEN_TEXT if token in text]
        if matched:
            leaks.append(f"{path.relative_to(root)}: {matched}")
    if leaks:
        raise AssertionError("Internal path or identity leak:\n" + "\n".join(leaks))

    historical_outputs = [
        str(path.relative_to(root))
        for path in (root / "reports").rglob("*")
        if path.is_file() and any(token in path.name.lower() for token in ("pilot", "sample"))
    ]
    if historical_outputs:
        raise AssertionError(f"Pilot/sample report artifacts found: {historical_outputs}")

    oversized = [
        f"{path.relative_to(root)} ({path.stat().st_size} bytes)"
        for path in root.rglob("*")
        if path.is_file() and ".git" not in path.parts and path.stat().st_size > 50 * 1024 * 1024
    ]
    if oversized:
        raise AssertionError(f"Files exceed the 50 MiB release limit: {oversized}")

    summary = json.loads((root / "reports/portfolio_summary.json").read_text(encoding="utf-8"))
    assert summary["cleaned_rows"] == 927_632_367
    assert summary["eligible_rows"] == 927_013_004
    assert summary["positive_tip_rows"] == 180_532_712
    assert summary["month_count"] == 48
    assert summary["group_b"]["population_acceptance"] == "PASS"
    assert summary["group_b"]["diagnostics_acceptance"] == "PASS"

    audit = json.loads(
        (root / "reports/audits/full_clean_2022_2025.json").read_text(encoding="utf-8")
    )
    assert audit["status"] == "PASS"
    assert audit["counts"]["rows"] == summary["cleaned_rows"]
    assert audit["counts"]["group_b_primary_rows"] == summary["positive_tip_rows"]

    predictions = json.loads(
        (root / "reports/group_a/predictions_check.json").read_text(encoding="utf-8")
    )
    assert predictions["status"] == "PASS"

    verify_checksums(root)
    print(f"release_file_count={sum(1 for path in root.rglob('*') if path.is_file())}")
    print(f"report_artifact_count={len(report_files(root))}")
    print("internal_path_scan=PASS")
    print("historical_output_scan=PASS")
    print("report_checksums=PASS")
    print("PUBLIC PORTFOLIO RELEASE VERIFICATION: PASS")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path.cwd())
    parser.add_argument("--write-checksums", action="store_true")
    args = parser.parse_args()
    root = args.root.resolve()
    if args.write_checksums:
        write_checksums(root)
    verify(root)


if __name__ == "__main__":
    main()
