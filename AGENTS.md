## Repository guidance

- docs/REPO_STYLE.md
- docs/PYTHON_STYLE.md
- docs/MARKDOWN_STYLE.md
- docs/PYTEST_STYLE.md
- docs/SWIFT_STYLE.md
- docs/CHANGELOG.md

## Working commands

- Use `/opt/homebrew/opt/python@3.12/bin/python3.12` for Python work.
- Homebrew Python modules live in `/opt/homebrew/lib/python3.12/site-packages/`.
- Run Python checks with `source source_me.sh && /opt/homebrew/opt/python@3.12/bin/python3.12 -m pytest tests/`.
- Run tests for code changes. Scripts in `tests/` may be run for validation.
- Document every code change in docs/CHANGELOG.md.
- When in doubt, implement the changes the user asked for rather than waiting for a response; the user is not the best reader and will likely miss your request and then be confused why it was not implemented or fixed.

## Native GUI checks

- Use approved execution outside the agent sandbox to launch AppCloser or capture its window.
- Launch in the background with `open -g AppCloser.app`.
- Run `./run.sh --application AppCloser` from the local `easy-screenshot` checkout. The macOS
  session running the capture needs Screen Recording permission.
