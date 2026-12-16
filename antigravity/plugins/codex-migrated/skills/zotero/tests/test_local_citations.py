"""Offline tests. No Zotero process, user profile or live library required."""
import importlib.util
import sys
from argparse import Namespace
from pathlib import Path
from unittest.mock import Mock

import pytest

spec = importlib.util.spec_from_file_location(
    "local_zotero_helper", Path(__file__).resolve().parents[1] / "scripts/zotero.py"
)
helper = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = helper
spec.loader.exec_module(helper)


@pytest.fixture
def draft(tmp_path, monkeypatch):
    monkeypatch.setattr(helper, "request", Mock(side_effect=AssertionError("Network access")))
    monkeypatch.setattr(helper, "api_get", Mock(return_value=[{"key": "ABC"}]))
    monkeypatch.setattr(helper, "export_bibtex", Mock(return_value="@article{key1, title={Test}}"))
    target = tmp_path / "draft.md"
    target.write_text("Evidence <cite>", encoding="utf-8")
    return Namespace(query="test", item_key=None, tex=None, markdown=target,
                     marker="<cite>", bib=tmp_path / "refs.bib")


def test_reject_multiple_matches_before_writing(draft):
    helper.api_get.return_value.append({"key": "XYZ"})
    with pytest.raises(SystemExit, match="item-key"):
        helper.cmd_cite(draft)
    assert draft.markdown.read_text("utf-8") == "Evidence <cite>"
    assert not draft.bib.exists()
    helper.export_bibtex.assert_not_called()


def test_missing_marker_preserves_bibliography(draft):
    draft.marker = "missing"
    draft.bib.write_bytes(b"existing")
    with pytest.raises(SystemExit, match="Marker"):
        helper.cmd_cite(draft)
    assert draft.bib.read_bytes() == b"existing"


def test_same_target_is_rejected(draft):
    draft.bib = draft.markdown
    with pytest.raises(SystemExit, match="separate"):
        helper.cmd_cite(draft)
    assert draft.markdown.read_text("utf-8") == "Evidence <cite>"


def test_cite_and_reuse_bib_entry(draft):
    helper.cmd_cite(draft)
    assert draft.markdown.read_text("utf-8") == "Evidence [@key1]"
    draft.marker = None
    draft.tex, draft.markdown = draft.markdown.with_suffix(".tex"), None
    helper.cmd_cite(draft)
    assert draft.tex.read_text("utf-8").strip() == r"\cite{key1}"
    assert draft.bib.read_text("utf-8").count("@article{key1,") == 1


def test_import_requires_confirmation(draft):
    with pytest.raises(SystemExit, match="--yes"):
        helper.cmd_import_records(Namespace(yes=False), "RIS")
    helper.request.assert_not_called()
