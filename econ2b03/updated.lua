-- Replace <!--updated:relative/path--> in raw HTML with "(updated Mon D, YYYY)" from the file's modification date.
-- A missing file gives nothing, so empty notes links show no date.
local function stamp(rel)
  local dir = pandoc.path.directory(quarto.doc.input_file)
  local f = pandoc.path.join({dir, rel})
  local h = io.popen('python -c "import os,sys,datetime; p=sys.argv[1]; print(datetime.date.fromtimestamp(os.path.getmtime(p)).strftime(\'%b %#d, %Y\') if os.path.exists(p) else \'\')" "' .. f .. '"')
  local d = h:read('*l') or ''
  h:close()
  if d == '' then return '' end
  return ' <span class="upd">(updated ' .. d .. ')</span>'
end
function RawBlock(el)
  if el.format == 'html' then
    el.text = el.text:gsub('<!%-%-updated:([^>]-)%-%->', stamp)
    return el
  end
end
function RawInline(el)
  if el.format == 'html' then
    local m = el.text:match('^<!%-%-updated:(.-)%-%->$')
    if m then
      local s = stamp(m)
      if s == '' then return {} end
      return pandoc.RawInline('html', s)
    end
  end
end
