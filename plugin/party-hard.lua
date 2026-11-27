if vim.g.loaded_party_hard then
  return
end
vim.g.loaded_party_hard = true

vim.api.nvim_create_user_command('PartyHard', function(args)
  local ph = require 'party-hard'
  local sub = args.fargs[1] or 'toggle'
  if sub == 'on' then
    ph.enable()
  elseif sub == 'off' then
    ph.disable()
  elseif sub == 'toggle' then
    ph.toggle()
  else
    vim.notify('PartyHard: use on, off or toggle', vim.log.levels.ERROR)
  end
end, {
  nargs = '?',
  complete = function()
    return { 'on', 'off', 'toggle' }
  end,
  desc = 'Change the terminal background on every keystroke',
})
