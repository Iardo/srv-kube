# Project Skills

This repo keeps its own rules and reference material under `.llms/skills/`, shared by every tool through a junction, read the relevant file with `read_file` when it applies, none of them are preloaded into this prompt.

Read whichever of these covers the area a task touches, before starting on it:

| Skill file                                   | What it covers                                                                |
| -------------------------------------------- | ----------------------------------------------------------------------------- |
| `.llms/skills/local-automation/SKILL.md`     | Anything a user would do by hand on a VPS must be automated in the repo        |
| `.llms/skills/local-integrations/SKILL.md`   | External tools/editors that integrate with this project's services            |
| `.llms/skills/local-komodo/SKILL.md`         | How Komodo connects to each host, how a Server is reached, and how to diagnose a log flood |
| `.llms/skills/local-services/SKILL.md`       | How services deploy across hosts, and the GPU-bound native-install exception  |
| `.llms/skills/local-ssh/SKILL.md`            | How to write commands the user runs by hand on a VPS over SSH                 |
