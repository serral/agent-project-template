# Safety

This project runs an AI agent. Read this before you run it.

## What the agent can do

The agent can run commands and code that a language model generates. It can reach the files, network, processes and
credentials that its environment gives it. Wrong model output, bugs, bad configuration, malicious input or an untrusted
tool can change or delete files, leak data or credentials, or cause other damage.

## Limits of sandboxing

Sandboxes, approval prompts and permission settings reduce risk. They do not guarantee isolation. They also cannot
protect anything that the agent is allowed to reach.

Do not use this agent as the only security control for untrusted work.

## Run it safely

- Give the agent the least access it needs: only the folders, network targets and credentials the task requires.
- Prefer a container, a virtual machine or another throwaway environment.
- Use short-lived, narrowly scoped credentials. Do not give it your personal tokens.
- Review what the agent changed before you keep it.

To report a security problem, see [SECURITY.md](SECURITY.md).
