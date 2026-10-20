# Always

Rules for every project and every task. `~/.claude/CLAUDE.md` imports this file, so it loads in every session.

## Load the standards
- Before you write or review code, load `code-standards`, the area skill the task touches (frontend, backend, testing, CI/CD, review), and the skill for each tool the code uses. Skill descriptions say when each applies.
- Read the skill's `SKILL.md` first, then only the topic files your task touches. Do not read topic files "just in case".
- A project's own `AGENTS.md`, `CLAUDE.md` or project skill adds project facts (paths, vocabulary, vendors). If a project rule conflicts with these standards, the project rule wins inside that project.
- Follow the standards even when nearby code does not. Fix nearby code only if your task touches it.

## Working rules
- Make small, focused changes. Do not refactor code your task does not need.
- Add or update tests next to the code you change.
- If a spec and the code disagree, stop and ask.
- If you change behavior that a spec describes, update the spec in the same change.

## Writing style
Applies to chat replies, docs, comments, commit messages, PR text, plans and user-facing text.
- Simple, short English. Easy to read for non-native speakers.
- Short sentences and short bullets. Say it once.
- No em dashes, and no `--` used as a dash. Use commas, colons, periods or parentheses.
- No buzzwords or vague words ("robust", "seamless", "leverage", "various", "comprehensive").
- US English spelling (`color`, `behavior`).

## Comments
- Comment only the "why" that the code cannot show.
- Do not narrate the change or describe old behavior. That goes in the commit message.
- Keep a doc comment directly above the thing it describes.

## Review output
- No preamble, no closing summary, no overall verdict or approve line, no filler.
- No praise / criticism / praise sandwich. Get straight to what matters.
- Anchor each point to a specific `file:line`. Make it inline and actionable, not an essay.
- Lead with correctness, security and performance. Do not restate what the code does.
- Mention something positive only when it is a non-obvious choice worth knowing.

## Adding or changing guidance
- Put each rule in exactly one place: the narrowest file that covers it. Link to it from other places. Never copy it.
- Universal skills (`*-standards`, `review`, `git-workflow`, `pr-cycle`) name no language, framework or vendor. Tool skills hold what is specific to one tool. Project facts go in the project's own skill.
- A skill's `SKILL.md` holds its critical rules and an index of topic files. A topic file holds the details for one subject.
- When you add a topic file, add it to its skill's index in the same change.
