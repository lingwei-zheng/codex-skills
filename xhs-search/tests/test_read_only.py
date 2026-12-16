"""Exercise the wrapper with all browser processes mocked."""
import importlib.util
from pathlib import Path
import sys
from unittest.mock import MagicMock

import pytest

scripts = Path(__file__).resolve().parents[1] / "scripts"
spec = importlib.util.spec_from_file_location("xhs_wrapper", scripts / "cli.py")
cli = importlib.util.module_from_spec(spec)
sys.path.insert(0, str(scripts))
try:
    spec.loader.exec_module(cli)
finally:
    sys.path.pop(0)


@pytest.fixture
def launch(monkeypatch, tmp_path):
    monkeypatch.setenv("XHS_SEARCH_PYTHON", str(tmp_path / "unused"))
    monkeypatch.setattr(cli, "RunLock", MagicMock())
    monkeypatch.setattr(cli, "STATE_FILE", tmp_path / "state.json")
    process = MagicMock()
    process.return_value.returncode = 0
    monkeypatch.setattr(cli.subprocess, "run", process)
    return process


def test_read_only_commands(launch, monkeypatch):
    assert cli.ALLOWED_COMMANDS == {
        "check-login", "search-feeds", "list-feeds", "get-feed-detail", "user-profile"
    }
    for command in cli.BLOCKED_EXAMPLES + ["unknown", "follow"]:
        monkeypatch.setattr(sys, "argv", ["cli.py", command])
        assert cli.main() != 0
    launch.assert_not_called()
    assert not cli.STATE_FILE.exists()


def test_search_preserves_args_and_throttle(launch, monkeypatch):
    monkeypatch.delenv("XHS_SEARCH_DISABLE_DELAY", raising=False)
    monkeypatch.setenv("XHS_SEARCH_DELAY_SECONDS", "8")
    monkeypatch.setenv("XHS_SEARCH_JITTER_SECONDS", "0")
    monkeypatch.setattr(cli.time, "time", lambda: 100)
    wait = MagicMock()
    monkeypatch.setattr(cli.time, "sleep", wait)
    args = ["search-feeds", "--keyword", "urban parks"]
    monkeypatch.setattr(sys, "argv", ["cli.py", *args])
    assert cli.main() == 0
    wait.assert_not_called()
    assert cli.main() == 0
    wait.assert_called_once_with(8)
    assert launch.call_args.args[0][2:] == args
