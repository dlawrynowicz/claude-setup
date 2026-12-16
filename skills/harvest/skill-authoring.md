# Skill authoring

Every new skill (vendored or original) must:

1. **Reference our docs** - `CLAUDE.md`, `docs/glossary.md`, relevant ADRs ([0001](../../../docs/decisions/0001-build-before-install.md) build-before-install, [0002](../../../docs/decisions/0002-layered-enforcement.md) layered enforcement, [0003](../../../docs/decisions/0003-feature-grouped-docs.md) feature-grouped docs, [0004](../../../docs/decisions/0004-vendor-for-learning-build-for-owning.md) vendor for learning).
2. **Follow our voice** - terse, "we" voice, matrix format, no formal phrasing.
3. **Understand the ecosystem** - know what hooks fire (`capture-nudge` on Write/Edit ≥10 lines, `review-required` on Write/Edit ≥50 lines, `session-start` check for docs naming deleted files), what companion skills exist (chain into them), what agents are available (`team-setup:architect`, `explore`, plus generics).
4. **Integrate, don't relabel** - a new skill that doesn't fit our ecosystem is a missed opportunity. The point of a custom skill is *team integration*, not relabeling existing patterns.
5. **The description is the only trigger.** Say what the skill does and exactly when to use it, in the words the user types. Say when not to use it if another skill is close. Skip "MUST" and "CRITICAL": on every skill, they stop telling Claude anything.

For vendored skills specifically, see [ADR 0004 §"Vendoring requirements"](../../../docs/decisions/0004-vendor-for-learning-build-for-owning.md) - additional rules on stripping, source documentation, and discipline inheritance.

## Agent Dispatch

When a skill dispatches an agent (`team-setup:architect`, `team-setup:explore`, a general-purpose agent, etc.), include this in the prompt:

> *"Apply our team discipline - see `./CLAUDE.md` and `./docs/decisions/`. Specifically: TDD, DRY (3+ repeats abstract), SOLID, no shortcuts on security or architecture."*

Three layers of discipline:
- **L1 (agent system prompt):** specialized agents bake the rules in (e.g., `team-setup:architect`).
- **L2 (dispatch prompt):** generic agents get the rules forwarded by the orchestrator. Use for design / planning agents whose output flows back through Claude.
- **L3 (Claude main context):** value-neutral agents (e.g., `code-explorer`) operate fine without team awareness. Claude applies discipline post-hoc to their findings.

Don't fork every plugin's agent. Specialize where it earns its keep; pass discipline forward elsewhere.
