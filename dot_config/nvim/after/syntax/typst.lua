-- Word-boundary fix for kaarmu/typst.vim's math conceal (see
-- lua/plugins/typst-vim.lua), plus custom conceals.
--
-- The problem: typst.vim defines each symbol as a bare pattern with no word
-- boundaries (`syn match typstMathSymbol 'in' ...`), so names are concealed
-- inside longer identifiers: `inter` shows as `∈ter`, `eqq` as `=q`,
-- `alphabet` as `αbet`.
--
-- The fix: the symbol tables are script-local to syntax/typst-symbols.vim,
-- but getscriptinfo() exposes them. Clear the plugin's typstMathSymbol rules
-- and redefine them in the same order, with the named-symbol table
-- (typstMathList: alpha, in, arrow.r, ...) guarded so a name matches only
-- when not preceded by a letter and not followed by a letter or `.letter`.
-- Underscores and digits still count as boundaries, so `x_alpha`, `alpha_1`
-- and `2alpha` keep concealing; `arrow.r` no longer conceals the front of an
-- unknown `arrow.r.foo`. Operator tables (->, <=, ...) and cal()/bb() are
-- re-added unchanged. Subscript/superscript rules (typstMathScripts) are not
-- touched.
--
-- If the plugin stops exposing the tables, the plugin's own rules are left
-- in place and only the custom symbols below are added.
if vim.g.typst_conceal_math ~= 1 then
  return
end

-- Custom conceals as { name, concealed char }. Matches `name` or `#name`,
-- as a whole word.
local symbols = {
  { "eqq", "⇔" }, -- quad <=> quad
}

local function define(pat, cchar)
  vim.cmd(("syntax match typstMathSymbol '%s' contained conceal cchar=%s"):format(pat, cchar))
end

-- Guard a pattern so it only matches as a whole name. Only applied at ends
-- that are letters, so entries like `dots.h` or `quote.single` still work.
local function bounded(pat)
  local pre = pat:match("^%a") and "\\a\\@1<!" or ""
  local post = pat:match("%a$") and "\\%(\\a\\|\\.\\a\\)\\@!" or ""
  return pre .. pat .. post
end

local info = vim.fn.getscriptinfo({ name = "typst-symbols\\.vim$" })[1]
local vars = info and vim.fn.getscriptinfo({ sid = info.sid })[1].variables or {}

if type(vars.typstMathList) == "table" and #vars.typstMathList > 0 then
  vim.cmd("syntax clear typstMathSymbol")
  for _, s in ipairs(vars.typstMathList) do
    define(bounded(s[1]), s[2])
    -- The table predates Typst renaming `sect` to `inter`, so alias every
    -- `sect` / `sect.*` entry (not `section`) under the new name.
    if s[1] == "sect" or s[1]:match("^sect\\%.") then
      define(bounded("inter" .. s[1]:sub(5)), s[2])
    end
  end
  for _, s in ipairs(vars.typstMathList2 or {}) do
    define(s[1], s[2])
  end
  for _, s in ipairs(vars.typstCalList or {}) do
    define("cal(" .. s[1] .. ")", s[2])
    define("fca(" .. s[1] .. ")", s[2])
  end
  for _, s in ipairs(vars.typstBBList or {}) do
    define("bb(" .. s[1] .. ")", s[2])
    define("fbb(" .. s[1] .. ")", s[2])
  end
end

-- Same bug in the one-character sub/superscript conceals: `x_alpha` showed
-- as `xₐlpha` and `x_12` as `x₁2`. Only conceal when the script is a single
-- letter or a whole number.
if type(vars.typstSubList) == "table" and #vars.typstSubList > 0 then
  vim.cmd("syntax clear typstMathScripts")
  local function guard(c)
    if c:match("^%a$") then
      return c .. "\\a\\@!"
    elseif c:match("^%d$") then
      return c .. "\\d\\@!"
    end
    return c
  end
  for _, s in ipairs(vars.typstSubList) do
    vim.cmd(("syntax match typstMathScripts '_%s' contained conceal cchar=%s"):format(guard(s[1]), s[2]))
  end
  for _, s in ipairs(vars.typstSupList or {}) do
    vim.cmd(("syntax match typstMathScripts '\\^%s' contained conceal cchar=%s"):format(guard(s[1]), s[2]))
  end
end

for _, s in ipairs(symbols) do
  define("#\\?" .. bounded(s[1]), s[2])
end
