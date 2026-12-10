---
name: file-uri-links
description: Use file URI links for local files mentioned in user-facing output, including reports, source files, and citations. Apply whenever a response mentions a local file.
---

# Link local files

- Link every local file mentioned in user-facing output using an absolute
  `file:///` URI, including files cited by name or shown as report locations.
- Resolve relative paths against their known base directory and percent-encode
  characters that require encoding in URIs. Use a concise, descriptive label.
- Use the link format supported by the output interface. For Markdown, use
  `[label](file:///absolute/path)`. For terminals that support OSC 8, use an
  OSC 8 hyperlink with the same URI.
- Keep commands and code snippets runnable. If a snippet contains a file path,
  also link that file elsewhere in the response.
- Do not invent a local path for a remote file. Link to its actual remote
  location instead. If a local file's absolute path cannot be determined, state
  that limitation rather than fabricating a URI.
