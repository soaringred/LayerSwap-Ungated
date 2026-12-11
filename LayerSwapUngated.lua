-- ==== LayerSwapUngated ====================================================================================
-- LayerSwap Ungated 0.1.0, for LayerSwap 1.14.67 to 1.14.80. MIT licence: see LICENSE and README.md.
--
-- Takes out the limits LayerSwap itself puts on asking for a layer. Blizzard's own limits are untouched.
-- The install script adds this file to the end of LayerSwap.lua, in place of any copy already there; pasting it
-- on a new line at the very end by hand does the same. Then type /reload in the game.
-- To remove it, delete everything from the first line above to the end of LayerSwap.lua.
-- A LayerSwap update replaces LayerSwap.lua, so install again after one.
--
-- On another LayerSwap version, a setting that no longer fits is skipped and named in chat, and an error in here
-- cannot stop LayerSwap loading.
xpcall(function()

  -- What you want. Set one to false to keep LayerSwap's own rule.
  local combat   = true    -- ask in a fight and right after it, and keep an invite that arrives in one
  local dead     = true    -- ask while dead or a ghost
  local flight   = true    -- ask on a flight path
  local retry    = true    -- try the player search again after the game refused it once this session
  local nohost   = true    -- Host stays as you set it: no swap and no login turns it on, only your own click
  local cap      = false   -- true: ignore LayerSwap's count of Blizzard's 10 swaps an hour in a zone
  local cooldown = 0       -- seconds between two asks (LayerSwap: 10)
  local general  = 20      -- seconds before the same request goes to General again (LayerSwap: 60)
  local reask    = 120     -- seconds before a player who did not answer is whispered again (LayerSwap: 900)

  local function has(tbl, name) return type(tbl) == "table" and type(tbl[name]) == "function" end

  -- The settings this LayerSwap has no place for; chat names them once everything else is done.
  local skipped, named = {}, {}
  local function skip(setting)
    if named[setting] then return end
    named[setting] = true
    skipped[#skipped + 1] = setting
  end

  -- LayerSwap asks these before every request and when an invite arrives. Each still runs, for whatever else it
  -- does, and then gives the answer that means "go ahead".
  local function goAhead(tbl, name, answer)
    local original = tbl[name]
    tbl[name] = function(...)
      pcall(original, ...)
      return answer
    end
  end
  if combat then
    if has(Who, "fightLeft") then goAhead(Who, "fightLeft", nil) else skip("combat") end
  end
  if dead then
    if has(Who, "dead") then goAhead(Who, "dead", false) else skip("dead") end
  end
  if cap then
    if has(Who, "capLeft") then goAhead(Who, "capLeft", 0) else skip("cap") end
  end

  -- When a fight starts or you die, LayerSwap drops a running search and declines an invite on offer.
  for _, name in ipairs({ "fightStart", "fightInvite" }) do
    if has(Who, name) then
      local original = Who[name]
      Who[name] = function(why, ...)
        if (why == "dead" and dead) or (why ~= "dead" and combat) then return end
        return original(why, ...)
      end
    else
      if combat then skip("combat") end
      if dead then skip("dead") end
    end
  end

  -- LayerSwap turns Host on by itself twice: for 4 minutes after a swap that worked, and at every login. Now neither
  -- does, so Host off stays off until you turn it on, and on stays on. Asking for a layer never needed Host.
  if nohost then
    if has(Host, "onAfterSwap") then Host.onAfterSwap = function() end else skip("nohost") end
    if type(onEnterWorld) == "function" and type(hosting) == "boolean" then
      local original = onEnterWorld
      -- with Host off, a login is handed on as a /reload, which keeps what was set
      onEnterWorld = function(isLogin, ...) return original(isLogin and hosting, ...) end
    else
      skip("nohost")
    end
    if type(HOST_OFF_LINE) == "string" then HOST_OFF_LINE = "Host off. It stays off until you turn it on." end
  end

  -- The waits.
  if cooldown then
    if type(SWAP_COOLDOWN) == "number" then SWAP_COOLDOWN = cooldown else skip("cooldown") end
  end
  if general then
    if type(Send) == "table" and type(Send.REPEAT_WAIT) == "number" then Send.REPEAT_WAIT = general else skip("general") end
  end
  if reask then
    if type(Who) == "table" and type(Who.ASKED_FOR) == "number" then Who.ASKED_FOR = reask else skip("reask") end
  end

  -- The flight path. While LayerSwap's own ask or its Swap button runs, it is told it is on the ground - and only
  -- then, so the landing, the panel and the mini bar still see the flight as it is.
  local asking = false
  if flight then
    if has(Layer, "flying") and has(Layer, "flightWatch") and type(requestSwap) == "function"
       and type(requestGuild) == "function" and type(swapState) == "function" then
      local flying, watch = Layer.flying, Layer.flightWatch
      Layer.flying = function(...)
        if asking then return false end
        return flying(...)
      end
      Layer.flightWatch = function(...)
        if asking then return end
        return watch(...)
      end
    else
      flight = false
      skip("flight")
    end
  end
  if retry and not (has(Who, "can") and type(requestSwap) == "function") then
    retry = false
    skip("retry")
  end

  -- Runs one of LayerSwap's functions with `asking` on, then puts it back as it was, even when the function fails.
  -- It is put back rather than turned off because an ask refreshes the panel, and that runs swapState inside it.
  local function finish(was, ok, ...)
    asking = was
    if not ok then error((...), 0) end
    return ...
  end
  local function whileAsking(original, before)
    return function(...)
      if before then before() end
      local was = asking
      asking = true
      return finish(was, pcall(original, ...))
    end
  end
  local function searchAgain() Who.refused = nil end

  if flight or retry then requestSwap = whileAsking(requestSwap, retry and searchAgain) end
  if flight then
    requestGuild = whileAsking(requestGuild)
    swapState = whileAsking(swapState)
  end

  if #skipped > 0 then
    print("LayerSwap Ungated: this LayerSwap has changed, so these keep LayerSwap's own rule: "
      .. table.concat(skipped, ", ") .. ".")
  end

end, function(problem) print("LayerSwap Ungated hit an error and may be only partly applied: " .. tostring(problem)) end)
