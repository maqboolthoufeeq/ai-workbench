# Contributing to AI Workbench

Thanks for your interest in contributing! AI Workbench is a community-driven hub
for AI engineering resources — Claude Skills, MCP servers, agents, workflows,
prompts, templates, and production patterns. Contributions of all kinds are welcome.

## Ways to Contribute

- **Add a resource** — a new skill, MCP server, agent, workflow, prompt, or template
- **Improve docs** — clarify guides, fix typos, expand tutorials and references
- **Share an example** — a real-world implementation under `examples/`
- **Add an integration** — connectors for third-party services under `integrations/`
- **Report or fix issues** — open an issue or submit a fix

## Where Things Go

| Directory         | What belongs here                                  |
| ----------------- | -------------------------------------------------- |
| `skills/`         | Reusable Claude Skills and capabilities            |
| `mcp-servers/`    | MCP server configurations and implementations      |
| `agents/`         | Autonomous and task-specific AI agents             |
| `workflows/`      | End-to-end agent workflows and automations         |
| `prompts/`        | Prompt libraries and reusable prompt patterns      |
| `templates/`      | Starter templates for projects and agents          |
| `tools/`          | Scripts, utilities, and automation helpers         |
| `examples/`       | Real-world implementations and demos               |
| `integrations/`   | Third-party integrations and connectors            |
| `knowledge-base/` | AI engineering concepts and references             |
| `experiments/`    | Research, prototypes, and proofs of concept        |
| `docs/`           | Architecture notes, guides, tutorials, references  |

## Workflow

1. **Fork** the repository and create a feature branch:
   `git checkout -b feature/my-contribution`
2. **Make your change** in the appropriate directory. Keep each contribution
   self-contained, with a short `README.md` explaining what it does and how to use it.
3. **Document it** — include setup steps, prerequisites, and an example where relevant.
4. **Commit** with a clear, descriptive message.
5. **Open a pull request** describing what you added or changed and why.

## Guidelines

- Keep resources focused and reusable — one clear purpose per contribution.
- Prefer working, tested examples over pseudo-code.
- Do not commit secrets, API keys, or credentials. Use placeholders and `.env.example` files.
- Match the existing folder structure and naming conventions.
- Be respectful and constructive in reviews and discussions.

## Questions

Open an issue if you're unsure where something belongs or want to propose a larger change.
We're happy to help shape the contribution before you invest the work.
