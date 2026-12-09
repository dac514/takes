--[[
  Entry point. Renoise runs this file once every time the tool is (re)loaded.

  Keep it thin and idempotent:
  * The tool has no preferences yet. If it gets some, create the document
    here, once: a dev-bridge soft reload re-requires `src/` without re-running
    this file, so `src/` must only read `renoise.tool().preferences`.
  * Behaviour lives in `src/app.lua` and is started with `APP.start()`.
  * The dev bridge in `dev/` is loaded only when present. `just package` strips
    `dev/`, so released builds never reference it.
]]

local bundle_path = renoise.tool().bundle_path
local DEV = io.exists(bundle_path .. "dev/bridge.lua")

-- Find modules in this bundle first: `require "src.x"` loads src/x.lua or
-- src/x/init.lua, whatever the LUA_PATH environment variable says. `just test`
-- uses the same patterns; tests/module_path_test.lua checks that they match.
package.path = bundle_path .. "?.lua;" .. bundle_path .. "?/init.lua;" .. package.path

-- Renoise can reload this tool by itself whenever its window regains focus after
-- a file changed (`_AUTO_RELOAD_DEBUG = true`). It is off here because opening a
-- dialog counts as "regaining focus", which makes `just reload-soft` unreliable;
-- `just reload` does a full reload through OSC instead. Set it to `true` if you
-- edit in an external editor and like alt-tab reloads.

-- The application module is a deliberate global so the dev bridge can reach it
-- (`APP.dialogs`, `APP.stop()`, `APP.start()`).
APP = require "src.app"
APP.start()

if DEV then
  require("dev.bridge").start()
end
