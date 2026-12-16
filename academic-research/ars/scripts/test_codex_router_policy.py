"""Check the active Codex routing table and its targets, independent of heading style."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
TEXT = (ROOT / "SKILL.md").read_text(encoding="utf-8")
TABLE = TEXT.split("| Main task | Entry |", 1)[1].split("\n\n", 1)[0]
ROUTES = re.findall(r"^\| ([^|]+) \| `([^`]+)` \|", TABLE, re.M)


def route(term):
    matches = [target for intent, target in ROUTES if term in intent.lower()]
    assert len(matches) == 1, (term, matches)
    return (ROOT / matches[0]).resolve()


def test_topic_scoping_and_established_outline_have_distinct_routes():
    assert route("research question") == ROOT.parent / "good-question/SKILL.md"
    assert route("outline") == ROOT / "ars/academic-paper/WORKFLOW.md"
    assert route("literature review") == ROOT / "ars/deep-research/WORKFLOW.md"
    assert "socratic" in TEXT and "socratic" in route("literature review").read_text("utf-8")


def test_reviewer_and_author_tasks_stay_separate():
    assert route("referee") == ROOT.parent / "peer-review/SKILL.md"
    assert route("author-side") == ROOT.parent / "academic-advisor/SKILL.md"
    assert route("polish") == ROOT.parent / "nature-polishing/SKILL.md"
    assert route("story") == ROOT.parent / "good-story/SKILL.md"


def test_word_export_and_revision_inspection():
    assert route("manuscript to word") == ROOT.parent / "md-to-docx/SKILL.md"
    assert route("tracked edits") == ROOT.parent / "docx/SKILL.md"


def test_routed_files_exist_and_modes_are_not_independent_skills():
    assert route("simulation") == ROOT / "ars/experiment-agent/WORKFLOW.md"
    assert route("end-to-end") == ROOT / "ars/academic-pipeline/WORKFLOW.md"
    for _, target in ROUTES:
        entry = (ROOT / target).resolve()
        assert entry.is_file(), target
        if entry.is_relative_to(ROOT / "ars"):
            assert entry.name == "WORKFLOW.md"
        else:
            assert entry.name == "SKILL.md" and entry.parent.parent == ROOT.parent
