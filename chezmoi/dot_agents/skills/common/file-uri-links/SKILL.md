---
name: file-uri-links
description: Format local file links in user-facing terminal output as OSC 8 hyperlinks, except responses intended for quoting.
---

# Link local files in terminal output

- In terminal output to the user, link every local file you mention as an OSC 8
  hyperlink with an absolute `file:///` URI.
- Resolve relative paths against their known base directory and percent-encode
  characters that require encoding in URIs. Use a concise, descriptive label.
- Do not add file links to text drafted for the user to quote or use verbatim,
  including runnable code or commands, such as a requested paragraph, email, or
  statement, unless the user asks to include them.
- Do not invent a local path for a remote file. Link to its actual remote
  location instead. If a local file's absolute path cannot be determined, state
  that limitation rather than fabricating a URI.
