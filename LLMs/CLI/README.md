# CLI BASED AI

This is very important as I am damn sure, the future will be all about this, **USING AI AGENT AND STUFF'S API KEY, AND THE CLI BASED AI WILL WORK**. Therefore, I am writing here, how to do those stuff and some of the `SKILLS` and other things present in the CLI based AI. 

### OMNIRUSH
This is the first Locally present AI CLI that I am using. Check the things about that on [Official Website](https://omnirush.ai/). Once you download and have it present, then, you can change the things by the following way:-

```bash
cd 
cd .config && ls
```

There you can see things and all. This is my `cli.json` on 26th October, 2026:-
```json
{
  "$schema": "https://opencode.ai/v2/cli.json",
  "theme": {
    "name": "palenight",
    "mode": "dark"
  },
  "animations": true,
  "session": {
    "sidebar": "auto",
    "scrollbar": false,
    "markdown": "rendered"
  },
  "attention": {
    "notifications": true,
    "sound": true
  },
  "debug": {
    "devtools": false
  }
}
```

For Omnirush- the thing is, it uses `OpenCode` and its architecture, thus, instead of doing things in the `Omnirush`, we should make a different directory called `opencode/` - and this is how the structure is present-
```markdown
PS C:\Users\Devesh Acharya\.config\opencode> tree
C:.
├───agents
├───plugins
└───skills
```

Now, these are some of the `SKILLS` and stuff's resource and references I have used-
- [SuperPowers](https://github.com/obra/superpowers/skills)
- [Thinking Skills](https://github.com/tjboudreaux/cc-thinking-skills/tree/main/skills)
- [Ponytail Skills](https://github.com/DietrichGebert/ponytail/tree/main/skills)
- [Caveman](https://github.com/JuliusBrussee/caveman/tree/main/skills)

So yes, I edited the things there, and this is what/how the current `.config/omnirush/skills` looks like for me:-
```text
├───brainstorming
├───caveman
├───diagnosing-superpowers
├───finishing-a-development-branch
├───ponytail
├───ponytail-audit
├───ponytail-debt
├───ponytail-gain
├───ponytail-help
├───ponytail-review
├───receiving-code-review
├───requesting-code-review
├───systematic-debugging
├───using-git-worktrees
└───writing-plans
```

And every directory has a `SKILL.md` or supporting markdowns along with that. To know which is what, check the [`skills/`](./skills/) directory in this [`CLI/`](../CLI/) directory itslef. Have copied the things there.

> Will be adding more skills and stuff here- so yes, this is going to change so on-and-on.