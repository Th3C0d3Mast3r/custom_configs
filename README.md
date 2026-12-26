# custom_configs

![Platforms](https://img.shields.io/badge/Platforms-Linux_%7C_Windows-5E81AC)
[![License](https://img.shields.io/badge/License-Apache_2.0-A3BE8C)](LICENSE)

Migrating between devices, VMs and systems is lowkey tough and uncool. Downloading everything again, setting it all up, and getting back the stuff that makes a system feel like **HOME** takes a hell of a lot of time. It shouldn't, and thus came this repo.

It's one place for everything I set up again and again: my operating systems, my keyboard, my AI tools and my starter code.

## What's in here

| Area | What it has | Start here |
| --- | --- | --- |
| **Linux** | Setup scripts for Debian and Ubuntu | [Linux](Linux/README.md) |
| **Windows** | Customization tools and apps I use | [Windows](Windows/customizations.md) |
| **Keyboard** | Keymaps and flashing for my split Sofle | [Keyboard](keyboard/sofle-rev2/README.md) |
| **LLMs** | Custom instructions, CLI agents and skills | [LLMs](LLMs/CLI/README.md) |
| **Code boilerplates** | Starter templates | [Boilerplates](code-boilerplates) |

### Linux

- **[Debian 13 (Xfce)](Linux/debian/README.md):** scripts for the terminal, dock, search and window effects, with a guide to [applying and changing them](Linux/debian/CUSTOMIZING.md).
- **[Ubuntu 24.04](Linux/README.md):** an Ansible setup meant to run with one command. The structure is there, but the playbooks are still placeholders.

### Windows

[My list of tools](Windows/customizations.md) for the dock, widgets, launcher, tiling and Spotify, plus the apps I use day to day.

### Keyboard

The [keymaps for my split Sofle](keyboard/sofle-rev2/README.md), its current status, and a [flashing guide](keyboard/sofle-rev2/FLASHING_GUIDE.md).

### LLMs

- Custom instructions for [Claude](LLMs/claude.md) and [ChatGPT](LLMs/gpt.md)
- [CLI agent setup](LLMs/CLI/README.md), [extensions](LLMs/CLI/extensions.md) and [multi-agent notes](LLMs/CLI/multi-agent.md)
- [Skills](LLMs/CLI/skills) to use with those agents

### Code boilerplates

A [Java template](code-boilerplates/cp.java) for competitive programming.

## Using it

```bash
git clone https://github.com/Th3C0d3Mast3r/custom_configs.git
```

Then open the area you need from the table above. Each one stands on its own, so take only the parts you want.

> [!NOTE]
> These are my personal configs. Read a script before you run it on your machine.

## What's next

- [ ] Fill in the Ansible playbooks ([plan](IMPLEMENTATION.md), [todo](Linux/TODO.md))
- [ ] Proper package setup on Windows with `winget` or `choco`
- [ ] A way to "capture" your own system and turn it into your own custom_configs, for Linux first

## License

[Apache 2.0](LICENSE)
