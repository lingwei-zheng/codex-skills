from pathlib import Path
from tempfile import TemporaryDirectory
import importlib.util


SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "audit_skill.py"
SPEC = importlib.util.spec_from_file_location("audit_skill", SCRIPT)
assert SPEC and SPEC.loader
AUDIT = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(AUDIT)


def make_skill(root: Path) -> None:
    (root / "SKILL.md").write_text(
        "---\nname: sample\ndescription: Sample skill.\n---\n\n# Sample\n",
        encoding="utf-8",
    )


def test_flags_unsafe_python_and_missing_validation():
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        make_skill(root)
        scripts = root / "scripts"
        scripts.mkdir()
        (scripts / "runner.py").write_text(
            "def run(value):\n    return eval(value)\n",
            encoding="utf-8",
        )
        issues = AUDIT.audit_skill_dir(root)
        assert any("unsafe eval" in issue for issue in issues)
        assert any("no deterministic test" in issue for issue in issues)


def test_accepts_script_with_test():
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        make_skill(root)
        scripts = root / "scripts"
        scripts.mkdir()
        (scripts / "runner.py").write_text(
            "def run(value):\n    return value.strip()\n",
            encoding="utf-8",
        )
        tests = root / "tests"
        tests.mkdir()
        (tests / "test_runner.py").write_text(
            "def test_runner():\n    assert True\n",
            encoding="utf-8",
        )
        issues = AUDIT.audit_skill_dir(root)
        assert not any("no deterministic test" in issue for issue in issues)


def test_flags_broken_local_markdown_link():
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        make_skill(root)
        with (root / "SKILL.md").open("a", encoding="utf-8") as handle:
            handle.write("[missing](references/missing.md)\n")
        issues = AUDIT.audit_skill_dir(root)
        assert any("broken local link" in issue for issue in issues)


def test_ignores_example_links_inside_code_fences():
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        make_skill(root)
        with (root / "SKILL.md").open("a", encoding="utf-8") as handle:
            handle.write("```markdown\n[example](references/example.md)\n```\n")
        issues = AUDIT.audit_skill_dir(root)
        assert not any("broken local link" in issue for issue in issues)


def test_metadata_and_explicit_only_policy_without_ui():
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        make_skill(root)
        skill = root / "SKILL.md"
        skill.write_text(skill.read_text("utf-8").replace(
            "name: sample", "name: sample\nmetadata:\n  category: tests"
        ), encoding="utf-8")
        (root / "agents").mkdir()
        ui = root / "agents/openai.yaml"
        ui.write_text("policy:\n  allow_implicit_invocation: false\n", encoding="utf-8")
        assert not AUDIT.audit_skill_dir(root)
        ui.write_text("policy:\n  allow_implicit_invocation: 'false'\n", encoding="utf-8")
        assert AUDIT.audit_skill_dir(root)


def test_ui_prompt_requires_exact_skill_name_and_valid_yaml():
    with TemporaryDirectory() as tmp:
        path = Path(tmp) / "openai.yaml"
        for prompt in ["Use  to inspect", "Use $docx-other", "Use $docx."]:
            path.write_text("interface:\n  default_prompt: " + prompt, encoding="utf-8")
            assert bool(AUDIT.validate_openai_yaml(path, "docx")) == (prompt != "Use $docx.")
        path.write_text("interface: [", encoding="utf-8")
        assert AUDIT.validate_openai_yaml(path, "docx")


def test_home_paths_are_distinct_from_api_routes():
    with TemporaryDirectory() as tmp:
        path = Path(tmp) / "example.py"
        for value in ["/api/users/0", "/Users/person/file", "/home/person/file", "C:/Users/person"]:
            path.write_text("VALUE = " + repr(value), encoding="utf-8")
            assert bool(AUDIT.python_script_issues(path)) == (value != "/api/users/0")
