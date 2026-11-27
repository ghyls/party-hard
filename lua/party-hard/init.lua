-- party-hard: change the terminal background on every keystroke.
--
-- How it works: the terminal background is set with the OSC 11 escape
-- sequence (ESC ] 11 ; #rrggbb BEL) and reset with OSC 111. While the party
-- is on, the background of Neovim's own highlight groups is cleared so the
-- terminal colour shows through; it is restored when the party stops.

local M = {}

M.config = {
  -- Oscilloscope phosphor and trace colours, fully saturated.
  colors = {
    '#00b030', -- P1 green phosphor
    '#5cc000', -- P31 lime phosphor
    '#00b890', -- P2 blue-green phosphor
    '#e08800', -- P3 amber phosphor
    '#ff5000', -- P12 orange phosphor
    '#0090ff', -- P11 blue phosphor
    '#3010d8', -- P5 deep-blue phosphor
    '#7000ff', -- P16 violet phosphor
    '#c8b400', -- CH1 yellow trace
    '#00b8d0', -- CH2 cyan trace
    '#e000c0', -- CH3 magenta trace
    '#0050ff', -- CH4 blue trace
    '#ff1e80', -- pink trace
    '#e8102c', -- math red trace
    '#a800e8', -- reference purple trace
    '#a0c800', -- FFT chartreuse trace
  },
  -- Highlight groups whose background is cleared while partying.
  transparent_groups = {
    'Normal', 'NormalNC', 'NormalFloat', 'SignColumn', 'LineNr',
    'CursorLineNr', 'FoldColumn', 'EndOfBuffer', 'StatusLine', 'StatusLineNC',
  },
}

local ns = vim.api.nvim_create_namespace 'party-hard'
local augroup = vim.api.nvim_create_augroup('party-hard', { clear = true })
local enabled = false
local last_index = nil
local saved_hl = {}

-- Send raw bytes to the terminal (the UI), not to a buffer.
local function term_write(seq)
  if os.getenv 'TMUX' then
    -- tmux needs the sequence wrapped in a passthrough (and `allow-passthrough on`).
    seq = '\027Ptmux;' .. seq:gsub('\027', '\027\027') .. '\027\\'
  end
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(seq) -- Neovim >= 0.12
  else
    vim.api.nvim_chan_send(vim.v.stderr, seq)
  end
end

local function set_term_bg(hex)
  term_write('\027]11;' .. hex .. '\007')
end

local function reset_term_bg()
  term_write '\027]111\007'
end

local function pick_color()
  local colors = M.config.colors
  if #colors == 1 then
    return colors[1]
  end
  local i
  repeat
    i = math.random(#colors)
  until i ~= last_index -- never the same colour twice in a row
  last_index = i
  return colors[i]
end

local function make_transparent()
  for _, name in ipairs(M.config.transparent_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    saved_hl[name] = saved_hl[name] or vim.deepcopy(hl)
    hl.bg, hl.ctermbg = nil, nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end

local function restore_highlights()
  for name, hl in pairs(saved_hl) do
    vim.api.nvim_set_hl(0, name, hl)
  end
  saved_hl = {}
end

local function on_key(_, typed)
  -- `typed` is empty for keys produced by mappings: count real keystrokes only.
  if typed == nil or typed == '' then
    return
  end
  vim.schedule(function()
    if enabled then
      set_term_bg(pick_color())
    end
  end)
end

function M.enable()
  if enabled then
    return
  end
  enabled = true
  make_transparent()
  vim.on_key(on_key, ns)
  -- A new colorscheme would paint the backgrounds again.
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = augroup,
    callback = function()
      saved_hl = {}
      make_transparent()
    end,
  })
  -- Leave the terminal as we found it.
  vim.api.nvim_create_autocmd('VimLeavePre', { group = augroup, callback = reset_term_bg })
  set_term_bg(pick_color())
end

function M.disable()
  if not enabled then
    return
  end
  enabled = false
  vim.on_key(nil, ns)
  vim.api.nvim_clear_autocmds { group = augroup }
  reset_term_bg()
  restore_highlights()
end

function M.toggle()
  if enabled then
    M.disable()
  else
    M.enable()
  end
end

function M.is_enabled()
  return enabled
end

function M.setup(opts)
  M.config = vim.tbl_deep_extend('force', M.config, opts or {})
  -- Lists are replaced, not merged, so a custom palette fully overrides the default.
  if opts and opts.colors then
    M.config.colors = opts.colors
  end
  if opts and opts.enabled then
    M.enable()
  end
end

math.randomseed(os.time())

return M
