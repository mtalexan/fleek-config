---
name: osc8-file-links
description: Format links to local reports and files as OSC 8 terminal hyperlinks using file URIs. Use when presenting report locations or other local file links in terminal output.
---

# OSC 8 file links

When presenting a local report or file location in terminal output, make it an OSC 8 hyperlink whose URI is an absolute `file:///` URI.

## Format

Wrap the link label with OSC 8 open and close sequences:

```text
ESC ] 8 ; ; file:///absolute/path/to/file ST label ESC ] 8 ; ; ST
```

Here, `ESC` is U+001B and `ST` is `ESC \`. Emit the actual control characters, not the words `ESC` or `ST`. For example, the visible label can be `Build report` while its URI points to the report's absolute local path.

Percent-encode characters that are not valid in a URI, including spaces. Use three slashes after `file:` for an absolute Unix path, such as `file:///home/user/reports/build%20report.html`.

## Requirements

- Use the real path of an existing or generated file. Do not invent paths or imply a report exists when it does not.
- Use a concise, descriptive label and keep the full path in the URI.
- Apply this format to local report links and other local file links in terminal output. Do not use a relative path as the URI.
- If OSC 8 hyperlinks are unsupported or cannot be emitted, provide the plain absolute path as a fallback.
