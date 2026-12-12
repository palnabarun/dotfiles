import json
import re
import sys
from pathlib import Path
from tempfile import NamedTemporaryFile


PUBLIC_SETTINGS = {
    "workbench.colorTheme",
    "window.menuBarVisibility",
    "editor.fontLigatures",
    "files.trimTrailingWhitespace",
    "files.trimFinalNewlines",
    "files.insertFinalNewline",
    "editor.formatOnSave",
    "editor.formatOnPaste",
    "editor.fontFamily",
    "editor.definitionLinkOpensInPeek",
    "workbench.sideBar.location",
    "go.toolsManagement.autoUpdate",
    "keyboard.dispatch",
    "telemetry.telemetryLevel",
    "vsicons.dontShowNewVersionMessage",
    "window.zoomLevel",
    "editor.inlineSuggest.enabled",
    "github.copilot.nextEditSuggestions.enabled",
    "docker.extension.enableComposeLanguageServer",
    "claudeCode.preferredLocation",
    "csv.enabled",
}
LANGUAGE_SETTINGS = {
    "[html]": {"editor.formatOnSave"},
    "[javascript]": {"editor.tabSize"},
    "[yaml]": {"editor.formatOnSave", "editor.defaultFormatter"},
    "[markdown]": {"editor.formatOnSave"},
    "[dockerfile]": {"editor.formatOnSave"},
}


def read_settings(source: Path) -> dict[str, object]:
    # Match quoted strings first so URLs, escapes and commas inside them survive.
    text = source.read_text(encoding="utf-8-sig")
    string = r'"(?:[^"\\]|\\.)*"'
    text = re.sub(rf'({string})|//[^\n]*|/\*.*?\*/', r'\1 ', text, flags=re.S)
    text = re.sub(rf'({string})|,(?=\s*[\]}}])', r'\1', text)
    settings = json.loads(text)
    if not isinstance(settings, dict):
        raise ValueError("Expected a VS Code settings object")
    return settings


def public_settings(settings: dict[str, object]) -> dict[str, object]:
    result: dict[str, object] = {}
    for key, value in settings.items():
        if key in PUBLIC_SETTINGS and not isinstance(value, (dict, list)):
            result[key] = value
        elif key in LANGUAGE_SETTINGS and isinstance(value, dict):
            overrides = {
                name: item for name, item in value.items()
                if name in LANGUAGE_SETTINGS[key] and not isinstance(item, (dict, list))
            }
            if overrides:
                result[key] = overrides
        elif key == "eslint.validate" and isinstance(value, list):
            result[key] = [item for item in value if isinstance(item, str)]
    return result


def export_settings(source: Path, target: Path) -> None:
    settings = public_settings(read_settings(source))
    if not settings:
        raise ValueError("No public settings found; refusing to overwrite the backup")
    output = json.dumps(settings, indent=4, ensure_ascii=False, allow_nan=False) + "\n"
    with NamedTemporaryFile(dir=target.parent, mode="w", encoding="utf-8", delete=False) as tmp:
        tmp.write(output)
    Path(tmp.name).replace(target)


if __name__ == "__main__":
    export_settings(Path(sys.argv[1]), Path(sys.argv[2]))
