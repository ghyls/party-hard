# party-hard.nvim

Changes the editor background colour on every keystroke, picking at random
from 16 oscilloscope phosphor / trace colours. The gutter (line numbers,
signs, folds) keeps its normal colour.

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
    -- colors = { '#006a1d', ... },  -- your own palette
    -- gutter_bg = '#000000',        -- gutter colour if the colorscheme is transparent
  },
}
```

## How it works

- On every real keystroke (not keys produced by mappings) the background of
  `Normal`, `NormalNC` and `EndOfBuffer` is set to a random colour, never the
  same one twice in a row.
- The gutter groups (`LineNr`, `SignColumn`, `FoldColumn`, ...) get the
  colorscheme's original background pinned, so they don't follow along.
- `:PartyHard off` restores every group exactly; changing colorscheme while
  partying is handled.
- Pure Neovim highlights, no terminal escape codes: works in any terminal,
  in tmux and in GUIs.
