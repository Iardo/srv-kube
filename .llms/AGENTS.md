# SRV-Kube

Rules for how anything in this project is written.
These apply always, to every file, comment, docstring, and skill, and are loaded here so they are never missed.

## Reference skills

These hold the project's own rules and data.
They are not loaded up front, read the one that covers the area a task touches, before starting on it.

| Skill                                        | What it covers                                                                |
| -------------------------------------------- | ----------------------------------------------------------------------------- |
| `.llms/skills/local-automation/SKILL.md`     | Anything a user would do by hand on a VPS must be automated in the repo        |
| `.llms/skills/local-integrations/SKILL.md`   | External tools/editors that integrate with this project's services            |
| `.llms/skills/local-komodo/SKILL.md`         | How Komodo connects to each host, how a Server is reached, and how to diagnose a log flood |
| `.llms/skills/local-services/SKILL.md`       | How services deploy across hosts, and the GPU-bound native-install exception  |
| `.llms/skills/local-ssh/SKILL.md`            | How to write commands the user runs by hand on a VPS over SSH                 |
