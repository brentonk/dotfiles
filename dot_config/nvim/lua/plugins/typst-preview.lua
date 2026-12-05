local function open_cmd()
  if vim.uv.os_uname().sysname == "Darwin" then
    -- Brave, not Chromium, on macOS: Homebrew disabled its chromium cask
    -- (fails Gatekeeper) on 2026-09-01. Brave takes the same --app flag.
    return "'/Applications/Brave Browser.app/Contents/MacOS/Brave Browser' --app=%s 2>/dev/null &"
  end
  return "chromium --enable-features=UseOzonePlatform,WaylandWindowDecorations --ozone-platform-hint=auto --app=%s 2>/dev/null"
end

return {
  "chomosuke/typst-preview.nvim",
  ft = "typst",
  version = "1.*",
  opts = {
    open_cmd = open_cmd(),
  },
}
