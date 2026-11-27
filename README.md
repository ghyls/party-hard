# party-hard.nvim

Changes the terminal background colour on every keystroke, picking at random
from a palette of oscilloscope trace / phosphor colours.

## Usage

```
:PartyHard          " toggle
:PartyHard on
:PartyHard off
```

## Setup (lazy.nvim)

```lua
{
  dir = '~/party-hard',
  cmd = 'PartyHard',
  opts = {
    -- enabled = true,               -- start partying at startup
    -- colors = { '#0f5f1f', ... },  -- your own palette
  },
}
```

## How it works

- Background is set with the OSC 11 escape sequence and reset with OSC 111
  when the party stops or Neovim exits (works in iTerm2, kitty, WezTerm,
  Alacritty, foot, Ghostty...).
- While on, the background of `Normal` and related highlight groups is cleared
  so the terminal colour shows through; it is restored on `:PartyHard off`.
- Inside tmux the sequence is wrapped in a passthrough; this needs
  `set -g allow-passthrough on` in `~/.tmux.conf`.
- Only real keystrokes count, not keys produced by mappings, and the same
  colour never comes twice in a row.
