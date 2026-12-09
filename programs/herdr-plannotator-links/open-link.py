import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from urllib.parse import unquote_to_bytes, urlsplit


def file_from_url(url):
    if not isinstance(url, str):
        raise ValueError("Expected a file URL")
    parts = urlsplit(url)
    if parts.scheme != "file" or parts.netloc not in ("", "localhost"):
        raise ValueError("Expected a local file URL")
    if parts.query or parts.fragment or not parts.path:
        raise ValueError("Invalid file URL")
    path = os.fsdecode(unquote_to_bytes(parts.path))
    if "\0" in path or not os.path.isabs(path) or Path(path).suffix not in (".md", ".markdown", ".mdx"):
        raise ValueError("Expected an absolute Markdown file path")
    if not os.path.isfile(path):
        raise ValueError("Markdown file does not exist or is not accessible")
    return path


def notify(message):
    print(f"Plannotator Links: {message}", file=sys.stderr)
    subprocess.run(
        ["herdr", "notification", "show", "Plannotator Links", "--body", message],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
    )


def save_feedback(feedback):
    state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "plannotator-links"
    state.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", prefix="feedback-", suffix=".txt", dir=state, delete=False) as result:
        result.write(feedback)
        return result.name


def main():
    try:
        context = json.loads(os.environ["HERDR_PLUGIN_CONTEXT_JSON"])
        if not isinstance(context, dict):
            raise ValueError("Invalid herdr link context")
        path = file_from_url(context["clicked_url"])
        pane = context.get("focused_pane_id")
        env = os.environ.copy()
        env["HERDR_ENV"] = "1"
        if pane:
            env["HERDR_PANE_ID"] = pane
        if context.get("workspace_id"):
            env["HERDR_WORKSPACE_ID"] = context["workspace_id"]
        cwd = context.get("focused_pane_cwd") or context.get("workspace_cwd")
        if cwd and not os.path.isdir(cwd):
            raise ValueError("Focused pane directory is not accessible")
        result = subprocess.run(
            ["plannotator", "annotate", path, "--json"],
            env=env,
            cwd=cwd,
            text=True,
            stdout=subprocess.PIPE,
            check=False,
        )
        if result.returncode:
            raise RuntimeError(f"Plannotator exited with status {result.returncode}")
        outcome = None
        for line in result.stdout.splitlines():
            try:
                candidate = json.loads(line)
            except json.JSONDecodeError:
                continue
            if isinstance(candidate, dict) and "decision" in candidate:
                outcome = candidate
        if outcome is None:
            raise RuntimeError("Plannotator returned no review result")
        feedback = outcome.get("feedback")
        if outcome["decision"] != "annotated" or outcome.get("nothingToSend") or not isinstance(feedback, str) or not feedback.strip():
            return 0
        if pane and context.get("focused_pane_agent"):
            sent = subprocess.run(
                ["herdr", "agent", "prompt", pane, feedback],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                check=False,
            )
            if sent.returncode == 0:
                return 0
        saved = save_feedback(feedback)
        notify(f"Feedback was not sent. Saved to {saved}")
        return 1
    except (KeyError, TypeError, ValueError, OSError, RuntimeError) as error:
        notify(str(error))
        return 1


if __name__ == "__main__":
    sys.exit(main())
