# AI tooling audit (skills, plugins, MCP servers, hooks)

Complete before first install and on every update. Record the result in `docs/security/ai-tooling.md`.

- [ ] Source known (official or reviewed repo); version pinned by tag or commit; no auto-update.
- [ ] Read every file: SKILL.md, scripts, references, hook commands, MCP manifest.
- [ ] No hidden or injected instructions ("ignore previous rules", "do not tell the user", encoded text).
- [ ] Scripts don't download-and-execute (`curl | sh`), obfuscate, or send data to unknown hosts.
- [ ] Least privilege: only the tools, paths, network and commands needed.
- [ ] MCP tokens are scoped and never production or corporate credentials (R3).
- [ ] Script dependencies pass the same CVE scan as the project.
- [ ] Entry added to `docs/security/ai-tooling.md`: name · source · version · permissions · reviewer · date.

Any unchecked item → do not install; ask a senior.
