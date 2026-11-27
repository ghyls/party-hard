-- party-hard: change the editor background on every keystroke.
--
-- How it works: on every keystroke the background of the `Normal` highlight
-- group (the text area of every window) is set to a random colour. The gutter
-- (line numbers, signs, folds) is pinned to the colorscheme's original
-- background so it stays still. Everything is restored when the party stops.

local M = {}

M.config = {
  -- Oscilloscope phosphor and trace colours: saturated, darkened so text stays readable.
  colors = {
    '#006a1d', -- P1 green phosphor
    '#377300', -- P31 lime phosphor
    '#006e56', -- P2 blue-green phosphor
    '#865200', -- P3 amber phosphor
    '#993000', -- P12 orange phosphor
    '#005699', -- P11 blue phosphor
    '#1d0a82', -- P5 deep-blue phosphor
    '#430099', -- P16 violet phosphor
    '#786c00', -- CH1 yellow trace
    '#006e7d', -- CH2 cyan trace
    '#860073', -- CH3 magenta trace
    '#003099', -- CH4 blue trace
    '#99124d', -- pink trace
    '#8b0a1a', -- math red trace
    '#65008b', -- reference purple trace
    '#607800', -- FFT chartreuse trace
  },
  -- Gutter background when the colorscheme has none (a transparent theme).
  gutter_bg = '#000000',
  -- Groups that make up the gutter: kept at a fixed background.
  gutter_groups = { 'LineNr', 'LineNrAbove', 'LineNrBelow', 'CursorLineNr', 'SignColumn', 'FoldColumn', 'CursorLineSign', 'CursorLineFold' },
  -- Groups that make up the text area: they follow the party colour.
  text_groups = { 'Normal', 'NormalNC', 'EndOfBuffer' },
}

local ns = vim.api.nvim_create_namespace 'party-hard'
local augroup = vim.api.nvim_create_augroup('party-hard', { clear = true })
local enabled = false
local last_index = nil
local saved_hl = {} -- original definitions, restored on disable

local function get_hl(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function save(name)
  if saved_hl[name] == nil then
    -- nvim_get_hl with link = false drops the link; keep it so restore is exact.
    saved_hl[name] = vim.api.nvim_get_hl(0, { name = name })
  end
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

local function set_text_bg(hex)
  for _, name in ipairs(M.config.text_groups) do
    local hl = get_hl(name)
    hl.bg = hex
    hl.ctermbg = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end

-- Give every gutter group an explicit background; otherwise it would inherit
-- Normal's and change colour along with the text area.
local function pin_gutter()
  local base = get_hl('Normal').bg or M.config.gutter_bg
  for _, name in ipairs(M.config.gutter_groups) do
    save(name)
    local hl = get_hl(name)
    hl.bg = hl.bg or base
    vim.api.nvim_set_hl(0, name, hl)
  end
end

local function start()
  for _, name in ipairs(M.config.text_groups) do
    save(name)
  end
  pin_gutter()
  set_text_bg(pick_color())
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
      set_text_bg(pick_color())
    end
  end)
end

function M.enable()
  if enabled then
    return
  end
  enabled = true
  start()
  vim.on_key(on_key, ns)
  -- A new colorscheme redefines everything: save its groups and start over.
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = augroup,
    callback = function()
      saved_hl = {}
      start()
    end,
  })
end

function M.disable()
  if not enabled then
    return
  end
  enabled = false
  vim.on_key(nil, ns)
  vim.api.nvim_clear_autocmds { group = augroup }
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
  opts = opts or {}
  M.config = vim.tbl_deep_extend('force', M.config, opts)
  -- Lists are replaced, not merged, so a custom list fully overrides the default.
  for _, key in ipairs { 'colors', 'gutter_groups', 'text_groups' } do
    if opts[key] then
      M.config[key] = opts[key]
    end
  end
  if opts.enabled then
    M.enable()
  end
end

math.randomseed(os.time())

return M
