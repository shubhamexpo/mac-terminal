" Ubuntu purple with orange and sand, to match the terminal
highlight clear
if exists('syntax_on') | syntax reset | endif
let g:colors_name = 'ubuntu-warm'
function! s:h(group, fg, cfg, bg, cbg, attr) abort
  execute 'highlight' a:group 'guifg='.a:fg 'ctermfg='.a:cfg 'guibg='.a:bg 'ctermbg='.a:cbg 'gui='.a:attr 'cterm='.a:attr 'term='.a:attr
endfunction
call s:h('Normal',       '#f7f1ee', '255',  '#300a24', '235',  'NONE')
call s:h('LineNr',       '#7a5f70', '241',  'NONE',    'NONE', 'NONE')
call s:h('CursorLine',   'NONE',    'NONE', '#431734', '237',  'NONE')
call s:h('CursorLineNr', '#ff7f50', '209',  '#431734', '237',  'bold')
call s:h('Visual',       'NONE',    'NONE', '#6b3a5c', '240',  'NONE')
call s:h('Search',       '#300a24', '235',  '#ffd0a1', '223',  'NONE')
call s:h('IncSearch',    '#300a24', '235',  '#ff7f50', '209',  'bold')
call s:h('MatchParen',   '#ffffff', '231',  '#8a4a72', '96',   'bold')
call s:h('Comment',      '#ab949f', '246',  'NONE',    'NONE', 'NONE')
call s:h('Constant',     '#e7a6cf', '182',  'NONE',    'NONE', 'NONE')
call s:h('String',       '#a9cf9a', '150',  'NONE',    'NONE', 'NONE')
call s:h('Identifier',   '#f7f1ee', '255',  'NONE',    'NONE', 'NONE')
call s:h('Function',     '#ffd0a1', '223',  'NONE',    'NONE', 'NONE')
call s:h('Statement',    '#ff7f50', '209',  'NONE',    'NONE', 'NONE')
call s:h('PreProc',      '#ff7f50', '209',  'NONE',    'NONE', 'NONE')
call s:h('Type',         '#ffd0a1', '223',  'NONE',    'NONE', 'NONE')
call s:h('Special',      '#b9b4f0', '147',  'NONE',    'NONE', 'NONE')
call s:h('Title',        '#ff7f50', '209',  'NONE',    'NONE', 'bold')
call s:h('Directory',    '#ffd0a1', '223',  'NONE',    'NONE', 'bold')
call s:h('Todo',         '#300a24', '235',  '#ffd0a1', '223',  'bold')
call s:h('Error',        '#ffffff', '231',  '#8a2740', '88',   'NONE')
call s:h('ErrorMsg',     '#ff6b7a', '204',  'NONE',    'NONE', 'bold')
call s:h('WarningMsg',   '#ffd0a1', '223',  'NONE',    'NONE', 'NONE')
call s:h('MoreMsg',      '#a9cf9a', '150',  'NONE',    'NONE', 'NONE')
call s:h('Question',     '#a9cf9a', '150',  'NONE',    'NONE', 'NONE')
call s:h('NonText',      '#5c3450', '239',  'NONE',    'NONE', 'NONE')
call s:h('SpecialKey',   '#5c3450', '239',  'NONE',    'NONE', 'NONE')
call s:h('Pmenu',        '#f7f1ee', '255',  '#4a2540', '238',  'NONE')
call s:h('PmenuSel',     '#300a24', '235',  '#ff7f50', '209',  'bold')
call s:h('WildMenu',     '#300a24', '235',  '#ff7f50', '209',  'bold')
call s:h('VertSplit',    '#5c3450', '239',  'NONE',    'NONE', 'NONE')
call s:h('Folded',       '#ab949f', '246',  '#431734', '237',  'NONE')
call s:h('StatusLine',   '#eae0dc', '254',  '#4a2540', '238',  'NONE')
call s:h('StatusLineNC', '#ab949f', '246',  '#431734', '237',  'NONE')
call s:h('StMode',       '#300a24', '235',  '#ff7f50', '209',  'bold')
call s:h('StFile',       '#ffd0a1', '223',  '#4a2540', '238',  'bold')
call s:h('DiffAdd',      'NONE',    'NONE', '#1f4430', '22',   'NONE')
call s:h('DiffDelete',   '#ff6b7a', '204',  '#5c1a2b', '52',   'NONE')
call s:h('DiffChange',   'NONE',    'NONE', '#4a3550', '238',  'NONE')
call s:h('DiffText',     'NONE',    'NONE', '#6b4a75', '96',   'bold')
call s:h('diffAdded',    '#a9cf9a', '150',  'NONE',    'NONE', 'NONE')
call s:h('diffRemoved',  '#ff6b7a', '204',  'NONE',    'NONE', 'NONE')
call s:h('Underlined',   '#ffd0a1', '223',  'NONE',    'NONE', 'underline')
call s:h('SpellBad',     '#ff96a0', '210',  'NONE',    'NONE', 'underline')
highlight! link SpellCap Normal
highlight! link SpellRare Normal
highlight! link SpellLocal Normal
highlight! link SignColumn LineNr
call s:h('GitGutterAdd',    '#a9cf9a', '150', 'NONE', 'NONE', 'NONE')
call s:h('GitGutterChange', '#ffd0a1', '223', 'NONE', 'NONE', 'NONE')
call s:h('GitGutterDelete', '#ff6b7a', '204', 'NONE', 'NONE', 'NONE')
highlight! link SignColumn LineNr
" The same 16 colours as the terminal, for pop-ups and :terminal inside Vim
let g:terminal_ansi_colors = ['#4a2540', '#ff6b7a', '#a9cf9a', '#ffd0a1', '#b9b4f0', '#e7a6cf', '#a5cfcf', '#eae0dc',
  \ '#ab949f', '#ff96a0', '#c0e0b3', '#ffe0c0', '#cfcbf7', '#f2c1df', '#c2e0e0', '#ffffff']
