-- ZenVCIExport: the helper add-on that comes with VCFI (Voice Commander: WoW Forever International), by TheZenaxa. Copyright (c) TheZenaxa, all rights reserved.
-- Its code is plain text, viewable by anyone, as Blizzard's add-on policy asks (viewable is not permission to copy it).
-- What it does:
-- * writes this character's spellbook, items and key bindings into WoW's saved-variables file
--   (WTF\Account\...\SavedVariables\ZenVCIExport.lua) so the voice commander can read them. WoW writes that file when you
--   reload or log out. Type /zenvci to see what it saved.
-- * gives voice commands their own keys through override bindings: your saved key bindings never change.
-- * when you ask by voice: outlines items in bags and windows and shows their tooltips, uses or destroys an item after you
--   confirm, gives a mail or Auction House box the keyboard for dictation, and moves and sizes pieces of the screen in the
--   game's Edit Mode layouts (LIMITED EDITING: place and size only).
-- * when you say read quest: reads the open quest, what someone says, or the quest picked in your quest log aloud,
--   with WoW's own text-to-speech.
-- * widens the interact range while you fish and puts it back afterward.
-- It cannot send anything off your PC: a WoW add-on has no way to.

ZenVCIExportDB = ZenVCIExportDB or {}

-- Bump this whenever the addon gains a feature. The voice commander shows it, so you can tell at a glance
-- whether a character's saved data came from the current addon or an older one.
-- v28 _casts is one timeline: each hidden press and every spell event of the player, with the seconds after the last press (so a cast from the person's own button can be told from one made by the key) | v27 each press also records what kind of button it hit (_clicks type/action/spell/macro) | v26 the player's own spell-cast events in the 4 seconds after a hidden button press are kept in _casts | v25 diagnostics: every press of a hidden button is counted and the last red messages the game showed are kept in the saved file (_clicks, _errors) | v24 an ability that sits on a bar but is not in the spellbook list (a profession ability such as Fishing) is pressed from the bar button that holds it instead of cast by name, and the saved file records what the game says about each (probe) | v23 pet abilities are also read from the pet's own action bar, and the saved file records what the game says about pets | v22 the PET spellbook is read too (hunter and warlock pet abilities such as Growl, Dust Cloud, Firebolt), remembered per character, so they get voice commands | v21 /reload runs from a plain button that calls the game's own ReloadUI (a secure macro button does not run it); the record of blocked actions is capped | v20 passes each character's own unique game ID, so a NEW character that reuses an old name is told apart | v19 the game shows this add-on as "VCFI Helper" (folder and saved data keep the name ZenVCIExport) | v18 emotes use a plain button that calls the game's own emote function (secure buttons ran spells but not emotes); /zenvci click and /zenvci keys help find faults | v17 no question box for the hidden keys (the game blocked an add-on box in controller mode): the voice commander asks, and tells this add-on through ZenVCICommands.lua | v16 hidden-key feature: override bindings (nothing in your saved key bindings changes), records and switches itself off if the game blocks anything | v15 hidden command buttons: emotes and /cast get their own key, so the chat box (and the controller Say: box) never opens | v14 in-game click-to-confirm box offers to place unplaced spells (no typing needed) | v13 /zenvci interact gives Interact With Target (looting, talking) a key | v12 choose ranks per character and spell: /zenvci ranks, /zenvci rank Moonfire 1 max (lower rank is named "Moonfire 1") | v11 placed spells follow your highest known rank automatically (a slot you changed yourself is left alone) | v10 only the highest rank of a spell is placed | v9 keys use WoW's own modifier order ALT-CTRL-SHIFT, and /zenvci fixkeys repairs ones placed in the wrong order | v8 one bad slot no longer stops the 400-slot scan; spells only on controller pages still get a key | v7 scan of all slots 1-400 | v7 /zenvci bars places spells that are on no bar with Ctrl+Alt+Shift keys (and /zenvci undo) | v6 no logout save + never overwrite good bars with empty | v5 action bars read from the button frames and every slot 1-180 | v4 action bar diagnostics | v1 spells + key bindings | v2 + spell-book fallback | v3 + action bars (spells, items, macros and their keys)
-- v42 a plain "/use Item" button no longer runs as a macro (the first real test, Hearthstone, pressed twice and did nothing): it presses the bar slot that holds the item, or else uses the item itself (type "item")
-- v43 "/zvibind ACTION" entries: a game action (Quest Log, Find Foe ...) that has no key of yours gets the voice key bound straight to that action (override binding,
-- your saved bindings untouched). No button is made for them.
-- v44 THE SILENT SECURE BUTTONS: every secure hidden button (/cast, /use, macros) was registered for key-UP clicks only. The game runs a secure action button on the
-- key DOWN when its setting ActionButtonUseKeyDown is on (the default), so the click arrived, PostClick logged the press, and the action itself never ran: no cast, no error.
-- That matches every silent failure (Keggar's combat spells, Rockbiter, Fishing, Hearthstone). Secure buttons now take both; the game itself runs only the matching one.
-- Buttons with their own plain Lua click (emotes, reload, quest, back) stay key-up only, so they still run once.
-- v45 SELECT (the controller's A in an NPC window): a gossip window chooses the line the controller has highlighted (else the first line, which is where the
-- controller starts); a quest window does what the quest button does (accept, continue, complete); a yes/no box says yes. What it saw is written to _select.
-- v46 MOVE / BUY / SELL JUNK / REPAIR ALL: VCFI's own marker in an NPC talk window and at a vendor ("move up/down/left/right" moves it, the line or item is
-- lit and named in chat), "select" or "buy" acts on it; "sell junk" sells every grey item, "repair all" repairs. Plain Lua buttons, nothing secure.
-- v47 the marker is a bright outline around the whole item or line (the button's own highlight was too faint to see), and the vendor item's real name is read
-- (GetMerchantItemInfo gave "?" in this game; C_MerchantFrame.GetItemInfo or the name on the item is used)
-- v48 YOUR BAGS: "switch side" moves VCFI's outline between the vendor and your bags; in the bags "move ..." walks the slots as they sit on screen and chat names
-- each item; "sell that" (or "select") sells the outlined bag item, only while a vendor is open (outside a vendor that would use or equip it, so it never does).
-- v49 NO ALT + F4, EVER: Windows closes the game on any Alt + F4 (Alt+Shift+F4 shut it on 2026-10-20). The bar key set that used Alt+Ctrl+Shift+F4 now uses
-- Alt+Ctrl+Shift+Insert for that slot, and an Alt+F4 key this add-on bound earlier is taken off at login.
-- v50 the per-character lists (ZENVCI_CHAR_BUTTONS, ZENVCI_AUTOPLACE) are keyed by the character's unique ID (UnitGUID); the name is only a fallback for an older list
-- v51 (stress test, 2026-10-21) "switch side" OPENED the bags itself when they were closed (OpenAllBags). In controller mode the game forbids an add-on
-- from opening them: every controller move inside those bags then raised the "blocked" box (SetPreferredGamepadInteractTarget), and the guard switched
-- EVERY hidden key off. Now "switch side" never opens bags (it asks you to), and the guard only switches the keys off for a block that is not that one.
-- Interact by voice worked as it was (talk, loot), so it is unchanged. A new version number also clears the old "switched off".
-- v52 (2026-11-05) READ ONLY: records the game's Interact settings (names with "interact" or "softtarget", value and default) in db.interactSettings,
-- to learn which one is the Options tickbox that binds Interact to a key. Changes nothing in the game.
-- Also (read only) the spellbook section of every spell (db.spellSections) and the learned talents (db.talents), so VCF can group spells the way the game does.
-- v53 (2026-11-05) the Interact settings list came back EMPTY in v52 (one failed read stopped it all): each read is now on its own, and a note says how it went.
-- Also (read only) db.itemUses: each bar item with the spell it casts when used ("Food", "Drink", "Refreshment") and its type, for "eat ..." / "drink ..." words.
-- v54 (2026-11-05) READ ONLY: db.passives, the spellbook entries the GAME marks passive (IsSpellBookItemPassive / IsPassiveSpell / isPassive). VCF gives them no key.
-- v55 (2026-11-05, ALPHA TESTING) cast profession abilities (Fishing, Cooking, Basic Campfire, First Aid, Smelting, crafting windows) are found by spell number
-- and offered by /zenvc bars like spells; READ ONLY db.professionSpells, db.professions, db.skillLines (to learn how camp abilities are offered).
-- v56 (2026-11-05) READ ONLY db.bagItems: every usable or wearable item the character carries (bags + equipped), for RENAME AN ITEM in VCF.
-- v268 (user, 2026-12-24): the ZENMAPS add-on (dungeon maps) by voice: dungeon map, next part, last part; DUNGEON MAPS in the GO TO menu. See QG.zm.
-- v269 (user, 2026-12-24): the GO TO menu says Dungeon Entrances, then Dungeon Maps.
local VERSION = "269"

-- v140 (2026-11-16, user: "can we also color pick the highlight box color?"): the outline's normal colour from VCF's Control Panel (ZENVCI_MARK_COLOR, "rrggbb"),
-- as { r, g, b } from 0 to 1; nil = the original colour. The warning colours (use, destroy, unlearn waiting for a yes) are not changed.
function ZenVCIOwnMark()
    local h = type(ZENVCI_MARK_COLOR) == "string" and ZENVCI_MARK_COLOR:match("^%x%x%x%x%x%x$")
    if not h then return nil end
    return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

-- v138 (2026-11-16, user: "can the player choose the color of the text showing into their chat box so it stands out?"): every line this helper writes into the
-- chat goes through here. With a colour chosen in VCFI's Control Panel (ZENVCI_CHAT_COLOR in the command list, "rrggbb"), the WHOLE line is that colour (a link
-- or a word coloured inside it keeps its own colour, then the line's colour carries on). With none chosen, the line is exactly as before.
function ZenVCIChat(msg)
    msg = tostring(msg)
    local c = type(ZENVCI_CHAT_COLOR) == "string" and ZENVCI_CHAT_COLOR:match("^%x%x%x%x%x%x$")
    if c then
        msg = msg:gsub("^|c%x%x%x%x%x%x%x%x(VCFI?:)|r", "%1")
        msg = "|cff" .. c .. (msg:gsub("|r", "|r|cff" .. c)) .. "|r"
    end
    if ZenVCIMsg and ZenVCIMsg.add and ZenVCIMsg.add(msg) then return end   -- v172 VCF's own message box, not the game's chat
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(msg) else print(msg) end
end

-- v172 (2026-11-18, user: VCF's tips in chat, "where ... all the rest of WoW in your zone yapping at each other. that is NOT the best place for VCF to be giving
-- instructions, tips, or announcements"; "can be placed where ever for the player and can be minimized so not stealing space"; "it needs to be able to be
-- scrolled. and your log file needs to read that now instead of the chat box"). VCF's OWN MESSAGE BOX: every line VCF showed in chat shows here instead.
-- Starts in the middle of the screen; drag it, size it from its corner, or move and size it in edit layout. "-" shrinks it to
-- the newest line, "+" opens it again; saying "messages size" does either (v187). Mouse wheel, UP and DOWN scroll it. Every line is also kept (last 300) for the voice commander's makers.
ZenVCIMsg = {}
do
    local B = ZenVCIMsg
    local f, smf, ready, broken = nil, nil, false, false
    local pending = {}
    local LINE, HEAD = 15, 24
    local last, lastAt = {}, -10   -- v185 the newest message: the lines that came in together (within a second of each other)
    local function note(msg)
        local now = GetTime and GetTime() or 0
        if now - lastAt > 1 then last = {} end
        last[#last + 1] = msg; lastAt = now
    end
    local function baseFont() local _, sz = ChatFontNormal:GetFont(); return math.floor((tonumber(sz) or 14) + 0.5) end
    local function db() if type(ZenVCIExportDB) ~= "table" then return nil end; ZenVCIExportDB._msgBox = ZenVCIExportDB._msgBox or {}; return ZenVCIExportDB._msgBox end
    local function remember(when, msg)
        if type(ZenVCIExportDB) ~= "table" then return end
        local l = ZenVCIExportDB._msgLog or {}; ZenVCIExportDB._msgLog = l
        local plain = tostring(msg):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
        l[#l + 1] = when .. "  " .. plain
        while #l > 300 do table.remove(l, 1) end
    end
    local function place()
        local d = db() or {}
        f:ClearAllPoints()
        f:SetPoint(d.point or "CENTER", UIParent, d.rel or "CENTER", d.x or 0, d.y or 0)
        f:SetScale(d.scale or 1)
        local w = math.max(d.w or 480, 480)   -- v185/v186 room for read progress, A- A+ READ
        if d.font then local path, _, flags = ChatFontNormal:GetFont(); pcall(smf.SetFont, smf, path, d.font, flags or "") end   -- v185 text size
        if d.small then f:SetSize(w, HEAD + (d.font and (d.font + 2) or LINE) + 8) else f:SetSize(w, d.h or 170) end
        f.toggle:SetText(d.small and "+" or "-")
        if f.grip then if d.small then f.grip:Hide() else f.grip:Show() end end
        if f.up then if d.small then f.up:Hide(); f.down:Hide() else f.up:Show(); f.down:Show() end end
        smf:ScrollToBottom()
    end
    function B.save()
        if not f then return end
        local p, _, rp, x, y = f:GetPoint(1)
        local d = db(); if not d then return end
        d.point, d.rel, d.x, d.y = p, rp, x, y
        if not d.small then d.w, d.h = math.floor(f:GetWidth() + 0.5), math.floor(f:GetHeight() + 0.5) end
    end
    local function button(text, w)
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetSize(w, 18); b:SetText(text)
        return b
    end
    function B.make()
        if f then return f end
        f = CreateFrame("Frame", "ZenVCIMsgBox", UIParent, "BackdropTemplate")
        f:SetFrameStrata("MEDIUM"); f:SetFrameLevel(40)
        f:SetClampedToScreen(true); f:SetMovable(true); f:SetResizable(true)
        pcall(function() f:SetResizeBounds(480, HEAD + LINE * 3, 1600, 1000) end)   -- v186 480 wide: room for read progress, A- A+ READ
        f:EnableMouse(true); f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
        f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); B.save() end)
        if f.SetBackdrop then
            f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
            f:SetBackdropColor(0, 0, 0, 0.85); f:SetBackdropBorderColor(0.45, 0.45, 0.45, 1)
        end
        local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOPLEFT", 8, -6); title:SetText((B.tr or tostring)("VCFI messages"))
        -- v186 the "read progress" tick box: quest progress lines read aloud as they come in (the same as saying "progress read")
        pcall(function()
            local cb = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
            cb:SetSize(20, 20); cb:SetPoint("LEFT", title, "RIGHT", 6, 0)
            local cl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            cl:SetPoint("LEFT", cb, "RIGHT", 1, 0); cl:SetText((B.tr or tostring)("read progress"))
            cb:SetScript("OnClick", function(self) if type(ZenVCIExportDB) == "table" then ZenVCIExportDB._progressRead = self:GetChecked() and true or nil end end)
            f.prog = cb
        end)
        f.toggle = button("-", 24); f.toggle:SetPoint("TOPRIGHT", -4, -3)
        f.toggle:SetScript("OnClick", function() local d = db(); B.small(not (d and d.small)) end)
        f.down = button((B.tr or tostring)("DOWN"), 56); f.down:SetPoint("RIGHT", f.toggle, "LEFT", -4, 0)
        f.up = button((B.tr or tostring)("UP"), 44); f.up:SetPoint("RIGHT", f.down, "LEFT", -4, 0)
        f.read = button((B.tr or tostring)("READ"), 52); f.read:SetPoint("RIGHT", f.up, "LEFT", -4, 0)   -- v185 reads the newest message once
        f.aplus = button("A+", 28); f.aplus:SetPoint("RIGHT", f.read, "LEFT", -4, 0)   -- v185 text size
        f.aminus = button("A-", 28); f.aminus:SetPoint("RIGHT", f.aplus, "LEFT", -4, 0)
        f.read:SetScript("OnClick", function() B.read() end)
        f.aplus:SetScript("OnClick", function() B.text(1) end)
        f.aminus:SetScript("OnClick", function() B.text(-1) end)
        smf = CreateFrame("ScrollingMessageFrame", nil, f)
        smf:SetPoint("TOPLEFT", 8, -HEAD); smf:SetPoint("BOTTOMRIGHT", -8, 6)
        smf:SetFontObject(ChatFontNormal); smf:SetJustifyH("LEFT")
        smf:SetFading(false); smf:SetMaxLines(300)
        smf:EnableMouseWheel(true)
        smf:SetScript("OnMouseWheel", function(self, delta) if delta > 0 then self:ScrollUp() else self:ScrollDown() end end)
        f.up:SetScript("OnClick", function() smf:ScrollUp() end)
        f.down:SetScript("OnClick", function() smf:ScrollDown() end)
        f.grip = CreateFrame("Button", nil, f); f.grip:SetSize(16, 16); f.grip:SetPoint("BOTTOMRIGHT", -2, 2)
        f.grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
        f.grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
        f.grip:SetScript("OnMouseDown", function() if not InCombatLockdown() then f:StartSizing("BOTTOMRIGHT") end end)
        f.grip:SetScript("OnMouseUp", function() f:StopMovingOrSizing(); B.save() end)
        f.GetSystemName = function() return (B.tr or tostring)("VCFI messages") end   -- its name in edit layout
        place()
        B.progressSync()   -- v186
        f:Show()
        return f
    end
    function B.add(msg)
        if broken then return false end
        local when = date("%Y-%m-%d %H:%M:%S")
        if not ready then pending[#pending + 1] = { when, msg }; return true end
        smf:AddMessage(msg)
        remember(when, msg)
        note(msg)   -- v185
        return true
    end
    -- "messages up" / "messages down" (user: "only scroll like, 2/3s the size of the length of the window at a time"): two thirds of the lines the box shows
    function B.scroll(dir)
        if not smf then return end
        local _, size = smf:GetFont()
        local shown = math.floor((smf:GetHeight() or 0) / ((tonumber(size) or 14) + 2))
        local n = math.max(1, math.floor(shown * 2 / 3))
        for _ = 1, n do if dir > 0 then smf:ScrollUp() else smf:ScrollDown() end end
    end
    -- v185 A- / A+ ("messages text smaller" / "messages text bigger"): the text size, 10 to 40, remembered
    function B.text(step)
        local d = db(); if not d then return end
        d.font = math.max(10, math.min(40, (d.font or baseFont()) + 2 * step))
        if f then place() end
        return d.font
    end
    -- v185 READ ("messages read"): the newest message, once, in the game's own voice; pressed again it starts over. Never by itself.
    function B.read()
        if #last == 0 or not B.speak then return end
        local t = {}
        for _, m in ipairs(last) do
            local x = tostring(m):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            x = x:gsub("^%s*VCFI?:%s*", "")
            x = x:gsub("^%d+%s+%S+%s+%d+%s*[:\239\188\154]+%s*", "")   -- v212 (user: "3 of 58 ... can be confusing and shouldnt be read"): a MOVE line's position
            t[#t + 1] = x
        end
        B.speak(table.concat(t, " "))
    end
    function B.progressSync() if f and f.prog and type(ZenVCIExportDB) == "table" then f.prog:SetChecked(ZenVCIExportDB._progressRead and true or false) end end   -- v186
    function B.small(on) local d = db(); if d then d.small = on and true or nil end; if f then place() end end
    function B.frame() return f end
    function B.nudge(dx, dy) local d = db(); if not (f and d) then return end; B.save(); d = db(); d.x = (d.x or 0) + dx; d.y = (d.y or 0) + dy; place() end
    function B.size(step) local d = db(); if not d then return 1 end; d.scale = (step == 0) and 1 or math.max(0.5, math.min(3, (d.scale or 1) + 0.1 * step)); if f then place() end; return d.scale end
    function B.snap() return CopyTable(db() or {}) end
    function B.restore(t) if not t or type(ZenVCIExportDB) ~= "table" then return end; ZenVCIExportDB._msgBox = t; if f then place() end end
    local boot = CreateFrame("Frame"); boot:RegisterEvent("PLAYER_LOGIN")
    boot:SetScript("OnEvent", function()
        local ok = pcall(B.make)
        if not ok or not smf then broken = true end
        local list = pending; pending = {}
        ready = true
        for _, p in ipairs(list) do
            if broken then if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(p[2]) end
            else smf:AddMessage(p[2]); remember(p[1], p[2]); note(p[2]) end
        end
    end)
end

-- v186 (2026-11-23, user: quest progress "6 of 10 of yadda yadda" in the VCF messages box, "colors and such too", and read aloud "without having to have vcf
-- helper messages always be on too"): every quest progress line the game shows ("Kobold Candle: 6/10") also goes into the messages box, in the colour picked
-- in the panel (none = the game's own colour for these lines). With "progress read" switched on, each one is read aloud as it comes in; nothing else in the box is.
do
    local pf = CreateFrame("Frame")
    pcall(pf.RegisterEvent, pf, "UI_INFO_MESSAGE")
    pf:SetScript("OnEvent", function(_, _, a, b)
        local msg = type(b) == "string" and b or a
        if type(msg) ~= "string" or not msg:find("%d+/%d+") then return end
        local c = type(ZENVCI_PROGRESS_COLOR) == "string" and ZENVCI_PROGRESS_COLOR:match("^%x%x%x%x%x%x$") or "ffff00"
        pcall(ZenVCIMsg.add, "|cff" .. c .. msg .. "|r")
        if type(ZenVCIExportDB) == "table" and ZenVCIExportDB._progressRead and ZenVCIMsg.queue then pcall(ZenVCIMsg.queue, msg) end
    end)
end
-- v216 (2026-11-25, user: "make the players little triangle arrow thing able to be color picked? or maybe put a highlight color on it? on minimap, on quest log map,
-- and on expanded map?"; "option to make the color pulse like 3x a second?"): a soft glow in the picked colour at the player's arrow: on the minimap (always its
-- centre) and on the world map (the quest log map is the same map), at the player's position. Optional soft pulse (a fade, never a hard flash). Drawing only:
-- the game's own arrow is not touched. What could be drawn is written down (DB._arrowLook).
do
    local AR = {}
    ZenVCIArrow = AR
    local function disc(parent, size)
        local f = CreateFrame("Frame", nil, parent)
        f:SetSize(size, size); f:EnableMouse(false)
        local t = f:CreateTexture(nil, "OVERLAY"); t:SetAllPoints(f); t:SetColorTexture(1, 1, 1, 1)
        local okMask = pcall(function()
            local m = f:CreateMaskTexture(); m:SetAllPoints(t)
            m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            t:AddMaskTexture(m)
        end)
        f.tex = t; f.round = okMask
        return f
    end
    function AR.color()
        local c = type(ZENVCI_ARROW) == "table" and type(ZENVCI_ARROW.color) == "string" and ZENVCI_ARROW.color:match("^%x%x%x%x%x%x$")
        if not c then return nil end
        return tonumber(c:sub(1, 2), 16) / 255, tonumber(c:sub(3, 4), 16) / 255, tonumber(c:sub(5, 6), 16) / 255
    end
    function AR.alpha(now)
        local a = ZENVCI_ARROW
        if not (a and a.pulse) then return 0.45 end
        local hz = math.max(0.2, math.min(3, tonumber(a.hz) or 1.5))   -- never more than 3 a second
        return 0.2 + 0.4 * (0.5 + 0.5 * math.sin(now * 2 * math.pi * hz))   -- a soft fade between 20% and 60%
    end
    -- v218: the highest layer of any marker on the map (the player's arrow is one), looked up at most twice a second
    function AR.topLevel(child)
        local now = GetTime()
        if AR.lvlAt and now - AR.lvlAt < 0.5 and AR.lvlOf == child then return AR.lvl end
        local top = (child.GetFrameLevel and child:GetFrameLevel()) or 1
        pcall(function()
            for _, k in ipairs({ child:GetChildren() }) do
                if k ~= AR.map and not (ZenVCIFacing and k == ZenVCIFacing.map) and k.GetFrameLevel then
                    local l = k:GetFrameLevel() or 0
                    if l > top then top = l end
                end
            end
        end)
        AR.lvl, AR.lvlAt, AR.lvlOf = math.min(top, 9000), now, child
        return AR.lvl
    end
    function AR.tick()
        local r, g, b = AR.color()
        if not r then
            if AR.mini then AR.mini:Hide() end
            if AR.map then AR.map:Hide() end
            return
        end
        local now = GetTime()
        local al = AR.alpha(now)
        -- the minimap: the arrow is always at its centre
        if Minimap and Minimap:IsVisible() then
            local sz = math.max(0.2, math.min(1, tonumber(ZENVCI_ARROW and ZENVCI_ARROW.size) or 1))   -- v249 the glow's size (half = 0.5)
            if not AR.mini then AR.mini = disc(Minimap, 30); AR.mini:SetPoint("CENTER", Minimap, "CENTER", 0, 0); AR.mini:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 5) end
            AR.mini:SetSize(30 * sz, 30 * sz)
            AR.mini.tex:SetVertexColor(r, g, b, al); AR.mini:Show()
        elseif AR.mini then AR.mini:Hide() end
        -- the world map (and the quest log map): at the player's position on the map shown
        local shown = false
        pcall(function()
            local wm = WorldMapFrame
            if not (wm and wm:IsVisible() and wm.GetMapID and C_Map and C_Map.GetPlayerMapPosition) then return end
            local child = wm.ScrollContainer and wm.ScrollContainer.Child
            if not child then return end
            local pos = C_Map.GetPlayerMapPosition(wm:GetMapID(), "player")
            if not pos then return end
            local x, y = pos:GetXY()
            if not x or x <= 0 or y <= 0 then return end
            if not AR.map then AR.map = disc(child, 40) end
            if AR.map:GetParent() ~= child then AR.map:SetParent(child) end
            local sc = (child.GetScale and child:GetScale()) or 1
            local szm = math.max(0.2, math.min(1, tonumber(ZENVCI_ARROW and ZENVCI_ARROW.size) or 1))
            AR.map:SetSize(40 * szm / sc, 40 * szm / sc)
            AR.map:ClearAllPoints(); AR.map:SetPoint("CENTER", child, "TOPLEFT", x * child:GetWidth(), -y * child:GetHeight())
            AR.map:SetFrameLevel(AR.topLevel(child) + 1)   -- v218 above every marker, the player's arrow included
            AR.map.tex:SetVertexColor(r, g, b, al); AR.map:Show(); shown = true
        end)
        if not shown and AR.map then AR.map:Hide() end
        if not AR.looked and type(ZenVCIExportDB) == "table" then
            AR.looked = true
            ZenVCIExportDB._arrowLook = { at = date("%H:%M:%S"), minimap = AR.mini and true or false, round = AR.mini and AR.mini.round or false, pulse = (ZENVCI_ARROW and ZENVCI_ARROW.pulse) and true or false }
        end
    end
    local acc = 0
    local af = CreateFrame("Frame")
    af:SetScript("OnUpdate", function(_, el) acc = acc + (el or 0); if acc < 0.03 then return end; acc = 0; pcall(AR.tick) end)
end
-- v217 (2026-11-25, user: "what I lack is being able to tell which direction I am facing ... animated lines in the direction I am facing"; "make the facing
-- line the color picked thing, and disallow white or yellow"; "can the facing line pulse?"): THE FACING LINE. Short dashes that move outward from the player's
-- arrow the way the player faces, on the minimap (straight up when the minimap turns with the player) and on the world map. Colour only from VCF's fixed list,
-- optional soft pulse (a fade, never more than 3 a second). Hidden where the game gives no facing (dungeons, raids). Drawing only. DB._facingLook records it.
do
    local FL = {}
    ZenVCIFacing = FL
    local LEN = { [0] = 24, [1] = 40, [2] = 58 }
    function FL.color()
        local c = type(ZENVCI_FACING) == "table" and type(ZENVCI_FACING.color) == "string" and ZENVCI_FACING.color:match("^%x%x%x%x%x%x$")
        if not c then return nil end
        return tonumber(c:sub(1, 2), 16) / 255, tonumber(c:sub(3, 4), 16) / 255, tonumber(c:sub(5, 6), 16) / 255
    end
    function FL.alpha(now)
        local a = ZENVCI_FACING
        if not (a and a.pulse) then return 1 end
        local hz = math.max(0.2, math.min(3, tonumber(a.hz) or 1.5))   -- never more than 3 a second
        return 0.45 + 0.55 * (0.5 + 0.5 * math.sin(now * 2 * math.pi * hz))   -- a soft fade, never off
    end
    -- the dashes between start and start + len (u = one minimap pixel), moving outward
    function FL.dashes(now, start, len, u)
        local out, dash, period = {}, 6 * u, 12 * u
        local d = start - period + (now * 20 * u) % period
        while d < start + len do
            local a, b = math.max(d, start), math.min(d + dash, start + len)
            if b > a then out[#out + 1] = { a, b } end
            d = d + period
        end
        return out
    end
    local function holder(parent)
        local f = CreateFrame("Frame", nil, parent); f:SetSize(1, 1); f:EnableMouse(false); f.l = {}
        return f
    end
    local function draw(f, ang, start, len, u, r, g, b, al, now)
        local dx, dy = -math.sin(ang), math.cos(ang)   -- the game's facing: 0 = north, turning left adds
        local ds = FL.dashes(now, start, len, u)
        for k = #f.l + 1, #ds do local ln = f:CreateLine(nil, "OVERLAY"); ln:SetColorTexture(1, 1, 1, 1); f.l[k] = ln end
        for k, ln in ipairs(f.l) do
            local s = ds[k]
            if s then
                ln:SetStartPoint("CENTER", f, dx * s[1], dy * s[1]); ln:SetEndPoint("CENTER", f, dx * s[2], dy * s[2])
                ln:SetThickness(3 * u); ln:SetVertexColor(r, g, b, al); ln:Show()
            else ln:Hide() end
        end
        f:Show()
    end
    function FL.tick()
        local r, g, b = FL.color()
        local face = r and GetPlayerFacing and GetPlayerFacing()
        if not face then
            if FL.mini then FL.mini:Hide() end
            if FL.map then FL.map:Hide() end
            return
        end
        local now = GetTime(); local al = FL.alpha(now)
        local len = LEN[tonumber(ZENVCI_FACING.len) or 1] or LEN[1]
        if Minimap and Minimap:IsVisible() then
            if not FL.mini then FL.mini = holder(Minimap); FL.mini:SetPoint("CENTER", Minimap, "CENTER", 0, 0); FL.mini:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 6) end
            local ang = face
            if GetCVar and GetCVar("rotateMinimap") == "1" then ang = 0 end
            draw(FL.mini, ang, 11, len, 1, r, g, b, al, now)
        elseif FL.mini then FL.mini:Hide() end
        local shown = false
        pcall(function()
            local wm = WorldMapFrame
            if not (wm and wm:IsVisible() and wm.GetMapID and C_Map and C_Map.GetPlayerMapPosition) then return end
            local child = wm.ScrollContainer and wm.ScrollContainer.Child
            if not child then return end
            local pos = C_Map.GetPlayerMapPosition(wm:GetMapID(), "player")
            if not pos then return end
            local x, y = pos:GetXY()
            if not x or x <= 0 or y <= 0 then return end
            if not FL.map then FL.map = holder(child) end
            if FL.map:GetParent() ~= child then FL.map:SetParent(child) end
            local u = 1 / ((child.GetScale and child:GetScale()) or 1)
            FL.map:ClearAllPoints(); FL.map:SetPoint("CENTER", child, "TOPLEFT", x * child:GetWidth(), -y * child:GetHeight())
            FL.map:SetFrameLevel(((ZenVCIArrow and ZenVCIArrow.topLevel) and ZenVCIArrow.topLevel(child) or ((child:GetFrameLevel() or 1) + 50)) + 2)   -- v218 above every marker
            draw(FL.map, face, 16 * u, len * 1.4 * u, u, r, g, b, al, now); shown = true
        end)
        if not shown and FL.map then FL.map:Hide() end
        if not FL.looked and type(ZenVCIExportDB) == "table" then
            FL.looked = true
            ZenVCIExportDB._facingLook = { at = date("%H:%M:%S"), minimap = FL.mini and true or false, rotate = (GetCVar and GetCVar("rotateMinimap")) or "?", pulse = ZENVCI_FACING.pulse and true or false }
        end
    end
    local acc = 0
    local ff = CreateFrame("Frame")
    ff:SetScript("OnUpdate", function(_, el) acc = acc + (el or 0); if acc < 0.03 then return end; acc = 0; pcall(FL.tick) end)
end
-- v204 (2026-11-25, user: "any cue is better than none inre minimap resource"): RESOURCE CUES. The game's soft interact target (the same one that finds the
-- fishing bobber) picks up things you can use in front of you; each new one (an ore vein, a herb, a chest ...) goes into the messages box as "<name> ahead",
-- once per object in two minutes, and is read aloud when that is ticked. Not while fishing (the bobber). Read only: nothing is targeted, clicked or changed.
do
    local RC = { seen = {} }
    ZenVCIRes = RC
    function RC.tick()
        if ZENVCI_RESOURCES == false then return end
        local g = UnitGUID and UnitGUID("softinteract")
        if not g then RC.last = nil return end
        if g == RC.last then return end
        RC.last = g
        if not g:find("^GameObject") then return end
        if type(ZenVCIExportDB) == "table" and ZenVCIExportDB._softOrig ~= nil then return end   -- fishing: the line is out
        local now = GetTime()
        if RC.seen[g] and now - RC.seen[g] < 120 then return end
        RC.seen[g] = now
        local n = UnitName and UnitName("softinteract")
        if type(n) ~= "string" or n == "" then return end
        if type(ZenVCIExportDB) == "table" then
            ZenVCIExportDB._resNames = ZenVCIExportDB._resNames or {}; ZenVCIExportDB._resNames[n] = true   -- v205 for VCF's tick boxes
            local ck = UnitGUID and UnitGUID("player") or "?"   -- v206 and this character's own list
            ZenVCIExportDB._resNamesChar = ZenVCIExportDB._resNamesChar or {}; ZenVCIExportDB._resNamesChar[ck] = ZenVCIExportDB._resNamesChar[ck] or {}; ZenVCIExportDB._resNamesChar[ck][n] = true
        end
        local off = ZENVCI_RESOURCES_OFF
        if ZENVCI_RESOURCES_PERCHAR then off = type(ZENVCI_RESOURCES_OFFC) == "table" and ZENVCI_RESOURCES_OFFC[UnitGUID and UnitGUID("player") or ""] or nil end   -- v206 each character's own
        if type(off) == "table" and off[n:lower()] then return end   -- v205 unticked by the player
        local line = n .. " ahead"
        if ZenVCIMsg.tr then line = ZenVCIMsg.tr(line) or line end
        if type(ZenVCIExportDB) == "table" then ZenVCIExportDB._resLook = { at = date("%H:%M:%S"), guid = g:match("^(GameObject%-%d+%-%d+%-%d+%-%d+%-%d+)") or g, name = n } end   -- for checking it works
        pcall(ZenVCIMsg.add, "|cff2ee6d6" .. line .. "|r")
        if ZENVCI_RESOURCES_READ and ZenVCIMsg.queue then pcall(ZenVCIMsg.queue, line) end
        RC.play(type(ZENVCI_RESSOUNDS) == "table" and ZENVCI_RESSOUNDS[n:lower()])   -- v207 its sound
    end
    -- v207 (2026-11-25, user: "a sound per type"; "choice is king"): one of the game's own sounds (by its name in the game's sound list), or a sound file VCF
    -- put in this add-on's "sounds" folder (a Windows sound or the player's own)
    function RC.play(token)
        if type(token) ~= "string" or token == "" then return end
        pcall(function()
            local file = token:match("^file:([%w_%-]+%.mp3)$")
            -- v211 (2026-11-25, user: "please do be careful of the volume"): on the game's Sound Effects channel, so the player's own effects volume sets it
            if file then PlaySoundFile("Interface\\AddOns\\ZenVCIExport\\sounds\\" .. file, "SFX") return end
            local fid = tonumber(token:match("^fid:(%d+)$"))   -- v214 a game sound file by its number (the murloc call)
            if fid then PlaySoundFile(fid, "SFX") return end
            local id = SOUNDKIT and SOUNDKIT[token]
            if id then PlaySound(id, "SFX")
            elseif ZenVCIMsg and ZenVCIMsg.add then pcall(ZenVCIMsg.add, "This game has no sound called " .. token .. ". Choose another in the Control Panel.") end   -- v211 never silent
        end)
    end
    -- the sound picked last in VCF, played once after the reload so it can be heard in the game (once per pick)
    local tryF = CreateFrame("Frame"); pcall(tryF.RegisterEvent, tryF, "PLAYER_ENTERING_WORLD")
    tryF:SetScript("OnEvent", function()
        local t = ZENVCI_RESSOUND_TRY
        if type(t) ~= "string" or type(ZenVCIExportDB) ~= "table" or ZenVCIExportDB._resSoundTried == t then return end
        ZenVCIExportDB._resSoundTried = t
        local tok = t:match("^(.-)|")
        if C_Timer and C_Timer.After then C_Timer.After(4, function() RC.play(tok) end) else RC.play(tok) end
    end)
    local acc = 0
    local rf = CreateFrame("Frame")
    rf:SetScript("OnUpdate", function(_, el) acc = acc + (el or 0); if acc < 0.25 then return end; acc = 0; pcall(RC.tick) end)
end
-- v187 (2026-11-23, user: "do the non risky changes"): camera up / lower camera use ONE key each way. One press tilts 1.2 seconds; each further press adds 1.2
-- seconds to the time left (camera 2 = 2 presses = 2.4 s, camera 3 = 4 presses = 4.8 s, exactly as before), so the camera never stops early.
-- v230 cleared: investigation records nothing writes any more (2026-11-24), removed from the saved data at login
do
    local cf = CreateFrame("Frame"); pcall(cf.RegisterEvent, cf, "PLAYER_LOGIN")
    cf:SetScript("OnEvent", function()
        if type(ZenVCIExportDB) == "table" then
            for _, k in ipairs({ "_charLook", "_charLookOut", "_charModeLook", "_arrowMapLook", "_soundPreview" }) do ZenVCIExportDB[k] = nil end
        end
    end)
end
ZenVCICam = {}
do
    local untilAt = { up = 0, down = 0 }
    function ZenVCICam.step(dir)
        local now = GetTime()
        if untilAt[dir] > now then untilAt[dir] = untilAt[dir] + 1.2; return end
        untilAt[dir] = now + 1.2
        local stop = dir == "up" and MoveViewUpStop or MoveViewDownStop
        pcall(dir == "up" and MoveViewUpStart or MoveViewDownStart, 0.1)
        local function check()
            local left = untilAt[dir] - GetTime()
            if left > 0.02 then C_Timer.After(left, check) else untilAt[dir] = 0; pcall(stop) end
        end
        C_Timer.After(1.2, check)
    end
end
-- ------------------------------------------------------------------------------------------------------------------
-- Ranks. The game casts the rank that is on the button. Default: the HIGHEST rank you know. Per character and per spell
-- you can ask for lower ranks too:  /zenvci ranks   and   /zenvci rank Moonfire 1 max
-- ------------------------------------------------------------------------------------------------------------------
-- v182 (2026-11-23, user: "CHARACTERS ARE SUPPOSED TO BE IN THERE BY ID NUMBER NOT JUST NAME"): everything kept per character is filed under the
-- character's own game ID, never name and realm (the game once gave an empty realm and Zenaxa got a second save). Name-realm only if the game gives no ID.
-- what an older helper filed under this character's name-realm is carried over to the ID, once; nothing is deleted
local function carryToId()
    pcall(function()
        local id = UnitGUID and UnitGUID("player"); if not id then return end
        local name = UnitName("player") or "?"
        local olds = { name .. "-" .. (GetRealmName and GetRealmName() or "") }
        for k, v in pairs(ZenVCIExportDB) do   -- the realm this ID was last saved under, and the empty-realm key
            if type(v) == "table" and v.guid == id and type(k) == "string" and k ~= id then olds[#olds + 1] = k end
        end
        olds[#olds + 1] = name .. "-"
        for _, t in ipairs({ "_prefs", "_hiddenResult", "_placed", "_extra", "_noask", "_barkeys" }) do
            local tbl = ZenVCIExportDB[t]
            if type(tbl) == "table" and tbl[id] == nil then
                for _, k in ipairs(olds) do if tbl[k] ~= nil then tbl[id] = tbl[k]; break end end
            end
        end
    end)
end
local carried = false
local function charKey()
    local id = UnitGUID and UnitGUID("player")
    if id and not carried then carried = true; carryToId() end   -- the first time the ID is known, before anything is read under it
    return id or ((UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or ""))
end
local petBarRows   -- v41 filled in further down; DECLARED HERE so the export code above it can see it (declared later, it was a different, empty variable and the pet bar always came out empty)

local function rankOf(id)
    local ok, sub = pcall(function() return C_Spell and C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(id) end)
    if ok and sub then
        local n = sub:match("(%d+)")
        if n then return tonumber(n) end
    end
    return nil
end

-- every castable spell you know, all ranks: name -> { best = id of the highest rank, ranks = { {rank=, id=}, ... } }
-- v55 the spell numbers (every rank) of the profession abilities that are CAST: Fishing, Cooking, Basic Campfire, First Aid, Smelting, Find Minerals, Find Herbs,
-- Disenchant and the crafting windows. Gathering by Interact (Mining a node, Skinning, Herbalism) is not here: VCF presses the Interact key for those.
local PROFESSION_SPELLS = {
    7620, 7731, 7732, 18248,             -- Fishing
    2550, 3102, 3413, 18260, 818,        -- Cooking, Basic Campfire
    3273, 3274, 7924, 10846,             -- First Aid
    2656, 2580, 2383, 13262,             -- Smelting, Find Minerals, Find Herbs, Disenchant
    2259, 3101, 3464, 11611,             -- Alchemy
    2018, 3100, 3538, 9785,              -- Blacksmithing
    7411, 7412, 7413, 13920,             -- Enchanting
    4036, 4037, 4038, 12656,             -- Engineering
    2108, 3104, 3811, 10662,             -- Leatherworking
    3908, 3909, 3910, 12180,             -- Tailoring
}

local function knownSpells()
    local out = {}
    pcall(function()
        local bank = Enum.SpellBookSpellBank.Player
        for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
            if info then
                for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                    local item = C_SpellBook.GetSpellBookItemInfo(i, bank)
                    local passive = C_SpellBook.IsSpellBookItemPassive and C_SpellBook.IsSpellBookItemPassive(i, bank)
                    local lowRank = C_SpellBook.IsSpellBookItemLowRank and C_SpellBook.IsSpellBookItemLowRank(i, bank)
                    if item and item.spellID and item.name and not passive and not item.isOffSpec
                       and (item.itemType == nil or item.itemType == Enum.SpellBookItemType.Spell) then
                        local e = out[item.name]
                        if not e then e = { best = 0, ranks = {} } out[item.name] = e end
                        local dup = false
                        for _, r in ipairs(e.ranks) do if r.id == item.spellID then dup = true end end
                        if not dup then e.ranks[#e.ranks + 1] = { rank = rankOf(item.spellID), id = item.spellID, low = lowRank and true or false } end
                        if not lowRank and item.spellID > e.best then e.best = item.spellID end
                    end
                end
            end
        end
    end)
    -- v55 (2026-11-05, ALPHA TESTING) profession abilities that are cast, not "Interact" (Fishing, Cooking, First Aid, Basic Campfire, Smelting, the crafting windows ...).
    -- They are not in the spellbook list the game gives an add-on (the beta save showed Fishing 7731, Cooking 3102, First Aid 3274 on controller pages with no key),
    -- so they are found by their spell numbers: the game says which ones this character knows. Then /zenvci bars can offer them a bar slot with a key like any spell.
    pcall(function()
        for _, id in ipairs(PROFESSION_SPELLS) do
            local known = (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id))
            local name = known and ((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and (GetSpellInfo(id))))
            if name and name ~= "" then
                local e = out[name]
                if not e then e = { best = 0, ranks = {}, profession = true } out[name] = e end
                local dup = false
                for _, r in ipairs(e.ranks) do if r.id == id then dup = true end end
                if not dup then e.ranks[#e.ranks + 1] = { rank = rankOf(id), id = id, low = false } end
                if id > e.best then e.best = id end
            end
        end
    end)
    for _, e in pairs(out) do   -- if nothing was flagged as the top rank, take the highest id
        if e.best == 0 then for _, r in ipairs(e.ranks) do if r.id > e.best then e.best = r.id end end end
        table.sort(e.ranks, function(x, y) return (x.rank or 99) < (y.rank or 99) end)
    end
    return out
end

local function bestRanks()
    local b = {}
    for n, e in pairs(knownSpells()) do b[n] = e.best end
    return b
end

local function getPref(spellName)
    local p = ZenVCIExportDB._prefs and ZenVCIExportDB._prefs[charKey()]
    return (p and p[spellName]) or { "max" }
end



-- ------------------------------------------------------------------------------------------------------------------
-- Hidden command buttons (v15). Typing a slash command through the chat box opens the box (the "Say:" box in controller
-- mode). A hidden secure button runs the slash command itself and a key is bound to that button, so nothing opens.
-- The list comes from ZenVCICommands.lua (written by the voice commander): ZENVCI_BUTTONS = { {id=, text=, key=}, ... }
-- ------------------------------------------------------------------------------------------------------------------
-- v30 buttons only ONE character gets (its spells, pet spells, items) come from ZENVCI_CHAR_BUTTONS[name]; the player gets those plus the shared list.
-- Only one character is ever in the game, so two characters may use the same key. Without ZENVCI_CHAR_BUTTONS this is exactly the old shared list.
local effCache
local function effectiveButtons()
    local name = UnitName and UnitName("player") or nil
    if effCache and effCache.name == name then return effCache.list end
    local list = {}
    local gid = UnitGUID and UnitGUID("player") or nil
    -- v113 (2026-11-10 KEY CLEANUP): a shared command this character freed is not bound for it, so its key can serve this character's own commands
    local skip = ZENVCI_CHAR_SKIP and ((gid and ZENVCI_CHAR_SKIP[gid]) or (name and ZENVCI_CHAR_SKIP[name]))
    for _, b in ipairs(ZENVCI_BUTTONS or {}) do if not (skip and b.text and skip[b.text]) then list[#list + 1] = b end end
    local mine = ZENVCI_CHAR_BUTTONS and ((gid and ZENVCI_CHAR_BUTTONS[gid]) or (name and ZENVCI_CHAR_BUTTONS[name]))
    if mine then for _, b in ipairs(mine) do list[#list + 1] = b end end
    if name and name ~= "Unknown" then effCache = { name = name, list = list } end
    return list
end
local BTN_PREFIX = "ZenVCIBtn_"
local function clickAction(id) return "CLICK " .. BTN_PREFIX .. id .. ":LeftButton" end
-- v43 the game action a "/zvibind ACTION" entry binds its key to, or nil for an ordinary hidden button
local function bindAction(b) return b and b.text and b.text:match("^/zvibind%s+([%w_]+)%s*$") end

-- what the game says about each button right now, for the voice commander to read: is its key really bound to it?
local function buttonStatus()
    local out = {}
    for _, b in ipairs(effectiveButtons()) do
        if b.id and b.text then
            local bound = false
            if b.key and b.key ~= "" and GetBindingAction then bound = (GetBindingAction(b.key, true) == (bindAction(b) or clickAction(b.id))) end
            out[#out + 1] = { b.id, b.text, b.key or "", bound and "yes" or "no" }
        end
    end
    return out
end

local function collect()
    local db = {}
    db.name = UnitName("player")
    db.keyDownSetting = GetCVar and tostring(GetCVar("ActionButtonUseKeyDown")) or "?"   -- v44 evidence: on = secure buttons run on key down
    db.realm = GetRealmName and GetRealmName() or ""
    local _, class = UnitClass("player")
    db.class = class
    local _, race = UnitRace("player")
    db.race = race
    db.exportedAt = date("%Y-%m-%d %H:%M")
    db.guid = (UnitGUID and UnitGUID("player")) or ""   -- unique per character, never reused, even when a name is
    db.addonVersion = VERSION
    db.build = select(1, GetBuildInfo())

    -- spellbook: every spell this character really knows (old and new client APIs, whichever exists)
    db.spells = {}
    -- v52: which section (spellbook tab) of the game's own spellbook each spell sits in, so the voice commander groups them the way the game does
    db.spellSections = {}
    local seen = {}
    local sectionOf = {}
    -- v54 READ ONLY: the spells the game itself marks PASSIVE (always on, nothing to press). VCF gives them no key. Asked of the game for every
    -- spellbook entry, in both ways a client may offer; one failed question never stops the list.
    db.passives = {}
    local passiveSeen = {}
    local function markPassive(n, isPassive)
        if n and n ~= "" and isPassive and not passiveSeen[n] then
            passiveSeen[n] = true
            db.passives[#db.passives + 1] = n
        end
    end
    local function add(n, section)
        if n and n ~= "" and not seen[n] then
            seen[n] = true
            db.spells[#db.spells + 1] = n
        end
        if n and n ~= "" and section and section ~= "" and not sectionOf[n] then
            sectionOf[n] = section
            db.spellSections[#db.spellSections + 1] = { n, section }
        end
    end
    pcall(function()
        if GetNumSpellTabs and GetSpellTabInfo and (GetSpellBookItemName or GetSpellName) then
            for tab = 1, GetNumSpellTabs() do
                local tabName, _, offset, count = GetSpellTabInfo(tab)
                for i = offset + 1, offset + count do
                    local n
                    if GetSpellBookItemName then n = GetSpellBookItemName(i, "spell") else n = GetSpellName(i, "spell") end
                    add(n, tabName)
                    pcall(function() if IsPassiveSpell then markPassive(n, IsPassiveSpell(i, "spell")) end end)
                end
            end
        end
    end)
    pcall(function()
        if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
            for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
                local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
                if info then
                    for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                        local item = C_SpellBook.GetSpellBookItemInfo(i, Enum.SpellBookSpellBank.Player)
                        add(item and item.name, info.name)
                        pcall(function()
                            if item and C_SpellBook.IsSpellBookItemPassive then markPassive(item.name, C_SpellBook.IsSpellBookItemPassive(i, Enum.SpellBookSpellBank.Player)) end
                        end)
                        pcall(function() if item and item.isPassive ~= nil then markPassive(item.name, item.isPassive) end end)
                    end
                end
            end
        end
    end)
    -- v52 READ ONLY: the talents this character has learned (any rank), so spells that come from a talent can sit in their own Talents section
    db.talents = {}
    pcall(function()
        if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
            for t = 1, (GetNumTalentTabs() or 0) do
                for i = 1, (GetNumTalents(t) or 0) do
                    local name, _, _, _, rank = GetTalentInfo(t, i)
                    if name and name ~= "" and (tonumber(rank) or 0) > 0 then db.talents[#db.talents + 1] = name end
                end
            end
        end
    end)

    -- v22 pet abilities (a hunter pet's Growl or Dust Cloud, a warlock pet's Firebolt or Torment) are in the PET spellbook, and
    -- that book only has anything in it while the pet is out. Every one seen is remembered for this character (by its own
    -- game ID), so a save made while the pet is away still lists them.
    pcall(function()
        ZenVCIExportDB._pets = ZenVCIExportDB._pets or {}
        local pk = (UnitGUID and UnitGUID("player")) or charKey()
        local mem = ZenVCIExportDB._pets[pk]
        if type(mem) ~= "table" then mem = {}; ZenVCIExportDB._pets[pk] = mem end
        pcall(function()
            local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
            local count = 0
            if C_SpellBook and C_SpellBook.HasPetSpells then count = C_SpellBook.HasPetSpells() or 0
            elseif HasPetSpells then count = HasPetSpells() or 0 end
            for i = 1, count do
                local name, isSpell, passive
                if C_SpellBook and C_SpellBook.GetSpellBookItemInfo and bank then
                    local item = C_SpellBook.GetSpellBookItemInfo(i, bank)
                    if item then
                        name = item.name
                        isSpell = (item.itemType == nil or item.itemType == Enum.SpellBookItemType.Spell)   -- not Attack / Follow / Stay
                    end
                    passive = C_SpellBook.IsSpellBookItemPassive and C_SpellBook.IsSpellBookItemPassive(i, bank)
                elseif GetSpellBookItemName then
                    name = GetSpellBookItemName(i, "pet"); isSpell = true
                    passive = IsPassiveSpell and IsPassiveSpell(i, "pet")
                end
                if name and name ~= "" and isSpell and not passive then mem[name] = true end
            end
        end)
        -- second way: the pet's own action bar (the row of buttons that appears when the pet is out). Its abilities are listed
        -- there whichever spellbook functions this client has. A "token" is a command (Attack, Follow, Stay), not an ability.
        pcall(function()
            if GetPetActionInfo then
                for i = 1, (NUM_PET_ACTION_SLOTS or 10) do
                    local name, _, isToken, _, _, _, spellID = GetPetActionInfo(i)
                    if spellID and spellID ~= 0 and C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(spellID) or name end
                    if name and name ~= "" and not isToken then mem[name] = true end
                end
            end
        end)
        -- what the game says about pets right now, so a miss can be understood from the saved file
        local dbgp = {}
        local function d(s) dbgp[#dbgp + 1] = s end
        pcall(function() d("pet out: " .. tostring(UnitExists and UnitExists("pet")) .. " name: " .. tostring(UnitName and UnitName("pet"))) end)
        pcall(function()
            local n, tok = nil, nil
            if C_SpellBook and C_SpellBook.HasPetSpells then n, tok = C_SpellBook.HasPetSpells() end
            d("C_SpellBook.HasPetSpells: " .. type(C_SpellBook and C_SpellBook.HasPetSpells) .. " -> " .. tostring(n) .. " " .. tostring(tok))
        end)
        pcall(function() d("global HasPetSpells: " .. type(HasPetSpells) .. " -> " .. tostring(HasPetSpells and HasPetSpells())) end)
        pcall(function()
            local keys = {}
            for k, v in pairs(Enum.SpellBookSpellBank) do keys[#keys + 1] = tostring(k) .. "=" .. tostring(v) end
            table.sort(keys); d("SpellBookSpellBank: " .. table.concat(keys, ", "))
        end)
        pcall(function()
            d("GetPetActionInfo: " .. type(GetPetActionInfo))
            for i = 1, (NUM_PET_ACTION_SLOTS or 10) do
                local name, _, isToken, _, _, _, spellID = GetPetActionInfo(i)
                if name then d("  pet bar " .. i .. ": " .. tostring(name) .. " token=" .. tostring(isToken) .. " spell=" .. tostring(spellID)) end
            end
        end)
        db.petDebug = dbgp
        local list = {}
        for nm in pairs(mem) do list[#list + 1] = nm end
        table.sort(list)
        for _, nm in ipairs(list) do add(nm) end
        db.petSpells = list   -- the pet ones, so the voice commander can file them under Pet
    end)

    -- fallback 3: walk numbered spell slots with the plain spell API (works on most older-style clients)
    if #db.spells == 0 then
        pcall(function()
            for i = 1, 1500 do
                local n
                if GetSpellBookItemName then n = GetSpellBookItemName(i, "spell") end
                if not n and GetSpellName then n = GetSpellName(i, "spell") end
                if not n and C_SpellBook and C_SpellBook.GetSpellBookItemName then n = C_SpellBook.GetSpellBookItemName(i, Enum.SpellBookSpellBank.Player) end
                if not n then break end
                add(n)
            end
        end)
    end
    -- which spell functions this client really has, so we can tell what to use if the list is still empty
    db.apis = {}
    for _, k in ipairs({"GetNumSpellTabs","GetSpellTabInfo","GetSpellBookItemName","GetSpellName","GetSpellInfo","IsSpellKnown"}) do
        db.apis[#db.apis + 1] = k .. "=" .. tostring(_G[k] ~= nil)
    end
    if C_SpellBook then
        for k in pairs(C_SpellBook) do
            if type(k) == "string" and k:find("SpellBook") then db.apis[#db.apis + 1] = "C_SpellBook." .. k end
        end
    end
    -- action bars: which spell (or item or macro) sits on which button, and the key that presses it.
    -- Two ways, because clients number their bars differently: (A) read the on-screen button frames, which know their own
    -- slot and key; (B) scan every slot and use the standard binding names for the ones we recognise.
    db.actions = {}
    db.actionDebug = {}
    local function dbg(s) if #db.actionDebug < 90 then db.actionDebug[#db.actionDebug + 1] = s end end
    local function nameOf(kind, id)
        local name
        if not id or id == 0 then return nil end
        if kind == "spell" and id then
            if C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(id) end
            if not name and GetSpellInfo then name = GetSpellInfo(id) end
        elseif kind == "item" and id then
            if C_Item and C_Item.GetItemNameByID then name = C_Item.GetItemNameByID(id) end
            if not name and GetItemInfo then name = GetItemInfo(id) end
        elseif kind == "macro" and id then
            name = GetMacroInfo and GetMacroInfo(id)
        end
        return name
    end
    local seenAction = {}
    local rawActions = {}
    local function record(name, kind, k1, k2, id)
        if name and k1 then rawActions[#rawActions + 1] = { name = name, kind = kind, k1 = k1, k2 = k2, id = id } end
    end
    pcall(function()
        -- (A) button frames
        local bars = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton",
                       "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button", "MultiBar8Button" }
        local framesFound, occupied = 0, 0
        for _, prefix in ipairs(bars) do
            for n = 1, 12 do
                local f = _G[prefix .. n]
                if f then
                    framesFound = framesFound + 1
                    local action = f.action or (f.GetAttribute and f:GetAttribute("action"))
                    if action then
                        local kind, id = GetActionInfo(action)
                        if kind then
                            occupied = occupied + 1
                            local cmd = f.commandName or f.buttonType
                            local k1, k2
                            if f.commandName then k1, k2 = GetBindingKey(f.commandName) end
                            if not k1 and f.buttonType then k1, k2 = GetBindingKey(f.buttonType .. n) end
                            dbg("frame " .. prefix .. n .. " action=" .. tostring(action) .. " " .. tostring(kind) .. ":" .. tostring(id) .. " cmd=" .. tostring(cmd) .. " key=" .. tostring(k1))
                            record(nameOf(kind, id), kind, k1, k2, id)
                        end
                    end
                end
            end
        end
        dbg("frames found=" .. framesFound .. " occupied=" .. occupied)
        -- (B) every slot
        local occupiedSlots = 0
        local ranges = {}
        for slot = 1, 400 do
          pcall(function()
            local kind, id = GetActionInfo(slot)
            if kind then
                occupiedSlots = occupiedSlots + 1
                local rk = math.floor((slot - 1) / 12) * 12 + 1
                ranges[rk] = (ranges[rk] or 0) + 1
                local cmd
                if slot <= 12 then cmd = "ACTIONBUTTON" .. slot
                elseif slot >= 25 and slot <= 36 then cmd = "MULTIACTIONBAR3BUTTON" .. (slot - 24)
                elseif slot >= 37 and slot <= 48 then cmd = "MULTIACTIONBAR4BUTTON" .. (slot - 36)
                elseif slot >= 49 and slot <= 60 then cmd = "MULTIACTIONBAR2BUTTON" .. (slot - 48)
                elseif slot >= 61 and slot <= 72 then cmd = "MULTIACTIONBAR1BUTTON" .. (slot - 60)
                elseif slot >= 145 and slot <= 156 then cmd = "MULTIACTIONBAR5BUTTON" .. (slot - 144)
                elseif slot >= 157 and slot <= 168 then cmd = "MULTIACTIONBAR6BUTTON" .. (slot - 156)
                elseif slot >= 169 and slot <= 180 then cmd = "MULTIACTIONBAR7BUTTON" .. (slot - 168) end
                local k1, k2
                if cmd then k1, k2 = GetBindingKey(cmd) end
                dbg("slot " .. slot .. " " .. tostring(kind) .. ":" .. tostring(id) .. " " .. tostring(nameOf(kind, id)) .. " cmd=" .. tostring(cmd) .. " key=" .. tostring(k1))
                record(nameOf(kind, id), kind, k1, k2, id)
            end
          end)
        end
        dbg("occupied slots 1-400 = " .. occupiedSlots)
        local keys = {}
        for k in pairs(ranges) do keys[#keys + 1] = k end
        table.sort(keys)
        for _, k in ipairs(keys) do dbg("slots " .. k .. "-" .. (k + 11) .. " have " .. ranges[k] .. " filled") end
    end)
    -- Name them. A spell with several ranks on keyed buttons: the highest keeps the plain name ("Moonfire"), a lower rank
    -- becomes "Moonfire 1" so the voice commander can tell them apart. A lone lower rank keeps the plain name.
    pcall(function()
        local best = bestRanks()
        local bestOnBar = {}
        for _, r in ipairs(rawActions) do
            if r.kind == "spell" and best[r.name] == r.id then bestOnBar[r.name] = true end
        end
        for _, r in ipairs(rawActions) do
            local name = r.name
            if r.kind == "spell" and best[name] and r.id ~= best[name] and bestOnBar[name] then
                local rk = rankOf(r.id)
                if rk then name = name .. " " .. rk end
            end
            local sig = name .. "|" .. tostring(r.k1)
            if not seenAction[sig] then
                seenAction[sig] = true
                db.actions[#db.actions + 1] = { name, r.kind, r.k1, r.k2 }
            end
        end
    end)
    -- v199 the dedicated slots: for each kind switched on, its slot's key and what is in it ("ok", "empty", "wrong")
    db.dedicated = {}
    pcall(function()
        for _, d in ipairs(ZenVCIDed) do
            local frame = ZenVCIDed.home(d)
            local f = frame and _G[frame]
            local key = f and f.commandName and GetBindingKey and GetBindingKey(f.commandName)
            if frame then db.dedicated[d.kind] = { frame, key or "", ZenVCIDed.state(d, frame) } end
        end
    end)
    if #db.actions == 0 then   -- the naming step failed: fall back to the plain names so nothing is lost
        for _, r in ipairs(rawActions) do db.actions[#db.actions + 1] = { r.name, r.kind, r.k1, r.k2 } end
    end
    -- the controller: is it on, which one, and what the game says about it (so controller schemes can be understood)
    db.gamepad = {}
    pcall(function()
        if C_GamePad then
            local function add(label, fn, ...) local ok, v = pcall(fn, ...) db.gamepad[#db.gamepad + 1] = label .. "=" .. tostring(ok and v or "n/a") end
            if C_GamePad.IsEnabled then add("enabled", C_GamePad.IsEnabled) end
            if C_GamePad.GetActiveDeviceID then add("activeDevice", C_GamePad.GetActiveDeviceID) end
            if C_GamePad.GetDeviceIDs then
                local ok, ids = pcall(C_GamePad.GetDeviceIDs)
                if ok and ids then for _, id in ipairs(ids) do db.gamepad[#db.gamepad + 1] = "device " .. tostring(id) end end
            end
        end
        if GetCVar then
            for _, cv in ipairs({"GamePadEnable", "GamePadEmulateShift", "GamePadEmulateCtrl", "GamePadEmulateAlt", "GamePadCursorLeftClick", "GamePadCursorRightClick", "GamePadTurnWithCamera"}) do
                local ok, v = pcall(GetCVar, cv)
                if ok and v then db.gamepad[#db.gamepad + 1] = cv .. "=" .. tostring(v) end
            end
        end
    end)
    -- controller bindings: ask the game what every controller button (alone and with the trigger/shoulder held) does.
    -- GetBindingByKey answers for one specific key name, so we try them all.
    db.padBindings = {}
    pcall(function()
        local buttons = { "PADDUP", "PADDDOWN", "PADDLEFT", "PADDRIGHT", "PAD1", "PAD2", "PAD3", "PAD4", "PAD5", "PAD6",
                          "PADLSTICK", "PADRSTICK", "PADLSHOULDER", "PADRSHOULDER", "PADLTRIGGER", "PADRTRIGGER",
                          "PADFORWARD", "PADBACK", "PADSYSTEM", "PADSOCIAL",
                          "PADLSTICKUP", "PADLSTICKDOWN", "PADLSTICKLEFT", "PADLSTICKRIGHT",
                          "PADRSTICKUP", "PADRSTICKDOWN", "PADRSTICKLEFT", "PADRSTICKRIGHT" }
        local mods = { "", "PADLTRIGGER-", "PADRTRIGGER-", "PADLTRIGGER-PADRTRIGGER-", "PADLSHOULDER-", "PADRSHOULDER-",
                       "PADLSHOULDER-PADRSHOULDER-", "PADLTRIGGER-PADLSHOULDER-", "PADRTRIGGER-PADRSHOULDER-" }
        for _, m in ipairs(mods) do
            for _, b in ipairs(buttons) do
                local key = m .. b
                if m == "" or (b ~= "PADLTRIGGER" and b ~= "PADRTRIGGER" and b ~= "PADLSHOULDER" and b ~= "PADRSHOULDER") then
                    local ok, cmd = pcall(GetBindingByKey, key)
                    if ok and cmd then db.padBindings[#db.padBindings + 1] = { key, cmd } end
                end
            end
        end
        -- what the game's controller API offers, so a next version can use it
        db.gamepadApi = {}
        if C_GamePad then
            for k, v in pairs(C_GamePad) do
                if type(v) == "function" then db.gamepadApi[#db.gamepadApi + 1] = k end
            end
            table.sort(db.gamepadApi)
        end
    end)
    -- v24 abilities that sit on a bar but are NOT in the spellbook list (profession abilities such as Fishing): what the game says about each,
    -- so it can be understood why casting one by name does not work when its bar button does. Only reads; nothing is changed.
    db.probe = {}
    pcall(function()
        local function pr(s) if #db.probe < 60 then db.probe[#db.probe + 1] = s end end
        local done = {}
        for slot = 1, 400 do
            local ok, kind, id = pcall(GetActionInfo, slot)
            if ok and kind == "spell" and id and id ~= 0 and not done[id] then
                done[id] = true
                local name
                if C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(id) end
                if not name and GetSpellInfo then name = GetSpellInfo(id) end
                if name and not seen[name] then
                    local line = "slot " .. slot .. " spell:" .. id .. " " .. tostring(name)
                    pcall(function() line = line .. " | IsSpellKnown=" .. tostring(IsSpellKnown and IsSpellKnown(id)) end)
                    pcall(function() line = line .. " | IsPlayerSpell=" .. tostring(IsPlayerSpell and IsPlayerSpell(id)) end)
                    pcall(function() local u = IsUsableSpell and IsUsableSpell(id); line = line .. " | usable=" .. tostring(u) end)
                    pcall(function() local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(name); line = line .. " | name->spellID=" .. tostring(info and info.spellID) end)
                    pcall(function() local _, _, _, _, _, _, sid = GetSpellInfo(name); line = line .. " | GetSpellInfo(name)->spellID=" .. tostring(sid) end)
                    pcall(function() line = line .. " | mainHandItem=" .. tostring(GetInventoryItemID and GetInventoryItemID("player", 16)) end)
                    pr(line)
                end
            end
        end
    end)
    -- v55 READ ONLY (ALPHA TESTING): the cast profession abilities this character knows (from PROFESSION_SPELLS), so VCF can group them;
    -- plus what the game says about its professions and every spellbook line (camp abilities: how the game offers them is not known yet, this is to find out)
    db.professionSpells = {}
    db.professions = {}
    db.skillLines = {}
    pcall(function()
        local seenP = {}
        for _, id in ipairs(PROFESSION_SPELLS) do
            local known = (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id))
            local name = known and ((C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)) or (GetSpellInfo and (GetSpellInfo(id))))
            if name and name ~= "" and not seenP[name] then seenP[name] = true; db.professionSpells[#db.professionSpells + 1] = { name, id } end
        end
    end)
    pcall(function()
        if GetProfessions and GetProfessionInfo then
            for _, idx in ipairs({ GetProfessions() }) do
                if idx then
                    local name, _, rank, maxRank, numSpells, spellOffset, skillLine = GetProfessionInfo(idx)
                    db.professions[#db.professions + 1] = { tostring(name), tostring(rank), tostring(maxRank), tostring(numSpells), tostring(spellOffset), tostring(skillLine) }
                end
            end
        end
    end)
    pcall(function()
        if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
            for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
                local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
                if info then
                    local names = {}
                    for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                        local item = C_SpellBook.GetSpellBookItemInfo(i, Enum.SpellBookSpellBank.Player)
                        if item and item.name then names[#names + 1] = item.name .. (item.isOffSpec and " (off)" or "") end
                    end
                    db.skillLines[#db.skillLines + 1] = { tostring(info.name), tostring(info.numSpellBookItems), tostring(info.offSpecID or ""), table.concat(names, ", ") }
                end
            end
        end
    end)
    -- v56 READ ONLY (2026-11-05, RENAME AN ITEM): every item this character carries that can be USED or WORN (bags and what is equipped), so the player can give it
    -- their own words in VCF. Each entry: name, "equip" or "use", "worn" when it is equipped now. Junk (grey) and quest items are left out. Nothing is changed.
    db.bagItems = {}
    pcall(function()
        local seenI = {}
        local function consider(id, link, quality, worn)
            if not id or seenI[id] then return end
            local name
            pcall(function() name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and (GetItemInfo(id))) end)
            if (not name or name == "") and link then name = link:match("%[(.-)%]") end
            if not name or name == "" then return end
            local classID
            pcall(function() local _, _, _, _, _, c = GetItemInfoInstant(id); classID = c end)
            local isQuest = classID == 12   -- v194 a quest item is listed when it can be worn or used (a disguise, a torch)
            local equip = false
            pcall(function() equip = (C_Item and C_Item.IsEquippableItem and C_Item.IsEquippableItem(id)) or (IsEquippableItem and IsEquippableItem(id)) or false end)
            local use
            pcall(function() if C_Item and C_Item.GetItemSpell then use = (C_Item.GetItemSpell(id)) elseif GetItemSpell then use = (GetItemSpell(id)) end end)
            local kind = equip and "equip" or (use and "use" or nil)
            if not kind then return end
            -- v194 (2026-11-23, user): of the things you wear only what is swapped or put on for fun: weapons (ranged, thrown, wands), shields and off hands,
            -- trinkets, tabards, ammo, clothing with no armour (costumes, holiday outfits, shirts), and quest items you can wear (a disguise).
            -- Real armour, rings and necklaces are not listed, even with a Use: effect ("Use breastplate of schmongerrog makes no sense").
            if equip and not isQuest then
                local loc, cls, sub
                pcall(function() local _, _, _, l, _, c, sc = GetItemInfoInstant(id); loc, cls, sub = l, c, sc end)
                local swap = { INVTYPE_WEAPON = true, INVTYPE_2HWEAPON = true, INVTYPE_WEAPONMAINHAND = true, INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true,
                               INVTYPE_HOLDABLE = true, INVTYPE_TRINKET = true, INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true,
                               INVTYPE_TABARD = true, INVTYPE_AMMO = true, INVTYPE_BODY = true }
                local clothing = cls == 4 and (sub == 0 or sub == 5) and loc ~= "INVTYPE_FINGER" and loc ~= "INVTYPE_NECK"   -- armour class, Miscellaneous or Cosmetic: no armour
                if loc and not swap[loc] and not clothing then return end
            end
            -- v60 (2026-11-06, user: RENAME "failed to find my axe"): grey (junk) quality is left out only for things that are not worn or wielded.
            -- A grey weapon or armour piece (the Rusty Hatchet in his hand) is still gear the player uses.
            if quality == 0 and kind ~= "equip" then return end
            seenI[id] = true
            db.bagItems[#db.bagItems + 1] = { name, kind, worn and "worn" or "", tostring(id), tostring(quality or "") }   -- v60: quality, 0 = junk (grey)
        end
        for slot = 1, 19 do
            local id = GetInventoryItemID and GetInventoryItemID("player", slot)
            if id then consider(id, GetInventoryItemLink and GetInventoryItemLink("player", slot), GetInventoryItemQuality and GetInventoryItemQuality("player", slot), true) end
        end
        for bag = 0, 4 do
            local n = (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bag)) or (GetContainerNumSlots and GetContainerNumSlots(bag)) or 0
            for s = 1, n do
                pcall(function()
                    if C_Container and C_Container.GetContainerItemInfo then
                        local info = C_Container.GetContainerItemInfo(bag, s)
                        if info then consider(info.itemID, info.hyperlink, info.quality, false) end
                    elseif GetContainerItemInfo then
                        local _, _, _, quality, _, _, link, _, _, id = GetContainerItemInfo(bag, s)
                        consider(id, link, quality, false)
                    end
                end)
            end
        end
    end)
    -- v53 READ ONLY: what each item on the bars and controller pages does when used, so food gets "eat ..." and drink "drink ..." as its words.
    -- The game itself says it: eating casts the spell "Food", drinking "Drink" (both at once: "Refreshment"). Also the item's type, for later.
    db.itemUses = {}
    pcall(function()
        local done = {}
        for slot = 1, 400 do
            local ok, kind, id = pcall(GetActionInfo, slot)
            if ok and kind == "item" and id and not done[id] then
                done[id] = true
                local name, use, itype, isub
                pcall(function() name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and (GetItemInfo(id))) end)
                pcall(function() if C_Item and C_Item.GetItemSpell then use = (C_Item.GetItemSpell(id)) elseif GetItemSpell then use = (GetItemSpell(id)) end end)
                pcall(function() local _, t, s = GetItemInfoInstant(id); itype, isub = t, s end)
                if name then db.itemUses[#db.itemUses + 1] = { name, tostring(use or ""), tostring(itype or ""), tostring(isub or "") } end
            end
        end
    end)
    db.interactCmds = {}
    pcall(function()
        for i = 1, (GetNumBindings() or 0) do
            local c = (GetBinding(i))
            if c and tostring(c):find("INTERACT") then db.interactCmds[#db.interactCmds + 1] = c end
        end
    end)
    -- v52 READ ONLY: the game's Interact settings (the Options tickbox that binds Interact to a key is one of them, name not known yet).
    -- Every setting whose name has "interact" or "softtarget" in it, with its value and the game's default. Nothing is changed.
    db.interactSettings = {}
    pcall(function()
        local function val(n)
            local v
            if C_CVar and C_CVar.GetCVar then v = C_CVar.GetCVar(n) elseif GetCVar then v = GetCVar(n) end
            return v
        end
        local function def(n)
            local d
            pcall(function() if C_CVar and C_CVar.GetCVarDefault then d = C_CVar.GetCVarDefault(n) elseif GetCVarDefault then d = GetCVarDefault(n) end end)
            return d
        end
        local seen = {}
        local function add(n)
            if type(n) ~= "string" or seen[n:lower()] then return end
            local ok, v = pcall(val, n)   -- v53: a console COMMAND (not a setting) can make the read fail; that one is skipped, not the whole list
            if not ok or v == nil then return end
            seen[n:lower()] = true
            db.interactSettings[#db.interactSettings + 1] = { n, tostring(v), tostring(def(n)) }
        end
        -- v53: the likely names FIRST, read one by one (in v52 one failure in the full list below stopped everything, so nothing was saved)
        for _, n in ipairs({ "SoftTargetInteract", "SoftTargetInteractArc", "SoftTargetInteractRange", "SoftTargetEnemy", "SoftTargetFriend",
                             "SoftTargetForce", "SoftTargetMatchLocked", "SoftTargetWithLocked", "GamePadEnable", "interactOnLeftClick",
                             "AutoInteract", "enableMouseoverCast" }) do
            pcall(add, n)
        end
        local found, how = 0, "no list offered"
        pcall(function()
            if C_Console and C_Console.GetAllCommands then
                how = "list read"
                for _, c in ipairs(C_Console.GetAllCommands() or {}) do
                    found = found + 1
                    local n = type(c) == "table" and c.command or nil
                    if type(n) == "string" then
                        local l = n:lower()
                        if l:find("interact") or l:find("softtarget") then pcall(add, n) end
                    end
                end
            end
        end)
        -- one line saying how it went, so an empty answer can be understood from the saved file
        db.interactSettingsNote = how .. ", " .. found .. " entries looked at, " .. #db.interactSettings .. " kept"
    end)
    -- real key bindings: command name, first key, second key
    db.bindings = {}
    pcall(function()
        for i = 1, GetNumBindings() do
            -- every key bound to the command (keyboard, mouse AND controller buttons, which can be a 3rd, 4th key)
            local r = { GetBinding(i) }
            if r[3] then
                local entry = { r[1] }
                for k = 3, #r do entry[#entry + 1] = r[k] end
                db.bindings[#db.bindings + 1] = entry
            end
        end
    end)
    db.buttons = {}
    pcall(function() db.buttons = buttonStatus() end)
    db.petBar = {}
    pcall(function() if petBarRows then db.petBar = petBarRows() end end)
    -- v40 why is the pet bar empty? what the game says about each pet bar slot, raw, so it can be read from the saved file
    db.petBarDebug = {}
    pcall(function()
        db.petBarDebug[#db.petBarDebug + 1] = "GetPetActionInfo=" .. type(GetPetActionInfo) .. " pet exists=" .. tostring(UnitExists and UnitExists("pet")) ..
            " HasPetUI=" .. tostring(HasPetUI and HasPetUI()) .. " PetActionButton1=" .. tostring(_G["PetActionButton1"] ~= nil) ..
            " PetActionBar shown=" .. tostring(PetActionBar and PetActionBar.IsShown and PetActionBar:IsShown())
        for i = 1, 12 do
            local ok, a1, a2, a3, a4, a5, a6, a7 = pcall(GetPetActionInfo, i)
            db.petBarDebug[#db.petBarDebug + 1] = i .. ": ok=" .. tostring(ok) .. " name=" .. tostring(a1) .. " token=" .. tostring(a3) .. " spell=" .. tostring(a7)
        end
    end)   -- v39 slot, token or spell name, kind, the chord key bound to that pet button, label
    -- v37 hidden /cast or /use keys that did nothing EVERY time they were pressed (at least twice, never once cast): the voice commander gives these a bar slot instead of a hidden key
    -- v114 (2026-11-10) KEY TEST: is the helper listening for a test (the voice commander starts only then), and the last result
    db.keyTestListening = (ZENVCI_KEYTEST and #ZENVCI_KEYTEST) or 0
    pcall(function()
        local kt = ZenVCIExportDB._keyTest
        if kt then db.keyTestAt, db.keyTestArrived, db.keyTestTotal, db.keyTestMissing, db.keyTestPad = kt.at, kt.arrived, kt.total, kt.missing, kt.pad end
    end)
    db.hiddenFailed = {}
    pcall(function()
        local r = ZenVCIExportDB._hiddenResult and ZenVCIExportDB._hiddenResult[charKey()]
        if r then for mt, v in pairs(r) do if mt:find("^/cast") and not mt:find("^/cast%s*%[") and (v.ok or 0) == 0 and (v.none or 0) >= 2 then db.hiddenFailed[#db.hiddenFailed + 1] = mt end end end   -- v152 spells only: an item can fail for other reasons (no room for a campfire) and keeps its key
        table.sort(db.hiddenFailed)
    end)
    return db
end

-- v199 THE DEDICATED SLOTS (2026-11-24, user: "we get to ASSIGN which slots are these dedicated slots. they are set by default to where the game first puts them";
-- "an hp pot or mana pot or any potion can be in the drink spot, it is a drink"; "each one is a choice"; "there is an option to not have dedicated slots")
ZenVCIDed = {
    { kind = "eat",     word = "eat",           r = 1,    g = 0.2,  b = 0.2,  icon = 2287, file = "Interface\\Icons\\INV_Misc_Food_14", start = "ActionButton12" },
    { kind = "drink",   word = "drink",         r = 0.3,  g = 0.6,  b = 1,    icon = 159,  file = "Interface\\Icons\\INV_Drink_07", start = "ActionButton11" },
    { kind = "potion",  word = "potion",        r = 0.85, g = 0.85, b = 0.85, icon = 118,  file = "Interface\\Icons\\INV_Potion_50", look = "four" },
    { kind = "bandage", word = "bandage",       r = 0.88, g = 0.12, b = 0.12, look = "checker" },
    { kind = "hearth",  word = "hearthstone",   r = 0.18, g = 0.42, b = 1,    look = "stripes" },
    { kind = "mount",   word = "mount",         r = 0.8,  g = 0.55, b = 0.25, look = "glow" },
}
ZenVCIDed.BARS = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button" }
-- does what is in a slot fit this kind? (names of spells in the game's own language, so VCFI works too)
function ZenVCIDed.accepts(kind, akind, id)
    if not akind or not id then return false end
    local function sname(sid) local n; pcall(function() n = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(sid)) or (GetSpellInfo and GetSpellInfo(sid)) end); return n end
    if kind == "mount" then
        if akind == "summonmount" then return true end
        local m
        pcall(function()
            if akind == "spell" then m = C_MountJournal and C_MountJournal.GetMountFromSpell and C_MountJournal.GetMountFromSpell(id)
            elseif akind == "item" then
                m = C_MountJournal and C_MountJournal.GetMountFromItem and C_MountJournal.GetMountFromItem(id)
                if not m then local _, _, _, _, _, c, sc = GetItemInfoInstant(id); m = (c == 15 and sc == 5) or nil end
            end
        end)
        return m and true or false
    end
    if akind ~= "item" then return false end
    if kind == "hearth" then return id == 6948 end
    local cls, sub, use
    pcall(function() local _, _, _, _, _, c, sc = GetItemInfoInstant(id); cls, sub = c, sc end)
    pcall(function() use = (C_Item and C_Item.GetItemSpell and C_Item.GetItemSpell(id)) or (GetItemSpell and GetItemSpell(id)) end)
    -- v201 this game files many potions as plain consumables: the potion category, a potion's name, or a potion's use
    local nm; pcall(function() nm = ((C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and GetItemInfo(id)) or ""):lower() end)
    local potion = (cls == 0 and sub == 1) or (use ~= nil and (use == sname(439) or use == sname(437) or use == sname(438)))
    if not potion and nm then for _, w in ipairs({ "potion", "trank", "poción", "pocion", "药水", "藥水", "ポーション" }) do if nm:find(w, 1, true) then potion = true break end end end
    if kind == "potion" then return potion end
    if kind == "drink" then return potion or (use ~= nil and (use == sname(430) or use == sname(431) or use == "Refreshment")) end   -- Drink; any potion is a drink too
    if kind == "eat" then return use ~= nil and (use == sname(433) or use == sname(434) or use == "Refreshment") end                 -- Food
    if kind == "bandage" then return (cls == 0 and sub == 7) or (use ~= nil and (use == sname(746) or use == sname(7926))) end    -- First Aid
    return false
end
-- the player's choice for a kind: "b:s", "auto", "off" or "" (where the game first put it)
function ZenVCIDed.choice(kind)
    if ZENVCI_DEDICATED == false then return "off" end
    local gid = UnitGUID and UnitGUID("player")
    local t = ZENVCI_DEDSLOTS and gid and ZENVCI_DEDSLOTS[gid]
    return (t and t[kind]) or ""
end
function ZenVCIDed.mem()
    ZenVCIExportDB._dedSlot = ZenVCIExportDB._dedSlot or {}
    local k = charKey()
    ZenVCIExportDB._dedSlot[k] = ZenVCIExportDB._dedSlot[k] or {}
    return ZenVCIExportDB._dedSlot[k]
end
-- v230 (from VCF helper 298; user: "id like the hearthstone slot to follow the item. it is only EVER a HEARTHSTONE"): the bar slot holding the Hearthstone now,
-- a side bar before the main bar (the main bar changes page with a stance or form), a slot with a key before one without; nil when it is on no bar
function ZenVCIDed.findHearth()
    local keyless
    local n = #ZenVCIDed.BARS
    for i = 1, n do
        local pfx = ZenVCIDed.BARS[(i % n) + 1]   -- bar 2 .. bar n, then bar 1 (the main bar) last
        for k = 1, 12 do
            local frame = pfx .. k
            local f = _G[frame]
            local a = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
            if a then
                local ak, id = GetActionInfo(a)
                if ak == "item" and id == 6948 then
                    local key = f.commandName and GetBindingKey and GetBindingKey(f.commandName)
                    if key then return frame end
                    keyless = keyless or frame
                end
            end
        end
    end
    return keyless
end
-- the frame of the slot a kind uses now, or nil
function ZenVCIDed.home(d)
    local c = ZenVCIDed.choice(d.kind)
    if c == "off" then return nil end
    if d.kind == "hearth" then local h = ZenVCIDed.findHearth(); if h then return h end end   -- v230 follows the stone; on no bar: the slot it had, shown as empty
    local b, n = c:match("^(%d+):(%d+)$")
    if b then local pfx = ZenVCIDed.BARS[tonumber(b)]; return pfx and (pfx .. n) or nil end
    local m = ZenVCIDed.mem()
    if c == "auto" then return m["auto:" .. d.kind] or m[d.kind] or d.start end
    if m[d.kind] then return m[d.kind] end
    if d.start then return d.start end
    -- where the game (or the player) first put that kind: found once, then remembered for good
    for bn, pfx in ipairs(ZenVCIDed.BARS) do
        for k = 1, 12 do
            local f = _G[pfx .. k]
            local a = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
            if a then local ak, id = GetActionInfo(a); if ZenVCIDed.accepts(d.kind, ak, id) then m[d.kind] = pfx .. k; return pfx .. k end end
        end
    end
    return nil
end
-- "ok" (the right kind is in it), "empty", or "wrong"
function ZenVCIDed.state(d, frame)
    local f = frame and _G[frame]
    local a = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
    if not a then return "empty" end
    local ak, id = GetActionInfo(a)
    if not ak then return "empty" end
    -- v230 (from VCF helper 298; user: eat and drink "dont eat nor drink what's placed there"; "potion slot should be using the potion stored in it regardless of
    -- what kind it is"): eat, drink and potion use whatever is in their slot
    if d.kind == "eat" or d.kind == "drink" or d.kind == "potion" then return "ok" end
    return ZenVCIDed.accepts(d.kind, ak, id) and "ok" or "wrong"
end
-- "a bar I'm not using": once, out of combat, the kind moves to a free slot on a switched-on bar holding nothing of the player's (bar 8 first), with its key
function ZenVCIDed.placeAuto()
    if InCombatLockdown() then return end
    local m = ZenVCIDed.mem()
    for _, d in ipairs(ZenVCIDed) do
        if ZenVCIDed.choice(d.kind) == "auto" and not m["auto:" .. d.kind] then
            local spots = ZenVCIBars and ZenVCIBars.spots and ZenVCIBars.spots() or {}
            local sp = spots[1]
            if sp then
                local fromFrame = m[d.kind] or d.start
                local ff = fromFrame and _G[fromFrame]
                local fa = ff and (ff.action or (ff.GetAttribute and ff:GetAttribute("action")))
                if fa and GetActionInfo(fa) and ZenVCIDed.accepts(d.kind, GetActionInfo(fa)) then ClearCursor(); PickupAction(fa); PlaceAction(sp.slot); ClearCursor() end
                if SetBinding(sp.key, sp.cmd) then pcall(SaveBindings, GetCurrentBindingSet and GetCurrentBindingSet() or 1) end
                local frame
                for _, pfx in ipairs(ZenVCIDed.BARS) do for k = 1, 12 do local f = _G[pfx .. k]; local a = f and (f.action or (f.GetAttribute and f:GetAttribute("action"))); if a == sp.slot then frame = pfx .. k end end end
                if frame then m["auto:" .. d.kind] = frame end
            end
        end
    end
end

local function save()
    local ok, db = pcall(collect)
    if ok and db and db.name then
        db.resNames = {}   -- v205 every name the resource cue has said (account-wide), for VCF's tick boxes
        for rn in pairs(type(ZenVCIExportDB._resNames) == "table" and ZenVCIExportDB._resNames or {}) do db.resNames[#db.resNames + 1] = rn end
        db.soundKits = {}   -- v215 (user: only sounds that play on an alert list): which of VCF's game sound names this game has
        for _, sk in ipairs({ "MAP_PING", "RAID_WARNING", "READY_CHECK", "TELL_MESSAGE", "IG_QUEST_LIST_COMPLETE", "ALARM_CLOCK_WARNING_3", "LOOT_WINDOW_COIN_SOUND", "IG_PLAYER_INVITE", "AUCTION_WINDOW_OPEN", "IG_MAINMENU_OPEN" }) do
            if SOUNDKIT and SOUNDKIT[sk] then db.soundKits[#db.soundKits + 1] = sk end
        end
        db.resNamesOwn = {}   -- v206 this character's own
        local own = type(ZenVCIExportDB._resNamesChar) == "table" and db.guid and ZenVCIExportDB._resNamesChar[db.guid]
        for rn in pairs(type(own) == "table" and own or {}) do db.resNamesOwn[#db.resNamesOwn + 1] = rn end
        local key = charKey()   -- v182 the character's game ID
        local old = ZenVCIExportDB[key]
        if not old then for k, v in pairs(ZenVCIExportDB) do if type(v) == "table" and v.guid and v.guid == db.guid and k ~= key then old = v end end end   -- v182 its last save under name-realm
        -- never replace good action-bar data with an empty read (bars are not readable while the UI is loading or closing)
        if #db.actions == 0 and old and old.actions and #old.actions > 0 then
            db.actions = old.actions
            db.actionDebug[#db.actionDebug + 1] = "kept the actions from the " .. tostring(old.exportedAt) .. " save"
        end
        ZenVCIExportDB[key] = db
    end
end


-- ===================================================================================================================
-- PLACING SPELLS THAT ARE ON NO BAR (only when YOU ask: /zenvci bars, then /zenvci bars yes). Undo with /zenvci undo.
-- It only fills EMPTY slots on an EMPTY bar, never replaces anything, and only out of combat. Each placed spell gets a
-- Ctrl+Alt+Shift key that nothing else of yours uses, so the voice commander can press it without opening the chat box.
-- ===================================================================================================================
local BAR_FRAMES = { "MultiBar7Button", "MultiBar6Button", "MultiBar5Button", "MultiBarLeftButton", "MultiBarRightButton",
                     "MultiBarBottomRightButton", "MultiBarBottomLeftButton" }
-- v36 FIVE key sets (60 slots), each with its own modifiers (WoW's own order: ALT-CTRL-SHIFT; CTRL-ALT-SHIFT is stored but never fires). Sets 1 and 2 are unchanged. Sets 3 to 5
-- use keys that were all proven to arrive in the game (41 of 41, 2026-10-19). The voice commander reserves every key here so it never hands one out as a hidden key.
local KEYSETS = {
    { mods = "ALT-CTRL-SHIFT-", keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" } },
    { mods = "ALT-CTRL-SHIFT-", keys = { "F1", "F2", "F3", "INSERT", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12" } },   -- v49 INSERT, never F4 (Alt+F4 closes the game)
    { mods = "ALT-CTRL-SHIFT-", keys = { "[", "]", ";", "'", ",", ".", "/", "\\", "`", "HOME", "END", "PAGEUP" } },
    { mods = "ALT-CTRL-",       keys = { "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "-", "=" } },
    { mods = "ALT-CTRL-",       keys = { "[", "]", ";", "'", ",", ".", "/", "\\", "`", "INSERT", "HOME", "END" } },
}
local planned

local function prettyKey(k)
    k = k:gsub("CTRL", "Ctrl"):gsub("ALT", "Alt"):gsub("SHIFT", "Shift")
    return (k:gsub("%-", "+"))
end

-- v37 does this spell have a hidden key button that has not been proven useless? (a button for "/cast Name" exists and its recorded presses are not "never cast")
local function hiddenWorks(name)
    local want = "/cast " .. name:lower()
    local has = false
    for _, b in ipairs(effectiveButtons()) do
        if b.text and (b.text:lower() == want or ZenVCIShare.has(b.text, name)) then has = true break end   -- v188 or inside a shared key
    end
    if not has then return false end
    local r = ZenVCIExportDB._hiddenResult and ZenVCIExportDB._hiddenResult[charKey()]
    if r then
        for mt, v in pairs(r) do
            if mt:lower() == want and (v.ok or 0) == 0 and (v.none or 0) >= 2 then return false end
        end
    end
    return true
end

local function spellsNotOnBars()
    local onId, onName = {}, {}
    local allBars = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton",
                      "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button", "MultiBar8Button" }
    for _, prefix in ipairs(allBars) do
        for n = 1, 12 do
            pcall(function()
                local f = _G[prefix .. n]
                local action = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
                if action and f.commandName and GetBindingKey(f.commandName) then
                    local kind, id = GetActionInfo(action)
                    if kind == "spell" and id and id ~= 0 then
                        onId[id] = true
                        local nm = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
                        if nm then onName[nm:lower()] = true end   -- v38 a lower RANK of the same spell on a keyed bar counts too (Raptor Strike was offered again)
                    end
                end
            end)
        end
    end
    local known = knownSpells()
    local names = {}
    for n in pairs(known) do names[#names + 1] = n end
    table.sort(names)
    local list, seen = {}, {}
    for _, name in ipairs(names) do
        local e = known[name]
        local function add(id, label, rank)
            -- v37 a spell that already has a hidden key which WORKS is left alone (hidden keys are used wherever they work); one whose hidden key never cast is offered a bar slot
            if id and id ~= 0 and not onId[id] and not seen[label] and (not hiddenWorks(name)) and not onName[name:lower()] then
                seen[label] = true
                list[#list + 1] = { name = label, spell = name, id = id, rank = rank }
            end
        end
        for _, w in ipairs(getPref(name)) do
            if w == "max" then
                add(e.best, name, "max")
            elseif w == "all" then
                for _, r in ipairs(e.ranks) do
                    if r.id == e.best then add(r.id, name, "max") else add(r.id, name .. " " .. tostring(r.rank or "?"), r.rank) end
                end
            elseif type(w) == "number" then
                for _, r in ipairs(e.ranks) do
                    if r.rank == w then
                        if r.id == e.best then add(r.id, name, "max") else add(r.id, name .. " " .. w, w) end
                    end
                end
            end
        end
    end
    return list
end

local function placedSlots()
    local set = {}
    local d = ZenVCIExportDB._placed and ZenVCIExportDB._placed[charKey()]
    if d then for _, p in ipairs(d) do set[p.slot] = true end end
    return set
end

-- Bars I may use: a bar that is entirely empty, OR one whose only contents are spells I placed myself (so my own bar can
-- grow as you learn more). A bar holding anything of yours is never touched. Free slots are the empty ones.
-- v194 (2026-11-23, user: "zenvc bars should work from action bar 8 and then 7 then 6 etc, and also place stuff in the furthest back empty slot ... the bars
-- the player is most likely to have visible, 1 2 and 3 and maybe 5, are left to last"; "only put things on bars ... that need to be there"; a bar switched OFF
-- in the game's settings is never used, a hidden one is fine). Every free slot VCF may fill, in the order it fills them: bars that hold nothing of yours
-- first (bar 8, 7, 6, 4, 5, 3, 2), then bars with your own things as a last resort; on each bar the furthest-back slot first. Each spot has its bar-slot key.
ZenVCIBars = {}
ZenVCIBars.ORDER = { { "MultiBar7Button", 8 }, { "MultiBar6Button", 7 }, { "MultiBar5Button", 6 }, { "MultiBarRightButton", 4 }, { "MultiBarLeftButton", 5 },
                    { "MultiBarBottomRightButton", 3 }, { "MultiBarBottomLeftButton", 2 } }
function ZenVCIBars.barOn(n)
    local on
    pcall(function() if Settings and Settings.GetValue then on = Settings.GetValue("PROXY_SHOW_ACTIONBAR_" .. n) end end)
    if on == nil then pcall(function()
        if GetActionBarToggles and n >= 2 and n <= 5 then local t = { GetActionBarToggles() }; on = t[n - 1] and true or false end
    end) end
    if on == nil then return true end   -- the game does not say: assume it is on
    return on and true or false
end
function ZenVCIBars.spots()
    local mine = placedSlots()
    local function map() ZenVCIExportDB._barkeys = ZenVCIExportDB._barkeys or {}; local k = charKey(); ZenVCIExportDB._barkeys[k] = ZenVCIExportDB._barkeys[k] or {}; return ZenVCIExportDB._barkeys[k] end
    local m = map()
    local used = 0
    for _, v in pairs(m) do if v > used then used = v end end
    local passes = { {}, {} }   -- 1: bars with nothing of yours, 2: bars with your own things
    for _, bo in ipairs(ZenVCIBars.ORDER) do
        local prefix, n = bo[1], bo[2]
        local f1 = _G[prefix .. "1"]
        if f1 and ZenVCIBars.barOn(n) then
            local slots, theirs = {}, false
            for k = 12, 1, -1 do
                local f = _G[prefix .. k]
                local action = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
                if f and action and f.commandName then
                    local occupied = GetActionInfo(action)
                    if occupied and not mine[action] then theirs = true end
                    if not occupied then slots[#slots + 1] = { slot = action, cmd = f.commandName, n = k } end
                end
            end
            if #slots > 0 then table.insert(passes[theirs and 2 or 1], { prefix = prefix, slots = slots }) end
        end
    end
    local spots = {}
    for _, pass in ipairs(passes) do
        for _, bar in ipairs(pass) do
            local idx = m[bar.prefix]
            if not idx and used < #KEYSETS then used = used + 1; idx = used end
            local ks = idx and KEYSETS[idx]
            if ks then
                for _, sl in ipairs(bar.slots) do
                    local key = ks.mods .. ks.keys[sl.n]
                    local inUse = GetBindingAction(key)
                    if inUse == nil or inUse == "" or inUse == sl.cmd then
                        spots[#spots + 1] = { slot = sl.slot, cmd = sl.cmd, key = key, prefix = bar.prefix, idx = idx }
                    end
                end
            end
        end
    end
    return spots
end

local function emptyBars()
    local mine = placedSlots()
    local bars = {}
    for _, prefix in ipairs(BAR_FRAMES) do
        local ok, slots, anyFree = true, {}, false
        for n = 1, 12 do
            local f = _G[prefix .. n]
            local action = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
            if not f or not action or not f.commandName then ok = false break end
            local occupied = GetActionInfo(action)
            if occupied and not mine[action] then ok = false break end
            slots[n] = { slot = action, cmd = f.commandName, free = not occupied }
            if not occupied then anyFree = true end
        end
        if ok and anyFree then bars[#bars + 1] = { prefix = prefix, slots = slots } end
    end
    return bars
end

-- Which key set each bar of mine uses (set 1 = Alt+Ctrl+Shift 1..=, set 2 = Alt+Ctrl+Shift F1..F12). Remembered, so a
-- bar keeps its keys even after another bar fills up.
local function barKeyMap()
    ZenVCIExportDB._barkeys = ZenVCIExportDB._barkeys or {}
    local k = charKey()
    ZenVCIExportDB._barkeys[k] = ZenVCIExportDB._barkeys[k] or {}
    return ZenVCIExportDB._barkeys[k]
end

local function makePlan()
    local spells = spellsNotOnBars()
    local spots = ZenVCIBars.spots()   -- v194 back to front, switched-on bars only, bars with your things last
    local nb = {}
    for _, sp in ipairs(spots) do nb[sp.prefix] = true end
    local nbars = 0; for _ in pairs(nb) do nbars = nbars + 1 end
    local plan, skipped = {}, {}
    for i, sp in ipairs(spells) do
        local spot = spots[i]
        if spot then
            plan[#plan + 1] = { name = sp.name, spell = sp.spell, rank = sp.rank, id = sp.id, slot = spot.slot,
                                cmd = spot.cmd, key = spot.key, prefix = spot.prefix, idx = spot.idx }
        else
            skipped[#skipped + 1] = sp.name
        end
    end
    return plan, skipped, nbars
end

local function say(msg) ZenVCIChat("VCFI Helper: " .. msg) end

local function showPlan()
    if InCombatLockdown() then say("not in combat, please.") return end
    local plan, skipped, nbars = makePlan()
    if nbars == 0 then say("I found no free slot on a switched-on action bar (bars 2 to 8; a hidden bar is fine), so I will change nothing.") return end
    if #plan == 0 then say("every spell you know is already on a bar. Nothing to place.") return end
    planned = plan
    say("PLAN (nothing changed yet). Free slots, bar 8 first, would get:")
    for _, p in ipairs(plan) do say("  " .. prettyKey(p.key) .. "  =  " .. p.name) end
    if #skipped > 0 then say("No room or no free key for: " .. table.concat(skipped, ", ")) end
    say("To do it, type:  /zenvci bars yes        To undo later:  /zenvci undo")
end

local function doPlace(quiet)   -- v136 quiet: NEW SPELLS says the result itself
    if InCombatLockdown() then say("not in combat, please.") return end
    if not planned then say("type /zenvci bars first to see the plan.") return end
    local plan = makePlan()   -- recompute: only what is STILL empty and free is touched
    local key = charKey()   -- v182 by ID
    ZenVCIExportDB._placed = ZenVCIExportDB._placed or {}
    local done = ZenVCIExportDB._placed[key] or {}
    local count = 0
    for _, p in ipairs(plan) do
        ClearCursor()
        if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(p.id) elseif PickupSpell then PickupSpell(p.id) end
        PlaceAction(p.slot)
        ClearCursor()
        local kind, id = GetActionInfo(p.slot)
        if kind == "spell" and id == p.id then
            if SetBinding(p.key, p.cmd) then
                done[#done + 1] = { name = p.name, spell = p.spell, rank = p.rank, id = p.id, slot = p.slot, key = p.key }
                barKeyMap()[p.prefix] = p.idx
                count = count + 1
            end
        end
    end
    if count > 0 then
        local set = GetCurrentBindingSet and GetCurrentBindingSet() or 1
        SaveBindings(set)
    end
    ZenVCIExportDB._placed[key] = done
    planned = nil
    if quiet then return count end
    say("placed " .. count .. " spell(s) with keys. Now type /reload, and then /reload a second time, so the voice commander can read them.")
end


-- Keeps the spells I placed at their HIGHEST known rank. Learn a new rank (trainer, level up) and the same slot, with the
-- same key, gets the new rank. It only touches a slot that still holds exactly the spell I placed there, so a lower rank
-- you put there on purpose (to save mana) is never overwritten, and nothing on your own bars is ever touched.
local refreshPending
local function refreshRanks()
    if InCombatLockdown() then refreshPending = true return end
    refreshPending = nil
    local key = charKey()   -- v182 by ID
    local done = ZenVCIExportDB._placed and ZenVCIExportDB._placed[key]
    if not done or #done == 0 then return end
    local best = bestRanks()
    local names = {}
    for _, p in ipairs(done) do
        local kind, id = GetActionInfo(p.slot)
        local b = best[p.spell or p.name]
        if (p.rank == nil or p.rank == "max") and kind == "spell" and id == p.id and b and b ~= p.id then
            ClearCursor()
            if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(b) elseif PickupSpell then PickupSpell(b) end
            PlaceAction(p.slot)
            ClearCursor()
            local k2, id2 = GetActionInfo(p.slot)
            if k2 == "spell" and id2 == b then
                p.id = b
                names[#names + 1] = p.name
            end
        end
    end
    if #names > 0 then ZenVCIChat("VCFI Helper: moved to the highest rank you know: " .. table.concat(names, ", ")) end
end

local function showRanks()
    local known = knownSpells()
    local names = {}
    for n, e in pairs(known) do if #e.ranks > 1 then names[#names + 1] = n end end
    table.sort(names)
    if #names == 0 then
        say("none of your spells shows more than one rank in the spellbook, so there is nothing to choose.")
        say("Every spell uses your highest rank.")
        return
    end
    say("Spells you know in more than one rank (and which you have asked for):")
    for _, n in ipairs(names) do
        local rs = {}
        for _, r in ipairs(known[n].ranks) do rs[#rs + 1] = tostring(r.rank or "?") end
        local want = {}
        for _, w in ipairs(getPref(n)) do want[#want + 1] = tostring(w) end
        say("  " .. n .. ":  ranks " .. table.concat(rs, " ") .. "   using: " .. table.concat(want, " "))
    end
    say("Choose with:  /zenvci rank Moonfire 1 max      (1 = rank 1, max = your highest, all = every rank)")
    say("A lower rank is spoken with its number: moonfire one. Then type /zenvci bars to place them.")
end

local function setRank(arg)
    local tokens = {}
    for w in arg:gmatch("%S+") do tokens[#tokens + 1] = w end
    local want = {}
    while #tokens > 0 do
        local last = tokens[#tokens]:lower()
        if last == "max" or last == "all" then
            table.insert(want, 1, last); table.remove(tokens)
        elseif tonumber(last) then
            table.insert(want, 1, tonumber(last)); table.remove(tokens)
        else
            break
        end
    end
    local name = table.concat(tokens, " "):lower()
    local real
    for n in pairs(knownSpells()) do if n:lower() == name then real = n end end
    if not real then say("I do not know a spell called '" .. name .. "'. Type /zenvci ranks to see your spells.") return end
    if #want == 0 then want = { "max" } end
    ZenVCIExportDB._prefs = ZenVCIExportDB._prefs or {}
    local key = charKey()
    ZenVCIExportDB._prefs[key] = ZenVCIExportDB._prefs[key] or {}
    ZenVCIExportDB._prefs[key][real] = want
    local shown = {}
    for _, w in ipairs(want) do shown[#shown + 1] = tostring(w) end
    say(real .. " will use: " .. table.concat(shown, ", ") .. ".  Type /zenvci bars to see the plan.")
end

local function doFixKeys()
    if InCombatLockdown() then say("not in combat, please.") return end
    local key = charKey()   -- v182 by ID
    local done = ZenVCIExportDB._placed and ZenVCIExportDB._placed[key]
    if not done or #done == 0 then say("nothing placed by me to fix for this character.") return end
    local allBars = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton", "MultiBarRightButton",
                      "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button", "MultiBar8Button" }
    local cmdForSlot = {}
    for _, prefix in ipairs(allBars) do
        for n = 1, 12 do
            local f = _G[prefix .. n]
            local action = f and (f.action or (f.GetAttribute and f:GetAttribute("action")))
            if action and f.commandName then cmdForSlot[action] = f.commandName end
        end
    end
    local fixed = 0
    for _, p in ipairs(done) do
        local suffix = p.key:match("^CTRL%-ALT%-SHIFT%-(.+)$")
        if suffix then
            local cmd = cmdForSlot[p.slot]
            if cmd then
                SetBinding(p.key)                       -- remove the old, wrong-order key
                if SetBinding("ALT-CTRL-SHIFT-" .. suffix, cmd) then
                    p.key = "ALT-CTRL-SHIFT-" .. suffix
                    fixed = fixed + 1
                end
            end
        end
    end
    if fixed > 0 then SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1) end
    say("re-bound " .. fixed .. " key(s) in WoW's own order (Alt+Ctrl+Shift). Try one now, then type /reload twice.")
end

-- "Interact With Target" is how a corpse is looted (and how you talk to and shop with someone). The game ships it with NO
-- key, so the voice commander had nothing to press. /zenvci interact gives it a key nothing else uses.
local function doInteract()
    if InCombatLockdown() then say("not in combat, please.") return end
    local found, others = nil, {}
    for i = 1, (GetNumBindings() or 0) do
        local c = (GetBinding(i))
        if c == "INTERACTTARGET" then found = c end
        if c and tostring(c):find("INTERACT") then others[#others + 1] = c end
    end
    if not found then
        say("I could not find 'Interact With Target' in your key bindings, so I changed nothing. Interact-like ones I did find: "
            .. (#others > 0 and table.concat(others, ", ") or "none"))
        return
    end
    local key = "ALT-CTRL-SHIFT-L"
    local cur = GetBindingAction(key)
    if cur ~= nil and cur ~= "" and cur ~= found then
        say(key .. " is already used by " .. cur .. ", so I changed nothing.")
        return
    end
    if SetBinding(key, found) then
        SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1)
        ZenVCIExportDB._extra = ZenVCIExportDB._extra or {}
        local k = charKey()
        ZenVCIExportDB._extra[k] = ZenVCIExportDB._extra[k] or {}
        local have = false
        for _, e in ipairs(ZenVCIExportDB._extra[k]) do if e.key == key then have = true end end
        if not have then ZenVCIExportDB._extra[k][#ZenVCIExportDB._extra[k] + 1] = { key = key, cmd = found } end
        say("Interact With Target is now Alt+Ctrl+Shift+L. Target a corpse, stand next to it and press it to loot. Now type /reload twice so the voice commander can read it.")
    else
        say("the game would not accept that key, so I changed nothing.")
    end
end

local function doUndo()
    if InCombatLockdown() then say("not in combat, please.") return end
    local key = charKey()   -- v182 by ID
    local ex = ZenVCIExportDB._extra and ZenVCIExportDB._extra[key]
    if ex and #ex > 0 then
        for _, e in ipairs(ex) do SetBinding(e.key) end
        ZenVCIExportDB._extra[key] = nil
        SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1)
        say("removed the Interact key I had added.")
    end
    local done = ZenVCIExportDB._placed and ZenVCIExportDB._placed[key]
    if not done or #done == 0 then say("nothing placed by me to undo for this character.") return end
    local n = 0
    for _, p in ipairs(done) do
        local kind, id = GetActionInfo(p.slot)
        if kind == "spell" and id == p.id then   -- only if it is still the spell I put there
            ClearCursor(); PickupAction(p.slot); ClearCursor()
            n = n + 1
        end
        SetBinding(p.key)   -- remove my key
    end
    local set = GetCurrentBindingSet and GetCurrentBindingSet() or 1
    SaveBindings(set)
    ZenVCIExportDB._placed[key] = nil
    say("removed " .. n .. " spell(s) I had placed, and their keys.")
end

-- ---------------------------------------------------------------------------------------------------------------
-- The click-to-confirm box. A person who has never heard of /zenvci never has to type anything: a short time after
-- login, if some of their spells are on no bar with a key and there is an empty bar to put them on, the game asks.
-- Yes = place them (same as /zenvci bars yes). Not now = ask again next login. Never ask = never again for this character.
-- Nothing is changed unless they click Yes.
-- ---------------------------------------------------------------------------------------------------------------
local offeredThisSession, readyToOffer = false, false
local lastBoxAt = nil   -- when a box of mine was last shown (the guard below reports it if the game blocks something)

StaticPopupDialogs["ZENVCI_PLACE"] = {
    text = "Voice Commander: %d of your spells are on no bar with a key, so your voice cannot press them.\n\nPlace them on a spare bar, each with its own key? You can undo this any time by typing /zenvci undo.",
    button1 = "Yes, place them",
    button2 = "Not now",
    button3 = "Never ask",
    OnAccept = function() doPlace() end,
    OnAlt = function()
        ZenVCIExportDB._noask = ZenVCIExportDB._noask or {}
        ZenVCIExportDB._noask[charKey()] = true
        ZenVCIChat("VCFI Helper: I will not ask again for this character. /zenvci bars still works whenever you want it.")
    end,
    timeout = 0, whileDead = false, hideOnEscape = true, preferredIndex = 3,
}

-- v194 (2026-11-23, user: "when using RENAME, put it on a players action bar. these keys get removed easily and sometimes often (like upgrading weapons and
-- such). this frees up the 37 limited keys"): every renamed item that still has a hidden key ("/use X", "/equip X") and is on no bar goes on a bar slot, out of
-- combat, with its bar-slot key. VCF then uses that key and gives the hidden one back. An item that finds no slot is NAMED in the messages box, never silent.
function ZenVCIBars.placeItems()
    if InCombatLockdown() then ZenVCIBars.pending = true return end
    ZenVCIBars.pending = nil
    -- v203 the items the player keeps on a HIDDEN key (RENAME tick box), by this character's ID
    local hid, hasKey, noHidden = {}, {}, {}
    local hl = ZENVCI_HIDDENITEMS and ((UnitGUID and ZENVCI_HIDDENITEMS[UnitGUID("player") or ""]) or ZENVCI_HIDDENITEMS[UnitName("player") or ""])
    for _, n in ipairs(hl or {}) do hid[n:lower()] = true end
    local want = {}
    for _, b in ipairs(effectiveButtons()) do
        local nm = b.text and (b.text:match("^/use%s+(.-)%s*$") or b.text:match("^/equip%s+(.-)%s*$"))
        if nm and nm ~= "" and not nm:find("[%[%];]") then
            if hid[nm:lower()] then hasKey[nm:lower()] = true else want[#want + 1] = nm end
        end
    end
    -- the commands VCF had no key left for: items go on bar slots too; anything else is named (never a silent fail)
    local nk = ZENVCI_NOKEY and ((UnitGUID and ZENVCI_NOKEY[UnitGUID("player") or ""]) or ZENVCI_NOKEY[UnitName("player") or ""])
    local other = {}
    for _, t in ipairs(nk or {}) do
        local nm = t:match("^/use%s+(.-)%s*$") or t:match("^/equip%s+(.-)%s*$")
        if nm and nm ~= "" then
            want[#want + 1] = nm
            if hid[nm:lower()] then noHidden[#noHidden + 1] = nm end   -- v203 wanted on a hidden key, but none is left: it stays on its bar
        else other[#other + 1] = (t:gsub("^/cast%s+", "")) end
    end
    for _, nm in ipairs(noHidden) do say("No room for " .. nm .. " on a hidden key. Remove a command you don't use to make room.") end
    -- v203 an item that now has its hidden key leaves the bar slot VCF put it on (only if that slot still holds it; never a slot the player filled)
    do
        local key0 = charKey()
        local done0 = ZenVCIExportDB._placed and ZenVCIExportDB._placed[key0]
        if done0 then
            local keep, moved = {}, {}
            for _, p in ipairs(done0) do
                local ok2, k2, id2 = pcall(GetActionInfo, p.slot)
                if p.item and p.name and hasKey[p.name:lower()] and ok2 and k2 == "item" and id2 == p.id then
                    ClearCursor(); PickupAction(p.slot); ClearCursor()
                    if p.key then SetBinding(p.key) end
                    moved[#moved + 1] = p.name
                elseif not (p.item and p.name and hasKey[p.name:lower()]) then
                    keep[#keep + 1] = p
                end
            end
            ZenVCIExportDB._placed[key0] = keep
            if #moved > 0 then
                pcall(SaveBindings, GetCurrentBindingSet and GetCurrentBindingSet() or 1)
                say("now on a hidden key, taken off the bar: " .. table.concat(moved, ", ") .. ".")
            end
        end
    end
    if #other > 0 then say("no key left for: " .. table.concat(other, ", ") .. ". Put them on one of your action bars, or free keys (remove words you do not use), then /RELOAD twice.") end
    if #want == 0 then return end
    local onBar = {}
    for slot = 1, 180 do
        local ok, kind, id = pcall(GetActionInfo, slot)
        if ok and kind == "item" and id then
            local n; pcall(function() n = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and GetItemInfo(id)) end)
            if n then onBar[n:lower()] = true end
        end
    end
    local function idOf(name)
        local want2, id = name:lower(), nil
        pcall(function()
            for slot = 1, 19 do
                local iid = GetInventoryItemID and GetInventoryItemID("player", slot)
                local n = iid and ((C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(iid)) or (GetItemInfo and GetItemInfo(iid)))
                if n and n:lower() == want2 then id = iid return end
            end
            local slots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
            for bag = 0, 4 do
                for s2 = 1, (slots(bag) or 0) do
                    local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, s2)
                    local iid = info and info.itemID
                    local n = iid and ((C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(iid)) or (GetItemInfo and GetItemInfo(iid)))
                    if n and n:lower() == want2 then id = iid return end
                end
            end
        end)
        return id
    end
    local spots = ZenVCIBars.spots()
    local key = charKey()
    ZenVCIExportDB._placed = ZenVCIExportDB._placed or {}
    local done = ZenVCIExportDB._placed[key] or {}
    local placed, noRoom, si = {}, {}, 1
    for _, nm in ipairs(want) do
        if not onBar[nm:lower()] then
            local id = idOf(nm)
            local sp = spots[si]
            if id and sp then
                ClearCursor()
                if C_Item and C_Item.PickupItem then C_Item.PickupItem(id) elseif PickupItem then PickupItem(id) end
                PlaceAction(sp.slot)
                ClearCursor()
                local k2, id2 = GetActionInfo(sp.slot)
                if k2 == "item" and id2 == id and SetBinding(sp.key, sp.cmd) then
                    done[#done + 1] = { name = nm, item = true, id = id, slot = sp.slot, key = sp.key }
                    local bm = ZenVCIExportDB._barkeys and ZenVCIExportDB._barkeys[key]; if bm then bm[sp.prefix] = sp.idx end
                    placed[#placed + 1] = nm
                    si = si + 1
                else
                    noRoom[#noRoom + 1] = nm
                end
            elseif id then
                noRoom[#noRoom + 1] = nm
            end
        end
    end
    ZenVCIExportDB._placed[key] = done
    if #placed > 0 then pcall(SaveBindings, GetCurrentBindingSet and GetCurrentBindingSet() or 1) end
    ZenVCIExportDB._itemsPlaced = { at = date("%Y-%m-%d %H:%M:%S"), placed = placed, noRoom = noRoom }
    if #placed > 0 then say("put on your action bars (bar 8 first): " .. table.concat(placed, ", ") .. ". /RELOAD twice so VCF uses their bar keys.") end
    if #noRoom > 0 then say("no free action bar slot for: " .. table.concat(noRoom, ", ") .. ". They keep their hidden keys for now. Free a slot on a switched-on bar, or switch on another bar in the game's settings, then /RELOAD twice.") end
end

-- v199 each dedicated slot that is switched on shows, while EMPTY, a bold outline in its colour and a faint picture (the colour just helps find it)
do
    local overlays = {}
    -- v200 each design is drawn from small coloured pieces; one overlay per slot and kind
    local function piece(o, layer, r, g, b, a)
        local t = o:CreateTexture(nil, layer or "OVERLAY"); t:SetColorTexture(r, g, b, a or 1); o.parts[#o.parts + 1] = t; return t
    end
    local function edgeSolid(o, cols, w)   -- cols: top, right, bottom, left
        local sides = { { "TOPLEFT", "TOPRIGHT", nil, w }, { "TOPRIGHT", "BOTTOMRIGHT", w, nil }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, w }, { "TOPLEFT", "BOTTOMLEFT", w, nil } }
        for k, sd in ipairs(sides) do
            local c = cols[k]; local t = piece(o, "OVERLAY", c[1], c[2], c[3], 1)
            t:SetPoint(sd[1], o, sd[1]); t:SetPoint(sd[2], o, sd[2])
            if sd[3] then t:SetWidth(sd[3]) else t:SetHeight(sd[4]) end
        end
    end
    local function edgeTiles(o, c1, c2, size, slant)   -- squares round the edge, two colours taking turns (slant: turned, for stripes)
        local W, H = o:GetWidth(), o:GetHeight(); if (W or 0) < 8 then W, H = 36, 36 end
        local n = math.floor(W / size)
        local k = 0
        local function sq(x, y)
            k = k + 1
            local c = (k % 2 == 0) and c1 or c2
            local t = piece(o, "OVERLAY", c[1], c[2], c[3], 1)
            t:SetSize(size, size); t:SetPoint("TOPLEFT", o, "TOPLEFT", x, -y)
            if slant and t.SetRotation then pcall(t.SetRotation, t, math.rad(45)) end
        end
        for a = 0, n - 1 do sq(a * size, 0) end
        for a = 1, n - 1 do sq(W - size, a * size) end
        for a = n - 2, 0, -1 do sq(a * size, H - size) end
        for a = n - 2, 1, -1 do sq(0, a * size) end
    end
    local function bar(o, r, g, b, a, x, y, w, h)   -- a piece of a picture, from the slot's centre (on the picture layer, shown only while empty)
        local p = o.pic or o
        local t = piece(p, "ARTWORK", r, g, b, a); t:SetSize(w, h); t:SetPoint("CENTER", p, "CENTER", x, y); return t
    end
    local function overlayOn(btn, d)
        overlays[btn] = overlays[btn] or {}
        local o = overlays[btn][d.kind]
        if not o then
            o = CreateFrame("Frame", nil, btn)
            o:SetAllPoints(btn); o:SetFrameLevel(btn:GetFrameLevel() + 5); o.parts = {}
            o.pic = CreateFrame("Frame", nil, o); o.pic:SetAllPoints(o); o.pic.parts = {}   -- v201 the faint picture, only while empty
            local look = d.look
            if look == "four" then
                edgeSolid(o, { { 1, 0, 0 }, { 0.71, 0.49, 1 }, { 0, 0.71, 1 }, { 1, 0.6, 0.24 } }, 4)   -- red, lavender, blue, VCF orange
            elseif look == "checker" then
                edgeTiles(o, { 0.88, 0.12, 0.12 }, { 1, 1, 1 }, 4, false)
                bar(o, 0.88, 0.12, 0.12, 0.35, 0, 0, 18, 18); bar(o, 1, 1, 1, 0.45, 0, 0, 4, 14); bar(o, 1, 1, 1, 0.45, 0, 0, 14, 4)   -- a faint cross
            elseif look == "stripes" then
                edgeTiles(o, { 0.18, 0.42, 1 }, { 1, 1, 1 }, 4, true)
                -- a faint home: a roof (a turned square, half hidden) over a house
                local roof = bar(o, 0.18, 0.42, 1, 0.35, 0, 4, 12, 12); if roof.SetRotation then pcall(roof.SetRotation, roof, math.rad(45)) end
                bar(o, 0.18, 0.42, 1, 0.35, 0, -5, 14, 10); bar(o, 0, 0, 0, 0.5, 0, -7, 4, 6)
            elseif look == "glow" then
                local g = o:CreateTexture(nil, "OVERLAY")
                g:SetTexture("Interface\\Buttons\\UI-ActionButton-Border"); g:SetBlendMode("ADD"); g:SetVertexColor(d.r, d.g, d.b, 1)
                g:SetPoint("CENTER", o, "CENTER"); g:SetSize((btn:GetWidth() or 36) * 1.8, (btn:GetHeight() or 36) * 1.8); o.parts[#o.parts + 1] = g
                -- a faint U-shaped saddle with stirrups
                local a = 0.35
                bar(o, d.r, d.g, d.b, a, -8, 3, 4, 12); bar(o, d.r, d.g, d.b, a, 8, 3, 4, 12); bar(o, d.r, d.g, d.b, a, 0, -3, 20, 4)
                bar(o, d.r, d.g, d.b, a, -6, -8, 2, 6); bar(o, d.r, d.g, d.b, a, 6, -8, 2, 6)
                bar(o, d.r, d.g, d.b, a, -6, -12, 6, 2); bar(o, d.r, d.g, d.b, a, 6, -12, 6, 2)
            else
                edgeSolid(o, { { d.r, d.g, d.b }, { d.r, d.g, d.b }, { d.r, d.g, d.b }, { d.r, d.g, d.b } }, 3)
            end
            if d.icon then   -- the game's own picture, faint (eat, drink, potion)
                local tex
                pcall(function() tex = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(d.icon)) or (GetItemIcon and GetItemIcon(d.icon)) end)
                local ic = o.pic:CreateTexture(nil, "ARTWORK"); ic:SetPoint("TOPLEFT", 5, -5); ic:SetPoint("BOTTOMRIGHT", -5, 5)
                ic:SetTexture(tex or d.file); ic:SetDesaturated(true); ic:SetAlpha(0.35)
                if d.look ~= "four" then ic:SetVertexColor(d.r, d.g, d.b) end
                o.parts[#o.parts + 1] = ic
            end
            overlays[btn][d.kind] = o
        end
        o:Show()
        return o
    end
    local function update()
        if type(ZenVCIExportDB) ~= "table" then return end
        pcall(ZenVCIDed.placeAuto)
        for _, set in pairs(overlays) do for _, o in pairs(set) do o:Hide() end end
        local used = {}
        for _, d in ipairs(ZenVCIDed) do
            local frame = ZenVCIDed.home(d)
            local btn = frame and _G[frame]
            if btn and not used[btn] then   -- v201 (user: the outline shows "always"; the picture only when empty)
                used[btn] = true
                local o = overlayOn(btn, d)
                if o and o.pic then o.pic:SetShown(ZenVCIDed.state(d, frame) == "empty") end
            end
        end
    end
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORM", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function() pcall(update) end)
end

local function offerPlacement()
    if offeredThisSession or not readyToOffer or InCombatLockdown() or ZenVCIExportDB._boxesOff then return end
    if ZenVCIExportDB._noask and ZenVCIExportDB._noask[charKey()] then return end
    local plan, skipped, nbars = makePlan()
    if nbars == 0 or #plan == 0 then return end
    offeredThisSession = true
    planned = plan
    lastBoxAt = GetTime and GetTime() or nil
    -- v39 a character the voice commander listed in ZENVCI_AUTOPLACE gets its spells placed by itself, no typing: only into EMPTY bar slots, only spells with no key a voice
    -- command can use (the plan above), and it says so in the chat. /zenvci undo takes them away.
    if ZENVCI_AUTOPLACE and (ZENVCI_AUTOPLACE[UnitGUID and UnitGUID("player") or ""] or ZENVCI_AUTOPLACE[UnitName("player") or ""]) then
        doPlace()
        return
    end
    -- v34 NO question box. A StaticPopup is blocked by the game in controller mode (ADDON_ACTION_FORBIDDEN SetPreferredGamepadInteractTarget, found 2026-10-13 and again
    -- 2026-10-19 when the new free-key check made the offer appear for a second character) and the guard then switches the hidden keys off. A line in the chat instead.
    say(#plan .. " of your spells have no key a voice command can use. Say NEW SPELLS (VCF asks first), or type  /zenvci bars  to see where they would go.")
end


-- ===================================================================================================================
-- HIDDEN COMMAND BUTTONS: emotes, /cast and /use run from a key with no chat box. Only after YOU say yes (the box, or
-- /zenvci emotes yes). The keys are OVERRIDE bindings: they are not written into your saved key bindings at all, the add-on
-- simply applies them each time you log in. Undo with /zenvci undo. If the game ever blocks one of these steps, the add-on
-- records which one and switches this feature off by itself.
-- ===================================================================================================================
local buttonOwner = CreateFrame("Frame", "ZenVCIButtonOwner")
local lastApplied = 0

local function buttonsOff() return ZenVCIExportDB._buttonsOff and true or false end

-- v39 THE PET BAR. A pet's abilities (Growl, Cower, Dust Cloud) and its commands (Attack, Follow, Stay, Passive ...) live on the PET bar, and a hidden "/cast Growl" key was proven
-- not to trigger them. So ten chord keys (Alt+Ctrl+Shift + D E F G H I J K M N) are bound to the ten pet bar buttons the way a bar slot key is, as override bindings (nothing is written
-- to the saved key bindings; they are put back at every login). The export lists each pet bar slot with its key (petBar) so the voice commander can give the pet commands and
-- abilities the right key. Out of combat only (the game does not allow binding in combat).
local PET_KEYS = { "D", "E", "F", "G", "H", "I", "J", "K", "M", "N" }
local petOwner = CreateFrame("Frame", "ZenVCIPetOwner")
local function petKeyFor(i) return PET_KEYS[i] and ("ALT-CTRL-SHIFT-" .. PET_KEYS[i]) or nil end
local function bindPetBar()
    if InCombatLockdown() or buttonsOff() or not ClearOverrideBindings then return end
    pcall(function()
        ClearOverrideBindings(petOwner)
        for i = 1, #PET_KEYS do
            if _G["PetActionButton" .. i] then SetOverrideBindingClick(petOwner, true, petKeyFor(i), "PetActionButton" .. i, "LeftButton") end
        end
    end)
end
petBarRows = function()
    local rows = {}
    pcall(function()
        for i = 1, #PET_KEYS do
            local name, _, isToken = GetPetActionInfo(i)
            if name then
                local label = (isToken and _G[name]) or name
                rows[#rows + 1] = { tostring(i), tostring(name), (isToken and "token" or "spell"), petKeyFor(i), tostring(label) }
            end
        end
    end)
    return rows
end
local function keysWanted() return (ZENVCI_EMOTES_ON == true) or (ZenVCIExportDB._emotesOn == true) end

-- the game tells an add-on exactly what it blocked. Keep that, and stop trying.
local guard = CreateFrame("Frame")
guard:RegisterEvent("ADDON_ACTION_FORBIDDEN")
guard:RegisterEvent("ADDON_ACTION_BLOCKED")
guard:SetScript("OnEvent", function(_, ev, addonName, funcName)
    -- v181 (2026-11-19, user: "I got the blocked interaction notice but not the disable addon message", in the professions window): EVERY block event is
    -- noted, whatever add-on name the game gives it (the one shown came without ours), with the time and the last window action
    pcall(function()
        local l = ZenVCIExportDB._blockedAny or {}; ZenVCIExportDB._blockedAny = l
        l[#l + 1] = date("%Y-%m-%d %H:%M:%S") .. " " .. tostring(ev) .. " addon=" .. tostring(addonName) .. " func=" .. tostring(funcName) .. " last action: " .. tostring(ZenVCIExportDB._lastAct)
        while #l > 50 do table.remove(l, 1) end
    end)
    if addonName == "ZenVCIExport" then
        local since = lastBoxAt and GetTime and string.format("%.0f s after a box of mine was shown", GetTime() - lastBoxAt) or "no box of mine had been shown"
        ZenVCIExportDB._blocked = ZenVCIExportDB._blocked or {}
        while #ZenVCIExportDB._blocked >= 100 do table.remove(ZenVCIExportDB._blocked, 1) end   -- v134 keep the last 100 (was 20)
        ZenVCIExportDB._blocked[#ZenVCIExportDB._blocked + 1] = tostring(ev) .. ": " .. tostring(funcName) .. " (step: " .. tostring(ZenVCIExportDB._step) .. "; last window action: " .. tostring(ZenVCIExportDB._lastAct) .. "; " .. since .. ") " .. tostring(date("%Y-%m-%d %H:%M:%S"))
            .. ((buttonOwner.zvDiag and (" || " .. tostring(buttonOwner.zvDiag()))) or "")   -- v134 what VCF was doing at that moment
        -- v51 the controller's own focus function is refused whenever an add-on touched a window the controller is moving in; that is not a hidden key
        -- going wrong, so the keys stay on (it switched every voice key off in the stress test). Anything else still switches them off.
        if tostring(funcName):find("SetPreferredGamepadInteractTarget") then
            ZenVCIChat("VCFI Helper: the game refused a controller focus change after one of my window actions. I wrote it down. Your voice keys stay on.")
            return
        end
        -- v74 (2026-11-09): this used to switch EVERY hidden key off until the next add-on version (_buttonsOff). One blocked window action
        -- (use() on 2026-11-07) left the person with no working voice keys for two days. Now only my question boxes go off; the keys stay on.
        ZenVCIExportDB._boxesOff = true   -- no question box of mine will be shown again
        ZenVCIChat("VCFI Helper: the game blocked '" .. tostring(funcName) .. "'. I wrote it down for the voice commander. Your voice keys stay on.")
    end
end)

local function step(name) ZenVCIExportDB._step = name end

-- v25 DIAGNOSTICS, so a key that "does nothing" can be understood from the saved file: every time one of my hidden buttons is pressed it is counted (with the time),
-- and the last few red messages the game showed ("Requires a fishing pole", "You cannot do that now"...) are kept. Reads and writes only my own saved data.
local lastClickAt = -100
-- v28 ONE timeline in _casts, newest last (the last 60): each press of a hidden button, and EVERY spell event of the player, each with the time since login and how many
-- seconds after the last hidden press it happened. A cast caused by the key lands within a fraction of a second of its press; one the person made with their own
-- button comes seconds later. (v26 only kept casts within 4 s of a press, which could not tell the two apart.)
local function castNote(text)
    pcall(function()
        ZenVCIExportDB._casts = ZenVCIExportDB._casts or {}
        while #ZenVCIExportDB._casts >= 60 do table.remove(ZenVCIExportDB._casts, 1) end
        local now = GetTime and GetTime() or 0
        ZenVCIExportDB._casts[#ZenVCIExportDB._casts + 1] = date("%H:%M:%S") .. string.format(" t=%.2f  ", now) .. text
    end)
end
-- v38 EVIDENCE for later: every hidden /cast or /use key press is judged 1.5 seconds afterward. For "/cast Name" the game must have started, sent, finished or failed THAT spell
-- (the player's or the pet's: a pet spell like Growl or Cower reports for the pet); for "/use Item" any spell event other than auto attacks counts. Anything else is "none".
-- Matching by name stops an Auto Shot or Attack in the middle of a fight from counting as the key working. Written per character and per command in _hiddenResult
-- {ok, none, at}. This is how we learned Rockbiter Weapon and Fishing cannot be cast from a hidden key; any other command that cannot be shows up here too.
local recentSpellEvents = {}
local IGNORE_EVENT = { ["auto shot"] = true, ["attack"] = true, ["shoot"] = true, ["auto attack"] = true }
local function noteSpellEvent(name)
    recentSpellEvents[#recentSpellEvents + 1] = { at = GetTime and GetTime() or 0, name = (name or ""):lower() }
    while #recentSpellEvents > 60 do table.remove(recentSpellEvents, 1) end
end
local function eventSince(at, want)
    for i = #recentSpellEvents, 1, -1 do
        local e = recentSpellEvents[i]
        if e.at < at then break end
        if want then if e.name == want then return true end
        elseif not IGNORE_EVENT[e.name] then return true end
    end
    return false
end
local function judgeHiddenPress(frame)
    pcall(function()
        if not (frame and frame.GetAttribute and C_Timer and C_Timer.After) then return end
        local mt = frame:GetAttribute("macrotext") or frame.zvText
        if not mt or not (mt:find("^/cast") or mt:find("^/use")) then return end
        local want = mt:match("^/cast%s+(.-)%s*$")
        if want then want = want:gsub("^%[.-%]%s*", ""):gsub("%(.-%)$", ""):lower() end
        local at = GetTime and GetTime() or 0
        C_Timer.After(1.5, function()
            pcall(function()
                ZenVCIExportDB._hiddenResult = ZenVCIExportDB._hiddenResult or {}
                local k = charKey()
                ZenVCIExportDB._hiddenResult[k] = ZenVCIExportDB._hiddenResult[k] or {}
                local r = ZenVCIExportDB._hiddenResult[k][mt] or { ok = 0, none = 0 }
                if eventSince(at, want) then r.ok = r.ok + 1 else r.none = r.none + 1 end
                r.at = date("%Y-%m-%d %H:%M:%S")
                ZenVCIExportDB._hiddenResult[k][mt] = r
            end)
        end)
    end)
end
local function noteClick(id, frame)
    lastClickAt = GetTime and GetTime() or 0
    if id == "click_staticpopup1button1" then ZenVCIPopYesAt = lastClickAt elseif id == "click_zenvciselect" then ZenVCIPopSelectAt = lastClickAt end   -- v236
    judgeHiddenPress(frame)
    castNote("PRESS of hidden button " .. tostring(id))
    pcall(function()
        ZenVCIExportDB._clicks = ZenVCIExportDB._clicks or {}
        local c = ZenVCIExportDB._clicks[id]
        if not c then c = { n = 0 }; ZenVCIExportDB._clicks[id] = c end
        c.n = c.n + 1
        c.at = date("%Y-%m-%d %H:%M:%S")
        -- v27 what kind of button it was at the moment of the press (macro / action slot N / spell), so a press that did nothing can be explained
        if frame and frame.GetAttribute then
            c.type = tostring(frame:GetAttribute("type"))
            c.action = tostring(frame:GetAttribute("action"))
            c.spell = tostring(frame:GetAttribute("spell"))
            c.macro = tostring(frame:GetAttribute("macrotext") or frame.zvText)
            c.item = tostring(frame:GetAttribute("item"))
        end
    end)
end
-- v26 what the game did with the spell after a hidden button was pressed: the player's own cast events (sent, started, failed, interrupted, stopped...) in the 4 seconds
-- after a press, with the spell number and name. Kept as the last 30 in _casts. Only my own saved data is written.
local castFrame = CreateFrame("Frame")
for _, e in ipairs({ "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_CHANNEL_STOP",
                     "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_SUCCEEDED" }) do
    pcall(function() if castFrame.RegisterUnitEvent then castFrame:RegisterUnitEvent(e, "player", "pet") else castFrame:RegisterEvent(e) end end)
end
castFrame:SetScript("OnEvent", function(_, ev, unit, a, b, c)
    if unit ~= "player" and unit ~= "pet" then return end
    pcall(function()
        local id = (ev == "UNIT_SPELLCAST_SENT") and c or b      -- SENT carries the target first: (unit, target, castGUID, spellID); the others (unit, castGUID, spellID)
        local name
        if id and C_Spell and C_Spell.GetSpellName then name = C_Spell.GetSpellName(id) end
        if id and not name and GetSpellInfo then name = GetSpellInfo(id) end
        noteSpellEvent(name)
        local since = (GetTime and GetTime() or 0) - lastClickAt
        castNote(string.format("%-14s spell %s %s   (%s)", (ev:gsub("^UNIT_SPELLCAST_", "")), tostring(id), tostring(name),
            since < 10 and string.format("+%.2fs after the last hidden press", since) or string.format("%.0fs after the last hidden press, so the key did not cause it", since)))
    end)
end)
local errFrame = CreateFrame("Frame")
pcall(function() errFrame:RegisterEvent("UI_ERROR_MESSAGE") end)
errFrame:SetScript("OnEvent", function(_, ev, a, b)
    if ev ~= "UI_ERROR_MESSAGE" then return end
    pcall(function()
        local msg = (type(b) == "string" and b) or (type(a) == "string" and a) or "?"
        ZenVCIExportDB._errors = ZenVCIExportDB._errors or {}
        while #ZenVCIExportDB._errors >= 12 do table.remove(ZenVCIExportDB._errors, 1) end
        ZenVCIExportDB._errors[#ZenVCIExportDB._errors + 1] = date("%H:%M:%S") .. "  " .. msg
    end)
end)


-- "/dance" -> "DANCE": the game lists every emote with its commands and its token
local NOT_EMOTES = {}
for w in ("cast use castsequence castrandom startattack stopattack stopcasting stopmacro equip equipslot target targetenemy targetfriend focus clearfocus assist cancelaura cancelform dismount userandom petattack petfollow petstay reload console run script click logout quit camp random roll tar assisttarget"):gmatch("%S+") do NOT_EMOTES[w] = true end
local emoteTokens
local function emoteToken(word)
    if not emoteTokens then
        emoteTokens = {}
        for i = 0, 500 do
            local tok = _G["EMOTE" .. i .. "_TOKEN"]
            if tok then
                for c = 1, 4 do
                    local cmd = _G["EMOTE" .. i .. "_CMD" .. c]
                    if cmd then emoteTokens[cmd:lower()] = tok end
                end
            end
        end
    end
    local tok = emoteTokens[(word or ""):lower()]
    if tok then return tok end
    -- the game's emote list could not be read: for a plain word that is clearly not a spell/target/UI command, the emote's
    -- token is that word in capitals (/dance -> DANCE). A wrong guess does nothing.
    local w = (word or ""):lower():gsub("^/", "")
    if next(emoteTokens) == nil and not NOT_EMOTES[w] then return w:upper() end
    return nil
end

-- v24 A profession ability such as Fishing is not in the spellbook list the game gives an add-on, so "/cast Fishing" may not find it by name. The same
-- ability sits on one of the person's own bar buttons, and pressing THAT button's action casts exactly the right thing. So for a plain "/cast Name" whose
-- spell is not in the spellbook list, the hidden key presses the action slot that holds it. Everything else stays a macro, as before.
local zvKnown, zvKnownAt
local function knownCached()
    local t = GetTime and GetTime() or 0
    if not zvKnown or not zvKnownAt or t - zvKnownAt > 2 then zvKnown = knownSpells(); zvKnownAt = t end
    return zvKnown
end

local function slotOfSpell(name)
    local want = name:lower()
    for slot = 1, 400 do
        local ok, kind, id = pcall(GetActionInfo, slot)
        if ok and kind == "spell" and id and id ~= 0 then
            local n
            if C_Spell and C_Spell.GetSpellName then n = C_Spell.GetSpellName(id) end
            if not n and GetSpellInfo then n = GetSpellInfo(id) end
            if n and n:lower() == want then return slot end
        end
    end
    return nil
end

local function slotOfItem(name)
    local want = name:lower()
    for slot = 1, 400 do
        local ok, kind, id = pcall(GetActionInfo, slot)
        if ok and kind == "item" and id and id ~= 0 then
            local n
            if C_Item and C_Item.GetItemNameByID then n = C_Item.GetItemNameByID(id) end
            if not n and GetItemInfo then n = GetItemInfo(id) end
            if n and n:lower() == want then return slot end
        end
    end
    return nil
end

-- v188 (2026-11-23, user: "it is worth the risk of having a spell fire in the wrong stance or form"): KEY SHARING. One hidden key holds abilities the game
-- never allows at the same moment, as the game's own macro. VCF names the stance or form ([zvform:Cat Form]); the number differs per character (it depends
-- on the forms learned), so it is looked up here, out of combat, and again when the forms change.
ZenVCIShare = { list = {} }
do
    local S = ZenVCIShare
    local function formIndex()
        local t, n = {}, (GetNumShapeshiftForms and GetNumShapeshiftForms()) or 0
        for i = 1, n do
            local _, b, _, d = GetShapeshiftFormInfo(i)
            local name = type(b) == "string" and b or nil
            if not name and type(d) == "number" then name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(d)) or (GetSpellInfo and GetSpellInfo(d)) end
            if not name then local _, _, _, sid = GetShapeshiftFormInfo(i); if type(sid) == "number" then name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(sid)) or (GetSpellInfo and GetSpellInfo(sid)) end end
            if name then t[name:lower()] = i end
        end
        return t
    end
    function S.resolve(text)
        -- v194 the shooting key: [zvequip:3] becomes [equipped:Guns] in the game's own language (weapon subclass names from the game)
        text = text:gsub("%[zvequip:(%d+)%]", function(n)
            local nm; pcall(function() nm = (C_Item and C_Item.GetItemSubClassInfo and C_Item.GetItemSubClassInfo(2, tonumber(n))) or (GetItemSubClassInfo and GetItemSubClassInfo(2, tonumber(n))) end)
            return nm and ("[equipped:" .. nm .. "]") or "[equipped:none]"
        end)
        if not text:find("zvform:", 1, true) then return text end
        local idx = formIndex()
        return (text:gsub("%[zvform:([^%]]+)%]", function(list)
            local nums = {}
            for nm in list:gmatch("[^/]+") do local i = idx[nm:lower()]; if i then nums[#nums + 1] = tostring(i) end end
            return "[form:" .. (#nums > 0 and table.concat(nums, "/") or "99") .. "]"   -- a form not learned yet never matches
        end))
    end
    -- true when this shared key's text holds the spell (its parts with the conditions taken off)
    function S.has(text, name)
        if type(text) ~= "string" or not text:find("^/cast%s*%[") then return false end
        local want = name:lower()
        for part in text:gsub("^/cast%s*", ""):gmatch("[^;]+") do
            if part:gsub("%b[]", ""):match("^%s*(.-)%s*$"):lower() == want then return true end
        end
        return false
    end
    function S.rebuild()
        if InCombatLockdown() then S.pending = true return end
        S.pending = nil
        for _, e in ipairs(S.list) do pcall(e) end
    end
    local ev = CreateFrame("Frame")
    for _, n in ipairs({ "UPDATE_SHAPESHIFT_FORMS", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD" }) do pcall(ev.RegisterEvent, ev, n) end
    ev:SetScript("OnEvent", function(_, e) if e == "PLAYER_REGEN_ENABLED" and not S.pending then return end; S.rebuild() end)
end

local function setButtonAction(f, b)
    f.zvText = b.text
    -- v188 a shared key: the game's macro with the stance and form numbers of this character
    if b.text:find("^/cast%s*%[") then
        f:SetAttribute("type", "macro"); f:SetAttribute("macrotext", ZenVCIShare.resolve(b.text)); f:SetAttribute("action", nil); f:SetAttribute("spell", nil)
        f.zvSlot = nil
        if not f.zvShareListed then
            f.zvShareListed = true
            local S = ZenVCIShare
            S.list[#S.list + 1] = function() if not InCombatLockdown() and f.zvText and f.zvText:find("^/cast%s*%[") then f:SetAttribute("macrotext", S.resolve(f.zvText)) end end
        end
        return
    end
    -- TESTING (v25): four different ways to cast one ability, named in the button's text ("/vcfslot Fishing"), so the person can say each one and we learn which
    -- way the game accepts. slot = press the bar slot that holds it; id = cast by its spell number; spell = cast by its name as a spell; macro = "/cast Name".
    local tmode, tname = b.text:match("^/vcf(%a+)%s+(.-)%s*$")
    if tmode and tname and tname ~= "" then
        local tslot = slotOfSpell(tname)
        local tid
        if tslot then local _, sid = GetActionInfo(tslot); tid = sid end
        f:SetAttribute("type", "macro"); f:SetAttribute("macrotext", "/cast " .. tname); f:SetAttribute("action", nil); f:SetAttribute("spell", nil)   -- the fallback
        if tmode == "slot" and tslot then f:SetAttribute("type", "action"); f:SetAttribute("action", tslot); f:SetAttribute("macrotext", nil)
        elseif tmode == "id" and tid then f:SetAttribute("type", "spell"); f:SetAttribute("spell", tid); f:SetAttribute("macrotext", nil)
        elseif tmode == "spell" then f:SetAttribute("type", "spell"); f:SetAttribute("spell", tname); f:SetAttribute("macrotext", nil) end
        f.zvSlot = tslot
        return
    end
    -- a plain "/use Item Name" (no brackets, semicolons or numbers): press the bar slot holding the item, else use the item by name
    local useName = b.text:match("^/use%s+(.-)%s*$")
    if useName and useName ~= "" and not useName:find("[%[%];,]") and not useName:find("^%d") then
        local islot = slotOfItem(useName)
        if islot then
            f:SetAttribute("type", "action"); f:SetAttribute("action", islot); f:SetAttribute("macrotext", nil); f:SetAttribute("item", nil)
            f.zvSlot = islot
        else
            f:SetAttribute("type", "item"); f:SetAttribute("item", useName); f:SetAttribute("macrotext", nil); f:SetAttribute("action", nil)
            f.zvSlot = nil
        end
        return
    end
    -- v153 (2026-11-17, Gallagar: "get prot" pressed this button 13 times, "/equip Outrunner's Shield", and the game never put the shield on, with no error,
    -- while "/equip Bronze Mace" from the same kind of button works): an "/equip" whose item name has an apostrophe equips by the item's number instead.
    -- Widened the same day (user: "let's do that with all weapons, trinkets, off hands and shields"): those always equip by the item's number.
    local equipName = b.text:match("^/equip%s+(.-)%s*$")
    if equipName then
        local want, eid = equipName:lower(), nil
        local function nameOf(id, link)
            local n
            pcall(function() n = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and (GetItemInfo(id))) end)
            if (not n or n == "") and link then n = link:match("%[(.-)%]") end
            return n
        end
        pcall(function()
            for slot = 1, 19 do
                local id = GetInventoryItemID and GetInventoryItemID("player", slot)
                if not eid and id then local n = nameOf(id, GetInventoryItemLink and GetInventoryItemLink("player", slot)); if n and n:lower() == want then eid = id end end
            end
            for bag = 0, 4 do
                local cnt = (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerNumSlots(bag)) or 0
                for s = 1, cnt do
                    local info = not eid and C_Container.GetContainerItemInfo(bag, s)
                    if info and info.itemID then local n = nameOf(info.itemID, info.hyperlink); if n and n:lower() == want then eid = info.itemID end end
                end
            end
        end)
        local loc
        if eid then pcall(function() local _, _, _, l = GetItemInfoInstant(eid); loc = l end) end
        local byNumber = { INVTYPE_WEAPON = true, INVTYPE_2HWEAPON = true, INVTYPE_WEAPONMAINHAND = true, INVTYPE_WEAPONOFFHAND = true, INVTYPE_SHIELD = true,
                           INVTYPE_HOLDABLE = true, INVTYPE_TRINKET = true, INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true }
        if eid and (equipName:find("'", 1, true) or byNumber[loc or ""]) then
            f:SetAttribute("type", "macro"); f:SetAttribute("macrotext", "/equip item:" .. eid); f:SetAttribute("action", nil)
            f.zvSlot = nil
            return
        end
    end
    local castName = b.text:match("^/cast%s+(.-)%s*$")
    if castName and castName:find("[%[%];,]") then castName = nil end   -- only a plain "/cast Name"
    local slot
    if castName and castName ~= "" and not knownCached()[castName] then slot = slotOfSpell(castName) end
    if slot then
        f:SetAttribute("type", "action"); f:SetAttribute("action", slot); f:SetAttribute("macrotext", nil)
        f.zvSlot = slot
    else
        f:SetAttribute("type", "macro"); f:SetAttribute("macrotext", b.text); f:SetAttribute("action", nil)
        f.zvSlot = nil
    end
end

-- v31 THE QUEST BUTTON. With a controller the quest window is answered by the controller's A button, and "/click QuestFrameAcceptButton" found nothing to click
-- (the key arrived and the click ran, the log proved it, yet no quest was accepted). So the key now does what the player means: click whichever quest button is
-- on screen (Accept, Continue, Complete Quest); with the controller those buttons are hidden, so it asks the game itself: hand in the quest (Continue, then the
-- reward when there is nothing to choose) or accept the one on offer. It also writes down which quest and
-- dialog windows were visible and what it did (_quest in the saved data), so that a failure is explained rather than silent.
-- v122 the quest greeting list (its functions are filled in further down, where the outline code is)
local QG = {}
-- v294 (user, 2026-12-02: "I cant see faint", the outline box showed a quest name dark on dark): a name copied from the game keeps the game's colour
-- codes, which win over the colour our box asks for. They are taken out, so every title in the box is drawn white.
function QG.plain(v) return (tostring(v):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
-- 2026-11-11 (user: "the hint of what to say from the users own control panel is a huge help"): this character's own words for a command
-- (written by the voice commander into ZENVCI_CHAR_WORDS), else the usual word
function QG.word(name, fallback)
    local gid = UnitGUID and UnitGUID("player")
    local who = UnitName and UnitName("player")
    local w = ZENVCI_CHAR_WORDS and ((gid and ZENVCI_CHAR_WORDS[gid]) or (who and ZENVCI_CHAR_WORDS[who]))
    local v = w and w[tostring(name):lower()]
    return (type(v) == "string" and v ~= "") and v or fallback
end
-- v229 (2026-11-24, user: "the activation word is below it NOT spoken and in high contrast color font of player choosing"): under a tooltip's title,
-- the player's own words for the command of that name (a spell, an item ...), in their colour. Never read aloud (RQ.tipLines skips it).
function QG.sayLine(t, add)
    t.zvSayText = nil   -- VCFI: the line added is remembered, so read aloud skips it in any language
    pcall(function()
        local nm = t.GetName and t:GetName(); if not nm then return end
        local l1 = _G[nm .. "TextLeft1"]
        local title = l1 and l1.GetText and l1:GetText()
        if type(title) ~= "string" or title == "" then return end
        title = title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("^%s+", ""):gsub("%s+$", "")
        local w = QG.word(title, nil)
        if not w then return end
        local hex = type(ZENVCI_TIP) == "table" and type(ZENVCI_TIP.say) == "string" and ZENVCI_TIP.say:match("^%x%x%x%x%x%x$") or "2ee6d6"
        local r, g, b = tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
        local line = QG.tr('Say "' .. w .. '"')   -- VCFI: in the game's language (Say "{0}")
        t.zvSayText = line
        ;(add or t.AddLine)(t, line, r, g, b, true)
    end)
end
-- 2026-11-11 (user: "IT NEEDS TO BE AGILE, PLAYERS CHANGE WORDING ALL THE TIME"): every hint writes a command as {Command Name:usual words}
-- 2026-11-11: the game's language for the helper's own lines ("fr", "de", "es", "zh-CN", "zh-TW"), or false for English
function QG.lang()
    if QG._lang == nil and ZENVCI_HELPER_LANG and ZENVCI_TEXT and ZENVCI_TEXT[ZENVCI_HELPER_LANG] then QG._lang = ZENVCI_HELPER_LANG end   -- the switch in VCFI
    if QG._lang == nil then
        local l = GetLocale and GetLocale() or "enUS"
        QG._lang = (l == "frFR" and "fr") or (l == "deDE" and "de") or ((l == "esES" or l == "esMX") and "es") or (l == "zhCN" and "zh-CN") or (l == "zhTW" and "zh-TW") or false
    end
    return QG._lang
end
-- a line in the game's language (ZENVCI_TEXT, VCFI only): the whole line, else a line with changing parts ({0}, {1} ...), else English as it is
function QG.tr(text)
    if type(text) ~= "string" or text == "" or not ZENVCI_TEXT then return text end
    local lang = QG.lang()
    local t = lang and ZENVCI_TEXT[lang]
    if not t then return text end
    local x = t[text]
    if x then return x end
    QG._pat = QG._pat or {}
    if not QG._pat[lang] then
        local list = {}
        for en, tr in pairs(t) do
            if en:find("{%d}") then
                local order = {}
                local pat = en:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"):gsub("{(%d)}", function(n) order[#order + 1] = tonumber(n); return "(.-)" end)
                list[#list + 1] = { pat = "^" .. pat .. "$", order = order, tr = tr, len = #en }
            end
        end
        table.sort(list, function(a, b) return a.len > b.len end)
        QG._pat[lang] = list
    end
    for _, e in ipairs(QG._pat[lang]) do
        local caps = { text:match(e.pat) }
        if #caps > 0 and #caps == #e.order then
            local byN = {}
            for k, n in ipairs(e.order) do byN[n] = t[caps[k]] or caps[k] end   -- a changing part that is itself a line is translated too
            return (e.tr:gsub("{(%d)}", function(n) return byN[tonumber(n)] or "" end))
        end
    end
    return text
end
-- VCFI: true for a "Say ..." line in English or in the language the helper shows (Dites, Sag, Di, the Chinese say, the Japanese to iu)
function QG.isSay(line)
    if type(line) ~= "string" then return false end
    if line:find("^%s*[Ss]ay ") then return true end
    local l = QG.lang()
    if l == "fr" then return line:find("^%s*Dites ") ~= nil end
    if l == "de" then return line:find("^%s*Sage? ") ~= nil end
    if l == "es" then return line:find("^%s*Di ") ~= nil end
    if l == "zh-CN" then return line:find("^%s*\232\175\180") ~= nil end
    if l == "zh-TW" then return line:find("^%s*\232\170\170") ~= nil end
    if l == "ja" then return line:find("\227\129\168\232\168\128", 1, true) ~= nil end
    return false
end
function QG.say(text)
    if type(text) ~= "string" or not text:find("{", 1, true) then return text end
    return (text:gsub("{([^:{}]+):([^{}]+)}", function(n, d) return QG.word(n, d) end))
end
-- v171 (2026-11-18, user: "the hint text in game needs to suggest it too where and if applicable", "I guess add, 'select' may work here"): one hint line when a
-- quest page opens, in this character's own words. Display only.
do
    local function hint(t) if DEFAULT_CHAT_FRAME then ZenVCIChat(QG.say(QG.tr(t))) end end
    local qev = CreateFrame("Frame")
    qev:RegisterEvent("QUEST_DETAIL"); qev:RegisterEvent("QUEST_PROGRESS"); qev:RegisterEvent("QUEST_COMPLETE")
    qev:SetScript("OnEvent", function(_, ev)
        local function say()
            pcall(function()
                if ev == "QUEST_DETAIL" then
                    hint("|cff2ee6d6VCF:|r to accept this quest, say {Accept this quest:accept this quest}. {Select:select} may work here.")
                elseif ev == "QUEST_PROGRESS" then
                    hint("|cff2ee6d6VCF:|r to go on, say {Complete (short):complete}. {Select:select} may work here.")
                elseif (GetNumQuestChoices and GetNumQuestChoices() or 0) > 1 then
                    hint("|cff2ee6d6VCF:|r choose a reward: say {Start Move:start move}, move to one, say {Select:select}, then {Complete (short):complete}.")
                else
                    hint("|cff2ee6d6VCF:|r to hand it in, say {Complete (short):complete}. {Select:select} may work here.")
                end
            end)
        end
        if C_Timer and C_Timer.After then C_Timer.After(0.2, say) else say() end
    end)
end
local QUEST_BUTTONS = { "QuestFrameAcceptButton", "QuestFrameCompleteButton", "QuestFrameCompleteQuestButton" }
local function questStep()
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing", shown = {}, seen = {} }
    pcall(function()
        for _, n in ipairs({ "GossipFrame", "QuestFrame", "QuestFrameDetailPanel", "QuestFrameProgressPanel", "QuestFrameRewardPanel", unpack(QUEST_BUTTONS) }) do
            local fr = _G[n]
            rec.shown[#rec.shown + 1] = n .. "=" .. (fr and ((fr.IsVisible and fr:IsVisible()) and "shown" or "hidden") or "missing")
        end
        -- every window on screen with Quest, Gossip, Dialog or Gamepad in its name, so the real one can be told from the list
        for _, fr in ipairs({ UIParent:GetChildren() }) do
            local nm = not (fr.IsForbidden and fr:IsForbidden()) and fr.GetName and fr:GetName()   -- v176 (2026-11-18, user: "Yes, build it"): never touch a window the game marks forbidden to add-ons
            if nm and fr.IsVisible and fr:IsVisible() and (nm:find("Quest") or nm:find("Gossip") or nm:find("Dialog") or nm:find("GamePad") or nm:find("Gamepad")) and #rec.seen < 25 then
                rec.seen[#rec.seen + 1] = nm
            end
        end
    end)
    -- v59 (2026-11-06, user: "can I just get an accept on those loot windows to take the item?"): the game sometimes leaves the loot window open with Auto Loot on
    -- (the v58 notes showed it deciding that by itself, per session). With a loot window open, Accept takes every item in it.
    local nLoot = GetNumLootItems and GetNumLootItems() or 0
    if nLoot > 0 and LootSlot then
        local took = 0
        for i = nLoot, 1, -1 do
            local ok = pcall(LootSlot, i)
            if ok then took = took + 1 end
        end
        rec.acted = "loot window: took " .. took .. " of " .. nLoot
        ZenVCIExportDB._quest = rec
        return
    end
    if QG.open and QG.open() then   -- v122 the quest greeting list: accept opens the chosen quest, as select does (QG is filled in further down)
        local e = QG.chosen()
        rec.acted = "quest list: " .. (e and QG.pick(e) or (QG.first() or "no quest lines found"))
        ZenVCExportDB._quest = rec
        return
    end
    -- v227 several rewards and none chosen yet, but one is outlined: choose that one now, so the game's Complete Quest button does not refuse ("You must choose a reward")
    if QG.rewardPick and (GetNumQuestChoices and GetNumQuestChoices() or 0) > 1 and QuestInfoFrame and (QuestInfoFrame.itemChoice or 0) == 0 then
        pcall(QG.rewardPick, "complete")
    end
    for _, n in ipairs(QUEST_BUTTONS) do
        local btn = _G[n]
        if btn and btn.IsVisible and btn:IsVisible() and (not btn.IsEnabled or btn:IsEnabled()) then
            local ok, err = pcall(btn.Click, btn)
            rec.acted = n .. (ok and " clicked" or (" failed: " .. tostring(err)))
            break
        end
    end
    local function up(n) local fr = _G[n]; return fr and fr.IsVisible and fr:IsVisible() end
    if rec.acted == "nothing" and up("QuestFrameRewardPanel") and GetQuestReward then
        -- handing in: the reward is taken only when there is nothing to choose (or one thing); with several rewards the choice is yours, so nothing is done
        local nch = GetNumQuestChoices and GetNumQuestChoices() or 0
        local chosen = QuestInfoFrame and QuestInfoFrame.itemChoice or 0
        if nch > 1 and chosen > 0 then   -- v106: the reward you selected (start move, select)
            local ok, err = pcall(GetQuestReward, chosen)
            rec.acted = "GetQuestReward(" .. chosen .. ") " .. (ok and "called" or ("failed: " .. tostring(err)))
        elseif nch > 1 then
            rec.acted = "reward window with " .. nch .. " rewards to choose from: left for you to choose"
            if DEFAULT_CHAT_FRAME then ZenVCIChat(QG.say(QG.tr("|cff2ee6d6VCF:|r choose a reward first: say {Start Move:start move}, move to one, say {Select:select}, then {Complete (short):complete}"))) end
        else
            local ok, err = pcall(GetQuestReward, nch == 1 and 1 or nil)
            rec.acted = "GetQuestReward() " .. (ok and "called" or ("failed: " .. tostring(err)))
        end
    elseif rec.acted == "nothing" and up("QuestFrameProgressPanel") and CompleteQuest then
        local ok, err = pcall(CompleteQuest)
        rec.acted = "CompleteQuest() " .. (ok and "called" or ("failed: " .. tostring(err)))
    elseif rec.acted == "nothing" and AcceptQuest then
        local ok, err = pcall(AcceptQuest)
        rec.acted = "AcceptQuest() " .. (ok and "called" or ("failed: " .. tostring(err)))
    end
    ZenVCIExportDB._quest = rec
end

-- v32 BACK: what the controller's B button does on the NPC windows (the gossip window and the quest window): close it. Only those two are closed; with neither on
-- screen nothing happens (it never sends Escape, which would open the game menu). What it did is written down as _back in the saved data.
-- v120 EDIT LAYOUT BY VOICE (the functions are below, after the outline)
local EM = { on = false }

local function backStep()
    if EM.on and EM.cancel then EM.cancel() return end   -- v120 while editing, "back" is "cancel editing"
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    local function up(n) local fr = _G[n]; return fr and fr.IsVisible and fr:IsVisible() end
    pcall(function()
        if up("QuestFrame") and CloseQuest then
            CloseQuest(); rec.acted = "CloseQuest()"
        elseif up("GossipFrame") then
            if C_GossipInfo and C_GossipInfo.CloseGossip then C_GossipInfo.CloseGossip()
            elseif CloseGossip then CloseGossip() end
            rec.acted = "CloseGossip()"
        end
    end)
    if rec.acted == "nothing" and QG.zm("IsOpen") then QG.zm("Close"); rec.acted = "dungeon map closed" end   -- v268
    ZenVCIExportDB._back = rec
end

-- v46 the marker: which talk line or vendor item VCFI points at. Cleared when the window closes.
local mark = { kind = nil, i = 0 }
ZenVCIMsg.tr = function(t) return QG.tr and QG.tr(t) or t end   -- v172 the message box speaks the player's language
local function isUp(n) local fr = _G[n]; return fr and fr.IsVisible and fr:IsVisible() end
local function say1(t) if DEFAULT_CHAT_FRAME then ZenVCIChat("|cff2ee6d6VCF:|r " .. QG.say(QG.tr(t))) end end
-- v268 ZENMAPS (user, 2026-12-24: "let's make a separate addon. if both installed and enabled, can vcf still call it open with voice?"; "or by the GOTO menu"):
-- a separate add-on that shows a map of a dungeon with the route. Only its table ZenMapsAPI is ever called, and only when it is there. Nothing is done in the game.
function QG.zm(what, ...)
    local A = _G.ZenMapsAPI
    local f = type(A) == "table" and A[what]
    if type(f) ~= "function" then return nil end
    local ok, a, b = pcall(f, ...)
    if ok then return a, b end
end
function QG.zmTold()   -- after the map opened or changed: its title in the messages, and the words that work on the map's bottom line
    QG.zm("Hint", QG.say(QG.tr("Say {Dungeon Map:dungeon map} to close it, {Next Part:next part} or {Last Part:last part}. {Move Up:move up}, {Move Down:move down}, {Move Left:move left} and {Move Right:move right} look around, {Read Quest:read quest} reads this aloud")))
    local t = QG.zm("Text")
    if type(t) == "string" and t ~= "" then say1(t) end
end
function QG.zmCan()   -- is the add-on there? If not, say so
    if type(_G.ZenMapsAPI) == "table" then return true end
    say1("the dungeon maps are in the add-on ZenMaps. It is not installed, or not ticked in the game's AddOns list")
    return false
end
function QG.zmToggle()
    if not QG.zmCan() then return end
    if QG.zm("Toggle") then QG.zmTold() else say1("dungeon map closed") end
end
function QG.zmStep(by) if QG.zmCan() then QG.zm(by > 0 and "Next" or "Prev"); QG.zmTold() end end
function QG.zmRead()   -- read quest, with nothing else to read: the words under the map
    if not QG.zm("IsOpen") then return false end
    local t, x = QG.zm("Text")
    if type(t) ~= "string" or t == "" then return false end
    QG.zmSpeak(t .. ". " .. (type(x) == "string" and x or ""))
    return true
end
-- v164 (2026-11-17, user: "can i get a box that just displays how much coin I have?", "can it be made and able to be moved?"): the COIN BOX. Read only.
do
    local function db() ZenVCIExportDB._coinBox = ZenVCIExportDB._coinBox or {}; return ZenVCIExportDB._coinBox end
    local f
    local function place()
        local d = db()
        f:ClearAllPoints()
        f:SetPoint(d.point or "CENTER", UIParent, d.rel or "CENTER", d.x or 0, d.y or 0)   -- v165 (user: "maybe go for the middle of the screen")
        f:SetScale(d.scale or 1)
    end
    local function save()
        local p, _, rp, x, y = f:GetPoint(1)
        local d = db(); d.point, d.rel, d.x, d.y = p, rp, x, y
    end
    local function fill()
        if not f then return end
        local m = (GetMoney and GetMoney()) or 0
        -- v166 (user: screenshot 442 showed "2840"; "maybe put copper number in copper color, silver in shiny silver color and gold in metallic gold color"):
        -- the game's GetCoinTextureString gave nothing here, so the text is built: each amount in its coin's colour with the game's coin picture, spaced apart.
        -- Gold shows once there is any, silver once there is gold or silver; copper always.
        local g, sv, c = math.floor(m / 10000), math.floor(m / 100) % 100, m % 100
        local function coin(n, colour, icon) return "|cff" .. colour .. n .. "|r |TInterface\\MoneyFrame\\UI-" .. icon .. "Icon:26:26:0:0|t" end
        local parts = {}
        if g > 0 then parts[#parts + 1] = coin(g, "ffd100", "Gold") end
        if g > 0 or sv > 0 then parts[#parts + 1] = coin(sv, "e6e8fa", "Silver") end
        parts[#parts + 1] = coin(c, "eda55f", "Copper")
        f.text:SetText(table.concat(parts, "    "))
        f:SetWidth(f.text:GetStringWidth() + 40); f:SetHeight(f.text:GetStringHeight() + 24)
    end
    function QG.coinMake()
        if f then return f end
        f = CreateFrame("Frame", "ZenVCICoinBox", UIParent, "BackdropTemplate")
        f:SetFrameStrata("HIGH"); f:SetFrameLevel(50);   -- v165 above the quest tracker and bars
        f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart", function(self) if not InCombatLockdown() then self:StartMoving() end end)
        f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); save() end)
        if f.SetBackdrop then
            f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
            f:SetBackdropColor(0, 0, 0, 0.85); f:SetBackdropBorderColor(0.45, 0.45, 0.45, 1)
        end
        f.text = f:CreateFontString(nil, "OVERLAY")
        f.text:SetFont(STANDARD_TEXT_FONT, 30, "OUTLINE"); f.text:SetPoint("CENTER")
        f.GetSystemName = function() return QG.tr("coin purse") end   -- its name in edit layout
        local ev = CreateFrame("Frame"); ev:RegisterEvent("PLAYER_MONEY"); ev:RegisterEvent("PLAYER_ENTERING_WORLD"); ev:SetScript("OnEvent", fill)
        place(); fill()
        return f
    end
    -- v165 (user: "TEST ... still no coin box"; the press arrived and shown was saved): what the box really is on screen, a second after it is shown
    local function look()
        pcall(function()
            local pt, _, rp, x, y = f:GetPoint(1)
            ZenVCIExportDB._coinLook = date("%H:%M:%S") .. " shown=" .. tostring(f:IsShown()) .. " visible=" .. tostring(f:IsVisible()) .. " size=" .. math.floor(f:GetWidth() or 0) .. "x" .. math.floor(f:GetHeight() or 0)
                .. " scale=" .. tostring(f:GetEffectiveScale()) .. " at " .. tostring(pt) .. " " .. tostring(rp) .. " " .. tostring(x) .. "," .. tostring(y) .. " left=" .. tostring(f:GetLeft()) .. " bottom=" .. tostring(f:GetBottom())
                .. " strata=" .. tostring(f:GetFrameStrata()) .. " alpha=" .. tostring(f:GetEffectiveAlpha()) .. " text=" .. tostring(f.text and f.text:GetText())
                .. " screen=" .. math.floor(UIParent:GetWidth()) .. "x" .. math.floor(UIParent:GetHeight())
        end)
    end
    function QG.coinShow(on)
        db().shown = on and true or nil
        if on then
            local ok, err = pcall(function() QG.coinMake():Show(); fill() end)
            if not ok then ZenVCIExportDB._coinLook = "could not make the coin box: " .. tostring(err) end
            if C_Timer and C_Timer.After then C_Timer.After(1, look) end
        elseif f then f:Hide() end
    end
    function QG.coinToggle() QG.coinShow(not db().shown); return db().shown end
    -- v172 (2026-11-18, user: "a FIND COIN PURSE button on the MIC IS that puts it back to the middle to be placed where the player wants it"):
    -- controller mode puts its own things in the lower corners, so a purse placed there can be hidden. Back to the middle, normal size, shown.
    function QG.coinFind() local d = db(); d.point, d.rel, d.x, d.y, d.scale = "CENTER", "CENTER", 0, 0, nil; QG.coinShow(true); if f then place() end end
    function QG.coinFrame() return f end
    function QG.coinNudge(dx, dy) if not f then return end; local d = db(); d.x = (d.x or 0) + dx; d.y = (d.y or 0) + dy; place() end
    function QG.coinSize(step) local d = db(); d.scale = (step == 0) and 1 or math.max(0.5, math.min(3, (d.scale or 1) + 0.1 * step)); if f then place() end; return d.scale end
    function QG.coinSnap() return CopyTable(db()) end
    function QG.coinRestore(t) if not t then return end; ZenVCIExportDB._coinBox = t; if f then place(); if t.shown then f:Show() else f:Hide() end end end
    local boot = CreateFrame("Frame"); boot:RegisterEvent("PLAYER_LOGIN"); boot:SetScript("OnEvent", function() if db().shown then QG.coinShow(true) end end)
end
-- v168/v169 (2026-11-17, user: "can you make it possible for me to move where my bags open up?"; "can I not move them independently if I open them
-- independently?", "Yes, each on its own"): MOVABLE BAGS (a test). The game places the bags; right after, each bag the player moved goes to its own saved spot
-- (by bag: backpack, bag 1, bag 2 ...), out of combat only. A bag the player never moved keeps the game's place, even when the bag it was stacked on moves.
do
    local function db() ZenVCIExportDB._bagPos = ZenVCIExportDB._bagPos or {}; return ZenVCIExportDB._bagPos end
    local base, rect = {}, {}   -- each bag frame's points and its spot on screen, as the game last set them
    local function bagFrames()
        local t = {}
        local cb = _G.ContainerFrameCombinedBags
        if cb and cb.IsShown and cb:IsShown() then t[#t + 1] = cb end
        for i = 1, 13 do local f = _G["ContainerFrame" .. i]; if f and f.IsShown and f:IsShown() then t[#t + 1] = f end end
        return t
    end
    local function keyOf(f)
        if f == _G.ContainerFrameCombinedBags then return "combined" end
        local id
        pcall(function() id = (f.GetBagID and f:GetBagID()) or (f.GetID and f:GetID()) end)
        return id and ("bag" .. tostring(id)) or nil
    end
    local function ratio(f) return (f:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1) end
    local function remember()
        for _, f in ipairs(bagFrames()) do
            local pts = {}
            for i = 1, (f:GetNumPoints() or 0) do pts[i] = { f:GetPoint(i) } end
            base[f] = pts
            local l, b = f:GetLeft(), f:GetBottom()
            rect[f] = (l and b) and { l * ratio(f), b * ratio(f) } or nil
        end
    end
    local function pin(f, x, y) f:ClearAllPoints(); f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / ratio(f), y / ratio(f)) end
    function QG.bagApply()
        if InCombatLockdown() then return end
        local pos = db()
        local frames = bagFrames()
        local moved = {}
        for _, f in ipairs(frames) do local k = keyOf(f); if k and pos[k] then moved[f] = pos[k] end end
        for _, f in ipairs(frames) do
            pcall(function()
                if moved[f] then pin(f, moved[f].x, moved[f].y)
                else
                    -- not moved by the player: the game's place; if it was stacked on a bag that has moved, it stays where the game put it
                    local onMoved = false
                    for _, p in ipairs(base[f] or {}) do if moved[p[2]] then onMoved = true end end
                    if onMoved and rect[f] then pin(f, rect[f][1], rect[f][2])
                    elseif base[f] and #base[f] > 0 then f:ClearAllPoints(); for _, p in ipairs(base[f]) do f:SetPoint(p[1], p[2], p[3], p[4], p[5]) end end
                end
            end)
        end
    end
    local function placed() remember(); QG.bagApply() end
    local gameHook = false
    if hooksecurefunc and _G.UpdateContainerFrameAnchors then hooksecurefunc("UpdateContainerFrameAnchors", placed); gameHook = true end
    local function opened() if gameHook then QG.bagApply() else placed() end end   -- never adds up: the game's place is already known
    local hooked = {}
    local drag = CreateFrame("Frame")
    local function hookFrame(f)
        if not f or hooked[f] then return end
        hooked[f] = true
        f:HookScript("OnShow", function() if C_Timer and C_Timer.After then C_Timer.After(0, opened) end end)
        -- press on THIS bag's own frame (its title or edge; an item takes its own click) and move: only this bag follows
        f:HookScript("OnMouseDown", function(self, button)
            if button ~= "LeftButton" or InCombatLockdown() then return end
            local k = keyOf(self)
            local l, b = self:GetLeft(), self:GetBottom()
            if not (k and l and b) then return end
            local r, s = ratio(self), UIParent:GetEffectiveScale()
            local sl, sb = l * r, b * r
            local cx, cy = GetCursorPosition()
            local sx, sy = cx / s, cy / s
            drag:SetScript("OnUpdate", function()
                if InCombatLockdown() then drag:SetScript("OnUpdate", nil) return end
                local x, y = GetCursorPosition()
                db()[k] = { x = math.floor(sl + x / s - sx + 0.5), y = math.floor(sb + y / s - sy + 0.5) }
                QG.bagApply()
            end)
        end)
        f:HookScript("OnMouseUp", function() drag:SetScript("OnUpdate", nil) end)
        f:HookScript("OnHide", function() drag:SetScript("OnUpdate", nil) end)
    end
    local function hookAll()
        hookFrame(_G.ContainerFrameCombinedBags)
        for i = 1, 13 do hookFrame(_G["ContainerFrame" .. i]) end
    end
    hookAll()
    local ev = CreateFrame("Frame"); ev:RegisterEvent("PLAYER_LOGIN"); ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:SetScript("OnEvent", function() hookAll(); opened() end)   -- after combat: back to the player's spots
    -- edit layout: each open bag is a piece of its own
    function QG.bagPieces() local t = {}; for _, f in ipairs(bagFrames()) do local k = keyOf(f); if k then t[#t + 1] = k end end; return t end
    function QG.bagFrameOf(k) for _, f in ipairs(bagFrames()) do if keyOf(f) == k then return f end end end
    function QG.bagName(k)
        local f = QG.bagFrameOf(k)
        local n
        pcall(function() n = f and f.GetTitle and f:GetTitle() end)
        if (not n or n == "") and f and f.Name and f.Name.GetText then n = f.Name:GetText() end
        if (not n or n == "") and f and f.TitleContainer and f.TitleContainer.TitleText then n = f.TitleContainer.TitleText:GetText() end
        return (type(n) == "string" and n ~= "") and n or QG.tr("bags")
    end
    function QG.bagNudge(k, dx, dy)
        local f = QG.bagFrameOf(k); if not f then return end
        local pos = db()
        if not pos[k] then local l, b = f:GetLeft(), f:GetBottom(); if not (l and b) then return end; pos[k] = { x = l * ratio(f), y = b * ratio(f) } end
        pos[k] = { x = pos[k].x + dx, y = pos[k].y + dy }
        QG.bagApply()
    end
    function QG.bagReset(k) db()[k] = nil; QG.bagApply() end
    function QG.bagSnap() local t = {}; for k, v in pairs(db()) do t[k] = { x = v.x, y = v.y } end; return t end   -- its own copy of every spot
    function QG.bagRestore(t) if not t then return end; ZenVCIExportDB._bagPos = t; QG.bagApply() end
end

local function gossipLines()
    local list = {}
    local box = GossipFrame and GossipFrame.GreetingPanel and GossipFrame.GreetingPanel.ScrollBox
    if box and box.ForEachFrame then
        box:ForEachFrame(function(fr)
            local d = fr.GetElementData and fr:GetElementData() or nil
            local info = d and d.info
            if info and (info.gossipOptionID or info.questID) and fr.Click then
                list[#list + 1] = { fr = fr, name = (fr.GetText and fr:GetText()) or info.name or info.title or "?" }
            end
        end)
    end
    return list
end

-- v122 the QUEST GREETING list (an NPC with several quests): its title buttons, top to bottom. Older windows name them QuestTitleButton1..;
-- newer ones keep them in a pool. Each knows its number in the list and whether it is a quest in progress (isActive).
local function qgreetLines()
    local list = {}
    local panel = _G.QuestFrameGreetingPanel
    if not (panel and panel.IsVisible and panel:IsVisible()) then return list end
    local seen = {}
    local function add(b)
        if b and not seen[b] and b.IsVisible and b:IsVisible() and b.GetText then
            local txt = b:GetText()
            if txt and txt ~= "" then seen[b] = true; list[#list + 1] = { fr = b, name = txt } end
        end
    end
    for i = 1, 40 do add(_G["QuestTitleButton" .. i]) end
    local pool = panel.titleButtonPool
    if pool and pool.EnumerateActive then pcall(function() for b in pool:EnumerateActive() do add(b) end end) end
    table.sort(list, function(a, b) return (a.fr:GetTop() or 0) > (b.fr:GetTop() or 0) end)
    return list
end
-- opens that quest the way its own button does: its number in the list, as a quest to pick up or one in progress
local function qgreetPick(e)
    local b = e.fr
    local id = b.GetID and b:GetID() or 0
    if id and id > 0 and (b.isActive ~= nil) then
        local active = b.isActive == 1 or b.isActive == true
        local fn = active and SelectActiveQuest or SelectAvailableQuest
        if fn then local ok, err = pcall(fn, id); return (active and "quest in progress " or "quest to pick up ") .. tostring(e.name) .. (ok and "" or (" failed: " .. tostring(err))) end
    end
    local ok, err = pcall(b.Click, b)
    return "pressed " .. tostring(e.name) .. (ok and "" or (" failed: " .. tostring(err)))
end
-- the line to open: the one start move points at, else the one the controller (or mouse) has highlighted, else the first
local function qgreetChosen()
    local list = qgreetLines()
    if mark.kind == "qgreet" and list[mark.i] then return list[mark.i] end
    for _, e in ipairs(list) do
        local f = e.fr
        if (f.IsHighlightLocked and f:IsHighlightLocked()) or (f.IsMouseMotionFocus and f:IsMouseMotionFocus()) or (f.IsMouseOver and f:IsMouseOver()) or (f.GetButtonState and f:GetButtonState() == "PUSHED") then return e end
    end
    return list[1]
end
local function qgreetFirstByNumber()
    if GetNumAvailableQuests and SelectAvailableQuest and (GetNumAvailableQuests() or 0) > 0 then SelectAvailableQuest(1) return "first quest to pick up" end
    if GetNumActiveQuests and SelectActiveQuest and (GetNumActiveQuests() or 0) > 0 then SelectActiveQuest(1) return "first quest in progress" end
end
QG.open = function() return isUp("QuestFrameGreetingPanel") end
QG.chosen, QG.pick, QG.first = qgreetChosen, qgreetPick, qgreetFirstByNumber
-- v130 the PROFESSIONS window: its recipe list (from the list's own data, so every line is there, not only those on screen) and its tabs
do
function QG.profOpen()
    local pf = _G.ProfessionsFrame
    return (pf and pf.IsVisible and pf:IsVisible() and pf.CraftingPage and pf.CraftingPage.IsVisible and pf.CraftingPage:IsVisible()) and true or false
end
function QG.profSB()
    local pf = _G.ProfessionsFrame
    return pf and pf.CraftingPage and pf.CraftingPage.RecipeList and pf.CraftingPage.RecipeList.ScrollBox
end
function QG.profLines()
    local list = {}
    pcall(function()
        local sb = QG.profSB()
        local dp = sb and sb.GetDataProvider and sb:GetDataProvider()
        if not dp then return end
        local function add(node)
            local d = (node and node.GetData and node:GetData()) or node
            if type(d) ~= "table" then return end
            if d.recipeInfo then
                local r = d.recipeInfo
                list[#list + 1] = { prof = true, node = node, recipeID = r.recipeID, info = r, name = tostring(r.name) }
            elseif d.categoryInfo then
                local col = node.IsCollapsed and node:IsCollapsed() and true or false
                list[#list + 1] = { prof = true, node = node, header = true, closed = col, name = tostring(d.categoryInfo.name) .. (col and " +" or " -") }
            end
        end
        if dp.EnumerateEntireRange then for _, node in dp:EnumerateEntireRange() do add(node) end
        elseif dp.Enumerate then for _, node in dp:Enumerate() do add(node) end
        elseif dp.ForEach then dp:ForEach(add) end
    end)
    return list
end
-- v132 Forever opens professions on an OVERVIEW page (ProfessionsFrame.BookPage): each profession with its button(s); a button opens its recipes
function QG.profBookOpen()
    local pf = _G.ProfessionsFrame
    local bp = pf and pf.BookPage
    return (pf and pf.IsVisible and pf:IsVisible() and bp and bp.IsVisible and bp:IsVisible() and not QG.profOpen()) and true or false
end
function QG.profAny() return QG.profOpen() or QG.profBookOpen() end
function QG.fsText(fr)
    local ok, t = pcall(function()
        for _, r in ipairs({ fr:GetRegions() }) do
            if r.GetObjectType and r:GetObjectType() == "FontString" and r:IsVisible() then
                local x = r:GetText(); if type(x) == "string" and x ~= "" then return x end
            end
        end
    end)
    return ok and t or nil
end
function QG.profBookLines()
    local list = {}
    pcall(function()
        local bp = ProfessionsFrame.BookPage
        local cf = bp.ProfessionsContentFrame or bp
        for _, key in ipairs({ "PrimaryProfession1", "PrimaryProfession2", "SecondaryProfession1", "SecondaryProfession2", "SecondaryProfession3", "SecondaryProfession4" }) do
            local pfr = cf[key]
            if pfr and pfr.IsVisible and pfr:IsVisible() then
                local pname = (pfr.professionName and pfr.professionName.GetText and pfr.professionName:GetText()) or QG.fsText(pfr)
                local rank = pfr.StatusBar and ((pfr.StatusBar.rank and pfr.StatusBar.rank.GetText and pfr.StatusBar.rank:GetText()) or QG.fsText(pfr.StatusBar) or (pfr.StatusBar.Rank and QG.fsText(pfr.StatusBar.Rank)))
                for b = 1, 4 do
                    local btn = pfr["SpellButton" .. b]
                    if btn and btn.IsVisible and btn:IsVisible() then
                        local sname = (btn.spellString and btn.spellString.GetText and btn.spellString:GetText()) or QG.fsText(btn) or pname or ("profession " .. #list + 1)
                        local sub = btn.subSpellString and btn.subSpellString.GetText and btn.subSpellString:GetText()
                        list[#list + 1] = { prof = true, book = true, fr = btn, pname = pname, rank = rank,
                                            name = tostring(sname) .. ((type(sub) == "string" and sub ~= "") and (" (" .. sub .. ")") or "") }
                    end
                end
                local ub = pfr.UnlearnButton   -- v133 (the game's own word for it, in the game's language)
                if ub and ub.IsVisible and ub:IsVisible() then
                    list[#list + 1] = { prof = true, book = true, unlearn = true, fr = ub, pname = pname, rank = rank,
                                        name = tostring(_G.UNLEARN or "Unlearn") .. " " .. tostring(pname or "") }
                end
            end
        end
    end)
    return list
end
-- the profession tabs down the side (the overview, then each profession)
function QG.profTabs()
    local list = {}
    local pf = _G.ProfessionsFrame
    if not pf then return list end
    for _, key in ipairs({ "ProfessionsOverviewTab", "Professions1Tab", "Professions2Tab", "Professions3Tab", "Professions4Tab", "Professions5Tab" }) do
        local tab = pf[key]
        if tab and tab.IsVisible and tab:IsVisible() then
            local nm = tab.tooltipText or tab.tooltip or (tab.Text and tab.Text.GetText and tab.Text:GetText()) or (tab.GetText and tab:GetText())
            if type(nm) ~= "string" or nm == "" then nm = (key == "ProfessionsOverviewTab") and "Overview" or ("profession " .. key:match("%d")) end
            list[#list + 1] = { prof = true, tab = true, fr = tab, name = nm }
        end
    end
    return list
end
-- v154 READ ONLY (2026-11-17, user: "Yes, add the record"): select on a profession tab did nothing. What each tab is, and which tab shows after a select press.
function QG.profTabLook(why)
    pcall(function()
        local pf = _G.ProfessionsFrame
        if not pf then return end
        local rec = ZenVCIExportDB._profTabLook or {}
        ZenVCIExportDB._profTabLook = rec
        local function s(v) return tostring(v) end
        local function shown()
            local out = {}
            for _, key in ipairs({ "ProfessionsOverviewTab", "Professions1Tab", "Professions2Tab", "Professions3Tab", "Professions4Tab", "Professions5Tab" }) do
                local t = pf[key]
                if t then
                    local sel = (t.IsSelected and t:IsSelected()) or (t.GetChecked and t:GetChecked()) or (t.isSelected)
                    out[#out + 1] = key .. (sel and "*" or "")
                end
            end
            local tabNow = pf.GetTab and pf:GetTab()
            return table.concat(out, " ") .. " | GetTab=" .. s(tabNow) .. " | crafting=" .. s(QG.profOpen()) .. " | book=" .. s(QG.profBookOpen())
                .. " | selectedSkillLine=" .. s(C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo and (C_TradeSkillUI.GetBaseProfessionInfo() or {}).professionName)
        end
        if why == "tabs" then
            rec.at = date("%Y-%m-%d %H:%M:%S")
            rec.tabs = {}
            rec.frame = "SetTab=" .. s(pf.SetTab ~= nil) .. " GetTab=" .. s(pf.GetTab ~= nil) .. " TabSystem=" .. s(pf.TabSystem ~= nil) .. " protected=" .. s(pf.IsProtected and pf:IsProtected())
            for _, key in ipairs({ "ProfessionsOverviewTab", "Professions1Tab", "Professions2Tab", "Professions3Tab", "Professions4Tab", "Professions5Tab" }) do
                local t = pf[key]
                if t then
                    local line = key .. " name=" .. s(t.GetName and t:GetName()) .. " type=" .. s(t.GetObjectType and t:GetObjectType())
                        .. " shown=" .. s(t.IsVisible and t:IsVisible()) .. " enabled=" .. s(t.IsEnabled and t:IsEnabled())
                        .. " protected=" .. s(t.IsProtected and t:IsProtected()) .. " forbidden=" .. s(t.IsForbidden and t:IsForbidden())
                        .. " id=" .. s(t.GetID and t:GetID()) .. " tabID=" .. s(t.tabID) .. " tip=" .. s(t.tooltipText or t.tooltip)
                    for _, h in ipairs({ "OnClick", "OnMouseDown", "OnMouseUp", "PreClick", "PostClick" }) do
                        local has = t.HasScript and t:HasScript(h) and t:GetScript(h) ~= nil
                        line = line .. " " .. h .. "=" .. s(has)
                    end
                    for _, a in ipairs({ "type", "spell", "macrotext", "clickbutton", "action" }) do
                        local v = t.GetAttribute and t:GetAttribute(a)
                        if v ~= nil then line = line .. " attr." .. a .. "=" .. s(v) end
                    end
                    rec.tabs[#rec.tabs + 1] = line
                end
            end
            rec.before = shown()
        else
            rec.presses = rec.presses or {}
            local tgt = _G.ZenVCIProfSelect and _G.ZenVCIProfSelect:GetAttribute("clickbutton")
            local line = date("%H:%M:%S") .. " select pressed, aimed at " .. s(tgt and tgt.GetName and tgt:GetName()) .. " | before: " .. shown()
            if C_Timer and C_Timer.After then C_Timer.After(0.4, function() pcall(function()
                line = line .. " || 0.4 s later: " .. shown()
                rec.presses[#rec.presses + 1] = line
                while #rec.presses > 20 do table.remove(rec.presses, 1) end
            end) end) else rec.presses[#rec.presses + 1] = line end
        end
    end)
end
-- the outlined line on screen: scrolled into view first (the list is longer than its window)
function QG.profFrame(e)
    if not (e and e.node) then return e and e.fr end
    local sb = QG.profSB()
    if not sb then return nil end
    pcall(function() sb:ScrollToElementData(e.node, ScrollBoxConstants and ScrollBoxConstants.AlignNearest) end)
    local ok, fr = pcall(function() return sb:FindFrame(e.node) end)
    return ok and fr or nil
end
end
-- v129 a TRAINER's list, from the game's own trainer functions; the outline is the line on screen with the same text
do
function QG.trainerOpen()
    return (GetNumTrainerServices and GetTrainerServiceInfo and (isUp("ClassTrainerFrame") or isUp("TrainerFrame"))) and true or false
end
-- v131 the visible line with this text (after the list was scrolled to it)
function QG.trainerFrameFor(text)
    local found
    pcall(function()
        local root = (isUp("ClassTrainerFrame") and _G.ClassTrainerFrame) or _G.TrainerFrame
        local function textOf(c)
            local t = c.GetText and c:GetText()
            for _, k in ipairs({ "name", "Name", "Text", "text" }) do
                if (type(t) ~= "string" or t == "") and type(c[k]) == "table" and c[k].GetText then t = c[k]:GetText() end
            end
            return t
        end
        local function scan(fr, depth)
            if found or depth > 7 then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                if c.IsVisible and c:IsVisible() then
                    if textOf(c) == text and (c.GetHeight and c:GetHeight() or 0) < 60 then found = c return end
                    scan(c, depth + 1)
                end
            end
        end
        if root then scan(root, 0) end
    end)
    return found
end
-- v131 scroll the trainer's list so service i shows (the list is longer than its window)
function QG.trainerShow(i)
    pcall(function()
        local sb = _G.ClassTrainerFrame and ClassTrainerFrame.ScrollBox
        if not sb then return end
        local align = ScrollBoxConstants and ScrollBoxConstants.AlignNearest
        if sb.ScrollToElementDataIndex then sb:ScrollToElementDataIndex(i, align)
        else
            local dp = sb.GetDataProvider and sb:GetDataProvider()
            local elem = dp and dp.Find and dp:Find(i)
            if elem then sb:ScrollToElementData(elem, align) end
        end
    end)
end
-- v136 why the game will not train this line yet, from its own requirement functions (first reason only); nil = nothing found
function QG.trainWhy(e)
    local why
    pcall(function()
        local lv = GetTrainerServiceLevelReq and tonumber(GetTrainerServiceLevelReq(e.trainer))
        local my = UnitLevel and UnitLevel("player") or 0
        if lv and lv > my then why = "cannot train " .. tostring(e.name) .. ": it needs level " .. lv .. ", you are level " .. my return end
        if GetTrainerServiceSkillReq then
            local sk, rk, has = GetTrainerServiceSkillReq(e.trainer)
            if sk and sk ~= "" and not has then why = "cannot train " .. tostring(e.name) .. ": it needs " .. tostring(sk) .. ((rk and rk ~= 0) and (" " .. tostring(rk)) or "") .. " first" return end
        end
        if GetTrainerServiceNumAbilityReq and GetTrainerServiceAbilityReq then
            for j = 1, (GetTrainerServiceNumAbilityReq(e.trainer) or 0) do
                local ab, ok = GetTrainerServiceAbilityReq(e.trainer, j)
                if ab and not ok then why = "cannot train " .. tostring(e.name) .. ": it needs " .. tostring(ab) .. " first" return end
            end
        end
    end)
    return why
end
function QG.trainerLines()
    local list = {}
    pcall(function()
        local root = (isUp("ClassTrainerFrame") and _G.ClassTrainerFrame) or _G.TrainerFrame
        local byText = {}
        local function textOf(c)
            local t = c.GetText and c:GetText()
            for _, k in ipairs({ "name", "Name", "Text", "text" }) do
                if (type(t) ~= "string" or t == "") and type(c[k]) == "table" and c[k].GetText then t = c[k]:GetText() end
            end
            return t
        end
        local function scan(fr, depth)
            if depth > 7 then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                if c.IsVisible and c:IsVisible() then
                    local t = textOf(c)
                    if type(t) == "string" and t ~= "" and not byText[t] and (c.GetHeight and c:GetHeight() or 0) < 60 then byText[t] = c end
                    scan(c, depth + 1)
                end
            end
        end
        if root then scan(root, 0) end
        for i = 1, (GetNumTrainerServices() or 0) do
            local name, rank, cat, expanded = GetTrainerServiceInfo(i)
            if name then
                local header = cat == "header"
                local label = header and (name .. (expanded and " -" or " +")) or (name .. ((type(rank) == "string" and rank ~= "") and (" (" .. rank .. ")") or ""))
                list[#list + 1] = { fr = byText[name], trainer = i, header = header, closed = header and not expanded, cat = cat, name = label, plain = name }
            end
        end
    end)
    return list
end
end

local function merchantOpen() return isUp("MerchantFrame") and (not MerchantFrame.selectedTab or MerchantFrame.selectedTab == 1) end
local function merchantSlots()
    local list = {}
    local per = MERCHANT_ITEMS_PER_PAGE or 10
    local page = (MerchantFrame and MerchantFrame.page) or 1
    local total = GetMerchantNumItems and GetMerchantNumItems() or 0
    for i = 1, per do
        local idx = (page - 1) * per + i
        local b = _G["MerchantItem" .. i .. "ItemButton"]
        if idx <= total and b and b:IsVisible() then
            local name
            if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
                local info = C_MerchantFrame.GetItemInfo(idx)
                name = info and info.name
            end
            local label = _G["MerchantItem" .. i .. "Name"]
            if (not name or name == "") and label and label.GetText then name = label:GetText() end
            if (not name or name == "") and GetMerchantItemInfo then name = GetMerchantItemInfo(idx) end
            list[#list + 1] = { fr = _G["MerchantItem" .. i] or b, index = idx, name = name or "?" }
        end
    end
    return list
end

-- v268 (user, 2026-11-30: the price is missing from the vendor box; the log showed the box had only 2 lines): this game gives no price from
-- GetMerchantItemInfo, so the price is read from the price the vendor window itself draws on that item (the gold, silver and copper numbers)
function QG.merchantPrice(e)
    local copper = 0
    pcall(function()
        local price
        if C_MerchantFrame and C_MerchantFrame.GetItemInfo then local i = C_MerchantFrame.GetItemInfo(e.index); price = i and i.price end
        if (tonumber(price) or 0) <= 0 and GetMerchantItemInfo then local _, _, p = GetMerchantItemInfo(e.index); price = p end
        if (tonumber(price) or 0) > 0 then copper = tonumber(price) return end
        local n = e.fr and e.fr.GetName and e.fr:GetName()
        if not n then return end
        local mf = _G[n .. "MoneyFrame"]
        if mf and tonumber(mf.staticMoney) and mf.staticMoney > 0 then copper = mf.staticMoney return end
        local function num(k)
            local b, t = _G[n .. "MoneyFrame" .. k .. "Button"], _G[n .. "MoneyFrame" .. k .. "ButtonText"]
            if not (b and b.IsVisible and b:IsVisible() and t and t.GetText) then return 0 end
            return tonumber((tostring(t:GetText() or ""):gsub("%D", ""))) or 0
        end
        copper = num("Gold") * 10000 + num("Silver") * 100 + num("Copper")
    end)
    return copper
end
function QG.coinWords(c)
    local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
    local p = {}
    if g > 0 then p[#p + 1] = g .. " " .. QG.tr("gold") end
    if s > 0 then p[#p + 1] = s .. " " .. QG.tr("silver") end
    if k > 0 or #p == 0 then p[#p + 1] = k .. " " .. QG.tr("copper") end
    return table.concat(p, " ")
end

-- v269 (user, 2026-11-30: "i need this to show in the tooltip whether or not I am utilizing MOVE"): the game's own vendor tooltip (mouse or controller cursor on an
-- item) gets the same "Price:" line. A plain after-the-fact hook on the game's SetMerchantItem: it adds one line and never calls any button's OnEnter.
pcall(function()
    if not (hooksecurefunc and GameTooltip and GameTooltip.SetMerchantItem) then return end
    hooksecurefunc(GameTooltip, "SetMerchantItem", function(tt, idx)
        pcall(function()
            if tt ~= GameTooltip or type(idx) ~= "number" then return end
            local per = MERCHANT_ITEMS_PER_PAGE or 10
            local page = (MerchantFrame and MerchantFrame.page) or 1
            local slot = idx - (page - 1) * per
            local e = { index = idx, fr = _G["MerchantItem" .. slot] }
            local parts = {}
            local price = QG.merchantPrice(e)
            if price > 0 then parts[#parts + 1] = QG.coinWords(price) end
            local nc = GetMerchantItemCostInfo and GetMerchantItemCostInfo(idx) or 0
            for c = 1, (tonumber(nc) or 0) do
                local _, value, link, name = GetMerchantItemCostItem(idx, c)
                local what = name or (link and link:match("%[(.-)%]")) or link
                if what then parts[#parts + 1] = tostring(value or 1) .. " " .. what end
            end
            if #parts > 0 then tt:AddLine((QG.tr("Price: {0}"):gsub("{0}", function() return table.concat(parts, ", ") end)), 1, 1, 1); tt:Show() end
        end)
    end)
end)

-- the marker itself: four bright bars around the chosen item or line, drawn above the window
local markFrame
local function markerOn(target)
    if not markFrame then
        markFrame = CreateFrame("Frame", "ZenVCIMarker", UIParent)
        markFrame:SetFrameStrata("TOOLTIP")
        markFrame.bars = {}
        for k = 1, 4 do
            local t = markFrame:CreateTexture(nil, "OVERLAY")
            local own = ZenVCIOwnMark()   -- v140 the player's own outline colour, if chosen
            if own then t:SetColorTexture(own[1], own[2], own[3], 1) else t:SetColorTexture(1, 0.6, 0.24, 1) end   -- the original: #ff993d
            markFrame.bars[k] = t
        end
        local w = 4
        local b = markFrame.bars
        b[1]:SetPoint("TOPLEFT", markFrame, "TOPLEFT"); b[1]:SetPoint("TOPRIGHT", markFrame, "TOPRIGHT"); b[1]:SetHeight(w)
        b[2]:SetPoint("BOTTOMLEFT", markFrame, "BOTTOMLEFT"); b[2]:SetPoint("BOTTOMRIGHT", markFrame, "BOTTOMRIGHT"); b[2]:SetHeight(w)
        b[3]:SetPoint("TOPLEFT", markFrame, "TOPLEFT"); b[3]:SetPoint("BOTTOMLEFT", markFrame, "BOTTOMLEFT"); b[3]:SetWidth(w)
        b[4]:SetPoint("TOPRIGHT", markFrame, "TOPRIGHT"); b[4]:SetPoint("BOTTOMRIGHT", markFrame, "BOTTOMRIGHT"); b[4]:SetWidth(w)
    end
    markFrame:ClearAllPoints()
    markFrame:SetPoint("TOPLEFT", target, "TOPLEFT", -4, 4)
    markFrame:SetPoint("BOTTOMRIGHT", target, "BOTTOMRIGHT", 4, -4)
    markFrame:Show()
end
-- v61 (2026-11-07, user: "if destroy is the word used, then the highlight should go RED, if USE it should go teal")
local MARK_ORANGE, MARK_RED, MARK_TEAL = { 1, 0.6, 0.24 }, { 0.776, 0.157, 0.157 }, { 0.18, 0.902, 0.839 }   -- #ff993d, #C62828 (GSIV's delete red), #2ee6d6 (VCFI teal)
local function markColor(c) if c == MARK_ORANGE then c = ZenVCIOwnMark() or c end; if markFrame then for k = 1, 4 do markFrame.bars[k]:SetColorTexture(c[1], c[2], c[3], 1) end end end

-- CREDIT (v120): parts of the block below (reading the layouts, making a preset changeable, telling the gamepad UI from the mouse) follow
-- Improved Forever by markgravity, https://github.com/markgravity/ImprovedForever, used under its MIT license, reproduced here:
--   MIT License
--
--   Copyright (c) 2026 markg
--
--   Permission is hereby granted, free of charge, to any person obtaining a copy
--   of this software and associated documentation files (the "Software"), to deal
--   in the Software without restriction, including without limitation the rights
--   to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
--   copies of the Software, and to permit persons to whom the Software is
--   furnished to do so, subject to the following conditions:
--
--   The above copyright notice and this permission notice shall be included in all
--   copies or substantial portions of the Software.
--
--   THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
--   IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
--   FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
--   AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
--   LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
--   OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
--   SOFTWARE.
-- The idea of changing the layout instead of the frames is also that of LibEditModeOverride by plusmouse (MIT); none of its code is used.
do   -- v120: its own block, so its names do not count toward the file's 200 (WoW's Lua limit)
-- v120 (2026-11-11, the user's plan, VOICE COMMANDER NOTES\EDIT MODE PLAN.md): EDIT LAYOUT BY VOICE (LIMITED EDITING: place and size only), with ONE new key.
-- "edit layout" turns editing on; while it is on, keys that already exist mean something else: move up/down/left/right nudge the selected piece,
-- move my box = next piece, keypad enter = previous piece (both harmless when not editing; select is never borrowed), box big / box small / box average = bigger / smaller / normal size, back = cancel editing
-- (puts the layout back as it was), stop move = done editing (keeps it). Off, every one of those keys does what it always did.
-- The method, learned from Improved Forever by markgravity (MIT) and LibEditModeOverride: the game's frames are never moved, and its Edit Mode
-- window is never opened, from here (both taint). The LAYOUT is changed (a piece's place, its size setting), saved, and made the active one
-- again, and the game places its own frames from it. A preset layout cannot be changed: the first change copies it into a layout of the
-- player's own, and says so. Out of combat only; combat ends editing. Nothing starts while the game's own Edit Mode window is open.
local EM_STEP = 5   -- pixels moved by one "move" step
local function emSay(msg) if DEFAULT_CHAT_FRAME then ZenVCIChat("|cff2ee6d6VCFI:|r " .. QG.say(QG.tr(msg))) end end
local function emReady()
    return C_EditMode and C_EditMode.GetLayouts and C_EditMode.SaveLayouts and Enum and Enum.EditModeSystem and Enum.EditModeLayoutType
        and EditModePresetLayoutManager and CopyTable and true or false
end
local function emGameEditing()
    local m = _G.EditModeManagerFrame
    return m and m.IsEditModeActive and m:IsEditModeActive() and true or false
end
-- the game's Gamepad UI on (Options > Gamepad); the game keeps the pad's layouts apart from the mouse's
local function emPadUI()
    local util = _G.InputUtil
    if util and util.IsGamepadUIEnabled then
        local ok, on = pcall(util.IsGamepadUIEnabled)
        if ok then return on and true or false end
    end
    local style = GetCVar and GetCVar("InputDeviceInterfaceStyle")
    local gamepad = Enum and Enum.InputDeviceInterfaceType and Enum.InputDeviceInterfaceType.Gamepad
    if style == nil or gamepad == nil then return true end
    return tostring(style) == tostring(gamepad)
end
-- the layouts as the game numbers them: its presets first, then the saved ones
local function emLayouts()
    local info = C_EditMode.GetLayouts()
    if not (info and info.layouts and info.activeLayout) then return end
    local all = EditModePresetLayoutManager:GetCopyOfPresetLayouts()
    for _, layout in ipairs(info.layouts) do all[#all + 1] = layout end
    info.layouts = all
    return info
end
local function emIsPreset(layout) return layout.layoutType == Enum.EditModeLayoutType.Preset end
-- the active layout made changeable: a preset swapped for our copy of it (made now, or already there); second value true when made now
local function emChangeable(info)
    local active = info.layouts[info.activeLayout]
    if not active or not emIsPreset(active) then return active, false end
    local name = emPadUI() and "Voice Commander" or "Voice Commander (Mouse)"
    for i, layout in ipairs(info.layouts) do
        if not emIsPreset(layout) and layout.layoutName == name then info.activeLayout = i; return layout, false end
    end
    local copy = CopyTable(active)
    copy.layoutType = Enum.EditModeLayoutType.Account
    copy.layoutName = name
    info.layouts[#info.layouts + 1] = copy
    info.activeLayout = #info.layouts
    return copy, true
end
local function emFrameFor(sys, idx)
    if sys == "coin" then return QG.coinFrame() end   -- v164 the coin box
    if sys == "msg" then return ZenVCIMsg.frame() end   -- v172 the message box
    if type(sys) == "string" and sys:find("^bag") then return QG.bagFrameOf(sys) end   -- v169 each open bag
    local m = _G.EditModeManagerFrame
    for _, f in ipairs((m and m.registeredSystemFrames) or {}) do
        if f.system == sys and f.systemIndex == idx then return f end
    end
end
local function emSystemKey(sys) for k, v in pairs(Enum.EditModeSystem) do if v == sys then return k end end end
local function emNameOf(pc)
    if type(pc.system) == "string" and pc.system:find("^bag") then return QG.bagName(pc.system) end   -- v169 the bag's own title
    local f = emFrameFor(pc.system, pc.systemIndex)
    if f and f.GetSystemName then
        local ok, n = pcall(f.GetSystemName, f)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    return (emSystemKey(pc.system) or "piece") .. (pc.systemIndex and (" " .. pc.systemIndex) or "")
end
local function emSystem(layout, pc)
    for _, sy in ipairs(layout.systems or {}) do if sy.system == pc.system and sy.systemIndex == pc.systemIndex then return sy end end
end
-- v120 (user: "some things just were not on screen"): a piece counts only when it is really on screen now: its frame found, visible (it and
-- every frame it sits in), with a real size and not see-through. Keyboard and mouse mode shows more pieces than the gamepad UI; this follows that.
local function emOnScreen(f)
    if not (f and f.IsVisible and f:IsVisible()) then return false end
    local w, h = f.GetWidth and f:GetWidth() or 0, f.GetHeight and f:GetHeight() or 0
    if not (w > 2 and h > 2) then return false end
    if f.GetEffectiveAlpha and f:GetEffectiveAlpha() < 0.05 then return false end
    return true
end
local function emPieceOnScreen(pc) return pc ~= nil and emOnScreen(emFrameFor(pc.system, pc.systemIndex)) end
local function emShow()
    local pc = EM.pieces and EM.pieces[EM.i]
    local f = pc and emFrameFor(pc.system, pc.systemIndex)
    if emOnScreen(f) then markerOn(f); markColor(MARK_ORANGE) elseif markFrame then markFrame:Hide() end
end
local function emEnd(msg)
    EM.on = false
    EM.n = (EM.n or 0) + 1   -- a save still waiting is dropped
    if markFrame then markFrame:Hide() end
    if msg then emSay(msg) end
end
local function emOk()
    if not EM.on then return false end
    if InCombatLockdown() then emEnd("LIMITED EDITING ended: you are in combat.") return false end
    if emGameEditing() then emEnd("LIMITED EDITING ended: the game's own Edit Mode is open.") return false end
    return true
end
-- saved and made active: the game places its frames from the layout now
local function emApply()
    if not EM.changed or InCombatLockdown() then return end
    local ok, err = pcall(function()
        C_EditMode.SaveLayouts(EM.info)
        if C_EditMode.SetActiveLayout then C_EditMode.SetActiveLayout(EM.info.activeLayout) end
    end)
    if not ok then emSay("the layout could not be saved: " .. tostring(err)) return end
    if EM.said then emSay(EM.said); EM.said = nil end
    if C_Timer and C_Timer.After then C_Timer.After(0.2, function() if EM.on then emShow() end end) else emShow() end
end
-- a run of steps ("move up 20") is saved once, a moment after the last one
local function emLater(msg)
    EM.changed, EM.said = true, msg
    EM.n = (EM.n or 0) + 1
    local n = EM.n
    if C_Timer and C_Timer.After then C_Timer.After(0.4, function() if EM.n == n and EM.on then emApply() end end) else emApply() end
end
local function emEdit()
    local layout, made = emChangeable(EM.info)
    if made then emSay("the game's own layouts cannot be changed, so your changes go into a copy named \"" .. layout.layoutName .. "\". Say {Cancel Editing:cancel editing} to undo them.") end
    return layout
end

function EM.toggle()
    if EM.on then EM.done() return end
    if InCombatLockdown() then emSay("edit layout works out of combat only.") return end
    if not emReady() then emSay("this game has no Edit Mode layouts that the voice commander can reach.") return end
    if emGameEditing() then emSay("close the game's own Edit Mode first, then say {Edit Layout:edit layout}.") return end
    local info = emLayouts()
    local active = info and info.layouts[info.activeLayout]
    if not active then emSay("the game's layouts could not be read.") return end
    local pieces = {}
    for _, sy in ipairs(active.systems or {}) do
        local pc = { system = sy.system, systemIndex = sy.systemIndex }
        if emPieceOnScreen(pc) then pieces[#pieces + 1] = pc end
    end
    if emPieceOnScreen({ system = "coin" }) then pieces[#pieces + 1] = { system = "coin" } end   -- v164 the coin box
    EM.coinOrig = QG.coinSnap()
    if emPieceOnScreen({ system = "msg" }) then pieces[#pieces + 1] = { system = "msg" } end   -- v172 the message box
    EM.msgOrig = ZenVCIMsg.snap()
    for _, k in ipairs(QG.bagPieces()) do pieces[#pieces + 1] = { system = k } end   -- v169 each open bag is a piece
    EM.bagOrig = QG.bagSnap()
    if #pieces == 0 then emSay("nothing on screen can be edited right now.") return end
    mark.kind, mark.i = nil, 0
    EM.on, EM.info, EM.original, EM.pieces, EM.i, EM.changed, EM.said = true, info, CopyTable(info), pieces, 1, false, nil
    emShow()
    emSay("LIMITED EDITING on (place and size only). Editing: " .. emNameOf(pieces[1]) .. " (1 of " .. #pieces .. " on screen). Say {Next Piece:next piece} or {Previous Piece:previous piece}, {Move Up:move up} and the other moves, {Bigger:bigger}, {Smaller:smaller} or {Normal Size:normal size}. {Done Editing:done editing} keeps it; {Cancel Editing:cancel editing} puts it all back.")
end
function EM.done()
    if not EM.on then return end
    if EM.changed and not InCombatLockdown() then EM.n = (EM.n or 0) + 1; emApply() end
    emEnd("LIMITED EDITING off. Your changes are kept.")
end
function EM.cancel()
    if not EM.on then return end
    EM.n = (EM.n or 0) + 1
    QG.coinRestore(EM.coinOrig)   -- v164 the coin box goes back too
    ZenVCIMsg.restore(EM.msgOrig)   -- v172 the message box too
    QG.bagRestore(EM.bagOrig)   -- v168 the bags too
    if EM.changed then
        if InCombatLockdown() then emEnd("LIMITED EDITING ended in combat: the changes already saved stay. Edit again after combat.") return end
        local ok, err = pcall(function()
            C_EditMode.SaveLayouts(EM.original)
            if C_EditMode.SetActiveLayout then C_EditMode.SetActiveLayout(EM.original.activeLayout) end
        end)
        if not ok then emEnd("the layout could not be put back: " .. tostring(err)) return end
    end
    emEnd("LIMITED EDITING cancelled: the layout is back as it was.")
end
function EM.pick(d)
    if not emOk() then return end
    -- the next piece that is still on screen (one that has gone since editing started is skipped)
    local n = #EM.pieces
    for _ = 1, n do
        EM.i = ((EM.i - 1 + d) % n) + 1
        if emPieceOnScreen(EM.pieces[EM.i]) then
            emShow()
            emSay("editing: " .. emNameOf(EM.pieces[EM.i]) .. " (" .. EM.i .. " of " .. n .. ")")
            return
        end
    end
    if markFrame then markFrame:Hide() end
    emSay("nothing on screen can be edited right now.")
end
function EM.nudge(dir)
    if not emOk() then return end
    local pc = EM.pieces[EM.i]
    if pc and pc.system == "msg" then   -- v172 the message box moves itself too
        ZenVCIMsg.nudge((dir == "left" and -EM_STEP) or (dir == "right" and EM_STEP) or 0, (dir == "up" and EM_STEP) or (dir == "down" and -EM_STEP) or 0)
        emShow(); emSay(emNameOf(pc) .. " moved.")
        return
    end
    if pc and pc.system == "coin" then   -- v164 the coin box moves itself (it is not one of the game's layout pieces)
        QG.coinNudge((dir == "left" and -EM_STEP) or (dir == "right" and EM_STEP) or 0, (dir == "up" and EM_STEP) or (dir == "down" and -EM_STEP) or 0)
        emShow(); emSay(emNameOf(pc) .. " moved.")
        return
    end
    if pc and type(pc.system) == "string" and pc.system:find("^bag") then   -- v169 one bag moves on its own
        QG.bagNudge(pc.system, (dir == "left" and -EM_STEP) or (dir == "right" and EM_STEP) or 0, (dir == "up" and EM_STEP) or (dir == "down" and -EM_STEP) or 0)
        emShow(); emSay(emNameOf(pc) .. " moved.")
        return
    end
    local sy = pc and emSystem(emEdit(), pc)
    if not (sy and sy.anchorInfo and type(sy.anchorInfo.offsetX) == "number") then emSay("this piece cannot be moved.") return end
    local dx = (dir == "left" and -EM_STEP) or (dir == "right" and EM_STEP) or 0
    local dy = (dir == "up" and EM_STEP) or (dir == "down" and -EM_STEP) or 0
    for _, a in ipairs({ sy.anchorInfo, sy.anchorInfo2 or false }) do
        if a and type(a.offsetX) == "number" and type(a.offsetY) == "number" then a.offsetX = a.offsetX + dx; a.offsetY = a.offsetY + dy end
    end
    sy.isInDefaultPosition = false
    emLater(emNameOf(pc) .. " moved.")
end
-- the piece's size slider (found by its setting's name in the game's own lists, so it does not depend on the game's language)
local function emSizeInfo(pc)
    local mgr = _G.EditModeSettingDisplayInfoManager
    if not mgr then return end
    local list
    if mgr.GetSystemSettingDisplayInfo then local ok, l = pcall(mgr.GetSystemSettingDisplayInfo, mgr, pc.system); if ok then list = l end end
    if type(list) ~= "table" and type(mgr.systemSettingDisplayInfo) == "table" then list = mgr.systemSettingDisplayInfo[pc.system] end
    if type(list) ~= "table" then return end
    local key = emSystemKey(pc.system)
    local enum = key and Enum["EditMode" .. key .. "Setting"]
    local slider = Enum.EditModeSettingDisplayType and Enum.EditModeSettingDisplayType.Slider
    for _, e in ipairs(list) do
        if e.type == slider and type(e.minValue) == "number" and type(e.maxValue) == "number" then
            local name
            if enum then for k, v in pairs(enum) do if v == e.setting then name = k end end end
            if name and (name:find("Size") or name:find("Scale")) then return e end
        end
    end
end
function EM.size(d)   -- +1 bigger, -1 smaller, 0 normal (100%)
    if not emOk() then return end
    local pc = EM.pieces[EM.i]
    if pc and pc.system == "msg" then local sc = ZenVCIMsg.size(d); emShow(); emSay(emNameOf(pc) .. " size " .. math.floor(sc * 100 + 0.5) .. ".") return end   -- v172
    if pc and pc.system == "coin" then local sc = QG.coinSize(d); emShow(); emSay(emNameOf(pc) .. " size " .. math.floor(sc * 100 + 0.5) .. ".") return end   -- v164
    if pc and type(pc.system) == "string" and pc.system:find("^bag") then   -- v169 bags have no size here; normal size puts this bag back where the game puts it
        if d == 0 then QG.bagReset(pc.system); emShow(); emSay(emNameOf(pc) .. " back in the game's place.") else emSay(emNameOf(pc) .. " has no size to change by voice.") end
        return
    end
    local e = pc and emSizeInfo(pc)
    if not e then emSay(emNameOf(pc) .. " has no size to change by voice.") return end
    local sy = emSystem(emEdit(), pc)
    local cur
    for _, st in ipairs((sy and sy.settings) or {}) do if st.setting == e.setting then cur = st end end
    if not (cur and type(cur.value) == "number") then emSay("the size of " .. emNameOf(pc) .. " could not be read.") return end
    local step = (type(e.stepSize) == "number" and e.stepSize > 0) and e.stepSize or 1
    local index = cur.value < e.minValue or cur.value > e.maxValue   -- stored as a step number (0, 1, 2 ...), not as the number shown
    local shown = index and (e.minValue + cur.value * step) or cur.value
    local want = (d == 0) and 100 or (shown + d * step)
    want = math.max(e.minValue, math.min(e.maxValue, want))
    if want == shown then emSay(emNameOf(pc) .. " is already at " .. shown .. ".") return end
    cur.value = index and math.floor((want - e.minValue) / step + 0.5) or want
    emLater(emNameOf(pc) .. " size " .. want .. ".")
end
local emEvents = CreateFrame("Frame")
emEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
emEvents:SetScript("OnEvent", function() if EM.on then emEnd("LIMITED EDITING ended: combat started. Changes already saved are kept.") end end)
end

-- v121 (2026-11-11, user: "IS it possible for this to read quest text?? that would be AMAZING" ... "can we build our own?"): READ QUEST.
-- One key, one word: "read quest" reads aloud what is open (the quest window's page, what an NPC says, or else the quest picked in the quest log)
-- with WoW's own text-to-speech, in the voice, speed and volume the player chose in WoW's own options. Said again, it stops. It never reads by
-- itself. Written for VCF from Blizzard's own functions; no other add-on's code is used, so no other add-on's update can break it.
local RQ = { reading = false }
do   -- its own block: WoW's Lua allows 200 names at the top of a file
local RQ_PIECE = 800   -- long text is read in pieces of up to this many letters, one after another
local function rqSay(msg) if DEFAULT_CHAT_FRAME then ZenVCIChat("|cff2ee6d6VCFI:|r " .. QG.say(QG.tr(msg))) end end
local function rqUp(n) local f = _G[n]; return f and f.IsVisible and f:IsVisible() end
local function rqCall(fn, ...) if type(fn) == "function" then local ok, a, b = pcall(fn, ...); if ok then return a, b end end end
-- the game's colour, picture and link codes are not words
local function rqClean(text)
    local x = tostring(text or "")
    x = x:gsub("|c%x%x%x%x%x%x%x%x", "")
    x = x:gsub("|r", "")
    x = x:gsub("|T.-|t", "")
    x = x:gsub("|A.-|a", "")
    x = x:gsub("|H.-|h(.-)|h", "%1")
    x = x:gsub("|n", " ")
    x = x:gsub("%s+", " ")
    x = x:gsub("^ ", "")
    x = x:gsub(" $", "")
    return x
end
local function rqPieces(text)
    local out = {}
    while #text > RQ_PIECE do
        local head = text:sub(1, RQ_PIECE)
        local cut = head:match("^.*()[%.%!%?]%s") or head:match("^.*()%s") or RQ_PIECE
        out[#out + 1] = text:sub(1, cut)
        text = text:sub(cut + 1)
        text = text:gsub("^%s+", "")
    end
    if #text > 0 then out[#out + 1] = text end
    return out
end
-- what is open, as (title, text, kind)
local function rqText()
    -- v195 the quest the outline is on in the quest log list
    if RQ.forceQuest then
        local qid = RQ.forceQuest
        local idx = C_QuestLog and C_QuestLog.GetLogIndexForQuestID and rqCall(C_QuestLog.GetLogIndexForQuestID, qid)
        if idx and SelectQuestLogEntry then pcall(SelectQuestLogEntry, idx) end
        if idx and GetQuestLogQuestText then
            local d, o = rqCall(GetQuestLogQuestText, idx)
            local title = (C_QuestLog.GetTitleForQuestID and rqCall(C_QuestLog.GetTitleForQuestID, qid)) or ""
            if (d or "") ~= "" or (o or "") ~= "" then return title, (d or "") .. " " .. (o or ""), "log" end
        end
    end
    -- v174 (2026-11-18, user: "can we just add READ TEXT to that same command?"): an open letter: who it is from, its subject, then its text;
    -- an auction house letter has no text, so its invoice is read instead (what sold and what you received)
    if rqUp("OpenMailFrame") and InboxFrame and InboxFrame.openMailID then
        local idx = InboxFrame.openMailID
        local okH, _, _, sender, subject = pcall(GetInboxHeaderInfo, idx)   -- all its answers (rqCall keeps only two)
        if not okH then sender, subject = nil, nil end
        local body = rqCall(GetInboxText, idx) or ""
        if body == "" and GetInboxInvoiceInfo then
            local okI, kind, item, buyer, bid, _, deposit, cut = pcall(GetInboxInvoiceInfo, idx)
            if not okI then item = nil end
            local function c(v) v = tonumber(v) or 0; local g, s2, k = math.floor(v / 10000), math.floor(v % 10000 / 100), v % 100
                local t = {}; if g > 0 then t[#t + 1] = g .. " " .. QG.tr("gold") end; if s2 > 0 then t[#t + 1] = s2 .. " " .. QG.tr("silver") end; if k > 0 or #t == 0 then t[#t + 1] = k .. " " .. QG.tr("copper") end
                return table.concat(t, " ") end
            if item then
                local got = (tonumber(bid) or 0) + (tonumber(deposit) or 0) - (tonumber(cut) or 0)
                body = (kind == "seller" and (QG.tr("Item sold:") .. " " .. tostring(item) .. ". " .. QG.tr("Amount received:") .. " " .. c(got) .. ".")) or (QG.tr("Item:") .. " " .. tostring(item) .. ". " .. QG.tr("Price:") .. " " .. c(bid) .. ".")
            end
        end
        return QG.tr("From") .. " " .. tostring(sender or QG.tr("someone")) .. ". " .. tostring(subject or ""), body, "mail"
    end
    if rqUp("QuestFrame") then
        local title = rqCall(GetTitleText) or ""
        if rqUp("QuestFrameProgressPanel") then return title, rqCall(GetProgressText), "quest" end
        if rqUp("QuestFrameRewardPanel") then return title, rqCall(GetRewardText), "quest" end
        if rqUp("QuestFrameGreetingPanel") then return "", rqCall(GetGreetingText), "talk" end
        return title, (rqCall(GetQuestText) or "") .. " " .. (rqCall(GetObjectiveText) or ""), "quest"
    end
    -- v183 a corpse, plaque, book, sign or other object's reading panel: its title and the page shown
    if rqUp("ItemTextFrame") then
        return rqCall(ItemTextGetItem) or "", rqCall(ItemTextGetText) or "", "item"
    end
    if rqUp("GossipFrame") then
        local said = (C_GossipInfo and rqCall(C_GossipInfo.GetText)) or rqCall(GetGossipText)
        return "", said, "talk"
    end
    -- the quest picked in the quest log (Forever's quest log works the classic way: pick, then read)
    local i = rqCall(GetQuestLogSelection)
    if type(i) == "number" and i > 0 and GetQuestLogQuestText then
        local title, _, _, header = rqCall(GetQuestLogTitle, i)
        if not header then
            local d, o = rqCall(GetQuestLogQuestText)
            return title or "", (d or "") .. " " .. (o or ""), "log"
        end
    end
    -- newer games keep the log in C_QuestLog
    if C_QuestLog and C_QuestLog.GetSelectedQuest and C_QuestLog.GetLogIndexForQuestID and GetQuestLogQuestText then
        local id = rqCall(C_QuestLog.GetSelectedQuest)
        local idx = type(id) == "number" and id > 0 and rqCall(C_QuestLog.GetLogIndexForQuestID, id)
        if idx then
            local d, o = rqCall(GetQuestLogQuestText, idx)
            return (C_QuestLog.GetTitleForQuestID and rqCall(C_QuestLog.GetTitleForQuestID, id)) or "", (d or "") .. " " .. (o or ""), "log"
        end
    end
end
-- the voice, speed and volume the player chose in WoW's own text-to-speech options
local function rqVoice()
    local id
    if C_TTSSettings and C_TTSSettings.GetVoiceOptionID and Enum and Enum.TtsVoiceType then
        local v = rqCall(C_TTSSettings.GetVoiceOptionID, Enum.TtsVoiceType.Standard)
        if type(v) == "number" then id = v end
    end
    if id == nil then
        local voices = rqCall(C_VoiceChat.GetTtsVoices)
        if type(voices) == "table" and voices[1] then id = voices[1].voiceID end
    end
    local rate = C_TTSSettings and rqCall(C_TTSSettings.GetSpeechRate)
    local vol = C_TTSSettings and rqCall(C_TTSSettings.GetSpeechVolume)
    return id, type(rate) == "number" and rate or 0, type(vol) == "number" and vol or 100
end
local function rqStop() RQ.reading, RQ.pieces, RQ.waitPage = false, nil, nil end
local function rqNext()
    -- v183 the item-text panel: when its page is read and there is another, turn to it (the next page comes with ITEM_TEXT_READY)
    if RQ.kind == "item" and (not RQ.pieces or #RQ.pieces == 0) and rqUp("ItemTextFrame") and ItemTextHasNextPage and rqCall(ItemTextHasNextPage) then
        if pcall(ItemTextNextPage) then RQ.waitPage = true; return end
    end
    local piece = RQ.pieces and table.remove(RQ.pieces, 1)
    if not piece then rqStop() return end
    local id, rate, vol = rqVoice()
    if id == nil then rqStop(); rqSay("WoW has no text-to-speech voice to read with. Look in the game's options: Accessibility, Text to Speech.") return end
    local text = piece:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    local ok, err = pcall(C_VoiceChat.SpeakText, id, text, rate, vol, false)   -- the way Forever's game takes it
    if not ok then
        local dest = (Enum and Enum.VoiceTtsDestination and (Enum.VoiceTtsDestination.LocalPlayback or Enum.VoiceTtsDestination.QueuedLocalPlayback)) or 1
        ok, err = pcall(C_VoiceChat.SpeakText, id, text, dest, rate, vol)       -- the older way
    end
    if not ok then rqStop(); rqSay("WoW's text-to-speech did not start: " .. tostring(err)) end
end
-- v189 the game's voice reads (what RQ.toggle always did)
function RQ.startRead(text, kind)
    RQ.pieces, RQ.reading, RQ.kind = rqPieces(text), true, kind
    rqSay((kind == "talk" and "reading what they say." or kind == "mail" and "reading the letter." or kind == "item" and "reading the page." or "reading the quest.") .. " Say {Read Quest:read quest} again to stop.")
    rqNext()
end
-- v189 (2026-11-23, user: "when I say read quest, if I have [SPOKEN] add-on enabled, then it uses spoken BUT if spoken doesnt read anything, then our
-- system takes over"): press SPOKEN's own Play button for what is open. SPOKEN's Play buttons carry its play/stop pictures (QuestLogPlayButton) or a
-- setPlayState of their own; one greyed out has no voice. True when SPOKEN was asked (VCF then waits 1.2 s and reads itself if SPOKEN stayed silent).
function RQ.trySpoken(kind, text)
    if ZENVCI_USE_SPOKEN == false or kind == "mail" then return false end
    local S = _G.Spoken
    if type(S) ~= "table" or type(S.IsPlaying) ~= "function" then return false end
    local look = { at = date("%Y-%m-%d %H:%M:%S"), kind = kind, found = {} }
    -- SPOKEN muted or paused in its own player would take the line and stay silent: the game's voice reads instead
    if (type(S.IsMuted) == "function" and S:IsMuted()) or (type(S.IsPaused) == "function" and S:IsPaused()) then
        look.result = "SPOKEN muted or paused: VCF reads"; ZenVCIExportDB._spokenLook = look; return false
    end
    -- SPOKEN tells add-ons when a line starts, stops or is dropped (its published callbacks); watched only while VCF waits on it
    if not RQ.spHooked and type(S.RegisterCallback) == "function" then
        RQ.spHooked = true
        pcall(S.RegisterCallback, S, "CLIP_STARTED", function() local w = RQ.spWait; if w then w.started = GetTime() end end)
        pcall(S.RegisterCallback, S, "CLIP_DROPPED", function() local w = RQ.spWait; if w then w.dropped = true end end)
        pcall(S.RegisterCallback, S, "CLIP_STOPPED", function(_, finished)
            local w = RQ.spWait
            if w and w.started and not finished and not RQ.spStopping and GetTime() - w.started < 2 then w.early = true end
        end)
    end
    ZenVCIExportDB._spokenLook = look
    if S:IsPlaying() then   -- SPOKEN is already speaking: never talk over it
        RQ.spokenAt = GetTime(); look.result = "SPOKEN was already speaking"
        rqSay("SPOKEN is already reading. Say {Read Quest:read quest} to stop it.")
        return true
    end
    local qid
    pcall(function()
        if (kind == "quest" or kind == "talk") and GetQuestID then qid = GetQuestID() end
        if kind == "log" and RQ.forceQuest then qid = RQ.forceQuest return end   -- v195 the outlined quest
        if kind == "log" then
            local i = GetQuestLogSelection and GetQuestLogSelection()
            if type(i) == "number" and i > 0 then qid = select(8, GetQuestLogTitle(i)) end
            if (not qid or qid == 0) and C_QuestLog and C_QuestLog.GetSelectedQuest then qid = C_QuestLog.GetSelectedQuest() end
        end
        if qid == 0 then qid = nil end
    end)
    look.quest = qid
    local pick, other, seen = nil, nil, 0
    local function isPlay(c)
        if type(c.setPlayState) == "function" then return true end
        local ok, tex = pcall(function() local t = c:GetNormalTexture(); return t and t:GetTexture() end)
        return ok and type(tex) == "string" and (tex:find("QuestLogPlayButton") or tex:find("QuestLogStopButton")) and true or false
    end
    local function walk(fr, depth, mayOther)
        if depth > 8 or seen > 4000 then return end
        for _, c in ipairs({ fr:GetChildren() }) do
            seen = seen + 1
            if not (c.IsForbidden and c:IsForbidden()) and c.IsVisible and c:IsVisible() then
                if c.Click and c.GetNormalTexture and isPlay(c) then
                    local en = not c.IsEnabled or c:IsEnabled()
                    local par = c:GetParent(); local nm = par and par.GetName and par:GetName()
                    look.found[#look.found + 1] = tostring(nm) .. " quest " .. tostring(c.questID) .. (en and "" or " greyed")
                    if en then
                        if qid and c.questID == qid then pick = pick or c
                        elseif mayOther and c.questID == nil then other = other or c end
                    end
                end
                walk(c, depth + 1, mayOther)
            end
        end
    end
    local roots = (kind == "log" and { "WorldMapFrame", "QuestMapFrame", "QuestLogFrame", "QuestLogDetailFrame" })
               or (kind == "item" and { "ItemTextFrame" }) or { "QuestFrame", "GossipFrame" }
    for _, n in ipairs(roots) do
        local f = _G[n]; if f and not (f.IsForbidden and f:IsForbidden()) and f.IsVisible and f:IsVisible() then pcall(walk, f, 0, true) end
    end
    if qid and not pick then   -- the quest's own Play button in the objective tracker
        for _, n in ipairs({ "ObjectiveTrackerFrame", "QuestWatchFrame" }) do
            local f = _G[n]; if f and not (f.IsForbidden and f:IsForbidden()) and f.IsVisible and f:IsVisible() then pcall(walk, f, 0, false) end
        end
    end
    local btn = pick or other
    if not btn then look.result = "no SPOKEN Play button: VCF reads"; return false end
    if not pcall(btn.Click, btn) then look.result = "SPOKEN Play button did not click: VCF reads"; return false end
    look.pressed = pick and "the quest's own Play button" or "the Play button in the window"
    RQ.spokenAt = GetTime()
    local w = { t0 = GetTime() }
    RQ.spWait = w
    local said = false
    local function fail(why)
        if RQ.spWait ~= w then return end
        RQ.spWait = nil; RQ.spokenAt = nil; look.result = why .. ": VCF reads"
        -- a line SPOKEN still holds is cleared, so it cannot start later on top of the game's voice
        if ((type(S.GetQueueSize) == "function" and S:GetQueueSize()) or 0) > 0 or S:IsPlaying() then RQ.spStopping = true; pcall(S.StopAll, S); RQ.spStopping = nil end
        RQ.startRead(text, kind)
    end
    local function check()
        if RQ.spWait ~= w then return end
        if w.dropped then fail("SPOKEN dropped the line") return end
        if w.early then fail("SPOKEN stopped by itself") return end
        -- v197 (2026-11-23: SPOKEN said "playing" but was silent): a line SPOKEN HOLDS sits first in its queue making no sound and still counts as playing,
        -- so only a line it is actually speaking counts (GetNowPlaying); why it holds one is kept for the record
        local now = type(S.GetNowPlaying) == "function" and S:GetNowPlaying() or nil
        local speaking
        if type(S.GetNowPlaying) == "function" then speaking = now ~= nil and not (type(S.IsPaused) == "function" and S:IsPaused())
        else speaking = S:IsPlaying() and not (type(S.IsPaused) == "function" and S:IsPaused()) end
        if not speaking and type(S.GetHeldReason) == "function" and type(S.GetQueue) == "function" then
            pcall(function() local q = S:GetQueue(); local head = q and q[1]; if head then look.held = tostring(S:GetHeldReason(head)) end end)
        end
        if speaking and not said then said = true; look.result = "SPOKEN reading"; rqSay("SPOKEN is reading it. Say {Read Quest:read quest} again to stop.") end
        if said and GetTime() - (w.started or w.t0) >= 2 then RQ.spWait = nil return end   -- spoke past the first 2 seconds: SPOKEN has it
        if not said and GetTime() - w.t0 >= 3 then fail("SPOKEN did not start within 3 seconds") return end
        -- a very short line that FINISHES in under 2 seconds is fine; only a cut-off (CLIP_STOPPED, not finished) is a failure (w.early)
        C_Timer.After(0.25, check)
    end
    C_Timer.After(0.25, check)
    return true
end
function RQ.toggle()
    -- v189 said again while SPOKEN reads: SPOKEN stops. v208 (2026-11-25, user: SPOKEN's zone introduction "i was not able to stop it with command because
    -- i didnt initiate it"): whenever SPOKEN is talking, whoever started it, "read quest" stops it at once
    if type(_G.Spoken) == "table" and type(Spoken.IsPlaying) == "function" and Spoken:IsPlaying() then
        RQ.spokenAt = nil; RQ.spWait = nil; RQ.spStopping = true; pcall(Spoken.StopAll, Spoken); RQ.spStopping = nil; rqSay("reading stopped.") return
    end
    RQ.spokenAt = nil
    -- v195 (2026-11-23, user: with the outline on a quest in the quest log list, read THAT quest, through SPOKEN when it has a voice): the outlined quest
    RQ.forceQuest = nil
    pcall(function()
        if mark.kind == "qlog" and QG.qlogOpen and QG.qlogOpen() then
            local e = QG.qlogLines()[mark.i]
            if e and e.questID and not e.header then RQ.forceQuest = e.questID end
        end
    end)
    if not (C_VoiceChat and C_VoiceChat.SpeakText) then rqSay("this game has no text-to-speech that add-ons can use.") return end
    if RQ.reading then
        rqStop()
        if C_VoiceChat.StopSpeakingText then pcall(C_VoiceChat.StopSpeakingText) end
        rqSay("reading stopped.")
        return
    end
    local title, body, kind = rqText()
    title = rqClean(title); body = rqClean(body)
    local text = (title ~= "" and (title .. ". ") or "") .. body
    if body == "" and RQ.readOutlineTip() then return end   -- v192 nothing else open: the outline's tooltip
    if body == "" and QG.zmRead() then return end   -- v268 the open dungeon map's words
    if body == "" then
        -- v183 which windows were open, so a panel this does not read yet can be found (read only; forbidden windows are never touched)
        pcall(function()
            local open = {}
            for _, fr in ipairs({ UIParent:GetChildren() }) do
                if not (fr.IsForbidden and fr:IsForbidden()) and fr.IsVisible and fr:IsVisible() and fr.GetName then
                    local nm = fr:GetName(); if nm and not nm:find("^ZenVC") then open[#open + 1] = nm end
                end
            end
            ZenVCIExportDB._readLook = date("%Y-%m-%d %H:%M:%S") .. " nothing to read; open: " .. table.concat(open, ", ")
        end)
        rqSay("nothing to read: open a quest, talk to someone, or pick a quest in your quest log.") return
    end
    if RQ.trySpoken(kind, text) then return end   -- v189 the SPOKEN add-on's own voice first, when it is there
    RQ.startRead(text, kind)
end
-- v185 the messages box READ button: what it is given, once; if something is being read it stops first, then starts over
function RQ.speak(text)
    if not (C_VoiceChat and C_VoiceChat.SpeakText) then rqSay("this game has no text-to-speech that add-ons can use.") return end
    text = rqClean(text); if text == "" then return end
    local function go() RQ.pieces, RQ.reading, RQ.kind = rqPieces(text), true, "msg"; rqNext() end   -- v192 also the outline's tooltip
    if RQ.reading then
        rqStop()
        if C_VoiceChat.StopSpeakingText then pcall(C_VoiceChat.StopSpeakingText) end
        if C_Timer and C_Timer.After then C_Timer.After(0.3, go) else go() end
    else go() end
end
QG.zmSpeak = RQ.speak   -- v268
ZenVCIMsg.speak = RQ.speak
-- v186 a quest progress line: read after whatever is being read now, never cutting it off
function RQ.queue(text)
    if not (C_VoiceChat and C_VoiceChat.SpeakText) then return end
    text = rqClean(text); if text == "" then return end
    if RQ.reading then RQ.pieces = RQ.pieces or {}; RQ.pieces[#RQ.pieces + 1] = text; return end
    RQ.pieces, RQ.reading, RQ.kind = { text }, true, "msg"; rqNext()
end
ZenVCIMsg.queue = RQ.queue
-- v190 TOOLTIPS READ ALOUD (a Control Panel choice, no key). The outline's tooltip and/or every other tooltip, once it has stayed for the chosen time,
-- at the chosen speed; an action bar button reads only its name.
RQ.tip = { key = nil, since = 0, said = nil, goneAt = nil, speaking = false }
function RQ.tipLines(tt, titleOnly)
    local name = tt:GetName(); if not name then return "" end
    local n = (tt.NumLines and tt:NumLines()) or 0
    local out = {}
    for i = 1, (titleOnly and math.min(n, 1) or n) do
        local l = _G[name .. "TextLeft" .. i]; local r = _G[name .. "TextRight" .. i]
        local lt = l and l:IsShown() and l:GetText() or ""
        local rt = r and r:IsShown() and r:GetText() or ""
        local line = rqClean(lt); local rl = rqClean(rt)
        if rl ~= "" then line = (line ~= "" and (line .. ", ") or "") .. rl end
        -- v229 the player's own words are shown, not read; v235 (user: "typically not read out loud ... a toggle option") every "Say ..." line
        -- is skipped unless the Control Panel's "Also read the Say lines aloud" is ticked
        local readSay = type(ZENVCI_TIPREAD) == "table" and ZENVCI_TIPREAD.say
        if line ~= "" and (readSay or not (QG.isSay(line) or (tt.zvSayText and line == rqClean(tt.zvSayText)))) then out[#out + 1] = line end   -- VCFI: Say lines in any language
    end
    return table.concat(out, ". ")
end
-- an action bar button (the player's own bars, the stance and pet bars, and any button that holds an action slot)
function RQ.tipOnBar(owner)
    if not owner or (owner.IsForbidden and owner:IsForbidden()) then return false end
    local nm = owner.GetName and owner:GetName() or ""
    if nm:find("^ActionButton%d") or nm:find("^MultiBar.-Button%d") or nm:find("^BonusActionButton%d") or nm:find("^PetActionButton%d")
       or nm:find("^StanceButton%d") or nm:find("^ShapeshiftButton%d") or nm:find("^MultiCastActionButton%d") then return true end
    if type(owner.action) == "number" then return true end
    local ok, act = pcall(function() return owner.GetAttribute and owner:GetAttribute("action") end)
    return ok and act ~= nil
end
function RQ.tipCount(bag, slot)
    if type(bag) ~= "number" or type(slot) ~= "number" then return nil end
    local n
    pcall(function()
        if C_Container and C_Container.GetContainerItemInfo then local i = C_Container.GetContainerItemInfo(bag, slot); n = i and i.stackCount
        elseif GetContainerItemInfo then local _, c = GetContainerItemInfo(bag, slot); n = c end
    end)
    return tonumber(n)
end
-- the bag and slot of a bag button the game's tooltip belongs to
function RQ.tipOwnerSlot(owner)
    if not owner or (owner.IsForbidden and owner:IsForbidden()) then return nil end
    local nm = owner.GetName and owner:GetName() or ""
    local isBag = nm:find("^ContainerFrame%d+Item%d+") or type(owner.GetBagID) == "function"
    if not isBag then return nil end
    local ok, bag, slot = pcall(function()
        local b = (type(owner.GetBagID) == "function" and owner:GetBagID()) or (owner:GetParent() and owner:GetParent():GetID())
        return b, owner:GetID()
    end)
    if ok then return bag, slot end
end
-- v192 the outline's tooltip read once, on demand (its READ button, or "read quest" when nothing else is open). True when there was one to read.
function RQ.readOutlineTip()
    local own = _G["ZenVCITooltip"]
    if not (own and own:IsShown() and not own.zvMirror) then return false end
    local words = RQ.tipLines(own, false)
    if words == "" then return false end
    local cnt = RQ.tipCount(own.zvBag, own.zvSlot)
    if cnt and cnt > 1 then
        local first, rest = words:match("^(.-)%. (.*)$")
        words = first and (first .. ", " .. cnt .. ". " .. rest) or (words .. ", " .. cnt)
    end
    if RQ.speak then RQ.speak(words) end
    return true
end
-- v206 (2026-11-25, user: "in town it started reading all players names"): who is named. Nothing is stored; each tooltip is checked as it shows.
-- No ZENVCI_TIPNAMES = all names (as before). Otherwise: anyone outside the major cities (notcity), NPCs (npc), yourself, your guild (same guild name),
-- your friends list (friends); anyone else's tooltip is not read.
local RQ_CITIES = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }   -- Stormwind, Orgrimmar, Ironforge, Thunder Bluff, Darnassus, Undercity
function RQ.inCity()
    local id; pcall(function() id = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player") end)
    return id and RQ_CITIES[id] or false
end
-- v237 (user: "a list of cities where you see character names being read ... select that on or off"; "Still read NPCs"): in a quiet place (a city or a hub
-- such as the Crossroads, ticked in the Control Panel) other players' names are not read; everywhere else they are. Matched on the zone and the sub-zone.
function RQ.inQuiet(n)
    local q = n and n.quiet
    if type(q) ~= "table" then return false end
    local function key(s) s = (s or ""):gsub("[A-Z]", string.lower):gsub("^%s+", ""):gsub("%s+$", ""); return (s:gsub("^the ", "")) end   -- VCFI: only A to Z made small, so accented and Chinese names are never changed
    local z, s = "", ""
    pcall(function() z = GetZoneText and GetZoneText() or ""; s = GetSubZoneText and GetSubZoneText() or "" end)
    return (q[key(z)] or q[key(s)]) and true or false
end
function RQ.nameOk(unit)
    local n = ZENVCI_TIPNAMES
    if type(n) ~= "table" then return true end
    local isPlayer = false; pcall(function() isPlayer = UnitIsPlayer(unit) end)
    if not isPlayer then return n.npc and true or false end
    if not RQ.inQuiet(n) then return true end   -- v237 outside the quiet places every player is named
    local me = false; pcall(function() me = UnitIsUnit(unit, "player") end)
    if me then return true end
    if n.guild then
        local g, mine; pcall(function() g = GetGuildInfo(unit); mine = GetGuildInfo("player") end)
        if g and mine and g == mine then return true end
    end
    if n.friends then
        local f = false
        pcall(function()
            local guid = UnitGUID(unit)
            if C_FriendList and C_FriendList.IsFriend and guid then f = C_FriendList.IsFriend(guid) end
            if not f and C_FriendList and C_FriendList.GetFriendInfo then f = C_FriendList.GetFriendInfo((UnitName(unit))) ~= nil end
        end)
        if f then return true end
    end
    return false
end
function RQ.tipText()
    local cfg = ZENVCI_TIPREAD
    if type(cfg) ~= "table" then return nil end
    local own = _G["ZenVCITooltip"]
    -- v229 (user: "if brief mode is not on, then full tooltip reading aloud, except the players chosen activation words; if brief mode ON then only title")
    local brief = type(ZENVCI_TIP) == "table" and ZENVCI_TIP.brief and true or false
    if cfg.outline and own and own:IsShown() and not own.zvMirror then return "o:" .. RQ.tipLines(own, brief), RQ.tipCount(own.zvBag, own.zvSlot) end
    if cfg.all and GameTooltip and not (GameTooltip.IsForbidden and GameTooltip:IsForbidden()) and GameTooltip:IsShown() then
        local okU, _, unit = pcall(GameTooltip.GetUnit, GameTooltip)   -- v206 a player's or an NPC's tooltip: is this name wanted?
        if okU and unit and not RQ.nameOk(unit) then return nil end
        local ok, owner = pcall(GameTooltip.GetOwner, GameTooltip)
        return "g:" .. RQ.tipLines(GameTooltip, brief), ok and RQ.tipCount(RQ.tipOwnerSlot(owner)) or nil   -- v229 brief: the title only; off: all of it
    end
    return nil
end
function RQ.tipSay(text)
    if RQ.reading or not (C_VoiceChat and C_VoiceChat.SpeakText) then return end   -- never over read quest
    if type(_G.Spoken) == "table" and type(Spoken.IsPlaying) == "function" and Spoken:IsPlaying() then return end   -- nor over SPOKEN
    local id, _, vol = rqVoice(); if id == nil then return end
    local rate = tonumber(ZENVCI_TIPREAD and ZENVCI_TIPREAD.rate) or 0
    rate = math.max(-10, math.min(10, rate))
    if RQ.tip.speaking and C_VoiceChat.StopSpeakingText then pcall(C_VoiceChat.StopSpeakingText) end   -- a new tooltip stops the last
    text = text:sub(1, 800):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    local ok = pcall(C_VoiceChat.SpeakText, id, text, rate, vol, false)
    if not ok then
        local dest = (Enum and Enum.VoiceTtsDestination and (Enum.VoiceTtsDestination.LocalPlayback or Enum.VoiceTtsDestination.QueuedLocalPlayback)) or 1
        ok = pcall(C_VoiceChat.SpeakText, id, text, dest, rate, vol)
    end
    RQ.tip.speaking = ok and true or false
end
function RQ.tipTick()
    local cfg = ZENVCI_TIPREAD
    if type(cfg) ~= "table" or not (cfg.outline or cfg.all) then return end
    local T = RQ.tip
    local now = GetTime()
    local ok, key, cnt = pcall(RQ.tipText)
    if not ok then key, cnt = nil, nil end
    if not key or key == "o:" or key == "g:" then
        if T.key then T.key = nil; T.goneAt = now end
        if T.goneAt and now - T.goneAt > 0.4 then T.said, T.saidCount = nil, nil end   -- gone a moment: the same tooltip may be read again later
        return
    end
    T.goneAt = nil
    local full = key .. "#" .. tostring(cnt)
    local delay = math.max(0, math.min(3, tonumber(cfg.delay) or 0.5))
    -- v202 (user: "in a fight you need the speed"): at "at once" a new tooltip is read on the first look; a longer wait still waits that long
    if full ~= T.key then T.key = full; T.since = now; if delay > 0 then return end end
    -- the same words are never read twice in a row, whichever tooltip shows them (the outline's, then the game's for the same thing)
    if now - T.since < delay then return end
    local words = key:sub(3)
    if words == T.said then
        -- v190 the same item again (the next stack in the bags): only its quantity
        if cnt and cnt ~= T.saidCount then T.saidCount = cnt; RQ.tipSay(tostring(cnt)) end
        return
    end
    T.said, T.saidCount = words, cnt
    if cnt and cnt > 1 then   -- the stack size right after the name: "Wool Cloth, 20"
        local first, rest = words:match("^(.-)%. (.*)$")
        words = first and (first .. ", " .. cnt .. ". " .. rest) or (words .. ", " .. cnt)
    end
    RQ.tipSay(words)
end
do local tf = CreateFrame("Frame"); local acc = 0
    tf:SetScript("OnUpdate", function(_, el) acc = acc + (el or 0); if acc < 0.05 then return end; acc = 0; pcall(RQ.tipTick) end)   -- v202 every twentieth of a second
end
local rqEvents = CreateFrame("Frame")
for _, ev in ipairs({ "VOICE_CHAT_TTS_PLAYBACK_FINISHED", "VOICE_CHAT_TTS_PLAYBACK_FAILED" }) do pcall(rqEvents.RegisterEvent, rqEvents, ev) end
pcall(rqEvents.RegisterEvent, rqEvents, "ITEM_TEXT_READY")   -- v183 a new page of the item-text panel
rqEvents:SetScript("OnEvent", function(_, ev)
    if not RQ.reading then return end
    if ev == "ITEM_TEXT_READY" then
        if RQ.waitPage then RQ.waitPage = nil; RQ.pieces = rqPieces(rqClean(rqCall(ItemTextGetText) or "")); rqNext() end
        return
    end
    if ev == "VOICE_CHAT_TTS_PLAYBACK_FAILED" then rqStop(); rqSay("WoW's text-to-speech could not read that.") return end
    rqNext()   -- the next piece, or the end
end)
end
local armed = { kind = nil, at = 0 }   -- "use" or "destroy" waiting for VCFI's yes
-- v74 (2026-11-09): "use that" no longer calls UseContainerItem. That function is PROTECTED in this game: on 2026-11-07 19:57 the game blocked it
-- (ADDON_ACTION_FORBIDDEN use()) and the old guard then switched every hidden key off, which made the game unplayable by voice. Now the first press
-- (out of combat) points the use key at a SECURE button whose macro is "/use <bag> <slot>", like a player's own macro; the second press (after the yes)
-- is the game-approved use. Afterwards, or when cancelled, the key goes back to its ordinary button.
local useSecure, useKey, usePlainId
local function useBindBack()
    if not useKey or not usePlainId or InCombatLockdown() then return end
    pcall(SetOverrideBindingClick, buttonOwner, true, useKey, BTN_PREFIX .. usePlainId, "LeftButton")
    useKey = nil
end
local function disarm() if armed.kind then armed.kind = nil; markColor(MARK_ORANGE) end; useBindBack(); if armed.unaim then local f = armed.unaim; armed.unaim = nil; pcall(f) end end   -- v95 unaim: finish trade
local function useArmSecure(e, key, plainId)
    if InCombatLockdown() or not key or key == "" or not plainId then return false end
    if not useSecure then
        useSecure = CreateFrame("Button", "ZenVCIUseSecure", UIParent, "SecureActionButtonTemplate")
        useSecure:RegisterForClicks("AnyUp", "AnyDown")
        useSecure:SetAttribute("type", "macro")
        useSecure:HookScript("PostClick", function(_, _, down)
            local onDown = GetCVar and GetCVar("ActionButtonUseKeyDown") ~= "0"
            if down == nil or down == onDown then
                ZenVCIExportDB._useThat = { at = date("%Y-%m-%d %H:%M:%S"), acted = "used " .. tostring(useSecure.zvName) .. " (secure /use)" }
                say1((isUp("TradeFrame") and "put in the trade: " or isUp("SendMailFrame") and "attached to the mail: " or "used ") .. tostring(useSecure.zvName))   -- v95
                armed.kind = nil; markColor(MARK_ORANGE)
                if C_Timer and C_Timer.After then C_Timer.After(0.3, useBindBack) else useBindBack() end
            end
        end)
    end
    useSecure:SetAttribute("macrotext", "/use " .. tostring(e.bag) .. " " .. tostring(e.slot))
    useSecure.zvName = e.name
    useKey, usePlainId = key, plainId
    SetOverrideBindingClick(buttonOwner, true, key, "ZenVCIUseSecure", "LeftButton")
    return true
end
-- v64 (2026-11-07): the outline's tooltip is the add-on's OWN tooltip window. Using the game's GameTooltip (v61-v63) was shared with the game's controller code,
-- and the game then blocked SetPreferredGamepadInteractTarget ("ZenVCIExport has been blocked...", 13:56 and 14:10). Nothing of the game's is set or called here.
-- v69 (2026-11-07, user: "the billy club I have is stuck on screen"): the tooltip's "Equipped" comparison boxes are the add-on's own too, and close with it.
local zvTip, zvCmp
local function tip()
    if not zvTip then
        zvTip = CreateFrame("GameTooltip", "ZenVCITooltip", UIParent, "GameTooltipTemplate")
        -- v274 (user, 2026-11-30: our box must be SOLID and on top, so nothing shows through it and a flickering game tooltip cannot show behind it; "I dont want to cause a seizure"):
        -- a fully opaque fill behind the words, and the highest layer
        pcall(function()
            local solid = zvTip:CreateTexture(nil, "BACKGROUND", nil, -8)
            solid:SetPoint("TOPLEFT", zvTip, "TOPLEFT", 3, -3); solid:SetPoint("BOTTOMRIGHT", zvTip, "BOTTOMRIGHT", -3, 3)
            solid:SetColorTexture(0.04, 0.05, 0.08, 1)
            zvTip.zvSolid = solid
            zvTip:SetFrameStrata("TOOLTIP")
            zvTip:SetFrameLevel(200)
        end)
        -- v192 (user: "a READ button on the tooltip ... a paler version of our orange"): beside the box, never above it; only on the outline's own tooltip
        pcall(function()
            -- v212 (2026-11-25, user: "too big ... covers buttons", "sticks out like a sore thumb being white block", "read tooltip. it needs to be specific"):
            -- a dark fill like the tooltip, the pale orange as outline and lettering, a third smaller, never scaled up with the tooltip, the words to say on it
            local b = CreateFrame("Button", nil, zvTip, "BackdropTemplate")
            b:SetPoint("TOPLEFT", zvTip, "TOPRIGHT", 4, 0)
            b:SetFrameStrata("TOOLTIP"); b:EnableMouse(true)
            pcall(function() b:SetIgnoreParentScale(true); b:SetScale(UIParent:GetEffectiveScale()) end)
            if b.SetBackdrop then
                b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
                b:SetBackdropColor(0, 0, 0, 0.9); b:SetBackdropBorderColor(1, 0.769, 0.549, 1)   -- #FFC48C outline
            end
            local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fs:SetPoint("CENTER"); fs:SetText(QG.tr("READ")); fs:SetTextColor(1, 0.769, 0.549, 1)   -- #FFC48C lettering
            b:SetSize(math.max(40, (fs:GetStringWidth() or 30) + 12), 16)
            b:SetScript("OnClick", function() if RQ and RQ.readOutlineTip then RQ.readOutlineTip() end end)
            zvTip:HookScript("OnUpdate", function(self) local want = not self.zvMirror; if b:IsShown() ~= want then b:SetShown(want) end end)
            zvTip.zvRead = b
        end)
        -- 2026-11-11: hints in this box say the player's own words (it is the add-on's OWN tooltip window, never the game's)
        local addLine, setText = zvTip.AddLine, zvTip.SetText
        zvTip.AddLine = function(self, text, ...) return addLine(self, QG.say(QG.tr(text)), ...) end
        zvTip.SetText = function(self, text, ...) return setText(self, QG.say(QG.tr(text)), ...) end
        zvCmp = {}
        for k = 1, 2 do
            local ok, f = pcall(CreateFrame, "GameTooltip", "ZenVCICompare" .. k, UIParent, "ShoppingTooltipTemplate")
            if not ok or not f then f = CreateFrame("GameTooltip", "ZenVCICompare" .. k, UIParent, "GameTooltipTemplate") end
            zvCmp[k] = f
            -- v276 (user: the "Equipped" comparison boxes copied too, built the same way as the big box): solid, on top
            pcall(function()
                local solid = f:CreateTexture(nil, "BACKGROUND", nil, -8)
                solid:SetPoint("TOPLEFT", f, "TOPLEFT", 3, -3); solid:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
                solid:SetColorTexture(0.04, 0.05, 0.08, 1)
                f.zvSolid = solid
                f:SetFrameStrata("TOOLTIP"); f:SetFrameLevel(200)
            end)
        end
        zvTip.shoppingTooltips = zvCmp
        zvTip:HookScript("OnHide", function() for _, f in ipairs(zvCmp) do f:Hide() end end)
    end
    return zvTip
end
local function unhover() pcall(function() if zvTip then zvTip.zvMirror = nil; zvTip:Hide() end; for _, f in ipairs(zvCmp or {}) do f:Hide() end end) end
-- v155 (2026-11-17, user: "to be able to read things i hover over with my mouse", "can you do that in controller mode too??"): what the game's own tooltip shows,
-- our lower-middle box shows too, at the player's size (tooltip small / normal / large). READ ONLY: the game's tooltip is only read (its lines and colours) from
-- the game's own after-hooks, never moved, changed, hidden or called. The outline's tooltip always has the box first: while it shows, nothing is copied.
do
    local gt = _G.GameTooltip
    local base = gt and getmetatable(gt).__index   -- the plain tooltip methods (our box's AddLine/SetText put the player's words into hints)
    local function copy()
        pcall(function()
            if not gt or not gt:IsShown() then return end
            QG.hideTok = (QG.hideTok or 0) + 1   -- v273 the game's tooltip is back: a pending hide of the big copy is cancelled
            local t = tip()
            if not t.zvAlphaHook then   -- v229 when our copy goes, the game's tooltip is seen again
                t.zvAlphaHook = true
                t:HookScript("OnHide", function() pcall(function() if QG.tipHid then QG.tipHid = nil; gt:SetAlpha(1) end end) end)
            end
            if t:IsShown() and not t.zvMirror then   -- the outline's own tooltip is showing: it wins (and the game's stays seen)
                if QG.tipHid then QG.tipHid = nil; gt:SetAlpha(1) end
                return
            end
            local n = gt:NumLines() or 0
            if n == 0 then return end
            -- v229 TOOLTIPS: BRIEF MODE: on an action bar button only the title (and the player's words under it)
            local okO, owner = pcall(gt.GetOwner, gt)
            if type(ZENVCI_TIP) == "table" and ZENVCI_TIP.brief and okO and RQ.tipOnBar(owner) then n = 1 end
            local scale = tonumber(ZenVCIExportDB._tipScale) or 2   -- v296 (user, 2026-12-03: "the TOOLTIP BOX needs to start as BOX BIG!"): big until the player picks a size
            -- v271 the flicker: the game fills its tooltip again many times a second; the big copy is rebuilt only when what it says has changed
            local gname0 = gt:GetName()
            local sig = n .. "@" .. scale
            for i = 1, n do
                local l0, r0 = _G[gname0 .. "TextLeft" .. i], _G[gname0 .. "TextRight" .. i]
                sig = sig .. "|" .. tostring(l0 and l0:IsShown() and l0:GetText() or "") .. "\1" .. tostring(r0 and r0:IsShown() and r0:GetText() or "")
            end
            -- v276 the game's own "Equipped" comparison boxes (its two shopping tooltips), copied beside the big box; part of the same changed-or-not test
            local sh = {}
            for k = 1, 2 do
                local g = _G["ShoppingTooltip" .. k]
                if g and g:IsShown() and (g:NumLines() or 0) > 0 then
                    sh[#sh + 1] = g
                    local gn = g:GetName()
                    sig = sig .. "#" .. k
                    for i = 1, g:NumLines() do
                        local l1, r1 = _G[gn .. "TextLeft" .. i], _G[gn .. "TextRight" .. i]
                        sig = sig .. "|" .. tostring(l1 and l1:IsShown() and l1:GetText() or "") .. "\1" .. tostring(r1 and r1:IsShown() and r1:GetText() or "")
                    end
                end
            end
            if t.zvMirror and t:IsShown() and t.zvSig == sig then
                return
            end
            t.zvSig = sig
            t:SetOwner(UIParent, "ANCHOR_NONE")
            base.ClearLines(t)
            t:SetScale(scale)
            t:ClearAllPoints()
            t:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 140 / scale)
            t:SetClampedToScreen(true)
            local gname = gt:GetName()
            for i = 1, n do
                local l, r = _G[gname .. "TextLeft" .. i], _G[gname .. "TextRight" .. i]
                local lt = l and l:IsShown() and l:GetText() or nil
                local rt = r and r:IsShown() and r:GetText() or nil
                if i == 1 and lt and okO and owner then   -- v271 (user: the quest's level, as the quest log's own list shows it): [15] Mura Runetotem
                    pcall(function()
                        local qid = owner.questID or (owner.GetParent and owner:GetParent() and owner:GetParent().questID)
                        if type(qid) == "number" and not lt:find("^%[%d+%]") and C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetInfo then
                            local idx = C_QuestLog.GetLogIndexForQuestID(qid)
                            local qi = idx and C_QuestLog.GetInfo(idx)
                            if qi and (tonumber(qi.level) or 0) > 0 then lt = "[" .. qi.level .. "] " .. lt end
                        end
                    end)
                end
                if lt or rt then
                    local lr, lg, lb = 1, 1, 1
                    local rr, rg, rb = 1, 1, 1
                    if l then lr, lg, lb = l:GetTextColor() end
                    if r then rr, rg, rb = r:GetTextColor() end
                    if rt and rt ~= "" then base.AddDoubleLine(t, lt or " ", rt, lr, lg, lb, rr, rg, rb)
                    elseif i == 1 then base.SetText(t, lt, lr, lg, lb)
                    else base.AddLine(t, lt, lr, lg, lb, true) end
                end
            end
            QG.sayLine(t, base.AddLine)   -- v229 the player's words, under the title
            t.zvMirror = true
            t:Show()
            t:SetAlpha(1)   -- v273 never left half faded in
            local shownCmp = {}
            for k, g in ipairs(sh) do
                local f = zvCmp and zvCmp[k]
                if f then
                    f:SetOwner(UIParent, "ANCHOR_NONE")
                    base.ClearLines(f)
                    f:SetScale(scale); f:SetClampedToScreen(true)
                    local gn = g:GetName()
                    for i = 1, (g:NumLines() or 0) do
                        local l, r = _G[gn .. "TextLeft" .. i], _G[gn .. "TextRight" .. i]
                        local lt = l and l:IsShown() and l:GetText() or nil
                        local rt = r and r:IsShown() and r:GetText() or nil
                        if lt or rt then
                            local lr, lg, lb = 1, 1, 1
                            local rr, rg, rb = 1, 1, 1
                            if l then lr, lg, lb = l:GetTextColor() end
                            if r then rr, rg, rb = r:GetTextColor() end
                            if rt and rt ~= "" then base.AddDoubleLine(f, lt or " ", rt, lr, lg, lb, rr, rg, rb)
                            elseif i == 1 then base.SetText(f, lt, lr, lg, lb)
                            else base.AddLine(f, lt, lr, lg, lb, true) end
                        end
                    end
                    if f.CompareHeader then f.CompareHeader:Show() else base.AddLine(f, "Equipped", 0.18, 0.9, 0.84) end
                    f:Show(); f:SetAlpha(1)
                    shownCmp[#shownCmp + 1] = f
                end
            end
            for k = #sh + 1, 2 do if zvCmp and zvCmp[k] then zvCmp[k]:Hide() end end
            if #shownCmp > 0 and QG.placeTips then pcall(QG.placeTips, t, shownCmp, scale) end
            -- v229 (user: "add our mirror back in even at small and ave size and simply HIDE the game's tooltip if ours is active"): shown at every size,
            -- in its own place (never moved up); the game's tooltip is made see-through (not closed) while ours shows, and seen again when ours goes.
            -- v272 (user, 2026-11-30: "I only asked it be made visible because I thought it was the flicker issue ... make it see through again"): see-through again
            -- v274 (user: "I thought trying to make the games tooltip see through was the REASON for the flicker"): the game's tooltip is no longer touched at all.
            -- Ours is solid and on top; making the game's see-through fought the game, which sets its own transparency as it shows and hides.
            if QG.tipHid then QG.tipHid = nil; pcall(gt.SetAlpha, gt, 1) end
        end)
    end
    local function later() if C_Timer and C_Timer.After then C_Timer.After(0, copy) else copy() end end   -- after the game has filled its tooltip
    QG.tipCopy = copy   -- v246 box big / average / small redraws the copy at once (its sig holds the size, so it is rebuilt)
    if gt then
        gt:HookScript("OnShow", later)
        for k = 1, 2 do   -- v276 the game's comparison boxes appear after the main tooltip: copy again when they show or go
            local g = _G["ShoppingTooltip" .. k]
            if g and g.HookScript then g:HookScript("OnShow", later); g:HookScript("OnHide", later) end
        end
        -- v273 (user's screenshot series 2026-11-30: the big box and the game's own tooltip took turns, the big one half see-through between): in the Auction House the game
        -- hides and shows its tooltip many times a second. The big copy now waits a moment before going, and is kept (not rebuilt) if the game's comes straight back.
        local function realHide() pcall(function()
            if QG.tipHid then QG.tipHid = nil; gt:SetAlpha(1) end   -- v229 the game's tooltip is never left see-through
            if zvTip and zvTip.zvMirror then zvTip.zvMirror = nil; zvTip:Hide() end
        end) end
        gt:HookScript("OnHide", function() pcall(function()
            QG.hideTok = (QG.hideTok or 0) + 1
            local my = QG.hideTok
            if C_Timer and C_Timer.After then
                C_Timer.After(0.25, function() if QG.hideTok == my and not gt:IsShown() then realHide() end end)
            else realHide() end
        end) end)
        -- v225 (same as VCF helper 279): the "changed while shown" post-call is put on every tooltip type EXCEPT Unit, so none of this add-on's code runs inside the
        -- game's own unit-tooltip update. A target's tooltip is still copied (the OnShow / OnHide hooks above still fire for it).
        if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
            if Enum and type(Enum.TooltipDataType) == "table" then   -- (no new locals here: the main chunk is at Lua's 200-local limit)
                for name, kind in pairs(Enum.TooltipDataType) do
                    if name ~= "Unit" and type(kind) == "number" then pcall(TooltipDataProcessor.AddTooltipPostCall, kind, function(tt) if tt == gt then later() end end) end
                end
            end
        end
        -- v275 (user, 2026-11-30: "we need to eliminate the REASON for the flicker", "add the log and I'll test"): LOG ONLY, no behaviour. Every show, hide and
        -- transparency change of the game's tooltip and of ours, with the time (to the thousandth of a second), kept in the saved data as ZenVCIExportDB._tipFlick
        -- (the last 400). It shows which tooltip starts the flicker.
        pcall(function()
            local function note(ev)
                local l = ZenVCIExportDB._tipFlick or {}; ZenVCIExportDB._tipFlick = l
                local own = ""
                pcall(function() local o = gt:GetOwner(); own = o and (o.GetName and o:GetName() or tostring(o:GetObjectType())) or "-" end)
                l[#l + 1] = string.format("%.3f %s | game shown=%s a=%.2f lines=%s owner=%s | ours shown=%s a=%.2f", GetTime and GetTime() or 0, ev,
                    tostring(gt:IsShown()), gt:GetAlpha() or 0, tostring(gt:NumLines()), own, tostring(zvTip and zvTip:IsShown()), zvTip and zvTip:GetAlpha() or 0)
                while #l > 400 do table.remove(l, 1) end
            end
            gt:HookScript("OnShow", function() pcall(note, "game OnShow") end)
            gt:HookScript("OnHide", function() pcall(note, "game OnHide") end)
            hooksecurefunc(gt, "SetAlpha", function() pcall(note, "game SetAlpha") end)
            hooksecurefunc(gt, "Hide", function() pcall(note, "game Hide() call") end)
            hooksecurefunc(gt, "Show", function() pcall(note, "game Show() call") end)
            local function watchOurs()
                if not zvTip or zvTip.zvWatched then return end
                zvTip.zvWatched = true
                zvTip:HookScript("OnShow", function() pcall(note, "ours OnShow") end)
                zvTip:HookScript("OnHide", function() pcall(note, "ours OnHide") end)
            end
            if C_Timer and C_Timer.NewTicker then C_Timer.NewTicker(1, function() pcall(watchOurs) end) end
        end)
    end
end

-- v72 (2026-11-07, user: "can we introduce our own?" comparison): the game shows its "Equipped" comparison only beside its own controller cursor.
-- Ours: what you have on in the slot the outlined item goes in, in our own boxes. Read only (item links and what is worn); nothing of the game's is set.
local SLOTS = { INVTYPE_HEAD = {1}, INVTYPE_NECK = {2}, INVTYPE_SHOULDER = {3}, INVTYPE_BODY = {4}, INVTYPE_CHEST = {5}, INVTYPE_ROBE = {5},
    INVTYPE_WAIST = {6}, INVTYPE_LEGS = {7}, INVTYPE_FEET = {8}, INVTYPE_WRIST = {9}, INVTYPE_HAND = {10}, INVTYPE_FINGER = {11, 12},
    INVTYPE_TRINKET = {13, 14}, INVTYPE_CLOAK = {15}, INVTYPE_WEAPON = {16, 17}, INVTYPE_SHIELD = {17}, INVTYPE_2HWEAPON = {16},
    INVTYPE_WEAPONMAINHAND = {16}, INVTYPE_WEAPONOFFHAND = {17}, INVTYPE_HOLDABLE = {17}, INVTYPE_RANGED = {18}, INVTYPE_RANGEDRIGHT = {18},
    INVTYPE_THROWN = {18}, INVTYPE_RELIC = {18}, INVTYPE_TABARD = {19} }
local function outlinedLink(e)
    if e.bag ~= nil and e.slot then
        local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(e.bag, e.slot)
        if info then return info.hyperlink end
        if GetContainerItemLink then return GetContainerItemLink(e.bag, e.slot) end
    elseif e.mailItem and GetSendMailItemLink then return GetSendMailItemLink(e.mailItem)   -- v95
    elseif e.gslot and GetGuildBankItemLink then return GetGuildBankItemLink(e.gtab, e.gslot)   -- v104
    elseif e.qchoice and GetQuestItemLink then return GetQuestItemLink("choice", e.qchoice)   -- v106
    elseif e.inAtt and GetInboxItemLink then return GetInboxItemLink(e.inIdx, e.inAtt)
    elseif e.tradeP and GetTradePlayerItemLink then return GetTradePlayerItemLink(e.tradeP)   -- v95
    elseif e.tradeT and GetTradeTargetItemLink then return GetTradeTargetItemLink(e.tradeT)
    elseif e.index and GetMerchantItemLink then
        return GetMerchantItemLink(e.index)
    elseif e.itemID then
        return (GetItemInfo and select(2, GetItemInfo(e.itemID))) or ("item:" .. e.itemID)   -- v77 an Auction House row
    end
end
-- v73 (2026-11-07): v72 showed no box. The plain GetItemInfoInstant gives nothing in this game (the itemUses list has always saved empty types), so the
-- slot is now found four ways, the first that answers wins: C_Item.GetItemInfoInstant, the old GetItemInfoInstant, GetItemInfo's equip slot, and last
-- (user: "it literally says which part it is for") the slot line our OWN tooltip shows ("Legs", "Chest"...). English words; another game language needs its own.
local SLOT_WORDS = { ["Head"] = "INVTYPE_HEAD", ["Neck"] = "INVTYPE_NECK", ["Shoulder"] = "INVTYPE_SHOULDER", ["Shirt"] = "INVTYPE_BODY",
    ["Chest"] = "INVTYPE_CHEST", ["Waist"] = "INVTYPE_WAIST", ["Legs"] = "INVTYPE_LEGS", ["Feet"] = "INVTYPE_FEET", ["Wrist"] = "INVTYPE_WRIST",
    ["Hands"] = "INVTYPE_HAND", ["Finger"] = "INVTYPE_FINGER", ["Trinket"] = "INVTYPE_TRINKET", ["Back"] = "INVTYPE_CLOAK",
    ["One-Hand"] = "INVTYPE_WEAPON", ["Main Hand"] = "INVTYPE_WEAPONMAINHAND", ["Off Hand"] = "INVTYPE_WEAPONOFFHAND",
    ["Held In Off-hand"] = "INVTYPE_HOLDABLE", ["Two-Hand"] = "INVTYPE_2HWEAPON", ["Ranged"] = "INVTYPE_RANGED", ["Thrown"] = "INVTYPE_THROWN",
    ["Relic"] = "INVTYPE_RELIC", ["Tabard"] = "INVTYPE_TABARD" }
-- VCFI: the game holds each slot's name in the game's own language (INVTYPE_HEAD = "Tete" in French and so on), so those words are added too
for loc in pairs(SLOTS) do local w = _G[loc]; if type(w) == "string" and w ~= "" and not SLOT_WORDS[w] then SLOT_WORDS[w] = loc end end
local function slotOf(link)
    local loc, how
    if link then
        pcall(function() if C_Item and C_Item.GetItemInfoInstant then local _, _, _, l = C_Item.GetItemInfoInstant(link); if l and l ~= "" then loc, how = l, "C_Item.GetItemInfoInstant" end end end)
        if not loc then pcall(function() local _, _, _, l = GetItemInfoInstant(link); if l and l ~= "" then loc, how = l, "GetItemInfoInstant" end end) end
        if not loc then pcall(function() local l = select(9, GetItemInfo(link)); if l and l ~= "" then loc, how = l, "GetItemInfo" end end) end
    end
    if not loc then
        pcall(function()
            for i = 2, 6 do
                local fs = _G["ZenVCITooltipTextLeft" .. i]
                local w = fs and fs.GetText and fs:GetText()
                if w and SLOT_WORDS[w] then loc, how = SLOT_WORDS[w], "tooltip line " .. i .. " '" .. w .. "'" return end
            end
        end)
    end
    return loc, how
end
local function equippedFor(link)
    local out = {}
    local loc, how = slotOf(link)
    for _, slot in ipairs((loc and SLOTS[loc]) or {}) do
        -- a game version with no ranged slot compares ranged items with the main hand
        if slot == 18 and not pcall(GetInventorySlotInfo, "RANGEDSLOT") then slot = 16 end
        if GetInventoryItemLink("player", slot) then out[#out + 1] = slot end
    end
    return out
end

-- user: "be mindful of the size that we don't run off screen or block the BAG display nor the vendor menu". Rectangles in UIParent units.
local function uiRect(f)
    if not (f and f.IsVisible and f:IsVisible() and f.GetLeft and f:GetLeft() and f:GetBottom()) then return nil end
    local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return { l = f:GetLeft() * k, r = f:GetRight() * k, b = f:GetBottom() * k, t = f:GetTop() * k }
end
local function keepClear()
    local list = {}
    local function add(f) local r = uiRect(f); if r then list[#list + 1] = r end end
    add(_G.MerchantFrame); add(_G.ContainerFrameCombinedBags); add(_G.AuctionHouseFrame); add(_G.TaxiFrame); add(_G.FlightMapFrame)   -- v77, v88
    for f = 1, 13 do add(_G["ContainerFrame" .. f]) end
    local kp = _G.ZenVCIKeypad   -- v231 (user: the tooltip and the letter pad shared the same place): the tooltip moves aside, never up
    if kp and kp:IsShown() then add(kp) end
    return list
end
local function covers(x, y, w, h, list)
    for _, r in ipairs(list) do
        if x < r.r and x + w > r.l and y < r.t and y + h > r.b then return true end
    end
    return false
end
-- the left edge for a group w wide at height y..y+h: nearest to the middle of the screen that covers nothing and stays on screen, or nil
local function findX(w, y, h, list)
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    if w > W - 16 or y + h > H - 8 then return nil end
    local mid = (W - w) / 2
    local tries = { mid }
    for _, r in ipairs(list) do tries[#tries + 1] = r.r + 8; tries[#tries + 1] = r.l - 8 - w end
    local best
    for _, x in ipairs(tries) do
        if x >= 8 and x + w <= W - 8 and not covers(x, y, w, h, list) and (not best or math.abs(x - mid) < math.abs(best - mid)) then best = x end
    end
    return best
end
-- places our tooltip and its comparison boxes: in a row (ours, then the equipped items to the right), or if a row does not fit clear of the
-- bags and the vendor, the comparison boxes stacked above ours. Last resort: the row in the middle, kept on screen.
local function placeTips(t, shown, scale)
    local list, gap, y = keepClear(), 6, 140
    local boxes = { t }
    for _, f in ipairs(shown) do boxes[#boxes + 1] = f end
    local function size(f) return f:GetWidth() * scale, f:GetHeight() * scale + ((f.CompareHeader and f.CompareHeader:IsShown()) and 22 * scale or 0) end
    local rowW, rowH = 0, 0
    for i, f in ipairs(boxes) do local w, h = size(f); rowW = rowW + w + (i > 1 and gap or 0); rowH = math.max(rowH, h) end
    local function put(f, x, yy) f:ClearAllPoints(); f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale, yy / scale) end
    local x = findX(rowW, y, rowH, list)
    if x or #shown == 0 then
        x = x or (UIParent:GetWidth() - rowW) / 2
        for _, f in ipairs(boxes) do put(f, x, y); x = x + size(f) + gap end
        return
    end
    local colW, colH = 0, 0
    for i, f in ipairs(boxes) do local w, h = size(f); colW = math.max(colW, w); colH = colH + h + (i > 1 and gap or 0) end
    x = findX(colW, y, colH, list)
    if x then
        for _, f in ipairs(boxes) do local _, h = size(f); put(f, x, y); y = y + h + gap end
        return
    end
    x = (UIParent:GetWidth() - rowW) / 2
    for _, f in ipairs(boxes) do put(f, x, y); x = x + size(f) + gap end
end
QG.placeTips = placeTips   -- v276 the mirror of the game's tooltip uses it for the copied comparison boxes
local function markerOff() disarm(); unhover(); if markFrame then markFrame:Hide() end end

-- v83 (2026-11-09, user: the Auction House by VOICE only, "select" and "back" first). The add-on never clicks the game's windows itself (that brought
-- the blocked box before). Instead, while the outline is on an Auction House row, the "select" key is pointed at a SECURE button of the game's own
-- "click" kind, aimed at that row: pressing it is the game's own click, like a player's /click macro. "back" is aimed the same way at the Auction
-- House's own Back button whenever one is showing. Only out of combat; when the outline or the Back button is gone the keys go back to normal.
local function keyFor(text)
    for _, b in ipairs(effectiveButtons()) do if b.text and b.text:lower() == text then return b.key, b.id end end
end
local function secureClicker(name)
    local f = _G[name]
    if not f then
        f = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
        f:SetAttribute("type", "click")
    end
    f:RegisterForClicks((GetCVar and GetCVar("ActionButtonUseKeyDown") ~= "0") and "AnyDown" or "AnyUp")   -- one click per press
    return f
end
local function aimKey(text, secName, target)
    if InCombatLockdown() or buttonsOff() then return end
    local key, id = keyFor(text)
    if not key or key == "" or not id then return end
    local want = target and secName or (BTN_PREFIX .. id)
    if target then secureClicker(secName):SetAttribute("clickbutton", target) end
    if GetBindingAction(key, true) ~= "CLICK " .. want .. ":LeftButton" then SetOverrideBindingClick(buttonOwner, true, key, want, "LeftButton") end
end
local ahSelTarget, ahBackAimed
local guildAimed   -- v84
local ahCurFr, ahCurName, ahCurFlags, searchAimed   -- v85
local taxiAimFr   -- v88
local ahBuyAimed   -- v94
local mailSelTarget, mailGetTarget   -- v95
local pad = {}   -- v91 the keypad (filled in further down); declared here so the tooltip box can show what is typed

-- v95 (2026-11-09, user: "FINISH TRADE AS THE COMPLETION OF THE TRADE. SAY IT 2X SO WE CAN SEE THE TERMS OF THE TRADE"; outline on the trade window when it
-- opens: "YES"). The trade window as an outline list: a first line with the whole trade (who, what you give, what you get), your gold, silver and copper
-- boxes (select opens the number pad), what they give in money, and the six item slots of each side. Read only: nothing in the game's window is clicked.
local TM = {}   -- v95 trade and mail, v100 bank: their functions live in ONE table so the add-on stays under the game's 200 top-level names
do
function TM.tradeOpen() return isUp("TradeFrame") end
local function coins(c)
    c = tonumber(c) or 0
    if c <= 0 then return nil end
    -- v99 (2026-11-09 mail test: GetCoinText gave "11|TInterface\MoneyFrame\UI-CopperIcon...|t", picture code instead of words): plain words, made here
    local g, s, k = math.floor(c / 10000), math.floor((c % 10000) / 100), c % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = g .. " gold" end
    if s > 0 then parts[#parts + 1] = s .. " silver" end
    if k > 0 then parts[#parts + 1] = k .. " copper" end
    return table.concat(parts, " ")
end
function TM.tradeName()
    local n = UnitName and UnitName("NPC")
    if not n or n == "" then local fs = _G.TradeFrameRecipientNameText; n = fs and fs.GetText and fs:GetText() end
    return (n and n ~= "") and n or "the other player"
end
local function tradeSide(getInfo, money)
    local parts = {}
    for i = 1, 6 do
        local name, _, num = getInfo(i)
        if name and name ~= "" then parts[#parts + 1] = name .. (((tonumber(num) or 1) > 1) and (" x" .. num) or "") end
    end
    local m = coins(money)
    if m then parts[#parts + 1] = m end
    return (#parts > 0) and table.concat(parts, ", ") or "nothing"
end
function TM.tradeTerms()
    local give, get = "nothing", "nothing"
    pcall(function() give = tradeSide(GetTradePlayerItemInfo, GetPlayerTradeMoney and GetPlayerTradeMoney()) end)
    pcall(function() get = tradeSide(GetTradeTargetItemInfo, GetTargetTradeMoney and GetTargetTradeMoney()) end)
    return give, get
end
local TRADE_COIN = { { "Gold", "gold" }, { "Silver", "silver" }, { "Copper", "copper" } }
function TM.tradeSlots()
    local list = {}
    if not TM.tradeOpen() then return list end
    pcall(function()
        list[#list + 1] = { fr = TradeFrame, tradeLine = true, tradeHead = true, name = "trade with " .. TM.tradeName(), x = (TradeFrame:GetLeft() or 0) + 1, y = (TradeFrame:GetTop() or 0) + 100 }
        for _, c in ipairs(TRADE_COIN) do
            local box = _G["TradePlayerInputMoneyFrame" .. c[1]]
            if box and box:IsVisible() then
                local v = box:GetText() or ""
                list[#list + 1] = { fr = box, tradeLine = true, tradeBox = box, name = "your " .. c[2] .. ": " .. (v ~= "" and v or "0"), x = box:GetLeft() or 0, y = box:GetTop() or 0 }
            end
        end
        local rm = _G.TradeRecipientMoneyFrame
        if rm and rm:IsVisible() then
            local m = coins(GetTargetTradeMoney and GetTargetTradeMoney())
            list[#list + 1] = { fr = rm, tradeLine = true, name = m and ("they give money: " .. m) or "they give no money", x = rm:GetLeft() or 0, y = rm:GetTop() or 0 }
        end
        for i = 1, 6 do
            for _, side in ipairs({ { "TradePlayerItem", GetTradePlayerItemInfo, "you give: ", "your slot ", "tradeP" }, { "TradeRecipientItem", GetTradeTargetItemInfo, "they give: ", "their slot ", "tradeT" } }) do
                local b = _G[side[1] .. i .. "ItemButton"]
                if b and b:IsVisible() then
                    local name, _, num = side[2](i)
                    local e = { fr = b, tradeLine = true, x = b:GetLeft() or 0, y = b:GetTop() or 0 }
                    if name and name ~= "" then
                        e.name = side[3] .. name .. (((tonumber(num) or 1) > 1) and (" x" .. num) or "")
                        e[side[5]] = i
                    else
                        e.name = side[4] .. i .. ": empty"; e.empty = true
                    end
                    list[#list + 1] = e
                end
            end
        end
    end)
    return list
end
function TM.tradeTip(t, e)
    if e.empty then t:Hide() return false end
    if e.tradeP then t:SetTradePlayerItem(e.tradeP) return true end
    if e.tradeT then t:SetTradeTargetItem(e.tradeT) return true end
    if e.tradeHead then
        local give, get = TM.tradeTerms()
        t:SetText("Trade with " .. TM.tradeName(), 1, 1, 1)
        t:AddLine("You give: " .. give, 1, 1, 1, true)
        t:AddLine("You get: " .. get, 1, 0.82, 0, true)
        t:AddLine("Say {Finish Trade:finish trade} twice to accept. {Escape:escape} cancels.", 1, 0.74, 0.85, true)
    elseif e.tradeBox then
        t:SetText(tostring(e.name), 1, 1, 1)
        t:AddLine("Say {Select:select} to open the number pad", 1, 0.74, 0.85)
    else
        t:SetText(tostring(e.name), 1, 1, 1)
    end
    return true
end
function TM.tradeMoneyApply()
    pcall(function()
        local function n(k) local b = _G["TradePlayerInputMoneyFrame" .. k]; return tonumber(b and b:GetText() or "") or 0 end
        local total = n("Gold") * 10000 + n("Silver") * 100 + n("Copper")
        if SetTradeMoney and (GetPlayerTradeMoney and GetPlayerTradeMoney() or -1) ~= total then SetTradeMoney(total) end
    end)
    if C_Timer and C_Timer.After then C_Timer.After(0.4, function() pcall(function()
        say1("you offer " .. (coins(GetPlayerTradeMoney and GetPlayerTradeMoney()) or "no money"))
    end) end) end
end

-- v95 (2026-11-09, user: "build together", mail with trade): the mailbox's Send Mail tab as an outline list: a first line with the whole mail, the name,
-- subject and letter boxes and the gold, silver and copper boxes (select opens the keypad), the attachment slots, and the mailbox's tabs (select opens
-- a tab: the game's own click, see aimKey). "send mail" said twice sends it, like "finish trade".
function TM.mailOpen() return isUp("MailFrame") end
function TM.mailSendOpen() return isUp("SendMailFrame") end
local function mailItem(i)
    local r = { GetSendMailItem(i) }
    if not r[1] then return nil end
    local count = (type(r[5]) == "number") and r[4] or r[3]   -- v99: this game gives name, itemID, texture, count, quality (r[5] a number); the old one name, texture, count, quality, canUse (2026-11-09: the texture 133910 was read as the count)
    return r[1] .. (((tonumber(count) or 1) > 1) and (" x" .. count) or "")
end
local function mailTermLines()
    local lines = {}
    pcall(function()
        local function tx(n) local b = _G[n]; return b and b.GetText and b:GetText() or "" end
        local to, sub = tx("SendMailNameEditBox"), tx("SendMailSubjectEditBox")
        lines[#lines + 1] = "To: " .. (to ~= "" and to or "(nobody yet)")
        lines[#lines + 1] = "Subject: " .. (sub ~= "" and sub or "(none)")
        local items = {}
        for i = 1, (ATTACHMENTS_MAX_SEND or 12) do local n = mailItem(i); if n then items[#items + 1] = n end end
        lines[#lines + 1] = "Items: " .. (#items > 0 and table.concat(items, ", ") or "none")
        local function n(k) local b = _G["SendMailMoney" .. k]; return tonumber(b and b:GetText() or "") or 0 end
        local m = coins(n("Gold") * 10000 + n("Silver") * 100 + n("Copper"))
        local cod = _G.SendMailCODButton and SendMailCODButton.GetChecked and SendMailCODButton:GetChecked()
        lines[#lines + 1] = (cod and "Cash on delivery: " or "Money: ") .. (m or "none")
    end)
    return lines
end
function TM.mailTerms() return table.concat(mailTermLines(), ". ") end
function TM.mailSlots()
    local list = {}
    if not TM.mailOpen() then return list end
    pcall(function()
        local function at(e, fr) e.fr, e.mailLine, e.x, e.y = fr, true, fr:GetLeft() or 0, fr:GetTop() or 0; list[#list + 1] = e; return e end
        if TM.mailSendOpen() then
            local h = at({ mailHead = true, name = "send mail" }, SendMailFrame); h.y = h.y + 100; h.x = h.x + 1
            for _, b in ipairs({ { "SendMailNameEditBox", "to" }, { "SendMailSubjectEditBox", "subject" }, { "SendMailBodyEditBox", "letter" } }) do
                local box = _G[b[1]]
                if box and box:IsVisible() then local v = box:GetText() or ""; at({ mailBox = box, name = b[2] .. ": " .. (v ~= "" and v or "(empty)") }, box) end
            end
            for _, c in ipairs(TRADE_COIN) do
                local box = _G["SendMailMoney" .. c[1]]
                if box and box:IsVisible() then local v = box:GetText() or ""; at({ mailBox = box, name = c[2] .. " to send: " .. (v ~= "" and v or "0") }, box) end
            end
            for i = 1, (ATTACHMENTS_MAX_SEND or 12) do
                local b = _G["SendMailAttachment" .. i]
                if b and b:IsVisible() then
                    local n = mailItem(i)
                    if n then at({ mailItem = i, name = "attached: " .. n }, b) else at({ empty = true, name = "attachment " .. i .. ": empty" }, b) end
                end
            end
        -- v95 (2026-11-09, user: "I need to be able to GET THAT (like buy that) from the mailbox TO my bags"; said once: "yep")
        elseif isUp("OpenMailFrame") and InboxFrame and InboxFrame.openMailID then   -- an open mail: its items and money
            local idx = InboxFrame.openMailID
            local _, _, sender, subject, money = GetInboxHeaderInfo(idx)
            local h = at({ inHead = idx, name = "mail from " .. tostring(sender or "?") .. ": " .. tostring(subject or "") }, OpenMailFrame); h.y = h.y + 100; h.x = h.x + 1
            for a = 1, (ATTACHMENTS_MAX_RECEIVE or 16) do
                local b = _G["OpenMailAttachmentButton" .. a]
                if b and b:IsVisible() then
                    local r = { GetInboxItem(idx, a) }
                    if r[1] then
                        local count = (type(r[5]) == "number") and r[4] or r[3]   -- v99: this game gives name, itemID, texture, count, quality (r[5] a number); the old one name, texture, count, quality, canUse (2026-11-09: the texture 133910 was read as the count)
                        at({ inIdx = idx, inAtt = a, mailTake = true, name = "attached: " .. r[1] .. (((tonumber(count) or 1) > 1) and (" x" .. count) or "") }, b)
                    end
                end
            end
            local mb = _G.OpenMailMoneyButton
            if mb and mb:IsVisible() and (tonumber(money) or 0) > 0 then at({ inIdx = idx, inMoney = money, mailTake = true, name = "money: " .. tostring(coins(money)) }, mb) end
            local cb = _G.OpenMailCancelButton or _G.OpenMailFrameCloseButton
            if cb and cb:IsVisible() then at({ mailClose = true, name = "close this mail" }, cb) end
        elseif isUp("InboxFrame") then   -- the inbox page: one line per mail
            local per = INBOXITEMS_TO_DISPLAY or 7
            local page = InboxFrame.pageNum or 1
            for i = 1, per do
                local b = _G["MailItem" .. i .. "Button"]
                if b and b:IsVisible() then
                    local idx = (page - 1) * per + i
                    local _, _, sender, subject = GetInboxHeaderInfo(idx)
                    if sender or subject then at({ inRow = idx, name = "mail from " .. tostring(sender or "?") .. ": " .. tostring(subject or "") }, b) end
                end
            end
            -- v174 (2026-11-18, user: "see if the MOVE can go down the that OPEN ALL button at the bottom in red"): the inbox's own Open All button, last
            local oa = _G.OpenAllMail or _G.OpenAllMailButton or (InboxFrame and InboxFrame.OpenAllMail)
            if not oa and InboxFrame then
                local want = OPEN_ALL_MAIL_BUTTON or "Open All"
                local function find(fr, depth)
                    if oa or depth > 3 then return end
                    for _, c in ipairs({ fr:GetChildren() }) do
                        if c.GetObjectType and c:GetObjectType() == "Button" and c.GetText and c:GetText() == want then oa = c return end
                        find(c, depth + 1)
                    end
                end
                find(InboxFrame, 0); if not oa and MailFrame then find(MailFrame, 0) end
            end
            -- v174 (user: Prev and Next too, "Yes, add them"): in the order on screen, Prev, Open All, Next; a page button only while it can be pressed
            local function pageBtn(fr, name) if fr and fr.IsVisible and fr:IsVisible() and (not fr.IsEnabled or fr:IsEnabled()) then at({ mailPage = true, name = name }, fr) end end
            pageBtn(_G.InboxPrevPageButton, "Prev page")
            if oa and oa.IsVisible and oa:IsVisible() then at({ mailOpenAll = true, name = tostring(oa.GetText and oa:GetText() or "Open All") }, oa) end
            pageBtn(_G.InboxNextPageButton, "Next page")
        end
        for i = 1, 2 do
            local tb = _G["MailFrameTab" .. i]
            if tb and tb:IsVisible() then at({ mailTab = true, name = tostring(tb.GetText and tb:GetText() or ("tab " .. i)) .. " tab" }, tb) end
        end
    end)
    return list
end
function TM.mailFirst(list)   -- the first mail of the inbox, else the Send Mail tab
    if TM.mailSendOpen() or isUp("OpenMailFrame") then return 1 end
    for k, e in ipairs(list) do if e.inRow then return k end end
    for k, e in ipairs(list) do if e.mailTab and e.fr == _G.MailFrameTab2 then return k end end
    return 1
end
-- v98 (2026-11-09, user: the game's list of "my alt characters ... would be a great option, since we have to use last names"): the names the game
-- itself suggests for the To box, read with GetAutoCompleteResults (read only). If it gives none, this account's characters on this realm.
function TM.mailNames()
    local out, seen, raw = {}, {}, 0
    local me = UnitName and UnitName("player")
    local function add(n)
        if type(n) == "string" and n ~= "" and n ~= me and not seen[n:lower()] and #out < 12 then seen[n:lower()] = true; out[#out + 1] = n end
    end
    pcall(function()
        local l = AUTOCOMPLETE_LIST and AUTOCOMPLETE_LIST.MAIL
        local inc = (l and l.include) or AUTOCOMPLETE_FLAG_ALL or 0xffffffff
        local exc = (l and l.exclude) or 0
        local r = { GetAutoCompleteResults("", 12, 0, true, inc, exc) }
        local list = (type(r[1]) == "table" and r[1].name == nil) and r[1] or r   -- one table of results, or several returns
        for _, x in ipairs(list) do raw = raw + 1; add(type(x) == "table" and x.name or x) end
    end)
    local fromGame = #out
    if #out == 0 then
        pcall(function()
            local seenN = {}
            for _, v in pairs(ZenVCIExportDB) do   -- v184 by the realm number in each character's ID; each name once
                if type(v) == "table" and type(v.name) == "string" and TM.sameRealm(v) and not seenN[v.name:lower()] then seenN[v.name:lower()] = true; add(v.name) end
            end
            table.sort(out)
        end)
    end
    return out
end

-- v143 the player's own characters on this realm (each one the helper has saved), and the friends from the Social tab, read live each time
-- v184 (2026-11-23): the realm NUMBER in a character's own ID ("Player-6794-0013609C" -> "6794"); the game hides the realm NAME from add-ons since 11-20
function TM.realmNo(guid) return type(guid) == "string" and guid:match("^Player%-(%d+)%-") or nil end
function TM.sameRealm(v)
    local mine = TM.realmNo(UnitGUID and UnitGUID("player"))
    local theirs = TM.realmNo(v.guid)
    if mine and theirs then return mine == theirs end
    local r = GetRealmName and GetRealmName() or ""
    return r ~= "" and v.realm == r   -- no ID to go by: the old way, only while the game still names the realm
end
function TM.myChars()
    local out, seen = {}, {}
    local me = UnitName and UnitName("player")
    pcall(function()
        for _, v in pairs(ZenVCIExportDB) do   -- v184 by the realm number in each character's ID
            if type(v) == "table" and type(v.name) == "string" and TM.sameRealm(v) and v.name ~= me and not seen[v.name:lower()] then seen[v.name:lower()] = true; out[#out + 1] = v.name end
        end
        table.sort(out)
    end)
    return out
end
function TM.friendNames()
    local out, seen = {}, {}
    local me = UnitName and UnitName("player")
    local function add(n) if type(n) == "string" and n ~= "" and n ~= me and not seen[n:lower()] then seen[n:lower()] = true; out[#out + 1] = n end end
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), characterFriends = "?", battleNet = {} }   -- v146 what the game gave back, for problems
    pcall(function()   -- character friends, online or not
        if C_FriendList and C_FriendList.GetNumFriends then
            rec.characterFriends = C_FriendList.GetNumFriends() or 0
            for i = 1, (C_FriendList.GetNumFriends() or 0) do local f = C_FriendList.GetFriendInfoByIndex(i); if f then add(f.name) end end
        else rec.characterFriends = "no C_FriendList" end
    end)
    pcall(function()   -- Battle.net friends: only while logged in to a character of this game (offline ones have no character name to mail)
        if BNGetNumFriends and C_BattleNet and C_BattleNet.GetFriendAccountInfo then
            for i = 1, (BNGetNumFriends() or 0) do
                local acc = C_BattleNet.GetFriendAccountInfo(i)
                local g = acc and acc.gameAccountInfo
                local same = g and ((g.wowProjectID and WOW_PROJECT_ID and g.wowProjectID == WOW_PROJECT_ID) or (not g.wowProjectID and g.clientProgram == (BNET_CLIENT_WOW or "WoW")))
                -- v147 every name the entry carries, and the names of each of its game accounts (an offline one may still remember its character)
                local acctNames = {}
                pcall(function()
                    local n = C_BattleNet.GetFriendNumGameAccounts and C_BattleNet.GetFriendNumGameAccounts(i) or 0
                    for j = 1, n do
                        local ga = C_BattleNet.GetFriendGameAccountInfo and C_BattleNet.GetFriendGameAccountInfo(i, j)
                        if ga then acctNames[#acctNames + 1] = tostring(ga.characterName) .. "/" .. tostring(ga.realmName) .. "/" .. tostring(ga.wowProjectID) .. "/" .. tostring(ga.isOnline) end
                    end
                end)
                local function plain(v) return type(v) == "string" and v ~= "" and not v:find("|K", 1, true) and not v:find("#", 1, true) and v or nil end
                rec.battleNet[#rec.battleNet + 1] = "online=" .. tostring(g and g.isOnline) .. " sameGame=" .. tostring(same) .. " character=" .. tostring(g and g.characterName) .. " project=" .. tostring(g and g.wowProjectID) .. "/" .. tostring(WOW_PROJECT_ID) .. " client=" .. tostring(g and g.clientProgram)
                    .. " accountName=" .. tostring(acc and acc.accountName) .. " battleTag=" .. tostring(acc and acc.battleTag) .. " note=" .. tostring(acc and acc.note)
                    .. " favorite=" .. tostring(acc and acc.isFavorite) .. " gameAccounts=" .. table.concat(acctNames, ";")
                if g and g.isOnline and same and g.characterName and g.characterName ~= "" then
                    local r = g.realmName
                    add((r and r ~= "" and GetRealmName and r ~= GetRealmName()) and (g.characterName .. "-" .. r:gsub("%s", "")) or g.characterName)
                elseif acc and not (g and g.isOnline) then
                    -- v147 offline: the character name the entry still carries, else its account name when that is a plain name (never a BattleTag or a protected Real ID name)
                    local nm = plain(g and g.characterName)
                    pcall(function()
                        local n = C_BattleNet.GetFriendNumGameAccounts and C_BattleNet.GetFriendNumGameAccounts(i) or 0
                        for j = 1, n do if not nm then local ga = C_BattleNet.GetFriendGameAccountInfo(i, j); nm = ga and plain(ga.characterName) end end
                    end)
                    nm = nm or plain(acc.accountName)
                    if nm then add(nm .. " (offline)") end
                end
            end
        end
    end)
    table.sort(out)
    rec.listed = #out
    ZenVCIExportDB._mailFriends = rec
    return out
end
-- v148 the names the player saved (per realm), and the To list's first rows: a "Save <name>" line while the To box holds a name not saved yet
function TM.savedNames()
    ZenVCIExportDB._savedNames = ZenVCIExportDB._savedNames or {}
    -- v184 filed under the realm number in the character's ID; names saved under the old realm name are carried over once (nothing deleted)
    local no = TM.realmNo(UnitGUID and UnitGUID("player"))
    local realm = no and ("realm " .. no) or (((GetRealmName and GetRealmName()) or "") ~= "" and GetRealmName() or "?")
    local sn = ZenVCIExportDB._savedNames
    if not sn[realm] and no then
        local t = {}
        for _, v in pairs(ZenVCIExportDB) do
            if type(v) == "table" and v.realm and v.realm ~= "" and TM.realmNo(v.guid) == no and type(sn[v.realm]) == "table" then
                for _, n in ipairs(sn[v.realm]) do local dup = false; for _, m in ipairs(t) do if m == n then dup = true end end; if not dup then t[#t + 1] = n end end
            end
        end
        if type(sn[""]) == "table" then for _, n in ipairs(sn[""]) do local dup = false; for _, m in ipairs(t) do if m == n then dup = true end end; if not dup then t[#t + 1] = n end end end
        sn[realm] = t
    end
    sn[realm] = sn[realm] or {}
    return sn[realm]
end
function TM.mailChoiceRows(box)
    local rows = { { "Type a name" }, { "Your characters" }, { "Saved names" } }
    local cur = box and box.GetText and box:GetText() or ""
    cur = cur:gsub("^%s+", ""):gsub("%s+$", "")
    if cur ~= "" and TM.typedName and TM.typedName:lower() == cur:lower() then   -- v148 (user): only a name that was TYPED is offered for saving
        local have = false
        for _, n in ipairs(TM.savedNames()) do if n:lower() == cur:lower() then have = true end end
        if not have then rows[#rows + 1] = { "Save and select " .. cur }; rows[#rows + 1] = { "Save " .. cur } end   -- v148 (user: "add another option save and select")
    end
    rows[#rows + 1] = { "Back" }
    return rows
end

-- v100 (2026-11-09, user: the bank "more like tabs, much like the AH ... MOVE DOWN that tab list ... from there it is just MOVE THAT from one spot to
-- another"). START MOVE at the bank outlines its slots and its tabs. Each item slot of the open bank window is found by what it is (a button that
-- knows its bag and slot), and each tab by its name, so the outline follows whatever the game draws. Read only: "select" on a tab is the game's own
-- click on it (see aimKey); "move that" picks up and puts down (PickupContainerItem, as the bags' destroy already does).
function TM.bankOpen() return isUp("BankFrame") end
function TM.bankSlots()
    local list = {}
    if not TM.bankOpen() then return list end
    pcall(function()
        local seen = {}
        local function scan(fr, depth)
            if depth > 8 then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                if c.IsVisible and c:IsVisible() and not seen[c] then
                    seen[c] = true
                    -- v101 (2026-11-09 20:11 bank test: the outline found nothing): this game's bank slots (unnamed buttons inside BankPanel) give their
                    -- place as GetBankTabID / GetContainerSlotID, not GetBagID / GetID like bag slots. A tab button carries its tab data.
                    local td
                    pcall(function() td = c.tabData or (c.GetTabData and c:GetTabData()) end)
                    local bag, slot
                    if not td then
                        pcall(function()
                            bag = (c.GetBankTabID and c:GetBankTabID()) or (c.GetBagID and c:GetBagID())
                            slot = (c.GetContainerSlotID and c:GetContainerSlotID()) or (c.GetID and c:GetID())
                        end)
                    end
                    local dn = (c.GetDebugName and c:GetDebugName()) or (c.GetName and c:GetName()) or ""
                    if bag ~= nil and slot and slot > 0 and c.GetLeft and c:GetLeft() then
                        local name = "empty"
                        local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
                        if info and info.itemID then
                            name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(info.itemID)) or (info.hyperlink and info.hyperlink:match("%[(.-)%]")) or "an item"
                            if (info.stackCount or 1) > 1 then name = name .. " x" .. info.stackCount end
                        end
                        list[#list + 1] = { fr = c, bag = bag, slot = slot, name = name, x = c:GetLeft(), y = c:GetTop() or 0 }
                    elseif (td or dn:find("Tab")) and c.GetObjectType and (c:GetObjectType() == "Button" or c:GetObjectType() == "CheckButton") and c.GetLeft and c:GetLeft() then
                        local tn = (type(td) == "table" and td.name) or (c.GetText and c:GetText()) or ""
                        if tn == "" then tn = "tab" end
                        list[#list + 1] = { fr = c, bankTab = true, name = tostring(tn) .. " (tab: say {Select:select} to open it)", x = c:GetLeft(), y = c:GetTop() or 0 }
                    elseif c.GetObjectType and (c:GetObjectType() == "Button" or c:GetObjectType() == "CheckButton") and c.GetLeft and c:GetLeft()
                        and not dn:find("CopperButton") and not dn:find("SilverButton") and not dn:find("GoldButton") then
                        -- v102 (2026-11-09, user: "there IS a purchase ... I need to be able to get to it"; "the TAB on the right ... I need to be able to"):
                        -- every other button of the bank window (Purchase, the bag slots, a tab on the side, sort, close) is a stop too; select is the
                        -- game's own click on it (the game asks its own question before buying). Its words: its text, else the last part of its name.
                        local tx = c.GetText and c:GetText()
                        local nm = (type(tx) == "string" and tx:find("%a")) and tx or (dn:match("([%a]+)$") or "")
                        if nm:match("^%x+$") then nm = "" end
                        nm = nm:gsub("(%l)(%u)", "%1 %2")
                        if nm == "" then nm = "button" end
                        local bf = BankFrame.GetRight and BankFrame:GetRight()
                        if bf and c:GetLeft() >= bf - 4 then nm = nm .. " (tab on the side)" end
                        if c.IsEnabled and not c:IsEnabled() then nm = nm .. " (not available now)" end
                        list[#list + 1] = { fr = c, bankBtn = true, name = nm .. ": say {Select:select} to press it", x = c:GetLeft(), y = c:GetTop() or 0 }
                    else
                        scan(c, depth + 1)
                    end
                end
            end
        end
        scan(BankFrame, 0)
        table.sort(list, function(a, b) if math.abs(a.y - b.y) > 6 then return a.y > b.y end return a.x < b.x end)
    end)
    return list
end
-- v104 (2026-11-09, user, agreed order: the bank, then the guild bank, "guild banks work in similar ways"). START MOVE at the guild bank outlines the
-- slots of the tab on show, its tabs and its other buttons (Deposit, Withdraw ...). A slot is a button inside a Column of GuildBankFrame; its slot
-- number is its ID and its tab the one on show. Read only: select is the game's own click on a tab or button; "move that" picks up and puts down
-- (PickupGuildBankItem for a guild slot, like the bank). The guild's own rules (what you may take out) are the game's.
function TM.gbankOpen() return isUp("GuildBankFrame") end
function TM.gbankSlots()
    local list = {}
    if not TM.gbankOpen() then return list end
    pcall(function()
        local tab = GetCurrentGuildBankTab and GetCurrentGuildBankTab() or 1
        local seen = {}
        local function scan(fr, depth, inColumn)
            if depth > 8 then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                if c.IsVisible and c:IsVisible() and not seen[c] then
                    seen[c] = true
                    local dn = (c.GetDebugName and c:GetDebugName()) or (c.GetName and c:GetName()) or ""
                    local ot = c.GetObjectType and c:GetObjectType()
                    local isBtn = ot == "Button" or ot == "CheckButton" or ot == "ItemButton"
                    local col = inColumn or dn:find("Column") ~= nil
                    if isBtn and col and c.GetID and c:GetID() > 0 and c.GetLeft and c:GetLeft() then
                        local slot = c:GetID()
                        local name = "empty"
                        local link = GetGuildBankItemLink and GetGuildBankItemLink(tab, slot)
                        if link then
                            name = link:match("%[(.-)%]") or "an item"
                            local _, count = GetGuildBankItemInfo(tab, slot)
                            if (tonumber(count) or 1) > 1 then name = name .. " x" .. count end
                        end
                        list[#list + 1] = { fr = c, gtab = tab, gslot = slot, name = name, x = c:GetLeft(), y = c:GetTop() or 0 }
                    elseif isBtn and c.GetLeft and c:GetLeft() and not dn:find("CopperButton") and not dn:find("SilverButton") and not dn:find("GoldButton") then
                        local tx = c.GetText and c:GetText()
                        local nm = (type(tx) == "string" and tx:find("%a")) and tx or (dn:match("([%a]+)$") or "")
                        if nm:match("^%x+$") then nm = "" end
                        nm = nm:gsub("(%l)(%u)", "%1 %2")
                        if nm == "" then nm = "button" end
                        if dn:find("Tab") then nm = nm .. " (tab)" end
                        if c.IsEnabled and not c:IsEnabled() then nm = nm .. " (not available now)" end
                        list[#list + 1] = { fr = c, bankBtn = true, name = nm .. ": say {Select:select} to press it", x = c:GetLeft(), y = c:GetTop() or 0 }
                    else
                        scan(c, depth + 1, col)
                    end
                end
            end
        end
        scan(GuildBankFrame, 0, false)
        table.sort(list, function(a, b) if math.abs(a.y - b.y) > 6 then return a.y > b.y end return a.x < b.x end)
        local n = 0
        for _, e in ipairs(list) do if e.gslot then n = n + 1 end end
        ZenVCIExportDB._gbankFound = date("%H:%M:%S") .. " tab " .. tostring(tab) .. ": " .. n .. " slots, " .. (#list - n) .. " buttons"
        local nowT = GetTime and GetTime() or 0
        if n == 0 or nowT - (TM.gbankSurveyT or -999) > 60 then   -- READ ONLY: what the guild bank window is made of, once a minute
            TM.gbankSurveyT = nowT
            local names = {}
            local function look(fr, depth)
                if depth > 5 or #names > 250 then return end
                for _, c in ipairs({ fr:GetChildren() }) do
                    local tx = c.GetText and c:GetText()
                    names[#names + 1] = string.rep(" ", depth) .. tostring((c.GetDebugName and c:GetDebugName()) or "?") .. " " .. tostring(c.GetObjectType and c:GetObjectType())
                        .. (c:IsVisible() and "" or " (hidden)") .. " id " .. tostring(c.GetID and c:GetID())
                        .. (type(tx) == "string" and tx ~= "" and (" '" .. tx .. "'") or "")
                    look(c, depth + 1)
                end
            end
            look(GuildBankFrame, 0)
            ZenVCIExportDB._gbankSurvey = { at = date("%Y-%m-%d %H:%M:%S"), parts = names }
        end
    end)
    return list
end
-- v106 (2026-11-09, user: "choosing a quest reward" ... "when there is no selection ... SELECT works just fine"): ONLY when the reward window offers a
-- choice (more than one reward to choose from). START MOVE outlines the rewards you can choose; the tooltip box shows each with your equipped item
-- beside it; select is the game's own click on it (the game marks it as your choice); "complete" then hands the quest in with that reward.
function TM.qrewardOpen()   -- v132: Forever's reward panel was never found (no record in the saved data); any shown quest window with a reward to choose
    return ((GetNumQuestChoices and GetNumQuestChoices() or 0) > 0) and (isUp("QuestFrameRewardPanel") or isUp("QuestFrame")) end
function TM.qrewardSlots()
    local list = {}
    if not TM.qrewardOpen() then return list end
    pcall(function()
        local chosen = QuestInfoFrame and QuestInfoFrame.itemChoice or 0
        local seen = {}
        local function scan(fr, depth)
            if depth > 6 then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                if c.IsVisible and c:IsVisible() and not seen[c] then
                    seen[c] = true
                    if c.type == "choice" and c.GetID and c:GetID() > 0 and c.GetLeft and c:GetLeft() then
                        local i = c:GetID()
                        local name, _, count = GetQuestItemInfo("choice", i)
                        local nm = tostring(name or "a reward") .. (((tonumber(count) or 1) > 1) and (" x" .. count) or "")
                        if chosen == i then nm = nm .. " (chosen: say {Complete (short):complete} to hand in)" end
                        list[#list + 1] = { fr = c, qchoice = i, name = nm, x = c:GetLeft(), y = c:GetTop() or 0 }
                    else
                        scan(c, depth + 1)
                    end
                end
            end
        end
        scan(QuestFrameRewardPanel, 0)
        if #list == 0 and QuestInfoRewardsFrame then scan(QuestInfoRewardsFrame, 0) end
        if #list == 0 and QuestFrame then scan(QuestFrame, 0) end   -- v132
        table.sort(list, function(a, b) if math.abs(a.y - b.y) > 6 then return a.y > b.y end return a.x < b.x end)
        ZenVCIExportDB._qrewardFound = date("%H:%M:%S") .. " " .. #list .. " of " .. tostring(GetNumQuestChoices()) .. " choices, chosen " .. tostring(chosen)
    end)
    return list
end
function TM.mailTip(t, e)
    if e.empty and TM.mailSendOpen() and tostring(e.name):find("^attachment") then   -- v149 an empty attachment slot: how to fill it
        t:SetText(tostring(e.name), 1, 1, 1)
        t:AddLine("To put an item in the letter: say {Move My Box:move my box}, move to the item in your bags, then say {Move That:move that} twice", 1, 0.74, 0.85, true)
        return true
    end
    if e.empty then t:Hide() return false end
    if e.mailItem then t:SetSendMailItem(e.mailItem) return true end
    if e.inAtt then t:SetInboxItem(e.inIdx, e.inAtt); t:AddLine("Say {Get That:get that} to take it", 1, 0.74, 0.85) return true end
    if e.inRow or e.inHead then
        local idx = e.inRow or e.inHead
        local _, _, sender, subject, money, cod, days, items = GetInboxHeaderInfo(idx)
        t:SetText(tostring(subject or ""), 1, 1, 1, 1, true)   -- v172 (2026-11-18 _tipLook: "bad argument #6 to SetText"): alpha 1, then wrap
        t:AddLine("From: " .. tostring(sender or "?"), 1, 1, 1)
        if coins(money) then t:AddLine("Money: " .. coins(money), 1, 0.82, 0) end
        if coins(cod) then t:AddLine("Cash on delivery: " .. coins(cod), 1, 0.3, 0.3) end
        if (tonumber(items) or 0) > 0 then t:AddLine("Items: " .. items, 1, 1, 1) end
        if tonumber(days) then t:AddLine("Days left: " .. math.floor(tonumber(days)), 0.18, 0.9, 0.84) end
        if e.inHead then
            -- v173 (2026-11-18, user: "the hint after select mail needs to be to MOVE DOWN which I had to do to actually get to the item, in this case the coins")
            if (tonumber(money) or 0) > 0 or (tonumber(items) or 0) > 0 then t:AddLine("Say {Move Down:move down} to reach the money and items", 1, 0.74, 0.85, true) end
            t:AddLine("Say read text to hear it", 1, 0.74, 0.85, true)   -- v174 (user's word; also "read quest")
            local body = GetInboxText and GetInboxText(idx)
            if body and body ~= "" then t:AddLine(" "); t:AddLine(body, 1, 1, 1, true) end
        else t:AddLine("Say {Select:select} to open it", 1, 0.74, 0.85) end
        return true
    end
    if e.inMoney then t:SetText(tostring(e.name), 1, 0.82, 0); t:AddLine("Say {Select:select} or {Get That:get that} to take it", 1, 0.74, 0.85) return true end
    if e.mailClose then t:SetText("Close this mail", 1, 1, 1); t:AddLine("Say {Select:select} to close it", 1, 0.74, 0.85) return true end
    if e.mailPage then t:SetText(tostring(e.name), 1, 1, 1); t:AddLine("Say {Select:select} to turn the page", 1, 0.74, 0.85) return true end   -- v174
    if e.mailOpenAll then t:SetText(tostring(e.name), 1, 1, 1); t:AddLine("Say {Select:select} to take the money and items from all your letters", 1, 0.74, 0.85, true) return true end   -- v174
    if e.mailHead then
        t:SetText("Send mail", 1, 1, 1)
        for _, l in ipairs(mailTermLines()) do t:AddLine(l, 1, 1, 1, true) end
        t:AddLine("Say {Send Mail:send mail} twice to send it. {Escape:escape} closes the mailbox.", 1, 0.74, 0.85, true)
    elseif e.mailBox then
        t:SetText(tostring(e.name), 1, 1, 1, 1, true)   -- v172 (2026-11-18 _tipLook: "bad argument #6 to SetText"): alpha 1, then wrap
        if e.mailBox == _G.SendMailNameEditBox then   -- v98
            t:AddLine("Say {Select:select}, then choose: Type a name, Your characters or Saved names", 1, 0.74, 0.85)   -- v143 (v148 saved names)
        else
            t:AddLine("Say {Select:select} to open the keypad", 1, 0.74, 0.85)
        end
    elseif e.mailTab then
        t:SetText(tostring(e.name), 1, 1, 1)
        t:AddLine("Say {Select:select} to open it", 1, 0.74, 0.85)
    else
        t:SetText(tostring(e.name), 1, 1, 1)
    end
    return true
end
end

-- v124 the map and its quest log, as outline lists
do
function QG.mapOpen() return isUp("WorldMapFrame") end
function QG.qlogOpen() return isUp("WorldMapFrame") and isUp("QuestScrollFrame") end
local function qTitle(qid, fallback)
    local t = qid and C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(qid)
    return t or fallback or ("quest " .. tostring(qid))
end
-- the quest lines in the quest log side, top to bottom (zone headers are left out: they have no quest)
function QG.qlogLines()
    local list = {}
    pcall(function()
        local c = QuestScrollFrame and QuestScrollFrame.Contents
        if not c then return end
        local function scan(fr, depth)
            if depth > 3 then return end
            for _, ch in ipairs({ fr:GetChildren() }) do
                if ch.IsVisible and ch:IsVisible() then
                    local qid = ch.questID
                    local hinfo = (not qid) and ch.questLogIndex and C_QuestLog and C_QuestLog.GetInfo and C_QuestLog.GetInfo(ch.questLogIndex)
                    if type(qid) == "number" and qid > 0 then
                        local txt = ch.GetText and ch:GetText()
                        if (not txt or txt == "") and ch.Text and ch.Text.GetText then txt = ch.Text:GetText() end
                        list[#list + 1] = { fr = ch, questID = qid, name = qTitle(qid, txt) }
                    elseif hinfo and hinfo.isHeader then   -- v127 a zone line: in the list too, with the game's own + (closed) or - (open)
                        list[#list + 1] = { fr = ch, header = true, closed = hinfo.isCollapsed and true or false, name = tostring(hinfo.title) .. (hinfo.isCollapsed and " +" or " -") }
                    else scan(ch, depth + 1) end
                end
            end
        end
        scan(c, 0)
        table.sort(list, function(a, b) return (a.fr:GetTop() or 0) > (b.fr:GetTop() or 0) end)
    end)
    return list
end
-- the quest markers on the map side, as a list by name (like the flight master)
function QG.mapPins()
    local list = {}
    pcall(function()
        local m = _G.WorldMapFrame
        if not (m and m.EnumeratePinsByTemplate) then return end
        for pin in m:EnumeratePinsByTemplate("QuestPinTemplate") do
            if pin.IsVisible and pin:IsVisible() then
                list[#list + 1] = { fr = pin, questID = pin.questID, name = qTitle(pin.questID, "quest marker"), x = pin:GetLeft() or 0, y = pin:GetTop() or 0 }
            end
        end
        table.sort(list, function(a, b) return tostring(a.name) < tostring(b.name) end)   -- user: "the map should work like the flight master": a list, by name
    end)
    return list
end
-- keeps the outlined quest inside the quest log's window (the list is taller than its window)
function QG.qlogShow(e)
    pcall(function()
        local sf = QuestScrollFrame
        local c = sf and sf.Contents
        if not (c and e and e.fr and sf.GetVerticalScroll and sf.SetVerticalScroll) then return end
        local top = (c:GetTop() or 0) - (e.fr:GetTop() or 0)
        local h = e.fr:GetHeight() or 16
        local view = sf:GetHeight() or 0
        local cur = sf:GetVerticalScroll() or 0
        local range = sf.GetVerticalScrollRange and sf:GetVerticalScrollRange() or 0
        local want = cur
        if top < cur then want = top elseif top + h > cur + view then want = top + h - view end
        want = math.max(0, math.min(range, want))
        if math.abs(want - cur) > 0.5 then sf:SetVerticalScroll(want) end
    end)
end
end

-- v231 (user: "I'd like to see the text being listed in the tooltip ... good contrast and bigger text so I could see it before sending"):
-- while dictating into a mail or Auction House box, the tooltip box shows what is in that box, and follows it as words are typed
function TM.dictFill(t)
    local txt = pad.dictBox and pad.dictBox.GetText and pad.dictBox:GetText() or ""
    -- v255 (user: "it needs to start BOX BIG and player can go smaller"): every dictation starts at the big size; "box average" / "box small" while dictating change it for
    -- this dictation only (and are not typed into the box)
    if not t.zvDict then ZenVCIExportDB._dictScale = 2 end
    local ds = tonumber(ZenVCIExportDB._dictScale) or 2
    t:SetScale(ds); t:ClearAllPoints(); t:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 140 / ds); t:SetClampedToScreen(true)
    t:SetText(QG.tr("Dictating"), 1, 0.82, 0)
    t:AddLine(txt ~= "" and txt or QG.tr("(nothing yet)"), 1, 1, 1, true)
    local english = not QG.lang()   -- VCFI: erase word, clear, "dictation stop" and the spoken punctuation are English words only
    t:AddLine(QG.say(QG.tr("Say {Dictation Send:send} or {Keypad Enter:enter} when it is right, or {Dictation Cancel:cancel} to throw it away")), 1, 0.74, 0.85, true)
    -- v255 (user: "hints for how to backspace or clear needs to be here ... this is for the AH too")
    -- VCFI: these hints are translated with the words each language really uses (see DictationWords.cs)
    t:AddLine(QG.say(QG.tr("To take back the last word say erase word. To take back the last thing you said, erase. To empty the box say clear")), 1, 0.74, 0.85, true)
    t:AddLine(QG.say(QG.tr("For punctuation say period, comma, question mark, exclamation point, colon, or open quote and close quote")), 1, 0.74, 0.85, true)
    t:AddLine(QG.say(QG.tr("To change this box say {Tooltip Large:box big}, {Tooltip Normal:box average} or {Tooltip Small:box small}")), 1, 0.74, 0.85, true)
    -- v231 (user: "if dictation, then it is fine to have it in front"): in front of the game's own boxes while dictating, back afterwards
    if not t.zvLevel0 then t.zvLevel0, t.zvStrata0 = t:GetFrameLevel(), t:GetFrameStrata() end
    t:SetFrameStrata("TOOLTIP")
    t:SetFrameLevel(math.max(t.zvLevel0, ((GameTooltip and GameTooltip:GetFrameLevel()) or 0)) + 50)
    t.zvDict = true
    pad.dictLast = txt
end
-- v344 (user, 2026-12-21: "MAKE SURE IT IS TRUE FOR EVERY USE"): "send" and "enter" press Enter, and the game does its own thing with it in each box (a mail's To goes
-- on to the subject, the Auction House searches). Whatever that is, after Enter in the box being dictated into, no box keeps the keyboard, so voice commands work.
-- A letter's text (many lines) is not hooked: Enter must stay a new line there when you type by hand; the watcher takes that line off after dictation.
function TM.dictHook(box)
    TM.dictHooked = TM.dictHooked or setmetatable({}, { __mode = "k" })
    if TM.dictHooked[box] or not box.HookScript or (box.IsMultiLine and box:IsMultiLine()) then return end
    TM.dictHooked[box] = true
    box:HookScript("OnEnterPressed", function(self)
        if pad.dictBox ~= self then return end   -- typed by hand: the game's own way, untouched
        C_Timer.After(0, function() pcall(function() local f = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus(); if f and f.ClearFocus then f:ClearFocus() end end) end)
    end)
end
function TM.dictRefresh()
    pcall(function()
        local t = tip()
        if not (pad.dictBox and t.zvDict and t:IsShown()) then return end
        -- v254 (user: "it just needs to be the same size as the other tooltips we use ... box big, box average and box small"): the same size and place as every
        -- other tooltip box, set again on every refresh
        t:SetOwner(UIParent, "ANCHOR_NONE")
        t:ClearLines(); TM.dictFill(t); t:Show()
    end)
end
-- v252 (user 2026-11-30, voiced: "I don't get to see what it is I'm typing as I type it in ... dictation needs to show somewhere"): the log showed the words reaching the
-- box but the tooltip staying on "(nothing yet)" until dictation stopped. The box's text is now watched four times a second on its own, and what the tooltip showed is
-- written to ZenVCIExportDB._dictShow so the next look at the file says what happened
do
    local f, acc = CreateFrame("Frame"), 0
    f:SetScript("OnUpdate", function(_, el)
        acc = acc + (el or 0); if acc < 0.25 then return end; acc = 0
        pcall(function()
            if not pad.dictBox then return end
            local t = tip()
            local txt = pad.dictBox:GetText() or ""
            if t.zvDict and txt ~= pad.dictLast then
                if not t:IsShown() then t:Show() end
                TM.dictRefresh()
                if type(ZenVCIExportDB) == "table" then ZenVCIExportDB._dictShow = { at = date("%H:%M:%S"), text = txt, shown = t:IsShown() and true or false, scale = t:GetScale(), tipScale = ZenVCIExportDB._tipScale, effective = t:GetEffectiveScale(), strata = t:GetFrameStrata() } end
            end
        end)
    end)
end
-- v233 (user: "saying select doesn't collect it"): taking the outlined mail item or money, for "get that" and for "select"
function TM.takeOutlined()
            local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
            pcall(function()
                local e = mark.kind == "mail" and TM.mailOpen() and TM.mailSlots()[mark.i]
                if not (e and e.mailTake) then
                    say1("open a mail first: say {Start Move:start move} at the mailbox, move to a mail and say {Select:select}, move to an item or the money, then say {Get That:get that}")
                    rec.acted = "nothing outlined" return
                end
                local cod = tonumber((select(6, GetInboxHeaderInfo(e.inIdx)))) or 0
                if cod > 0 then
                    say1("this mail is cash on delivery (" .. tostring(cod) .. " copper" .. "): not taken by voice")
                    rec.acted = "cash on delivery: not taken" return
                end
                if e.inAtt then
                    TakeInboxItem(e.inIdx, e.inAtt)
                    say1("taking " .. (tostring(e.name):gsub("^attached: ", "")))
                    rec.acted = "TakeInboxItem " .. e.inIdx .. " " .. e.inAtt .. " " .. tostring(e.name)
                elseif e.inMoney then
                    TakeInboxMoney(e.inIdx)
                    say1("taking the money")
                    rec.acted = "TakeInboxMoney " .. e.inIdx
                end
            end)
end
local function lightUp(list)
    disarm()   -- moving to another item cancels a waiting use or destroy
    local e = list[mark.i]
    if e then
        if e.prof and e.node then e.fr = QG.profFrame(e) end   -- v130 a recipe or section line: scrolled into view, then outlined
        -- v160 (2026-11-17, user: "Yes, build it"): the game's middle panel follows the outline: its recipe list selects the outlined recipe (out of combat)
        if e.prof and e.node and e.info and not e.header and not InCombatLockdown() then
            local how = "nothing"
            pcall(function()
                local pf = _G.ProfessionsFrame
                local cp = pf and pf.CraftingPage
                local rl = cp and cp.RecipeList
                if rl and rl.SelectRecipe then rl:SelectRecipe(e.info, false); how = "RecipeList:SelectRecipe"
                elseif rl and rl.selectionBehavior and rl.selectionBehavior.SelectElementData then rl.selectionBehavior:SelectElementData(e.node); how = "selectionBehavior"
                elseif cp and cp.SelectRecipe then cp:SelectRecipe(e.info); how = "CraftingPage:SelectRecipe" end
            end)
            pcall(function()
                local shown = C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo and ProfessionsFrame.CraftingPage.SchematicForm and ProfessionsFrame.CraftingPage.SchematicForm.GetRecipeInfo
                    and ProfessionsFrame.CraftingPage.SchematicForm:GetRecipeInfo()
                ZenVCIExportDB._recipeFollow = date("%H:%M:%S") .. " " .. tostring(e.name) .. " (" .. tostring(e.recipeID) .. ") by " .. how .. "; the panel shows " .. tostring(shown and shown.name)
            end)
        end
        if e.trainer then
            if not e.header and SelectTrainerService then pcall(SelectTrainerService, e.trainer) end   -- v136 the game's own highlight and details show this line too
            QG.trainerShow(e.trainer); e.fr = QG.trainerFrameFor(e.plain) or e.fr   -- v131 a trainer line further down: scrolled to, then found
            if C_Timer and C_Timer.After and not e.header then local plain = e.plain; C_Timer.After(0.15, function() pcall(function()
                if mark.kind == "trainer" and QG.trainerOpen() then local f = QG.trainerFrameFor(plain); if f then markerOn(f) end end
            end) end) end
        end
        if e.fr then markerOn(e.fr) elseif markFrame then markFrame:Hide() end   -- v88: a flight point may have no button
        if (mark.kind == "prof" or mark.kind == "proftab" or mark.kind == "profbook") and e.fr then pcall(function()   -- v130 select = the game's own click on it (v132 the overview too)
            if e.unlearn then QG.profSel = nil; aimKey("/click zenvciselect")   -- v133 select never unlearns
            elseif e.tab then QG.profSel = nil; aimKey("/click zenvciselect")   -- v158 a tab answers no click: select runs the helper's own select (selectStep)
            else QG.profSel = e.fr; aimKey("/click zenvciselect", "ZenVCIProfSelect", e.fr) end
            if mark.kind == "proftab" then   -- v154 READ ONLY record of the tabs, and of each select press on one
                QG.profTabLook("tabs")
                local sc = _G.ZenVCIProfSelect
                if sc and not sc.zvLook then sc.zvLook = true; sc:HookScript("OnClick", function() if mark.kind == "proftab" then QG.profTabLook("press") end end) end
            end
        end) end
        if (mark.kind == "qlog" or mark.kind == "qmap" or mark.kind == "qmenu" or mark.kind == "popup" or mark.kind == "roll" or mark.kind == "qdetail") and e.fr then pcall(function()   -- v124 (v142 the quest menu too)
            if mark.kind == "qlog" then QG.qlogShow(e) end
            QG.mapSel = e.fr; aimKey("/click zenvciselect", "ZenVCIMapSelect", e.fr)
        end) end
        say1(mark.i .. " of " .. #list .. ": " .. tostring(e.name))
        if mark.kind == "taxi" then pcall(function()   -- v88, v90
            -- v90 (2026-11-09, user: "Flight master works, but I would like a CONFIRM on yes"): only "take off" flies, and VCFI asks yes or no
            -- before it presses; select and accept no longer fly
            if e.fr then taxiAimFr = e.fr; aimKey("/click zenvcitakeoff", "ZenVCITaxiGo", e.fr)
            else say1("this flight point has no button to press on this map") end
        end) end
        if mark.kind == "ah" then pcall(function()   -- v83
            if e.noClick then aimKey("/click zenvciselect"); ahSelTarget = nil; say1(e.edit and "say {Select:select} to open the keypad for this box" or e.hint or "to buy, say {Buy:buy}")   -- v84, v91, v94 (v219 own hint)
            else ahSelTarget = e.fr; aimKey("/click zenvciselect", "ZenVCIAHSelect", e.fr) end
            -- v85 (2026-11-09, user): "accept" works as select while the outline is in the Auction House
            if e.noClick then aimKey("/click questframeacceptbutton") else aimKey("/click questframeacceptbutton", "ZenVCIAHAccept", e.fr) end
            -- v85 the bottom / top row on screen: "move down" / "move up" press the list's own scroll arrow while it can still scroll
            if e.isLast and e.fwd and e.fwd.IsEnabled and e.fwd:IsEnabled() then aimKey("/click zenvcimovedown", "ZenVCIAHDown", e.fwd) else aimKey("/click zenvcimovedown") end
            if e.isFirst and e.back and e.back.IsEnabled and e.back:IsEnabled() then aimKey("/click zenvcimoveup", "ZenVCIAHUp", e.back) else aimKey("/click zenvcimoveup") end
            ahCurFr, ahCurName, ahCurFlags = e.fr, e.name, tostring(e.isFirst) .. tostring(e.isLast)
        end) end
        if mark.kind == "qreward" then pcall(function()   -- v106 select is the game's own click on the reward
            mailSelTarget = e.fr; aimKey("/click zenvciselect", "ZenVCIMailSelect", e.fr)
            -- v227 the aimed click alone did not choose the reward on Forever: once the select key has been pressed, the add-on clicks the outlined reward itself
            local sc = _G.ZenVCIMailSelect
            if sc and not sc.zvQrHook then sc.zvQrHook = true; sc:HookScript("PostClick", function()
                if C_Timer and C_Timer.After then C_Timer.After(0.15, function() pcall(function()
                    if mark.kind == "qreward" and TM.qrewardOpen() then
                        QG.rewardPick("select")
                        lightUp(TM.qrewardSlots())
                    end
                end) end) end
            end) end
        end) end
        if mark.kind == "bank" or mark.kind == "gbank" then pcall(function()   -- v100 a bank tab: select is the game's own click on it (v104 guild bank too)
            if e.bankTab or e.bankBtn then mailSelTarget = e.fr; aimKey("/click zenvciselect", "ZenVCIMailSelect", e.fr)
            elseif mailSelTarget then aimKey("/click zenvciselect"); mailSelTarget = nil end
        end) end
        if mark.kind == "tal" or mark.kind == "taltab" then pcall(function()   -- v179 a talents tab: select is the game's own click on it; a talent is read only
            if e.talTab then mailSelTarget = e.fr; aimKey("/click zenvciselect", "ZenVCIMailSelect", e.fr)
            elseif e.talNode or e.talApply then   -- v223 a talent (marks a point) or Apply Changes (learns them): the game's own click
                mailSelTarget = e.fr; QG.talSelFr = e.fr; aimKey("/click zenvciselect", "ZenVCITalSelect", e.fr)
                local sc = _G.ZenVCITalSelect
                if sc and not sc.zvTalHook then sc.zvTalHook = true; sc:HookScript("OnClick", function()
                    if C_Timer and C_Timer.After then C_Timer.After(0.2, function() pcall(function()
                        if mark.kind ~= "tal" or not QG.talOpen() then return end
                        local l2 = QG.talSlots()
                        for k, e2 in ipairs(l2) do
                            if e2.fr == QG.talSelFr then
                                mark.i = k; lightUp(l2)
                                local u = QG.talUnspent()
                                if e2.talApply then say1("applied" .. (u and (": " .. u .. " unspent talents left") or ""))
                                else say1(tostring(e2.name) .. ", not applied yet" .. (u and (", " .. u .. " unspent") or "") .. ". Move to Apply Changes and say {Select:select} to learn it") end
                                ZenVCIExportDB._talSpend = { at = date("%Y-%m-%d %H:%M:%S"), what = tostring(e2.name), unspent = u }
                                return
                            end
                        end
                    end) end) end
                end) end
            elseif mailSelTarget then aimKey("/click zenvciselect"); mailSelTarget = nil end
        end) end
        if mark.kind == "sbook" or mark.kind == "sbooktab" then pcall(function()   -- v178 a spellbook tab or page button: select is the game's own click on it
            if e.sbTab or e.sbPage then mailSelTarget = e.fr; aimKey("/click zenvciselect", "ZenVCIMailSelect", e.fr)
            elseif mailSelTarget then aimKey("/click zenvciselect"); mailSelTarget = nil end
        end) end
        if mark.kind == "char" then pcall(function()   -- v222 a tab in the column at the character window's right edge: select is the game's own click
            if e.charSide and not (e.fr.GetObjectType and (e.fr:GetObjectType() == "Button" or e.fr:GetObjectType() == "CheckButton")) then
                -- v225 a Frame tab (like the profession tabs): select runs the helper's own select, which presses it the tab's own way
                if QG.charSideAim then aimKey("/click zenvciselect"); QG.charSideAim = nil end
                QG.charSideFr = e.fr
            elseif e.charSide then
                aimKey("/click zenvciselect", "ZenVCICharSide", e.fr); QG.charSideAim = true; QG.charSideFr = e.fr
                -- after the click the panel changes and the gear slots leave the list: find the same tab again and keep the outline on it
                local sc = _G.ZenVCICharSide
                if sc and not sc.zvCharHook then sc.zvCharHook = true; sc:HookScript("OnClick", function()
                    if C_Timer and C_Timer.After then C_Timer.After(0.15, function() pcall(function()
                        if mark.kind ~= "char" or not QG.charOpen() then return end
                        local l2 = QG.charSlots()
                        for k, e2 in ipairs(l2) do if e2.fr == QG.charSideFr then mark.i = k; lightUp(l2) return end end
                    end) end) end
                end) end
            elseif QG.charSideAim then aimKey("/click zenvciselect"); QG.charSideAim = nil end
        end) end
        if mark.kind == "mail" then pcall(function()   -- v95 a mailbox tab: select is the game's own click on it
            if e.mailTab or e.inRow or e.mailClose or e.mailOpenAll or e.mailPage then mailSelTarget = e.fr; aimKey("/click zenvciselect", "ZenVCIMailSelect", e.fr)
            elseif mailSelTarget then aimKey("/click zenvciselect"); mailSelTarget = nil end
            if mailGetTarget then aimKey("/click zenvcigetthat"); mailGetTarget = nil end   -- v97: "get that" is no longer aimed at the button (that took nothing)
        end) end
        -- v61 (2026-11-07, user: "is there any way to trigger the tooltip when hovering?" and "the tooltip needs to be in anything it is around"): the game's own
        -- tooltip for what is outlined. First the button's own mouse-over (works for bag slots, vendor items and other windows' buttons), else the item itself.
        -- v63: NEVER the button's own OnEnter/OnLeave. Calling them from the add-on (v61-v62) tainted the game's controller code: SetPreferredGamepadInteractTarget
        -- was then blocked and the game showed "ZenVCIExport has been blocked from an action only available to the Blizzard UI" (2026-11-07 13:56). Only the plain
        -- tooltip calls below, which touch nothing else.
        unhover()
        local okTip, errTip = pcall(function()
            if not e.fr and not e.taxi then return end   -- v88
            local t = tip()
            t.zvDict = nil   -- v231
            if t.zvLevel0 then t:SetFrameStrata(t.zvStrata0 or "TOOLTIP"); t:SetFrameLevel(t.zvLevel0); t.zvLevel0 = nil end
            t.zvBag, t.zvSlot = e.bag, e.slot   -- v190 for the stack size read with the tooltip
            for _, f in ipairs(zvCmp or {}) do f:Hide() end
            -- v71 (2026-11-07, user): one place for every window, the LOWER MIDDLE of the screen, clear of the game's own controller cursor and tooltip.
            -- Size small / normal / large (half, as is, twice) by the spoken "tooltip small / normal / large"; always kept inside the screen.
            local scale = tonumber(ZenVCIExportDB._tipScale) or 2   -- v296 (user, 2026-12-03: "the TOOLTIP BOX needs to start as BOX BIG!"): big until the player picks a size
            t:SetOwner(UIParent, "ANCHOR_NONE")
            t:SetScale(scale)
            for _, f in ipairs(zvCmp or {}) do f:SetScale(scale); f:SetClampedToScreen(true) end
            t:ClearAllPoints()
            t:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 140 / scale)
            t:SetClampedToScreen(true)
            -- v72: placed for real at the end, once every box knows its size (see placeTips)
            if pad.dictBox and (e.mailBox == pad.dictBox or e.edit == pad.dictBox) then   -- v231 the box being dictated into
                TM.dictFill(t)
            elseif e.tradeLine then   -- v95
                if not TM.tradeTip(t, e) then return end
            elseif e.mailLine then   -- v95
                if not TM.mailTip(t, e) then return end
            elseif e.qchoice then   -- v106 a quest reward to choose
                t:SetQuestItem("choice", e.qchoice)
            elseif e.sbSlot then   -- v178 a spell in the spellbook: the game's own tooltip
                local shown = t.SetSpellBookItem and pcall(t.SetSpellBookItem, t, e.sbSlot, e.sbBank)
                if not shown then if e.sbSpell and t.SetSpellByID then t:SetSpellByID(e.sbSpell) else t:SetText(QG.plain(e.name), 1, 1, 1) end end
                t:AddLine("Say {Move My Box:move my box} for the tabs", 1, 0.74, 0.85)
            elseif e.talNode then   -- v179 a talent: its name, rank and what it does
                -- v180 (2026-11-18, user: "Talents is missing the name of the spell"): the game's talent tooltip has no name line here, so the spell tooltip
                -- (name first, then what it does) is shown, with the rank under it
                if e.talSpell and t.SetSpellByID then t:SetSpellByID(e.talSpell) else t:SetText(QG.plain(e.name), 1, 1, 1) end
                if e.talCur and e.talMax then t:AddLine(QG.tr("Rank") .. " " .. e.talCur .. "/" .. e.talMax, 1, 1, 1) end
                t:AddLine("Say {Select:select} to add a point, then Apply Changes to learn it. {Move My Box:move my box} for the tabs", 1, 0.74, 0.85, true)   -- v223
            elseif e.talApply then   -- v223
                t:SetText(QG.plain(e.name), 1, 1, 1)
                t:AddLine("Say {Select:select} to learn the points you added", 1, 0.74, 0.85, true)
            elseif e.talTab then   -- v179
                t:SetText(QG.plain(e.name), 1, 1, 1)
                t:AddLine("Say {Select:select} to open this tab. {Move My Box:move my box} goes back to the talents", 1, 0.74, 0.85, true)
            elseif e.sbTab or e.sbPage then   -- v178
                t:SetText(QG.plain(e.name), 1, 1, 1)
                t:AddLine(e.sbTab and "Say {Select:select} to open this tab. {Move My Box:move my box} goes back to the spells" or "Say {Select:select} to turn the page", 1, 0.74, 0.85, true)
            elseif e.charSide then   -- v222 a tab at the window's right edge
                t:SetText(QG.plain(e.name), 1, 1, 1)
                t:AddLine("Say {Select:select} to open this panel", 1, 0.74, 0.85, true)
            elseif e.charTab then   -- v220 a character pane side tab
                t:SetText(QG.plain(e.name), 1, 1, 1)
                t:AddLine("Say {Select:select} to open this tab", 1, 0.74, 0.85, true)
            elseif e.invSlot then   -- v177 a character pane slot
                if e.empty then t:SetText(QG.plain(e.name), 1, 1, 1) else t:SetInventoryItem("player", e.invSlot) end
                t:AddLine(e.empty and "To wear something here: say {Move My Box:move my box}, move to the item in your bags, then say {Use That:use that}" or "Say {Select:select} to take it off into your bags", 1, 0.74, 0.85, true)   -- v221, v222 (putting on stays use that)
            elseif e.gslot then   -- v104 a guild bank slot
                if e.name == "empty" then t:Hide() return end
                t:SetGuildBankItem(e.gtab, e.gslot)
            elseif e.bag ~= nil and e.slot then
                if e.name == "empty" then t:Hide() return end
                t:SetBagItem(e.bag, e.slot)
                if TM.mailSendOpen() then t:AddLine("Say {Move That:move that} twice to put it in the letter", 1, 0.74, 0.85) elseif TM.tradeOpen() then t:AddLine("Say {Move That:move that} twice to put it in the trade", 1, 0.74, 0.85) end   -- v149 Send Mail is open (v150 trade too, move that twice)
            elseif e.index then
                t:SetMerchantItem(e.index)
                -- v191 (user: "in shops when using MOVE, no price is mirrored"): the vendor's price, in the game's own money words, or what it costs in items
                pcall(function()
                    local qty
                    if C_MerchantFrame and C_MerchantFrame.GetItemInfo then local i = C_MerchantFrame.GetItemInfo(e.index); if i then qty = i.stackCount end end
                    if qty == nil and GetMerchantItemInfo then local _, _, _, q = GetMerchantItemInfo(e.index); qty = q end
                    local price = QG.merchantPrice(e)
                    local parts = {}
                    if price > 0 then parts[#parts + 1] = QG.coinWords(price) end
                    local nc = GetMerchantItemCostInfo and GetMerchantItemCostInfo(e.index) or 0
                    for c = 1, (tonumber(nc) or 0) do
                        local _, value, link, name = GetMerchantItemCostItem(e.index, c)
                        local what = name or (link and link:match("%[(.-)%]")) or link
                        if what then parts[#parts + 1] = tostring(value or 1) .. " " .. what end
                    end
                    if #parts > 0 then
                        t:AddLine(QG.tr("Price: {0}"):gsub("{0}", function() return table.concat(parts, ", ") .. ((tonumber(qty) or 1) > 1 and (" (" .. QG.tr("for {0}"):gsub("{0}", tostring(qty)) .. ")") or "") end), 1, 1, 1)
                    end
                end)
                t:AddLine("Say {Buy That:buy that} twice to buy it", 1, 0.74, 0.85)
            elseif e.spellID then
                t:SetSpellByID(e.spellID)
            elseif e.padKey and pad.names then   -- v98 the names list of the To box: all of it, the outlined one marked
                local cur = pad.box and pad.box.GetText and pad.box:GetText() or ""
                t:SetText("To: " .. (cur ~= "" and cur or "(empty)"), 1, 1, 1)
                for _, k in ipairs(pad.keys) do
                    local on = k.padKey == e.padKey
                    t:AddLine((on and "> " or "    ") .. k.padKey, 1, on and 0.82 or 1, on and 0 or 1)
                end
                t:AddLine("Say {Select:select} to choose it", 1, 0.74, 0.85)   -- v146
            elseif e.padKey then   -- v91 a keypad key
                t:SetText("Key: " .. tostring(e.padKey), 1, 1, 1)
                local typed = pad.box and pad.box.GetText and pad.box:GetText() or ""
                t:AddLine("Typed: " .. (typed ~= "" and typed or "(nothing yet)"), 1, 1, 1)
                t:AddLine("Say {Keypad Enter:enter} to press it", 1, 0.74, 0.85)
            elseif e.prof then   -- v130 the professions window
                if e.book and e.unlearn then   -- v133
                    t:SetText(QG.plain(e.name), 1, 1, 1)
                    if e.rank then t:AddLine(tostring(e.rank), 1, 1, 1) end
                    t:AddLine("Say {Destroy That#unlearn:unlearn profession} to unlearn it. VCFI asks first.", 1, 0.74, 0.85)
                elseif e.book then   -- v132 a profession on the overview page
                    t:SetText(QG.plain(e.name), 1, 1, 1)
                    if e.pname and e.pname ~= e.name then t:AddLine(tostring(e.pname), 1, 1, 1) end
                    if e.rank then t:AddLine(tostring(e.rank), 1, 1, 1) end
                    t:AddLine("Say {Select:select} to choose it, or {Move My Box:move my box} for the tabs", 1, 0.74, 0.85)
                elseif e.tab then
                    t:SetText(QG.plain(e.name), 1, 1, 1)
                    t:AddLine("Say {Select:select} to open it, or {Move My Box:move my box} for the recipes", 1, 0.74, 0.85)
                elseif e.header then
                    t:SetText(QG.plain(e.name), 1, 1, 1)
                    t:AddLine(e.closed and "Closed: say {Select:select} to open it" or "Open: say {Select:select} to close it", 1, 0.74, 0.85)
                else
                    local ok = e.recipeID and t.SetRecipeResultItem and pcall(t.SetRecipeResultItem, t, e.recipeID)
                    if not ok and e.recipeID and C_TradeSkillUI and C_TradeSkillUI.GetRecipeItemLink then
                        local link = C_TradeSkillUI.GetRecipeItemLink(e.recipeID)
                        ok = link and pcall(t.SetHyperlink, t, link)
                    end
                    if not ok then t:SetText(QG.plain(e.name), 1, 1, 1) end
                    local sch = e.recipeID and C_TradeSkillUI and C_TradeSkillUI.GetRecipeSchematic and C_TradeSkillUI.GetRecipeSchematic(e.recipeID, false)
                    for _, slot in ipairs((sch and sch.reagentSlotSchematics) or {}) do
                        local r = slot.reagents and slot.reagents[1]
                        if r and r.itemID then
                            local nm = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(r.itemID)) or (GetItemInfo and GetItemInfo(r.itemID)) or ("item " .. r.itemID)
                            local have = (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(r.itemID)) or (GetItemCount and GetItemCount(r.itemID)) or 0
                            t:AddLine("Needs: " .. tostring(slot.quantityRequired or 1) .. " x " .. tostring(nm) .. " (you have " .. tostring(have) .. ")", 1, 1, 1)
                        end
                    end
                    if e.info and type(e.info.numAvailable) == "number" then t:AddLine("You can make: " .. e.info.numAvailable, 1, 1, 1) end
                    t:AddLine("Say {Select:select} to choose it, or {Move My Box:move my box} for the tabs", 1, 0.74, 0.85)
                end
            elseif e.trainer then   -- v129 a trainer's line
                if e.header then
                    t:SetText(QG.plain(e.name), 1, 1, 1)
                    t:AddLine(e.closed and "Closed: say {Select:select} to open it" or "Open: say {Select:select} to close it", 1, 0.74, 0.85)
                else
                    local shown = t.SetTrainerService and pcall(t.SetTrainerService, t, e.trainer)
                    if not shown then t:SetText(QG.plain(e.name), 1, 1, 1) end
                    -- v233 (user: "the level requirement and coin cost wasnt in the mirrored tooltip"): the level it needs, red while you are under it
                    -- (the game's red, as Already known), and the cost in words, as at a vendor (v191): the box drops the coin pictures GetMoneyString gives
                    pcall(function()
                        local lv = GetTrainerServiceLevelReq and tonumber(GetTrainerServiceLevelReq(e.trainer))
                        if lv and lv > 0 then
                            local under = lv > ((UnitLevel and UnitLevel("player")) or 0)
                            t:AddLine("Requires level " .. lv, 1, under and 0.125 or 1, under and 0.125 or 1)
                        end
                    end)
                    local cost = GetTrainerServiceCost and GetTrainerServiceCost(e.trainer)
                    if cost and cost > 0 then t:AddLine("Cost: " .. QG.coinWords(cost), 1, 1, 1) end
                    if e.cat == "available" then t:AddLine("Say {Buy:buy} to train it", 1, 0.74, 0.85)
                    elseif e.cat == "used" then t:AddLine("Already known", 1, 0.125, 0.125)   -- v191 (user: "make Already Known red"): the game's own red, #FF2020
                    else t:AddLine("Not available yet", 0.18, 0.9, 0.84) end
                end
            elseif e.header and mark.kind == "qlog" then   -- v127 a zone line in the quest log
                t:SetText(QG.plain(e.name), 1, 1, 1)
                t:AddLine(e.closed and "Closed: say {Select:select} to open it" or "Open: say {Select:select} to close it", 1, 0.74, 0.85)
            elseif e.questID and (mark.kind == "qlog" or mark.kind == "qmap") then   -- v124 a quest in the quest log or on the map
                t:SetText(QG.plain(e.name), 1, 1, 1)
                -- v266 (user, 2026-11-30: quest level in the quest log tooltip while moving)
                pcall(function()
                    local lvl
                    local idx = C_QuestLog and C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(e.questID)
                    if idx and C_QuestLog.GetInfo then local qi = C_QuestLog.GetInfo(idx); lvl = qi and qi.level end
                    if not lvl and idx and GetQuestLogTitle then lvl = select(2, GetQuestLogTitle(idx)) end
                    if (tonumber(lvl) or 0) > 0 then t:AddLine(QG.tr("Level {0}"):gsub("{0}", tostring(lvl)), 1, 0.82, 0) end
                end)
                local obj = C_QuestLog and C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(e.questID)
                for _, o in ipairs(type(obj) == "table" and obj or {}) do
                    if o.text and o.text ~= "" then t:AddLine((o.finished and "Done: " or "") .. o.text, 1, 1, 1, true) end
                end
                if C_QuestLog and C_QuestLog.IsComplete and C_QuestLog.IsComplete(e.questID) then t:AddLine("Ready to hand in", 1, 1, 1) end
                t:AddLine(mark.kind == "qlog" and "Say {Select:select} to open it (its page has Abandon, Share and Untrack). Or say {Abandon Quest:abandon quest}, {Share Quest:share quest} or {Link Quest:link quest} right here. {Move My Box:move my box} for the map" or "Say {Select:select} to show this quest, or {Move My Box:move my box} for the quest log", 1, 0.74, 0.85)
            elseif e.taxi then   -- v88 a flight point
                t:SetText(QG.plain(e.name), 1, 1, 1)
                if e.cost and e.cost > 0 then
                    t:AddLine("Cost: " .. ((GetMoneyString and GetMoneyString(e.cost, true)) or tostring(e.cost)), 1, 1, 1)
                end
                t:AddLine("Say {Take Off:take off} to fly here", 1, 0.74, 0.85)   -- v90; 2026-11-11 the player's own words
            elseif e.itemID then
                t:SetItemByID(e.itemID)   -- v77 an Auction House row
                local function money(c) return (GetMoneyString and GetMoneyString(c, true)) or (GetCoinTextureString and GetCoinTextureString(c)) or tostring(c) end
                local own = e.buyout or e.unit
                if own or e.bid then
                    t:AddLine(" ")
                    if own then t:AddLine("This auction: " .. money(own) .. (e.unit and not e.buyout and " each" or ""), 1, 0.82, 0) end
                    if e.bid and e.bid > 0 then t:AddLine("Bid: " .. money(e.bid), 1, 1, 1) end
                    if e.aqty then t:AddLine("Quantity: " .. e.aqty, 1, 1, 1) end
                end
                local low = e.minPrice or (e.itemID and ahLowest[e.itemID])
                if low then
                    if not (own or e.bid) then t:AddLine(" ") end
                    t:AddLine("Lowest auction price: " .. money(low), 1, 1, 1)
                end
                if e.qty then t:AddLine("Available: " .. e.qty, 1, 1, 1) end
                -- v233 (user: the helper text should say what to do): on the buying screen, how to buy
                local ahf = _G.AuctionHouseFrame
                local buying = ahf and ((ahf.ItemBuyFrame and ahf.ItemBuyFrame:IsVisible()) or (ahf.CommoditiesBuyFrame and ahf.CommoditiesBuyFrame:IsVisible()))
                -- v236 (user: "once it's highlighted ... if you do, say buy that ... that will skip you having to use the move function"): the shortcut, advertised
                if own or buying then t:AddLine("Say {Select:select} to highlight it, then {Buy:buy that} to buy it. No need to move to Buyout", 1, 0.74, 0.85, true) end
            else
                t:SetText(QG.plain(e.name), 1, 1, 1)   -- v294 white, like every other title in this box
                local hinted = false
                if e.isBuy then t:AddLine("Say {Buy:buy that} on an auction row to buy it", 1, 0.74, 0.85, true); hinted = true end   -- v234
                if e.gotoHint then t:AddLine(e.gotoHint, 1, 0.74, 0.85, true); hinted = true end   -- v238 the go to list
                if e.qdHint then t:AddLine(e.qdHint, 1, 0.74, 0.85, true); hinted = true end   -- v295 a quest page button
                if e.ahRow then   -- v236 an auction row with no item number (the item's own auctions): the same shortcut
                    local ahf = _G.AuctionHouseFrame
                    if ahf and ((ahf.ItemBuyFrame and ahf.ItemBuyFrame:IsVisible()) or (ahf.CommoditiesBuyFrame and ahf.CommoditiesBuyFrame:IsVisible())) then
                        t:AddLine("Say {Select:select} to highlight it, then {Buy:buy that} to buy it. No need to move to Buyout", 1, 0.74, 0.85, true); hinted = true
                    end
                end
                -- v294 (user: "consistent with all the stuff that lands in there, including and especially the hint"): every outlined thing says what to say,
                -- in the same colour as every other Say line
                if not hinted then t:AddLine("Say {Select:select} to click it", 1, 0.74, 0.85, true) end
            end
            -- v229 (user: "since they share the same tooltip box, they should match"): Brief Mode shows the outline's box as its title only, too
            if type(ZENVCI_TIP) == "table" and ZENVCI_TIP.brief then pcall(function()
                local l1 = _G[t:GetName() .. "TextLeft1"]
                local title = l1 and l1:GetText()
                if type(title) == "string" and title ~= "" then
                    local r, g, b = l1:GetTextColor()
                    -- v234 (user: "I want the 'say that' available wherever we can have it ... These are crucial"): the lines that say what to say stay
                    local keep = {}
                    for n = 2, t:NumLines() do
                        local fs = _G[t:GetName() .. "TextLeft" .. n]
                        local tx = fs and fs:GetText()
                        if type(tx) == "string" and tx ~= "" then
                            local lr, lg, lb = fs:GetTextColor()
                            local plain = tx:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
                            if QG.isSay(plain) or (math.abs(lr - 1) < 0.03 and math.abs(lg - 0.74) < 0.03 and math.abs(lb - 0.85) < 0.03) then keep[#keep + 1] = { tx, lr, lg, lb } end
                        end
                    end
                    t:ClearLines(); t:SetText(title, r, g, b)
                    for _, k in ipairs(keep) do t:AddLine(k[1], k[2], k[3], k[4], true) end
                end
            end) end
            QG.sayLine(t)   -- v229 the player's words for this spell or item, under its title
            t:Show()
            -- v72: our own "Equipped" boxes, then everything placed clear of the bags, the vendor and the screen edge
            local shown = {}
            local okCmp, errCmp = pcall(function()
                if e.spellID or e.talApply or e.charTab or e.charSide or e.invSlot or e.sbSlot or e.sbTab or e.sbPage or e.talNode or e.talTab or e.name == "empty" or e.empty or (e.tradeLine and not (e.tradeP or e.tradeT)) or (e.mailLine and not (e.mailItem or e.inAtt)) then return end   -- v95
                for k, slot in ipairs(equippedFor(outlinedLink(e))) do
                    local f = zvCmp and zvCmp[k]
                    if f then
                        f:SetOwner(UIParent, "ANCHOR_NONE")
                        f:SetInventoryItem("player", slot)
                        if f.CompareHeader then f.CompareHeader:Show() else f:AddLine((type(CURRENTLY_EQUIPPED) == "string" and CURRENTLY_EQUIPPED) or "Equipped", 0.18, 0.9, 0.84) end
                        f:Show()
                        shown[#shown + 1] = f
                    end
                end
            end)
            local okPlace, errPlace = pcall(placeTips, t, shown, scale)
        end)
        -- v172 (2026-11-18, user: on the mail inbox with MOVE, "no tolltip and no helper hint"): what the outline's tooltip did, kept for the makers
        pcall(function()
            local function look(when)
                local t = zvTip
                local l = ZenVCIExportDB._tipLook or {}; ZenVCIExportDB._tipLook = l
                l[#l + 1] = date("%H:%M:%S") .. " " .. when .. " kind=" .. tostring(mark.kind) .. " name=" .. tostring(e and e.name) .. " ok=" .. tostring(okTip) .. " err=" .. tostring(errTip)
                    .. " shown=" .. tostring(t and t:IsShown()) .. " mirror=" .. tostring(t and t.zvMirror) .. " lines=" .. tostring(t and t.NumLines and t:NumLines())
                    .. " left=" .. tostring(t and t:GetLeft()) .. " bottom=" .. tostring(t and t:GetBottom()) .. " scale=" .. tostring(t and t:GetEffectiveScale())
                while #l > 40 do table.remove(l, 1) end
            end
            look("now")
            if C_Timer and C_Timer.After then C_Timer.After(0.5, function() pcall(look, "0.5s") end) end
        end)
    end
end


-- v48 the item slots of every open bag window, each with its bag, slot, position and item name
local function bagSlots()
    local list = {}
    local function add(btn)
        if not (btn and btn.IsVisible and btn:IsVisible()) then return end
        local bag = (btn.GetBagID and btn:GetBagID()) or (btn:GetParent() and btn:GetParent().GetID and btn:GetParent():GetID())
        local slot = btn.GetID and btn:GetID()
        if bag == nil or not slot then return end
        local name = "empty"
        local info = C_Container and C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
        if info and info.itemID then
            name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(info.itemID)) or (info.hyperlink and info.hyperlink:match("%[(.-)%]")) or "an item"
            if (info.stackCount or 1) > 1 then name = name .. " x" .. info.stackCount end
        end
        list[#list + 1] = { fr = btn, bag = bag, slot = slot, name = name, x = btn:GetLeft() or 0, y = btn:GetTop() or 0 }
    end
    local combined = _G.ContainerFrameCombinedBags
    if combined and combined:IsVisible() and combined.EnumerateValidItems then
        for _, btn in combined:EnumerateValidItems() do add(btn) end
    end
    for f = 1, 13 do
        local cf = _G["ContainerFrame" .. f]
        if cf and cf:IsVisible() then
            if cf.EnumerateValidItems then for _, btn in cf:EnumerateValidItems() do add(btn) end
            else for i = 1, 36 do add(_G["ContainerFrame" .. f .. "Item" .. i]) end end
        end
    end
    -- reading order on screen: top row first, left to right
    table.sort(list, function(a, b) if math.abs(a.y - b.y) > 6 then return a.y > b.y end return a.x < b.x end)
    return list
end

local function bagsOpen() return #bagSlots() > 0 end

-- v177 (2026-11-18, user: MOVE for the character pane): its worn slots, read only. Each slot's own button gives the place on screen; the game's
-- inventory functions give what is worn. A button the game marks forbidden to add-ons is never touched.
local CHAR_SLOTS = { "HeadSlot", "NeckSlot", "ShoulderSlot", "BackSlot", "ChestSlot", "ShirtSlot", "TabardSlot", "WristSlot",
    "HandsSlot", "WaistSlot", "LegsSlot", "FeetSlot", "Finger0Slot", "Finger1Slot", "Trinket0Slot", "Trinket1Slot",
    "MainHandSlot", "SecondaryHandSlot", "RangedSlot" }
function QG.charOpen() return isUp("CharacterFrame") end
-- v225 the six tabs beside the character window, found the professions way (named parts ending in "Tab", any frame type) and by place (a frame in the
-- column just right of the window that reacts to a mouse press). Looked up once while the window stays open.
function QG.charSideFind(cf)
    if QG.charSideCache then
        local okAll = true
        for _, f in ipairs(QG.charSideCache) do if not (f.IsVisible and f:IsVisible()) then okAll = false end end
        if okAll and #QG.charSideCache > 0 then return QG.charSideCache end
    end
    local found, seen = {}, {}
    -- v226 the game's own names (log 20:50: CharacterFrameModeTab1-6): when they exist they are the tabs, and nothing else is taken
    local named = {}
    for k = 1, 10 do
        local t = _G["CharacterFrameModeTab" .. k]
        if t and t.IsVisible and t:IsVisible() and not (t.IsForbidden and t:IsForbidden()) and t.GetLeft and t:GetLeft() then t.zvId = k; named[#named + 1] = t end
    end
    if #named > 0 then QG.charSideCache = named; return named end
    local right, top, bottom = cf:GetRight() or 0, cf:GetTop() or 0, cf:GetBottom() or 0
    local function reacts(f)
        local ok, r = pcall(function()
            return (f.GetScript and (f:GetScript("OnMouseDown") or f:GetScript("OnMouseUp") or f:GetScript("OnClick"))) and true or false
        end)
        return ok and r
    end
    local function usable(f) return f and type(f) == "table" and f.IsVisible and not (f.IsForbidden and f:IsForbidden()) and f:IsVisible() and f.GetLeft and f:GetLeft() end
    local function add(f, key) if usable(f) and not seen[f] then seen[f] = true; found[#found + 1] = { f = f, key = key } end end
    -- (a) the window's named parts ending in "Tab" (ProfessionsFrame keeps its tabs this way)
    pcall(function()
        for k, v in pairs(cf) do
            if type(k) == "string" and k:find("Tab%d*$") and not k:find("^PaperDollSidebar") and type(v) == "table" and v.GetObjectType then add(v, k) end
        end
    end)
    -- (b) by place: frames in the column just right of the window that react to a mouse press (under the window, then anywhere under UIParent)
    local n = 0
    local function walk(f, depth)
        if depth > 5 or n > 4000 then return end
        local ok, kids = pcall(function() return { f:GetChildren() } end)
        if not ok then return end
        for _, c in ipairs(kids) do
            n = n + 1
            if usable(c) then
                local l, t, w = c:GetLeft(), c:GetTop() or 0, c.GetWidth and c:GetWidth() or 0
                if l >= right - 30 and l <= right + 160 and t <= top + 20 and t >= bottom - 20 and w >= 16 and w <= 90 and reacts(c) then add(c, nil)
                else walk(c, depth + 1) end
            end
        end
    end
    pcall(walk, cf, 0)
    if #found == 0 then pcall(walk, UIParent, 0) end
    table.sort(found, function(a, b) return (a.f:GetTop() or 0) > (b.f:GetTop() or 0) end)
    local out = {}
    for _, e in ipairs(found) do out[#out + 1] = e.f; e.f.zvKey = e.key end
    QG.charSideCache = out
    return out
end   -- v222: the whole window (the gear slots show only on its Character panel)
function QG.charSlots()
    local list = {}
    if not QG.charOpen() then return list end
    pcall(function()
        for _, sn in ipairs(CHAR_SLOTS) do
            local b = _G["Character" .. sn]
            if b and not (b.IsForbidden and b:IsForbidden()) and b.IsVisible and b:IsVisible() then
                local id = GetInventorySlotInfo and select(1, GetInventorySlotInfo(sn))
                if id then
                    local label = _G[sn:upper()] or sn:gsub("Slot$", "")
                    local link = GetInventoryItemLink and GetInventoryItemLink("player", id)
                    local item = link and link:match("%[(.-)%]")
                    list[#list + 1] = { fr = b, invSlot = id, slotLabel = label, empty = (item == nil) or nil,
                                        name = tostring(label) .. ": " .. (item or QG.tr("empty")), x = b:GetLeft() or 0, y = b:GetTop() or 0 }
                end
            end
        end
    end)
    -- v220 (2026-11-24, user: "I couldn't use the right side vertical choices"): the side tabs on the right (Character Stats, Titles, Equipment
    -- Manager), placed where they sit on screen, so "move right" from the right-hand slots reaches them. Select opens the tab.
    pcall(function()
        local fallback = { "Character Stats", "Titles", "Equipment Manager" }
        for k = 1, 3 do
            local tb = _G["PaperDollSidebarTab" .. k]
            if tb and not (tb.IsForbidden and tb:IsForbidden()) and tb.IsVisible and tb:IsVisible() and tb:GetLeft() then
                local nm
                pcall(function()
                    local sb = PAPERDOLL_SIDEBARS and PAPERDOLL_SIDEBARS[k]
                    local n = sb and sb.name
                    if type(n) == "function" then n = n() end
                    if type(n) == "string" and n ~= "" then nm = n end
                end)
                list[#list + 1] = { fr = tb, charTab = true, tabID = (tb.GetID and tb:GetID()) or k, name = (nm or fallback[k]) .. " tab",
                                    x = tb:GetLeft() or 0, y = tb:GetTop() or 0 }
            end
        end
    end)
    -- v222 (user: "the next one down is reputation ... skills ... statistics ... six of those"): the column of tabs outside the window's right edge.
    -- Found by name (CharacterFrameTab1..10) and by place (any button of the window sitting past its right edge); each named by the game's own text.
    pcall(function()
        local cf = _G.CharacterFrame
        local right = cf and cf.GetRight and cf:GetRight()
        if not right then return end
        local seen, found = {}, {}
        local function nameOf(b)
            local tx
            for _, f in ipairs({ function() return b.GetText and b:GetText() end, function() return b.Text and b.Text.GetText and b.Text:GetText() end,
                                 function() return b.tooltipText end, function() return b.tooltip end, function() return b.newbieText end,
                                 function() return b.tip end, function() return b.tabName end, function() return b.name end,   -- v225
                                 function() local k = b.zvKey; if k then k = k:gsub("Tab%d*$", ""):gsub("(%l)(%u)", "%1 %2"); return k ~= "" and k or nil end end,
                                 function() local n = b.GetName and b:GetName(); return n and _G[n .. "Text"] and _G[n .. "Text"]:GetText() end }) do
                local ok, v = pcall(f)
                if ok and type(v) == "string" and v:find("%a") then tx = v break end
            end
            return tx
        end
        local function add(b, byName)
            if not b or seen[b] or (b.IsForbidden and b:IsForbidden()) or not (b.IsVisible and b:IsVisible()) or not b:GetLeft() then return end
            if not byName and b:GetLeft() < right - 4 then return end   -- v224: the game's own tabs (by name) count wherever they sit
            seen[b] = true; found[#found + 1] = b
        end
        for k = 1, 10 do add(_G["CharacterFrameTab" .. k], true) end
        local okF, sideL = pcall(QG.charSideFind, cf)   -- v225 the professions way (its own guard)
        if okF and type(sideL) == "table" then for _, f in ipairs(sideL) do add(f, true) end end
        local function scan(f, depth)
            if depth > 2 then return end
            for _, c in ipairs({ f:GetChildren() }) do
                if c.GetObjectType and (c:GetObjectType() == "Button" or c:GetObjectType() == "CheckButton") then add(c) end
                scan(c, depth + 1)
            end
        end
        scan(cf, 0)
        table.sort(found, function(a, b2) return (a:GetTop() or 0) > (b2:GetTop() or 0) end)
        local rec = {}
        for k, b in ipairs(found) do
            local nm = nameOf(b)
            list[#list + 1] = { fr = b, charSide = true, name = (nm or ("tab " .. k)) .. " tab", x = b:GetLeft() or 0, y = b:GetTop() or 0 }
            rec[#rec + 1] = tostring(b.GetName and b:GetName() or "?") .. " = " .. tostring(nm)
        end
        if type(ZenVCIExportDB) == "table" and #rec > 0 and not QG.charSideLooked then QG.charSideLooked = true; ZenVCIExportDB._charSide = { at = date("%Y-%m-%d %H:%M:%S"), tabs = rec } end

    end)
    return list
end
-- v177 left and right go to the slot beside it on screen (the other column), up and down to the one above or below, like the bags
function QG.charNeighbour(list, i, dir)
    local cur = list[i]
    if not cur then return 1 end
    if dir == "up" or dir == "down" then   -- the same as the bags: the nearest row above or below, then the nearest in that row
        local best, bestRowY, bestDx
        for k, e in ipairs(list) do
            if ((dir == "down" and cur.y - e.y > 6) or (dir == "up" and e.y - cur.y > 6)) and (not e.charTab) == (not cur.charTab) and (not e.charSide) == (not cur.charSide) then   -- v220 tabs and slots keep to their own column (v222 the right-edge column too)
                local rowDist, dx = math.abs(cur.y - e.y), math.abs(e.x - cur.x)
                if not best or rowDist < bestRowY - 6 or (math.abs(rowDist - bestRowY) <= 6 and dx < bestDx) then best, bestRowY, bestDx = k, rowDist, dx end
            end
        end
        return best or i
    end
    local best, bestD
    for k, e in ipairs(list) do
        local dx = e.x - cur.x
        if ((dir == "right" and dx > 6) or (dir == "left" and dx < -6)) then
            local d = math.abs(dx) + 3 * math.abs(e.y - cur.y)   -- the same height first, then the nearest
            if not best or d < bestD then best, bestD = k, d end
        end
    end
    return best or i
end
-- v221 (2026-11-24, user: "select them move to bags"; "and move from bags to worn"): gear both ways while the character window is open.
function QG.gearRec(t) t.at = date("%Y-%m-%d %H:%M:%S"); ZenVCIExportDB._gearMove = t end
-- a worn slot: take it off into the first bag with room (backpack first). Never in combat.
function QG.gearOff(e)
    local r = { from = tostring(e.name), acted = "nothing" }
    pcall(function()
        if InCombatLockdown() then say1("not in combat") r.acted = "in combat" return end
        if e.empty then say1("that slot is empty") r.acted = "empty" return end
        local free = (C_Container and C_Container.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
        local bag
        for b = 0, 4 do
            local n, kind = free(b)
            if (n or 0) > 0 and (kind == nil or kind == 0) then bag = b break end
        end
        if not bag then say1("your bags are full: nothing was taken off") r.acted = "bags full" return end
        local link = GetInventoryItemLink and GetInventoryItemLink("player", e.invSlot)
        local item = (link and link:match("%[(.-)%]")) or "it"
        PickupInventoryItem(e.invSlot)
        if bag == 0 then PutItemInBackpack()
        else
            local inv = (C_Container and C_Container.ContainerIDToInventoryID and C_Container.ContainerIDToInventoryID(bag)) or (ContainerIDToInventoryID and ContainerIDToInventoryID(bag))
            PutItemInBag(inv)
        end
        if CursorHasItem and CursorHasItem() then ClearCursor(); say1("it could not go in your bags") r.acted = "cursor cleared" return end
        say1(item .. " is in your bags")
        r.acted = "taken off into bag " .. bag; r.item = item
    end)
    QG.gearRec(r)
end
-- v178 the SPELLBOOK as an outline list: the category tabs (left to right), the spells on the page (each an entry with its spellbook number), Prev and Next page.
-- Read only: names from the game's spellbook functions; nothing forbidden is touched.
function QG.sbookFrame()
    local root = _G.PlayerSpellsFrame
    if not (root and not (root.IsForbidden and root:IsForbidden()) and root.IsVisible and root:IsVisible()) then return nil end
    local sb = root.SpellBookFrame
    if sb and not (sb.IsForbidden and sb:IsForbidden()) and sb.IsVisible and sb:IsVisible() then return sb end
end
function QG.sbookOpen() return QG.sbookFrame() ~= nil end
function QG.sbookSlots(tabsOnly)   -- v178: tabsOnly = the tab list ("move my box"); otherwise the spells and the page buttons
    local list = {}
    local sb = QG.sbookFrame()
    if not sb then return list end
    pcall(function()
        local function ok(f) return f and not (f.IsForbidden and f:IsForbidden()) and f.IsVisible and f:IsVisible() end
        local tabs = {}
        local ts = sb.CategoryTabSystem
        if ok(ts) then for _, c in ipairs({ ts:GetChildren() }) do if ok(c) and c.GetObjectType and c:GetObjectType() == "Button" then tabs[#tabs + 1] = c end end end
        table.sort(tabs, function(a, b) return (a:GetLeft() or 0) < (b:GetLeft() or 0) end)
        for k, c in ipairs(tabs) do
            local nm = c.GetText and select(2, pcall(c.GetText, c))
            if type(nm) ~= "string" or nm == "" then nm = rawget(c, "tooltipText") end
            if (type(nm) ~= "string" or nm == "") and C_SpellBook and C_SpellBook.GetSpellBookSkillLineInfo then   -- the game's category name, tabs left to right
                local okI, info = pcall(C_SpellBook.GetSpellBookSkillLineInfo, k)
                if okI and type(info) == "table" then nm = info.name end
            end
            if type(nm) ~= "string" or nm == "" then nm = QG.tr("tab") .. " " .. k end
            if tabsOnly then list[#list + 1] = { fr = c, sbTab = true, name = tostring(nm), x = c:GetLeft() or 0, y = c:GetTop() or 0 } end
        end
        if tabsOnly then return end
        local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
        local seen = {}
        local function scan(fr, depth)
            if depth > 3 or not ok(fr) then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                local idx = ok(c) and rawget(c, "slotIndex")
                if type(idx) == "number" and not seen[c] then
                    seen[c] = true
                    local anchor = (ok(c.Button) and c.Button) or c
                    local info = C_SpellBook and C_SpellBook.GetSpellBookItemInfo and C_SpellBook.GetSpellBookItemInfo(idx, bank)
                    local nm = (type(info) == "table" and info.name) or QG.fsText(c) or (QG.tr("spell") .. " " .. idx)
                    local sub = type(info) == "table" and info.subName
                    list[#list + 1] = { fr = anchor, sbSlot = idx, sbBank = bank, sbSpell = type(info) == "table" and info.spellID or nil,
                                        name = tostring(nm) .. ((type(sub) == "string" and sub ~= "") and (" (" .. sub .. ")") or ""), x = anchor:GetLeft() or 0, y = anchor:GetTop() or 0 }
                elseif ok(c) then scan(c, depth + 1) end
            end
        end
        scan(sb.PagedSpellsFrame, 0)
        local pc = sb.PagedSpellsFrame and sb.PagedSpellsFrame.PagingControls
        for _, p in ipairs({ { pc and pc.PrevPageButton, "Prev page" }, { pc and pc.NextPageButton, "Next page" } }) do
            local b = p[1]
            if ok(b) and (not b.IsEnabled or b:IsEnabled()) then list[#list + 1] = { fr = b, sbPage = true, name = QG.tr(p[2]), x = b:GetLeft() or 0, y = b:GetTop() or 0 } end
        end
    end)
    return list
end
-- v179 the TALENTS as an outline list: each talent (its button: name, rank, place), and the Primary / Secondary tabs as their own list ("move my box").
function QG.talFrame()
    local root = _G.PlayerSpellsFrame
    if not (root and not (root.IsForbidden and root:IsForbidden()) and root.IsVisible and root:IsVisible()) then return nil end
    local tf = root.TalentsFrame
    if tf and not (tf.IsForbidden and tf:IsForbidden()) and tf.IsVisible and tf:IsVisible() then return tf end
end
function QG.talOpen() return QG.talFrame() ~= nil end
function QG.talInfo(b)   -- name, rank and spell of a talent button, from the game's talent functions (read only)
    local name, cur, max, spell
    pcall(function()
        local def = rawget(b, "definitionID")
        local di = def and C_Traits and C_Traits.GetDefinitionInfo and C_Traits.GetDefinitionInfo(def)
        spell = di and (di.overriddenSpellID or di.spellID)
        if spell then name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spell)) or (GetSpellInfo and GetSpellInfo(spell)) end
        local cfg = C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
        local ni = cfg and C_Traits and C_Traits.GetNodeInfo and C_Traits.GetNodeInfo(cfg, rawget(b, "nodeID"))
        if ni then cur, max = ni.currentRank, ni.maxRanks end
    end)
    if not name and b.GetDebugName then local ok, d = pcall(b.GetDebugName, b); if ok and type(d) == "string" and not d:find("%.") then name = d end end
    return name, cur, max, spell
end
function QG.talSlots(tabsOnly)
    local list = {}
    local tf = QG.talFrame()
    if not tf then return list end
    pcall(function()
        local function ok(f) return f and not (f.IsForbidden and f:IsForbidden()) and f.IsVisible and f:IsVisible() end
        if tabsOnly then
            local ts = tf.TabSystem
            if ok(ts) then
                for _, c in ipairs({ ts:GetChildren() }) do
                    if ok(c) and c.GetObjectType and c:GetObjectType() == "Button" then
                        local nm = c.GetText and select(2, pcall(c.GetText, c)) or ""
                        nm = tostring(nm or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|A.-|a", ""):gsub("^%s+", ""):gsub("%s+$", "")
                        list[#list + 1] = { fr = c, talTab = true, name = (nm ~= "" and nm or QG.tr("tab")), x = c:GetLeft() or 0, y = c:GetTop() or 0 }
                    end
                end
            end
            table.sort(list, function(a, b) return a.x < b.x end)
            return
        end
        local bp = tf.ButtonsParent
        if not ok(bp) then return end
        for _, c in ipairs({ bp:GetChildren() }) do
            if ok(c) and rawget(c, "nodeID") then
                local nm, cur, max, spell = QG.talInfo(c)
                list[#list + 1] = { fr = c, talNode = rawget(c, "nodeID"), talEntry = rawget(c, "entryID"), talSpell = spell, talCur = cur, talMax = max,
                                    name = tostring(nm or QG.tr("talent")) .. ((cur and max) and (" " .. cur .. "/" .. max) or ""), x = c:GetLeft() or 0, y = c:GetTop() or 0 }
            end
        end
        -- reading order: the trees left to right, each top to bottom
        table.sort(list, function(a, b) if math.abs(a.x - b.x) > 200 then return a.x < b.x end if math.abs(a.y - b.y) > 6 then return a.y > b.y end return a.x < b.x end)
        -- v223 Apply Changes, last: the button that learns the points marked (move down past the bottom of a tree reaches it, by position)
        local ab = rawget(tf, "ApplyButton")
        if not ok(ab) then
            local function scan(f, depth)
                if ab or depth > 5 then return end
                for _, c in ipairs({ f:GetChildren() }) do
                    if ok(c) and c.GetObjectType and c:GetObjectType() == "Button" and c.GetText then
                        local okT, tx = pcall(c.GetText, c)
                        if okT and type(tx) == "string" and tx:lower():find("apply") then ab = c return end
                    end
                    if ok(c) then scan(c, depth + 1) end
                end
            end
            scan(tf, 0)
        end
        if ok(ab) and ab:GetLeft() then
            local off = ab.IsEnabled and not ab:IsEnabled()
            list[#list + 1] = { fr = ab, talApply = true, name = "Apply Changes" .. (off and " (nothing to apply)" or ""), x = ab:GetLeft() or 0, y = ab:GetTop() or 0 }
        end
    end)
    return list
end
-- v223 how many talent points are unspent: the game's own number (from its talent functions, else the number shown beside "Unspent")
function QG.talUnspent()
    local n
    pcall(function()
        local tf = QG.talFrame(); if not tf then return end
        local cfg = C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
        local tree = tf.GetTalentTreeID and tf:GetTalentTreeID()
        if cfg and tree and C_Traits and C_Traits.GetTreeCurrencyInfo then
            local info = C_Traits.GetTreeCurrencyInfo(cfg, tree, false)
            if info and info[1] and info[1].quantity then n = info[1].quantity end
        end
        if n then return end
        local texts = {}
        local function walk(f, depth)
            if depth > 6 then return end
            for _, r in ipairs({ f:GetRegions() }) do
                local tx = r.GetText and r:GetText()
                if type(tx) == "string" and tx ~= "" and r.IsVisible and r:IsVisible() and r:GetLeft() then texts[#texts + 1] = { t = tx, x = r:GetLeft(), y = r:GetTop() or 0 } end
            end
            for _, c in ipairs({ f:GetChildren() }) do if c.IsVisible and c:IsVisible() then walk(c, depth + 1) end end
        end
        walk(tf, 0)
        for _, l in ipairs(texts) do
            if l.t:lower():find("unspent") then
                local best, bd
                for _, v in ipairs(texts) do
                    if v.t:match("^%s*%d+%s*$") and v.x > l.x and math.abs(v.y - l.y) < 25 then
                        local d = v.x - l.x
                        if not best or d < bd then best, bd = v, d end
                    end
                end
                if best then n = tonumber(best.t) end
            end
        end
    end)
    return n
end
function QG.sbookFirst(list) for k, e in ipairs(list) do if e.sbSlot then return k end end return 1 end
-- v177 talents and spellbook: their layout, noted once per start move (read only, forbidden parts skipped), so the MOVE lists can be built from it
function QG.spellsLook()
    local root = _G.PlayerSpellsFrame
    if not (root and not (root.IsForbidden and root:IsForbidden()) and root.IsVisible and root:IsVisible()) then return false end
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), frames = {}, forbidden = 0 }
    pcall(function()
        local seen, n = {}, 0
        local function walk(fr, depth)
            if n >= 500 or seen[fr] or depth > 9 then return end
            seen[fr] = true
            if fr.IsForbidden and fr:IsForbidden() then rec.forbidden = rec.forbidden + 1 return end
            if not (fr.IsVisible and fr:IsVisible()) then return end
            n = n + 1
            local nm = fr.GetName and fr:GetName()
            if not nm and fr.GetDebugName then local ok, d = pcall(fr.GetDebugName, fr); if ok then nm = d end end
            local w, h = fr.GetWidth and fr:GetWidth() or 0, fr.GetHeight and fr:GetHeight() or 0
            local txt = fr.GetText and select(2, pcall(fr.GetText, fr)) or nil
            local extra = ""
            for _, k in ipairs({ "spellID", "nodeID", "entryID", "definitionID", "slotIndex", "spellBookItemSlotIndex" }) do
                local v = rawget(fr, k); if v ~= nil then extra = extra .. " " .. k .. "=" .. tostring(v) end
            end
            rec.frames[n] = string.rep(" ", depth) .. tostring(nm or "?") .. " | " .. tostring(fr.GetObjectType and fr:GetObjectType())
                .. string.format(" | %dx%d @%d,%d", w, h, fr.GetLeft and fr:GetLeft() or 0, fr.GetTop and fr:GetTop() or 0)
                .. ((type(txt) == "string" and txt ~= "") and (" | " .. txt:sub(1, 40)) or "") .. extra
            for _, c in ipairs({ fr:GetChildren() }) do walk(c, depth + 1) end
        end
        walk(root, 0)
    end)
    if root.SpellBookFrame and root.SpellBookFrame.IsVisible and root.SpellBookFrame:IsVisible() then ZenVCIExportDB._spellsLook = rec else ZenVCIExportDB._talentsLook = rec end   -- v178 kept apart
    return true
end

-- v77 (2026-11-09, user: "Let's do navigation and tooltips first, then do entries"): the Auction House (WoW Forever uses the modern AuctionHouseFrame:
-- survey 11:56). Every visible list in it (the categories on the left, the results on the right, the lists of the Sell and Auctions tabs) is a
-- scrolling list; its rows on screen are read (GetFrames / GetElementData: READ ONLY, nothing is clicked, scrolled or set in the game's window).
-- Each row gets its list number (lists ordered left to right), its name and, for an item, its item ID (for our tooltip and the comparison).
local function ahOpen() return isUp("AuctionHouseFrame") end
-- v88 (2026-11-09, user: "list first, put where the tooltip we show is so I can read it. same rules as the tooltips, just like vendors and ah"):
-- START MOVE on an open flight map: the flight points you can fly to, A to Z. The box (lower middle) shows the name and the cost; "select" or
-- "accept" takes off by pressing that point the game's own way (a secure click, see aimKey). Read only otherwise.
local function taxiOpen() return isUp("TaxiFrame") or isUp("FlightMapFrame") end
local function taxiSlots()
    local list = {}
    pcall(function()
        local pins = {}
        pcall(function()
            local fm = _G.FlightMapFrame
            if fm and fm:IsShown() and fm.EnumerateAllPins then
                for pin in fm:EnumerateAllPins() do
                    local d = pin.taxiNodeData
                    if d and d.slotIndex then pins[d.slotIndex] = pin end
                end
            end
        end)
        for i = 1, (NumTaxiNodes and NumTaxiNodes() or 0) do
            local kind = TaxiNodeGetType and TaxiNodeGetType(i)
            if kind == "REACHABLE" then
                local fr = pins[i] or _G["TaxiButton" .. i]
                list[#list + 1] = { fr = fr, taxi = i, name = TaxiNodeName(i) or ("flight point " .. i), cost = TaxiNodeCost and TaxiNodeCost(i) }
            end
        end
        table.sort(list, function(a, b) return tostring(a.name) < tostring(b.name) end)
    end)
    return list
end
local ahLowest = {}   -- v82: item ID -> lowest price seen in the first results list (read only)
-- v270 (user, 2026-11-30: a price on the mouse-hover tooltip in the Auction House, "the thing that is safe"): READ ONLY. When the game's own tooltip shows an item
-- while the Auction House is open, the lowest price the game ALREADY loaded for that item (its own browse results, or one VCFI read earlier) is added as a line.
-- VCFI sends no search, buys nothing and bids on nothing; an item with no loaded price gets no line. The mirror then copies the line into the big box.
pcall(function()
    if not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item) then return end
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data)
        pcall(function()
            if tt ~= GameTooltip or not ahOpen() or type(data) ~= "table" then return end
            local id = tonumber(data.id)
            if not id then return end
            local low
            if C_AuctionHouse and C_AuctionHouse.GetBrowseResults then
                local res = C_AuctionHouse.GetBrowseResults()
                for _, r in ipairs(type(res) == "table" and res or {}) do
                    if r.itemKey and r.itemKey.itemID == id and tonumber(r.minPrice) then low = tonumber(r.minPrice) break end
                end
            end
            low = low or ahLowest[id]
            if low and low > 0 then
                tt:AddLine((QG.tr("Lowest in the Auction House: {0}"):gsub("{0}", function() return QG.coinWords(low) end)), 1, 0.82, 0)
                tt:Show()
            end
        end)
    end)
end)
-- v219 the line of tabs (Buy, Sell, Auctions) under the lists, and the Sell screen shown now
ZenVCIAHS = { TABS = 1000 }
function ZenVCIAHS.sellFrame()
    for _, k in ipairs({ "CommoditiesSellFrame", "ItemSellFrame" }) do
        local f = _G.AuctionHouseFrame and AuctionHouseFrame[k]
        if f and f.IsVisible and f:IsVisible() then return f, k end
    end
end
function ZenVCIAHS.inside(c, f)
    local q = c
    for _ = 1, 12 do
        if not q then return false end
        if q == f then return true end
        q = q.GetParent and q:GetParent()
    end
    return false
end
local function ahSlots()
    local list = {}
    pcall(function()
        local boxes = {}
        local function walk(f, depth)
            if not f or depth > 7 then return end
            for _, c in ipairs({ f:GetChildren() }) do
                if c.IsVisible and c:IsVisible() then
                    if c.GetFrames and c.GetDataProvider then boxes[#boxes + 1] = c else walk(c, depth + 1) end
                end
            end
        end
        walk(_G.AuctionHouseFrame, 0)
        local sf = ZenVCIAHS.sellFrame()   -- v219: the Sell screen is line 1 (left of the lists), so the lists move one along
        local off = sf and 1 or 0
        -- v84 (2026-11-09, user: "cant get to search to click search"): the search row (favourites, search box, Search, Filter) is line 0, above the lists
        pcall(function()
            local bar = AuctionHouseFrame.SearchBar
            if not (bar and bar:IsVisible()) then return end
            local parts = { { bar.FavoritesSearchButton, "Favourites" }, { bar.SearchBox, "Search box", true }, { bar.SearchButton, "Search" }, { bar.FilterButton, "Filter" } }
            for _, p in ipairs(parts) do
                local f = p[1]
                if f and f.IsVisible and f:IsVisible() and f:GetLeft() then
                    list[#list + 1] = { fr = f, group = 0, name = p[2], noClick = p[3], edit = p[3] and f or nil, x = f:GetLeft(), y = f:GetTop() or 0 }
                end
            end
        end)
        -- v91 (2026-11-09, user: an on-screen keypad for the search and quantity boxes): any other text or number box the Auction House shows
        -- (the quantity box when buying) is a stop on line 0 too
        pcall(function()
            local seen = { [AuctionHouseFrame.SearchBar and AuctionHouseFrame.SearchBar.SearchBox or 0] = true }
            local function scan(f, depth)
                if depth > 9 then return end
                for _, c in ipairs({ f:GetChildren() }) do
                    if c.IsVisible and c:IsVisible() then
                        if c:GetObjectType() == "EditBox" and not seen[c] and c:GetLeft() and not (sf and ZenVCIAHS.inside(c, sf)) then
                            seen[c] = true
                            local numeric = c.IsNumeric and c:IsNumeric()
                            list[#list + 1] = { fr = c, group = 0, name = numeric and "Quantity box" or "Text box", noClick = true, edit = c, x = c:GetLeft(), y = c:GetTop() or 0 }
                        else scan(c, depth + 1) end
                    end
                end
            end
            scan(AuctionHouseFrame, 0)
        end)
        table.sort(boxes, function(a, b) return (a:GetLeft() or 0) < (b:GetLeft() or 0) end)
        for g, box in ipairs(boxes) do
            local firstIdx = #list + 1   -- v85
            for _, row in ipairs(box:GetFrames() or {}) do
                if row.IsVisible and row:IsVisible() and row:GetTop() then
                    local data = row.GetElementData and row:GetElementData()
                    -- v80: the results list keeps the item on the row itself
                    local rd = row.rowData
                    if not rd and row.GetRowData then pcall(function() rd = row:GetRowData() end) end
                    if (type(data) ~= "table" or next(data) == nil) and type(rd) == "table" then data = { rowData = rd, itemKey = rd.itemKey } end
                    local itemID, name
                    pcall(function()
                        local key = data and (data.itemKey or (data.rowData and data.rowData.itemKey))
                        if key and key.itemID then
                            itemID = key.itemID
                            local info = C_AuctionHouse and C_AuctionHouse.GetItemKeyInfo and C_AuctionHouse.GetItemKeyInfo(key)
                            name = (info and info.itemName) or (GetItemInfo and GetItemInfo(itemID))
                        elseif data and data.itemID then
                            itemID = data.itemID
                            name = GetItemInfo and GetItemInfo(itemID)
                        end
                        if not name and data and type(data.name) == "string" then name = data.name end
                        if not name then
                            for _, r in ipairs({ row:GetRegions() }) do
                                if r.GetText and r:GetText() and r:GetText() ~= "" then name = r:GetText() break end
                            end
                        end
                        if not name and row.Text and row.Text.GetText then name = row.Text:GetText() end
                        -- v80: the text inside the row's cells (Name, Price, Level ...): the first one with letters in it is the name
                        if not name then
                            local function cells(f, depth)
                                if name or depth > 3 then return end
                                for _, r in ipairs({ f:GetRegions() }) do
                                    local tx = r.GetText and r:GetText()
                                    if type(tx) == "string" and tx:find("%a") then name = tx return end
                                end
                                for _, c in ipairs({ f:GetChildren() }) do cells(c, depth + 1) end
                            end
                            cells(row, 0)
                        end
                    end)
                    local keys = {}
                    pcall(function()
                        for k, v in pairs(data or {}) do keys[#keys + 1] = tostring(k) .. ((type(v) == "table") and "{}" or "") end
                        if data and type(data.rowData) == "table" then for k in pairs(data.rowData) do keys[#keys + 1] = "rowData." .. tostring(k) end end
                    end)
                    local minPrice, qty, buyout, bid, unit, aqty
                    pcall(function()
                        local r = data and (data.rowData or data)
                        if type(r) == "table" then
                            minPrice, qty = tonumber(r.minPrice), tonumber(r.totalQuantity)
                            -- v82 (2026-11-09, user: "I need to see the price of the item being hovered over, not just the lowest, if possible show both"):
                            -- a single auction (the list after an item is selected) carries its own buyout, bid, unit price and quantity
                            buyout, bid, unit, aqty = tonumber(r.buyoutAmount), tonumber(r.bidAmount), tonumber(r.unitPrice), tonumber(r.quantity)
                            if not itemID and r.itemKey and r.itemKey.itemID then itemID = r.itemKey.itemID end
                            if not itemID and type(r.itemLink) == "string" then itemID = tonumber(r.itemLink:match("item:(%d+)")) end   -- not GetItemInfoInstant: it gives nothing in this game
                        end
                    end)
                    if itemID and minPrice then ahLowest[itemID] = minPrice end
                    list[#list + 1] = { fr = row, group = g + off, itemID = itemID, name = name or "a row", x = row:GetLeft() or 0, y = row:GetTop() or 0, ahRow = true,
                        minPrice = minPrice, qty = qty,   -- v81
                        buyout = buyout, bid = bid, unit = unit, aqty = aqty,   -- v82
                        dataKeys = table.concat(keys, ","):sub(1, 300) }   -- v79 note only
                end
            end
            -- v85 (2026-11-09, user: scrolling by voice, "there are no pages in the AH"): the list's own scroll arrows (its ScrollBar's Forward / Back),
            -- and its top and bottom rows on screen. "move down" on the bottom row presses the down arrow, the game's own click (see aimKey).
            local fwd, back
            pcall(function()
                for _, h in ipairs({ box:GetParent(), box:GetParent() and box:GetParent():GetParent() }) do
                    local sb = h and h.ScrollBar
                    if sb and not fwd then fwd, back = sb.Forward or sb.ScrollDownButton, sb.Back or sb.ScrollUpButton end
                end
            end)
            local top, bottom
            for k = firstIdx, #list do
                local e = list[k]; e.fwd, e.back = fwd, back
                if not top or e.y > top.y then top = e end
                if not bottom or e.y < bottom.y then bottom = e end
            end
            if top then top.isFirst = true end
            if bottom then bottom.isLast = true end
        end
        -- v94 (2026-11-09, user: "the move function will not go to the BUY spot ... it should at least let me highlight the button"): the buttons of the
        -- buying screen (Buy Now, Buyout, Bid, Cancel ...) are one more line, to the right of the lists. Read only; pressing Buy is "buy that".
        pcall(function()
            local g = #boxes + off + 1
            for _, k in ipairs({ "CommoditiesBuyFrame", "ItemBuyFrame" }) do
                local f = AuctionHouseFrame[k]
                if f and f:IsVisible() then
                    local function scan(fr, depth)
                        if depth > 6 then return end
                        for _, c in ipairs({ fr:GetChildren() }) do
                            if c.IsVisible and c:IsVisible() then
                                local tx = c.GetObjectType and c:GetObjectType() == "Button" and c.GetText and c:GetText()
                                if type(tx) == "string" and tx:find("%a") and c:GetLeft() then
                                    local off = c.IsEnabled and not c:IsEnabled()
                                    list[#list + 1] = { fr = c, group = g, name = tx .. (off and (" " .. QG.tr("(not available now)")) or ""), noClick = true, x = c:GetLeft(), y = c:GetTop() or 0,
                                        buyBtn = true, off = off and true or nil, isBuy = (tx:lower():find("buyout") or tx:lower():find("buy now") or c == (f.BuyoutFrame and f.BuyoutFrame.BuyoutButton) or c == (f.BuyDisplay and f.BuyDisplay.BuyButton) or (type(BUYOUT) == "string" and BUYOUT ~= "" and tx:lower() == BUYOUT:lower())) and true or nil }   -- v233; VCFI: also the game's own Buyout button in any language
                                else scan(c, depth + 1) end
                            end
                        end
                    end
                    scan(f, 0)
                end
            end
        end)
        -- v219 B: the Sell screen's own parts, line 1, top to bottom
        if sf then pcall(function()
            local seen = {}
            local function put(f, name, kind)
                if not (f and f.IsVisible and f:IsVisible() and f:GetLeft()) or seen[f] then return end
                seen[f] = true
                local e = { fr = f, group = 1, name = name, x = f:GetLeft(), y = f:GetTop() or 0, sell = true }
                if kind == "edit" then e.noClick = true; e.edit = f
                elseif kind == "read" then e.noClick = true; e.hint = "to put an item here, move to it in your bags and say {Select:select}"
                else local off2 = f.IsEnabled and not f:IsEnabled(); if off2 then e.name = name .. " (not available now)" end end
                list[#list + 1] = e
            end
            local item = "empty"
            pcall(function()
                local loc = sf.GetItem and sf:GetItem()
                if loc and C_Item and C_Item.GetItemName then item = C_Item.GetItemName(loc) or item end
            end)
            local disp = sf.ItemDisplay
            put(disp and (disp.ItemButton or disp), "Item to sell: " .. tostring(item), "read")
            put(sf.QuantityInput and sf.QuantityInput.InputBox, "Quantity box", "edit")
            local function money(m, what)
                local mf = m and (m.MoneyInputFrame or m)
                if not mf then return end
                put(mf.GoldBox, what .. ", gold", "edit"); put(mf.SilverBox, what .. ", silver", "edit"); put(mf.CopperBox, what .. ", copper", "edit")
            end
            money(sf.PriceInput, "Price"); money(sf.SecondaryPriceInput, "Bid")
            put(sf.PostButton, "Post", "button")
            -- anything else on the Sell screen with words or a box (the game may differ from the names above)
            local function scan(fr, depth)
                if depth > 7 then return end
                for _, c in ipairs({ fr:GetChildren() }) do
                    if c.IsVisible and c:IsVisible() and not seen[c] then
                        local ty = c.GetObjectType and c:GetObjectType()
                        local tx = ty == "Button" and c.GetText and c:GetText()
                        if ty == "EditBox" then put(c, (c.IsNumeric and c:IsNumeric()) and "Number box" or "Text box", "edit")
                        elseif type(tx) == "string" and tx:find("%a") then put(c, tx, "button")
                        else scan(c, depth + 1) end
                    end
                end
            end
            scan(sf, 0)
        end) end
        -- v219 A: the tabs at the bottom, their own line, left to right; select presses the tab
        pcall(function()
            local tabs = AuctionHouseFrame.Tabs or { _G.AuctionHouseFrameBuyTab, _G.AuctionHouseFrameSellTab, _G.AuctionHouseFrameAuctionsTab }
            local fallback = { "Buy", "Sell", "Auctions" }
            for k, t in ipairs(tabs) do
                if t and t.IsVisible and t:IsVisible() and t:GetLeft() then
                    local tx = t.GetText and t:GetText()
                    if type(tx) ~= "string" or not tx:find("%a") then tx = fallback[k] or ("tab " .. k) end
                    list[#list + 1] = { fr = t, group = ZenVCIAHS.TABS, name = tx .. " tab", ahTab = true, x = t:GetLeft(), y = t:GetTop() or 0 }
                end
            end
        end)
        table.sort(list, function(a, b)
            if a.group ~= b.group then return a.group < b.group end
            if a.group == 0 or a.group == ZenVCIAHS.TABS then return a.x < b.x end   -- v84 the search row: left to right (v219 the tabs too)
            if a.y == b.y then return a.x < b.x end   -- v219 side by side (gold before silver): left to right
            return a.y > b.y
        end)
    end)
    return list
end
-- up/down: the next row in the same list; left/right: the row at about the same height in the next list (categories <-> results)
local function ahNeighbour(list, i, dir)
    local cur = list[i]
    if not cur then return 1 end
    -- v84 the search row (line 0)
    local function nearestIn(g, top)
        local best, bd
        for k, e in ipairs(list) do
            if e.group == g then
                local d = top and -e.y or math.abs(e.x - cur.x)
                if not best or d < bd then best, bd = k, d end
            end
        end
        return best
    end
    if cur.group == 0 then
        if dir == "left" or dir == "right" then
            local k = i + (dir == "right" and 1 or -1)
            if list[k] and list[k].group == 0 then return k end
            return i
        end
        if dir == "down" then return nearestIn(1, true) or i end
        return i
    end
    -- v219 the tabs line: left / right along it, up back to the nearest row above, down stays
    if cur.group == ZenVCIAHS.TABS then
        if dir == "left" or dir == "right" then
            local k = i + (dir == "right" and 1 or -1)
            if list[k] and list[k].group == ZenVCIAHS.TABS then return k end
            return i
        end
        if dir == "up" then
            local best, bd
            for k, e in ipairs(list) do
                if e.group ~= ZenVCIAHS.TABS and e.group ~= 0 then
                    local d = math.abs(e.x - cur.x) + math.abs(e.y - cur.y)
                    if not best or d < bd then best, bd = k, d end
                end
            end
            return best or nearestIn(0) or i
        end
        say1("these are the tabs: move left or right")
        return i
    end
    if dir == "up" and not (list[i - 1] and list[i - 1].group == cur.group) then
        local k = nearestIn(0)
        if k then return k end
    end
    if dir == "up" or dir == "down" then
        local k = i + (dir == "down" and 1 or -1)
        if cur.buyBtn then   -- v233 the buying screen's buttons: greyed-out ones are passed over
            while list[k] and list[k].group == cur.group and list[k].off do k = k + (dir == "down" and 1 or -1) end
        end
        if list[k] and list[k].group == cur.group then return k end
        if dir == "down" then   -- v219: past the end of a list, the tabs line
            local best, bd
            for k2, e in ipairs(list) do
                if e.group == ZenVCIAHS.TABS then
                    local d = e.x   -- always the first tab (leftmost), the same place every time
                    if not best or d < bd then best, bd = k2, d end
                end
            end
            if best then return best end
        end
        say1(dir == "down" and "end of this list" or "top of this list")   -- v85: scrolling is done by the list's own arrows (aimed keys)
        return i
    end
    local want = cur.group + (dir == "right" and 1 or -1)
    -- v233 (user: "i wanted to go right but needed to direct it to move down to go that right space to the buyout key"): the buying screen's buttons
    -- are the next line to the right; move right goes to Buyout (or Buy Now), else the first button that can be pressed now (the Back button and a
    -- greyed-out Bid were nearer in height and took the outline before)
    do
        local buy, first
        for k, e in ipairs(list) do
            if e.group == want and e.buyBtn then
                if e.isBuy and not buy then buy = k end   -- v234 Buyout even while greyed (it waits for a row to be chosen)
                if not first and not e.off then first = k end
            end
        end
        if buy or first then return buy or first end
    end
    local best, bestDy
    for k, e in ipairs(list) do
        if e.group == want then
            local dy = math.abs(e.y - cur.y)
            if not best or dy < bestDy then best, bestDy = k, dy end
        end
    end
    if not best then say1(dir == "right" and "no list further right" or "no list further left") end
    return best or i
end

-- the slot one step away on screen: left/right stay in the row, up/down go to the nearest slot in the next row
local function bagNeighbour(list, i, dir)
    local cur = list[i]
    if not cur then return 1 end
    if dir == "left" then return math.max(1, i - 1) end
    if dir == "right" then return math.min(#list, i + 1) end
    local best, bestRowY, bestDx
    for k, e in ipairs(list) do
        local below = cur.y - e.y > 6
        local above = e.y - cur.y > 6
        if (dir == "down" and below) or (dir == "up" and above) then
            local rowDist = math.abs(cur.y - e.y)
            local dx = math.abs(e.x - cur.x)
            if not best or rowDist < bestRowY - 6 or (math.abs(rowDist - bestRowY) <= 6 and dx < bestDx) then best, bestRowY, bestDx = k, rowDist, dx end
        end
    end
    return best or i
end

-- v63 (2026-11-07, user: "READ PANEL should work for these panels that are NOT trade or vendor windows"): the open panel's buttons as an outline list.
-- First the spellbook: each spell on the page, with its position (for up/down/left/right) and its spellbook slot (for its tooltip).
local function panelSlots()
    local list = {}
    pcall(function()
        if isUp("SpellBookFrame") then
            for k = 1, 12 do
                local b = _G["SpellButton" .. k]
                local label = _G["SpellButton" .. k .. "SpellName"]
                local name = label and label.GetText and label:GetText()
                if b and b.IsVisible and b:IsVisible() and name and name ~= "" then
                    local id = GetSpellInfo and select(7, GetSpellInfo(name))
                    list[#list + 1] = { fr = b, spellID = id, name = name, x = b:GetLeft() or 0, y = b:GetTop() or 0 }
                end
            end
        end
    end)
    return list
end

-- v91 (2026-11-09, user: "can we put a number pad on screen for the Quantity or number fields and use the MOVE function within it with a BACKSPACE
-- and DONE key ... and then the same for just letters"; "ENTER works"). "select" on a search or quantity box opens our own keypad: numbers like a
-- phone (1-9, Backspace, 0, Done) or the letters A to Z with Space, Backspace and Done. The move commands walk the outline over its keys; "enter"
-- (or "select") presses the outlined key. The key goes straight into that one box (nothing is typed on the keyboard, so no letter can set off a
-- game shortcut). Done closes the pad and puts the outline back on the box.
pad.frame, pad.keys, pad.box, pad.numeric, pad.back = nil, {}, nil, false, nil   -- declared above lightUp (v91)
local PAD_NUM = { { "1", "2", "3" }, { "4", "5", "6" }, { "7", "8", "9" }, { "Backspace", "0", "Done" } }
-- v92 (2026-11-09, user: "shouldnt letters keys be qwerty" ... "maybe make a choice"): two letter layouts, QWERTY first; the last key of the bottom row
-- switches to the other one and the choice is remembered (saved as _padLayout)
local PAD_ABC = { { "A", "B", "C", "D", "E", "F", "G" }, { "H", "I", "J", "K", "L", "M", "N" }, { "O", "P", "Q", "R", "S", "T", "U" },
    { "V", "W", "X", "Y", "Z" }, { "Space", "Backspace", "Done", "123", "QWERTY" } }
local PAD_QWERTY = { { "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P" }, { "A", "S", "D", "F", "G", "H", "J", "K", "L" },
    { "Z", "X", "C", "V", "B", "N", "M" }, { "Space", "Backspace", "Done", "123", "ABC" } }
-- v231 (user: "a way to get to the numbers and then back to letters"): 123 on a letter pad opens these numbers; Letters goes back to the letter layout
local PAD_NUM_L = { { "1", "2", "3" }, { "4", "5", "6" }, { "7", "8", "9" }, { "Space", "0", "Backspace" }, { "Done", "Letters" } }
local function padLetters() return (ZenVCIExportDB._padLayout == "abc") and PAD_ABC or PAD_QWERTY end
local function padBuild(rows)
    if not pad.frame then
        pad.frame = CreateFrame("Frame", "ZenVCIKeypad", UIParent)
        pad.frame:SetFrameStrata("DIALOG")
        local bg = pad.frame:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.85)
    end
    for _, k in ipairs(pad.keys) do k:Hide() end
    pad.keys = {}
    local size, gap = 54, 6
    local cols = 0
    for _, r in ipairs(rows) do cols = math.max(cols, #r) end
    local y = -gap
    local widest = 0   -- v231 the frame is as wide as its widest row (the letter pads' bottom row grew)
    for ri, r in ipairs(rows) do
        local x = gap
        for _, label in ipairs(r) do
            local w = pad.names and 300 or ((#label > 1) and (size * 2 + gap) or size)   -- v98 names are wide keys
            local k = CreateFrame("Button", nil, pad.frame)
            -- v357 (user, 2026-12-22: "I need the mouse to be able to click the letters"; "one click per letter yes"): every key of the pad, wherever the pad is used
            k:RegisterForClicks("LeftButtonUp")
            local idx = #pad.keys + 1
            k:SetScript("OnClick", function() if not pad.box then return end mark.kind, mark.i = "pad", idx; pad.press() end)
            k:SetSize(w, size); k:SetPoint("TOPLEFT", pad.frame, "TOPLEFT", x, y)
            local t = k:CreateTexture(nil, "ARTWORK"); t:SetAllPoints(); t:SetColorTexture(0.18, 0.18, 0.18, 1)
            local fs = k:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge"); fs:SetPoint("CENTER"); fs:SetText(label)
            k.padKey = label
            pad.keys[#pad.keys + 1] = k
            x = x + w + gap
        end
        widest = math.max(widest, x)
        y = y - size - gap
    end
    -- v231 (user: "maybe put dictation as a key on the pads? and stop dictation too"): the add-on cannot start VCFI's listening, so the pad shows the words
    if not pad.foot then pad.foot = pad.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); pad.foot:SetJustifyH("LEFT") end
    local footOn = not pad.names and not pad.numeric and pad.from ~= "whisper"
    local footH = 0
    if footOn then
        pad.foot:ClearAllPoints(); pad.foot:SetPoint("TOPLEFT", pad.frame, "TOPLEFT", gap, y - 2); pad.foot:SetWidth(math.max(widest, cols * (size + gap) + gap + size) - gap * 2)
        pad.foot:SetText(QG.say(QG.tr("Say {Dictation:dictation} to speak into this box, then {Dictation Send:send} or {Keypad Enter:enter}")))
        pad.foot:Show(); footH = (pad.foot:GetStringHeight() or 16) + 8
    else pad.foot:Hide() end
    pad.frame:SetSize(pad.names and (300 + gap * 2) or math.max(widest, cols * (size + gap) + gap + size), #rows * (size + gap) + gap + footH)
    pad.frame:ClearAllPoints(); pad.frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 300)
    pad.frame:SetClampedToScreen(true)
    pad.frame:Show()
end
local function padSlots()
    local list = {}
    for _, k in ipairs(pad.keys) do
        list[#list + 1] = { fr = k, padKey = k.padKey, name = k.padKey, x = k:GetLeft() or 0, y = k:GetTop() or 0 }
    end
    return list
end
local function padOpen(box, backI, from, names)
    pad.box, pad.back, pad.from = box, backI, from or "ah"   -- v95 from: "ah" or "trade"
    pad.numeric = box.IsNumeric and box:IsNumeric() and true or false
    pad.names = (names and #names > 0) and true or false   -- v98 the To box of a mail: a list of names first
    if pad.names then
        pcall(function() if C_FriendList and C_FriendList.ShowFriends then C_FriendList.ShowFriends() end end)   -- v146 the game loads its friend list from its server
        pad.stage = "choose"   -- v143 three choices first
        padBuild(TM.mailChoiceRows(box))
    else
        padBuild(pad.numeric and PAD_NUM or padLetters())
    end
    mark.kind, mark.i = "pad", 1
    say1((pad.names and "To: choose Type a name, Your characters or Saved names: {Move Down:move down}, then {Select:select}") or (pad.numeric and "number pad: move to a number, say {Keypad Enter:enter}. Done when finished") or "letter pad: move to a letter, say {Keypad Enter:enter}. Done when finished. 123 for numbers. Say {Dictation:dictation} to speak into the box")
end
local function padClose(toBox)
    if pad.frame then pad.frame:Hide() end
    local back = pad.back
    local box0 = pad.box
    pad.box = nil
    -- v118 (2026-11-11, user: "TARGETTED IF THERE IS A TARGET OTHERWISE OUR KEYBOARD FROM MAIL AND AH"): the name spelled on the keypad opens the whisper
    if pad.from == "goto" then   -- v242 the go to search: Done runs it; an empty box waits (dictation is coming)
        local q = box0 and box0.GetText and box0:GetText() or ""
        mark.kind, mark.i = nil, 0
        markerOff()
        if pad.dictWait then return end   -- v259 (VCF 342) dictation is starting: the box stays, with whatever is spelled in it
        if toBox and q ~= "" then pcall(ZenVCIGoto.searchRun, q) else pcall(ZenVCIGoto.sboxClose) end   -- nothing in it, or the pad was closed: the box goes too
        return
    end
    if pad.from == "whisper" then
        local name = box0 and box0.GetText and (box0:GetText() or ""):gsub("%s+", "") or ""
        if box0 and box0.Hide then box0:Hide() end
        mark.kind, mark.i = nil, 0
        markerOff()
        if toBox and name ~= "" then pcall(function() ChatFrame_OpenChat("/w " .. name .. " ") end) end
        return
    end
    if toBox and pad.from == "trade" and TM.tradeOpen() then   -- v95
        TM.tradeMoneyApply()
        mark.kind, mark.i = "trade", back or 1
        lightUp(TM.tradeSlots())
    elseif toBox and pad.from == "mail" and TM.mailOpen() then   -- v95
        mark.kind, mark.i = "mail", back or 1
        lightUp(TM.mailSlots())
    elseif toBox and ahOpen() then
        mark.kind, mark.i = "ah", back or 1
        lightUp(ahSlots())
    else
        mark.kind, mark.i = nil, 0
        markerOff()
    end
end
local function padPress()
    if EM.on then EM.pick(-1) return end   -- v120 edit layout: previous piece
    if mark.kind ~= "pad" or not pad.box then
        say1("open a keypad first: {Start Move:start move}, move to the search box or a quantity box, then say {Select:select}")
        return
    end
    local e = padSlots()[mark.i]
    if not e then return end
    local box, k = pad.box, e.padKey
    pcall(function()
        if pad.names then   -- v98 (v143 three choices, then a list of names; v148 Saved names in place of the friends list, Save and Remove)
            local function choices() pad.stage = "choose"; padBuild(TM.mailChoiceRows(box)); mark.i = 1; lightUp(padSlots()); say1("To: choose Type a name, Your characters or Saved names: {Move Down:move down}, then {Select:select}") end
            local function savedList()
                local list = TM.savedNames()
                if #list == 0 then say1("no saved names yet: choose Type a name and type it; when you finish, you are asked whether to save it") choices() return end
                local rows = {}
                for _, n in ipairs(list) do rows[#rows + 1] = { n } end
                rows[#rows + 1] = { "Remove a name" }
                rows[#rows + 1] = { "Back" }
                pad.stage = "saved"; padBuild(rows); mark.i = 1; lightUp(padSlots())
                say1(#list .. " saved names: {Move Down:move down} to one and say {Select:select}. Remove a name is at the end")
            end
            if k == "Back" then
                if pad.stage == "remove" then savedList() return end
                if pad.stage == "names" or pad.stage == "saved" then choices() return end
                padClose(true) return
            end
            if pad.stage == "choose" and k:find("^Save and select ") then   -- saves the typed name and keeps it in the To box, the list closes
                local nm = k:sub(17)
                local list = TM.savedNames()
                list[#list + 1] = nm
                table.sort(list, function(x, y) return x:lower() < y:lower() end)
                TM.typedName = nil
                box:SetText(nm)
                say1("saved: " .. nm)
                say1("to: " .. nm)
                padClose(true)
                return
            end
            if pad.stage == "choose" and k:find("^Save ") then
                local nm = k:sub(6)
                local list = TM.savedNames()
                list[#list + 1] = nm
                table.sort(list, function(x, y) return x:lower() < y:lower() end)
                say1("saved: " .. nm)
                TM.typedName = nil
                choices()
                return
            end
            if pad.stage == "choose" and k == "Saved names" then savedList() return end
            if pad.stage == "saved" and k == "Remove a name" then
                local rows = {}
                for _, n in ipairs(TM.savedNames()) do rows[#rows + 1] = { "Remove: " .. n } end
                rows[#rows + 1] = { "Back" }
                pad.stage = "remove"; padBuild(rows); mark.i = 1; lightUp(padSlots())
                say1("move to the name to remove and say {Select:select}. Back keeps them all")
                return
            end
            if pad.stage == "remove" then
                local nm = k:match("^Remove: (.+)$")
                local list = TM.savedNames()
                for i = #list, 1, -1 do if nm and list[i] == nm then table.remove(list, i) end end
                if nm then say1("removed: " .. nm) end
                if #list == 0 then choices() else savedList() end
                return
            end
            if pad.stage == "choose" and k == "Your characters" then
                local list = TM.myChars()
                if #list == 0 then say1("none of your other characters on this realm are known yet: each one must log in once with the helper") return end
                local rows = {}
                for _, n in ipairs(list) do rows[#rows + 1] = { n } end
                rows[#rows + 1] = { "Back" }
                pad.stage = "names"; padBuild(rows); mark.i = 1; lightUp(padSlots())
                say1(#list .. " names: {Move Down:move down} to one and say {Select:select}. Back goes back to the three choices")
                return
            end
            if k == "Type a name" then
                pad.names = false
                box:SetText("")
                padBuild(padLetters()); mark.i = 1
                say1("letter pad: move to a letter, say {Keypad Enter:enter}. Done when finished")
                lightUp(padSlots())
                return
            end
            TM.typedName = nil   -- v148 chosen from a list, not typed
            box:SetText(k)
            say1("to: " .. k)
            padClose(true)
            return
        end
        if k == "Done" then
            local b0, back0 = pad.box, pad.back
            local typed = (b0 == _G.SendMailNameEditBox) and b0.GetText and (b0:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
            padClose(true)
            if typed ~= "" then   -- v148 a name typed into the To box: ask once whether to save it
                local have = false
                for _, n in ipairs(TM.savedNames()) do if n:lower() == typed:lower() then have = true end end
                if not have then
                    TM.typedName = typed
                    padOpen(b0, back0, "mail", TM.mailNames())
                    for kk, e in ipairs(padSlots()) do if e.padKey == "Save and select " .. typed then mark.i = kk end end
                    lightUp(padSlots())
                    say1("save " .. typed .. " in Saved names? Say {Select:select} on Save and select to save it and send to it, {Move Down:move down} for Save only, or Back to skip")
                end
            end
            return
        end
        if k == "123" or k == "Letters" then   -- v231 numbers on a letter pad, and back
            padBuild((k == "123") and PAD_NUM_L or padLetters())
            local list = padSlots()
            for i, x in ipairs(list) do if x.padKey == ((k == "123") and "Letters" or "123") then mark.i = i end end
            say1((k == "123") and "numbers: Letters goes back to the letters" or "letters: 123 goes to the numbers")
            lightUp(list)
            return
        end
        if k == "ABC" or k == "QWERTY" then   -- v92 switch the letter layout, keep the outline on the switch key
            ZenVCIExportDB._padLayout = (k == "ABC") and "abc" or "qwerty"
            padBuild(padLetters())
            local list = padSlots()
            for i, x in ipairs(list) do if x.padKey == "ABC" or x.padKey == "QWERTY" then mark.i = i end end
            say1((k == "ABC") and "letters in A B C order" or "letters in keyboard order")
            lightUp(list)
            return
        end
        if k == "Backspace" then
            local t = box:GetText() or ""
            box:SetText(t:sub(1, -2))
        elseif k == "Space" then box:Insert(" ")
        else box:Insert(k:lower()) end
        lightUp(padSlots())
    end)
end
pad.press = padPress   -- v357 for a click on a key

-- v63 (2026-11-07, user: "I want a START MOVE command that puts the box IN PLACE. this way STOP MOVE makes sense and SWITCH MOVE can replace the switch command")
-- The outline goes onto what is open: the spellbook (or another panel), else a vendor, else the bags, else a talk window.
-- v123 LOOK ONLY: what the map shows, by name, for building start move on the map and its quest log. Reads only; nothing is pressed or set.
-- v124 "move my box" on the map: the other side, on the same quest when it is there too
function QG.flip()
    local fromLog = mark.kind == "qlog"
    local before = (fromLog and QG.qlogLines() or QG.mapPins())[mark.i]
    local list = fromLog and QG.mapPins() or (QG.qlogOpen() and QG.qlogLines() or {})
    if #list == 0 then say1(fromLog and "there are no quest markers on this map" or "the quest log is not open beside the map") return end
    mark.kind, mark.i = fromLog and "qmap" or "qlog", 1
    if before and before.questID then for k, e in ipairs(list) do if e.questID == before.questID then mark.i = k break end end end
    lightUp(list)
end
local MAPLOOK = {}
-- v128 LOOK ONLY for trainer and profession windows (see the note at v128 above startMoveStep's fallback)
function MAPLOOK.window(quiet)
    local roots = {}
    for _, nm in ipairs({ "ClassTrainerFrame", "TradeSkillFrame", "ProfessionsFrame", "CraftFrame", "TrainerFrame", "QuestFrame" }) do   -- v132 QuestFrame (reward choices)
        local fr = _G[nm]
        if fr and fr.IsVisible and fr:IsVisible() then roots[#roots + 1] = nm end
    end
    if #roots == 0 then   -- a window by another name: any shown window whose name speaks of trainers, professions or crafting
        for _, fr in ipairs({ UIParent:GetChildren() }) do
            local nm = not (fr.IsForbidden and fr:IsForbidden()) and fr.GetName and fr:GetName()   -- v176 (2026-11-18, user: "Yes, build it"): never touch a window the game marks forbidden to add-ons
            if nm and fr.IsVisible and fr:IsVisible() and (nm:find("Trainer") or nm:find("Profession") or nm:find("TradeSkill") or nm:find("Craft")) then roots[#roots + 1] = nm end
        end
    end
    if #roots == 0 then return false end
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), roots = roots, frames = {}, api = {} }
    pcall(function()
        local seen, n = {}, 0
        local function nameOf(fr)
            local nm = fr.GetName and fr:GetName()
            if not nm and fr.GetDebugName then local ok, d = pcall(fr.GetDebugName, fr); if ok then nm = d end end
            return nm or "?"
        end
        local function walk(fr, depth)
            if n >= 260 or seen[fr] or depth > 6 then return end
            if fr.IsForbidden and fr:IsForbidden() then return end   -- v176 (2026-11-18, user: "Yes, build it"): never touch a window the game marks forbidden to add-ons
            seen[fr] = true
            if not (fr.IsVisible and fr:IsVisible()) then return end
            local w, h = fr.GetWidth and fr:GetWidth() or 0, fr.GetHeight and fr:GetHeight() or 0
            local txt = fr.GetText and select(2, pcall(fr.GetText, fr)) or nil
            n = n + 1
            rec.frames[n] = string.rep(" ", depth) .. nameOf(fr) .. " | " .. tostring(fr.GetObjectType and fr:GetObjectType()) .. string.format(" | %dx%d", w, h)
                .. ((type(txt) == "string" and txt ~= "") and (" | " .. txt:sub(1, 40)) or "") .. (fr.GetElementData and " | data" or "")
            for _, c in ipairs({ fr:GetChildren() }) do walk(c, depth + 1) end
        end
        for _, nm in ipairs(roots) do walk(_G[nm], 0) end
        for _, fn in ipairs({ "GetNumTrainerServices", "GetTrainerServiceInfo", "SelectTrainerService", "BuyTrainerService", "GetNumTradeSkills",
                              "GetTradeSkillInfo", "SelectTradeSkill", "DoTradeSkill", "GetNumCrafts", "GetCraftInfo" }) do
            rec.api[#rec.api + 1] = fn .. "=" .. type(_G[fn])
        end
        rec.api[#rec.api + 1] = "C_TradeSkillUI=" .. type(C_TradeSkillUI)
        if C_TradeSkillUI then for _, fn in ipairs({ "GetAllRecipeIDs", "GetRecipeInfo", "GetFilteredRecipeIDs", "OpenTradeSkill", "GetCategories" }) do rec.api[#rec.api + 1] = "C_TradeSkillUI." .. fn .. "=" .. type(C_TradeSkillUI[fn]) end end
        if GetNumTrainerServices then rec.api[#rec.api + 1] = "trainer services=" .. tostring(GetNumTrainerServices()) end
        if GetNumQuestChoices then rec.api[#rec.api + 1] = "quest choices=" .. tostring(GetNumQuestChoices()) end   -- v132
    end)
    ZenVCIExportDB._windowLook = rec
    if not quiet and DEFAULT_CHAT_FRAME then ZenVCIChat("|cff2ee6d6VCFI:|r this window was noted for the voice commander (nothing was pressed). Close the game as usual to save the note.") end
    return true
end
function MAPLOOK.run(quiet)
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), frames = {}, pins = {}, api = {} }
    pcall(function()
        local seen, n = {}, 0
        local function nameOf(fr)
            local nm = fr.GetName and fr:GetName()
            if not nm and fr.GetDebugName then local ok, d = pcall(fr.GetDebugName, fr); if ok then nm = d end end
            return nm or "?"
        end
        local function walk(fr, depth)
            if n >= 160 or seen[fr] or depth > 4 then return end
            seen[fr] = true
            if not (fr.IsVisible and fr:IsVisible()) then return end
            local w, h = fr.GetWidth and fr:GetWidth() or 0, fr.GetHeight and fr:GetHeight() or 0
            local txt = fr.GetText and select(2, pcall(fr.GetText, fr)) or nil
            n = n + 1
            rec.frames[n] = string.rep(" ", depth) .. nameOf(fr) .. " | " .. tostring(fr.GetObjectType and fr:GetObjectType()) .. string.format(" | %dx%d", w, h) .. ((type(txt) == "string" and txt ~= "") and (" | " .. txt:sub(1, 40)) or "")
            for _, c in ipairs({ fr:GetChildren() }) do walk(c, depth + 1) end
        end
        for _, nm in ipairs({ "WorldMapFrame", "QuestMapFrame", "QuestLogFrame", "QuestScrollFrame", "QuestLogDetailFrame" }) do
            local fr = _G[nm]
            rec.api[#rec.api + 1] = nm .. "=" .. (fr and ((fr.IsVisible and fr:IsVisible()) and "shown" or "hidden") or "missing")
            if fr and fr.IsVisible and fr:IsVisible() and n < 160 then walk(fr, 0) end
        end
        local qc = _G.QuestScrollFrame and QuestScrollFrame.Contents   -- v124 the quest list's own lines (deeper than the walk above reaches)
        if qc then n = math.min(n, 140); seen[qc] = nil; walk(qc, 0) end
        for _, fn in ipairs({ "GetQuestLogSelection", "SelectQuestLogEntry", "GetNumQuestLogEntries", "QuestLog_SetSelection", "QuestMapFrame_ShowQuestDetails" }) do
            rec.api[#rec.api + 1] = fn .. "=" .. type(_G[fn])
        end
        rec.api[#rec.api + 1] = "C_QuestLog.GetNumQuestLogEntries=" .. type(C_QuestLog and C_QuestLog.GetNumQuestLogEntries)
        rec.api[#rec.api + 1] = "C_QuestLog.SetSelectedQuest=" .. type(C_QuestLog and C_QuestLog.SetSelectedQuest)
        local m = _G.WorldMapFrame
        if m and m.pinPools then
            for template, pool in pairs(m.pinPools) do
                local count = 0
                if pool.EnumerateActive then for _ in pool:EnumerateActive() do count = count + 1 end end
                if count > 0 then rec.pins[#rec.pins + 1] = tostring(template) .. " x" .. count end
            end
        end
        if m and m.GetMapID then rec.api[#rec.api + 1] = "mapID=" .. tostring(m:GetMapID()) end
    end)
    ZenVCIExportDB._mapLook = rec
    if not quiet and DEFAULT_CHAT_FRAME then ZenVCIChat("|cff2ee6d6VCFI:|r the map's windows were noted for the voice commander (nothing was pressed). Close the game as usual to save the note.") end
end

local function startMoveStep()
    if QG.trainerOpen() then pcall(MAPLOOK.window, true) end   -- v129 the trainer window's names, noted quietly
    if isUp("WorldMapFrame") then   -- v124 the map: its quest log side first, then ("move my box") the quest markers
        MAPLOOK.run(true)   -- the quiet record stays, in case some lines are built differently
        if QG.qdetails() then   -- v295 a quest's open page (the list is hidden then): its buttons
            local l = QG.qdetailLines()
            if #l > 0 then
                mark.kind, mark.i = "qdetail", 1
                lightUp(l)
                say1("quest page: {Move Up:move up} or {Move Down:move down}, {Select:select} presses the outlined button")
                return
            end
        end
        local list, kind = QG.qlogOpen() and QG.qlogLines() or {}, "qlog"
        if #list == 0 then list, kind = QG.mapPins(), "qmap" end
        if #list == 0 then say1("nothing on the map to move to: no quests in the quest log or on this map") return end
        mark.kind, mark.i = kind, 1
        lightUp(list)
        say1(kind == "qlog" and "quest log: {Move Up:move up} or {Move Down:move down}, {Select:select} opens the quest, {Move My Box:move my box} goes to the map" or "map: {Move Up:move up} or {Move Down:move down}, {Select:select} shows that quest, {Move My Box:move my box} goes back to the quest log")
        return
    end
    ZenVCIExportDB._lastAct = date("%H:%M:%S") .. " start move"
    local tries = {
        { "qreward", function() return TM.qrewardOpen() and TM.qrewardSlots() or {} end },   -- v106
        { "qgreet", qgreetLines },   -- v122 an NPC's list of quests
        { "prof", function() return QG.profOpen() and QG.profLines() or {} end },   -- v130 the professions window's recipes
        { "profbook", function() return QG.profBookOpen() and QG.profBookLines() or {} end },   -- v132 the professions OVERVIEW page
        { "trainer", function() return QG.trainerOpen() and QG.trainerLines() or {} end },   -- v129 a trainer's list
        { "trade", function() return TM.tradeOpen() and TM.tradeSlots() or {} end },   -- v95
        { "mail", function() return TM.mailOpen() and TM.mailSlots() or {} end },   -- v95
        { "bank", function() return TM.bankOpen() and TM.bankSlots() or {} end },   -- v100
        { "gbank", function() return TM.gbankOpen() and TM.gbankSlots() or {} end },   -- v104
        { "taxi", function() return taxiOpen() and taxiSlots() or {} end },   -- v88
        { "ah", function() return ahOpen() and ahSlots() or {} end },   -- v77
        { "merchant", function() return merchantOpen() and merchantSlots() or {} end },
        { "bags", bagSlots },
        { "char", QG.charSlots },   -- v177 the character pane
        { "sbook", QG.sbookSlots },   -- v178 the spellbook
        { "tal", QG.talSlots },   -- v179 the talents
        { "gossip", function() return isUp("GossipFrame") and gossipLines() or {} end },
    }
    -- v175 (2026-11-18, user: "Yes, build it"): start move gave no hint on talents, spellbook and character, in both modes. Each check now runs on its own;
    -- a check that fails is recorded (its name and the game's error) and the rest carry on, so the hint still shows.
    local look = {}
    for _, t in ipairs(tries) do
        local okT, list = pcall(t[2])
        if not okT then look[#look + 1] = t[1] .. " FAILED: " .. tostring(list); list = {} end
        if type(list) ~= "table" then list = {} end
        if #list > 0 then look[#look + 1] = t[1] .. " " .. #list end
        ZenVCIExportDB._startLook = date("%Y-%m-%d %H:%M:%S") .. " " .. table.concat(look, " / ")
        if #list > 0 then
            mark.kind, mark.i = t[1], 1
            if t[1] == "mail" then mark.i = TM.mailFirst(list) end   -- v95
            if t[1] == "sbook" then mark.i = QG.sbookFirst(list) end   -- v178 begin on the first spell
            if t[1] == "ah" then for k, e in ipairs(list) do if e.group >= 1 then mark.i = k break end end end   -- v84: begin on the categories, not the search row
            lightUp(list)
            if t[1] == "tal" then local u = QG.talUnspent(); if u then say1(u .. " unspent talents") end end   -- v223
            return
        end
    end
    if QG.talOpen() and #QG.talSlots() == 0 then QG.spellsLook() end   -- v179 noted only when no talent could be read
    if QG.spellsLook() then say1("talents and spellbook: noted for the voice commander. MOVE here comes next.") return end   -- v177
    local okW, noted = pcall(MAPLOOK.window)
    if not okW then look[#look + 1] = "window note FAILED: " .. tostring(noted); noted = false end
    ZenVCIExportDB._startLook = date("%Y-%m-%d %H:%M:%S") .. " " .. (#look > 0 and table.concat(look, " / ") or "every check ran, nothing found")
    if noted then return end   -- v128 a trainer or professions window: noted, look only, for now
    say1("open your bags, a vendor, a trainer, your professions, the auction house, a flight map, a talk window or a quest list first, then say {Start Move:start move}")
end

-- v141 QUEST LOG OPTIONS (user 2026-11-16): the details page of a quest in the quest log, its Abandon and Share buttons (found by name, else by their words)
function QG.qdetails()
    local q = _G.QuestMapFrame
    local df = q and (q.DetailsFrame or (q.QuestsFrame and q.QuestsFrame.DetailsFrame))
    if not (df and df.IsVisible and df:IsVisible()) then return nil end
    return df
end
function QG.qdetailID()   -- v141 (put back in v144: "options" needs it) the quest whose details page is open
    local id = QuestMapFrame_GetDetailQuestID and QuestMapFrame_GetDetailQuestID()
    if (not id or id == 0) and C_QuestLog and C_QuestLog.GetSelectedQuest then id = C_QuestLog.GetSelectedQuest() end
    return (id and id ~= 0) and id or nil
end
-- v295 (user, 2026-12-03: "START MOVE and being able to navigate to then SELECT the right button is the way to go because sharing it might be what
-- is wanted"): a quest's open page in the quest log. START MOVE outlines its own buttons, top to bottom; select is the game's own click on the outlined one.
function QG.qdetailLines()
    local list = {}
    pcall(function()
        local df = QG.qdetails()
        if not df then return end
        local function add(b, name, hint, offHint)
            if b and b.IsVisible and b:IsVisible() then
                local t = b.GetText and b:GetText()
                if type(t) ~= "string" or t == "" then t = name end
                local off = b.IsEnabled and not b:IsEnabled()
                list[#list + 1] = { fr = b, name = QG.plain(t) .. (off and " (not available now)" or ""), qdHint = off and ("The game has this switched off here" .. (offHint or "")) or hint }
            end
        end
        local bf = df.BackFrame
        local back = (bf and (bf.BackButton or bf.Button)) or df.BackButton
        if not back and bf then for _, c in ipairs({ bf:GetChildren() }) do if c.IsVisible and c:IsVisible() and c.GetObjectType and c:GetObjectType() == "Button" then back = c break end end end
        add(back, "Back", "Say {Select:select} to go back to the list of quests")
        add(df.AbandonButton, "Abandon", "Say {Select:select} to abandon this quest. The game asks first: say {Accept invite:yes select} or {Decline invite:no don't}")
        add(df.ShareButton, "Share", "Say {Select:select} to share this quest with your party", ": sharing needs a party")
        add(df.TrackButton, "Track", "Say {Select:select} to track or untrack this quest")
    end)
    return list
end
function QG.qdetailOpen() return #QG.qdetailLines() > 0 end
-- v142 the game's own quest MENU (Untrack, Share Quest, Share in Chat, Abandon Quest ...), opened by a right-click on a quest line. Its lines, top to bottom.
function QG.qmenuLines()
    local list = {}
    pcall(function()
        local root
        if Menu and Menu.GetManager then local mgr = Menu.GetManager(); root = mgr and mgr.GetOpenMenu and mgr:GetOpenMenu() end
        if not root and _G.DropDownList1 and DropDownList1:IsVisible() then root = DropDownList1 end
        if not (root and root.IsVisible and root:IsVisible()) then return end
        local found = {}
        local function textOf(c)
            local t = c.GetText and c:GetText()
            if (type(t) ~= "string" or t == "") and c.fontString and c.fontString.GetText then t = c.fontString:GetText() end
            if (type(t) ~= "string" or t == "") and c.GetRegions then
                for _, r in ipairs({ c:GetRegions() }) do
                    if r.GetObjectType and r:GetObjectType() == "FontString" and r.IsVisible and r:IsVisible() and r.GetText and r:GetText() and r:GetText() ~= "" then t = r:GetText() break end
                end
            end
            return t
        end
        local function scan(fr, d)
            if d > 6 then return end
            for _, c in ipairs({ fr:GetChildren() }) do
                if c.IsVisible and c:IsVisible() then
                    local t = textOf(c)
                    if type(t) == "string" and t ~= "" and c.Click and c.GetTop and c:GetTop() then
                        local off = c.IsEnabled and not c:IsEnabled()
                        found[#found + 1] = { fr = c, top = c:GetTop(), plain = t, off = off, name = t .. (off and " (not available)" or "") }
                    else scan(c, d + 1) end
                end
            end
        end
        scan(root, 0)
        table.sort(found, function(x, y) return x.top > y.top end)
        list = found
    end)
    return list
end
function QG.qmenuOpen() return #QG.qmenuLines() > 0 end
-- v144 the game's own yes/no box (StaticPopup1..4): its visible buttons, left to right. Read only; the add-on never opens a box.
function QG.popupLines()
    local list = {}
    pcall(function()
        for n = 1, 4 do
            local f = _G["StaticPopup" .. n]
            if f and f.IsVisible and f:IsVisible() then
                for b = 1, 4 do
                    local btn = _G["StaticPopup" .. n .. "Button" .. b] or (f.ButtonContainer and f.ButtonContainer["Button" .. b])
                    if btn and btn.IsVisible and btn:IsVisible() then
                        local t = btn.GetText and btn:GetText()
                        -- v145 (user: "the hint text needs to say the full phrase that needed to be heard not JUST yes"): each button's line names the words that press it
                        local say = (b == 1 and ": say {Select:select} or {Accept invite:yes select}. To say no, say {Decline invite:no don't}") or (b == 2 and ": say {Select:select} or {Decline invite:no don't}. To say yes, say {Accept invite:yes select}")   -- v253 each button also names the way to the OTHER answer (user: wanted Cancel on Exit now and could not remember the words) or ": say {Select:select}"
                        list[#list + 1] = { fr = btn, name = ((type(t) == "string" and t ~= "") and t or ("button " .. b)) .. say, box = f, popB = b }
                    end
                end
                if #list > 0 then return end
            end
        end
    end)
    return list
end
function QG.popupOpen() return #QG.popupLines() > 0 end
-- v151 the game's loot rolls (GroupLootFrame1-4): each visible roll's buttons, in order Need, Greed, Pass (and any other the game shows). Read only.
function QG.rollFrames()
    local out = {}
    for n = 1, 4 do local f = _G["GroupLootFrame" .. n]; if f and f.IsVisible and f:IsVisible() then out[#out + 1] = f end end
    return out
end
function QG.rollButtons(f)
    local list = {}
    local item = "an item"
    pcall(function() local _, nm = GetLootRollItemInfo(f.rollID); if nm and nm ~= "" then item = nm end end)
    for _, b in ipairs({ { f.NeedButton, "Need", "{Roll Need:roll need}" }, { f.GreedButton, "Greed", "{Roll Greed:roll greed}" }, { f.DisenchantButton, "Disenchant", nil }, { f.TransmogButton, "Transmog", nil }, { f.PassButton, "Pass", "{Roll Pass:roll pass}" } }) do
        local btn = b[1]
        if btn and btn.IsVisible and btn:IsVisible() then
            local on = not (btn.IsEnabled and not btn:IsEnabled())
            list[#list + 1] = { fr = btn, kind = b[2], roll = f, name = item .. ": " .. b[2] .. (on and (": say {Select:select}" .. (b[3] and (" or " .. b[3]) or "")) or " (not possible on this item)"), off = not on }
        end
    end
    return list
end
function QG.rollLines() local f = QG.rollFrames()[1]; return f and QG.rollButtons(f) or {} end
function QG.rollOpen() return #QG.rollLines() > 0 end
function QG.popupText()
    local t
    pcall(function() for n = 1, 4 do local f = _G["StaticPopup" .. n]; if f and f:IsVisible() then local fs = _G["StaticPopup" .. n .. "Text"] or f.Text; t = fs and fs.GetText and fs:GetText() return end end end)
    return t
end
-- which line the spoken command wants: by the game's own words first, then by English words
function QG.qmenuWanted(list, want)
    if want == nil then return 1 end   -- v144 "options": the first line
    local words = (want == "abandon" and { ABANDON_QUEST, ABANDON_QUEST_ABBREV, "abandon" }) or (want == "share" and { SHARE_QUEST, SHARE_QUEST_ABBREV, "share quest" })
        or { "chat", "link" }
    for _, w in ipairs(words) do
        if type(w) == "string" and w ~= "" then
            for k, e in ipairs(list) do if e.plain == w then return k end end
            for k, e in ipairs(list) do if e.plain:lower():find(w:lower(), 1, true) then return k end end
        end
    end
    return 1
end
-- a moment after the right-click: the menu's lines become the outline's list, the outline on the wanted line, select aimed at it (the game's own click)
function QG.qmenuStart(want)
    local list = QG.qmenuLines()
    local texts = {}
    for _, e in ipairs(list) do texts[#texts + 1] = e.name end
    ZenVCIExportDB._qmenu = { at = date("%Y-%m-%d %H:%M:%S"), want = want, lines = texts }   -- what the game showed, for problems
    if #list == 0 then say1("the game's quest menu did not open, nothing was done") return end
    mark.kind, mark.i = "qmenu", QG.qmenuWanted(list, want)
    lightUp(list)
    local e = list[mark.i]
    if e and e.off then say1("the game has that option switched off here" .. (want == "share" and ": sharing needs a party and a quest the game will share" or "") .. ", nothing was done")
    else say1("say {Select:select} to choose it, or {Move Down:move down} for the other options. {Escape:escape} closes the menu") end
end
-- twice a second: with a quest line outlined in the quest log, the three keys RIGHT-click it (the game's own click opens the game's own menu)
function QG.qoptsAim()
    if InCombatLockdown() then return end
    local e
    if mark.kind == "qlog" and QG.qlogOpen() then e = QG.qlogLines()[mark.i] end
    local fr = e and e.questID and e.fr and e.fr.IsVisible and e.fr:IsVisible() and e.fr or nil
    for _, w in ipairs({ "abandon", "share", "link" }) do
        local text, sec = "/click zenvci" .. w .. "quest", "ZenVCIQMenu" .. w
        if fr then
            local key, id = keyFor(text)
            if key and key ~= "" and id then
                local f = secureClicker(sec)
                f:SetAttribute("clickbutton", fr)
                if not f.zvHooked then f.zvHooked = true; local ww = w; f:HookScript("PostClick", function() C_Timer.After(0.25, function() pcall(QG.qmenuStart, ww) end) end) end
                if GetBindingAction(key, true) ~= "CLICK " .. sec .. ":RightButton" then SetOverrideBindingClick(buttonOwner, true, key, sec, "RightButton") end
            end
        else aimKey(text) end
    end
    -- v144 "options" on a quest's details page: key 1 is the game's own Back (then the quest's line is outlined), key 2 opens the menu on it
    local df = QG.qdetails()
    local back
    if df then
        local bf = df.BackFrame
        back = (bf and (bf.BackButton or bf.Button)) or df.BackButton
        if not back and bf then for _, c in ipairs({ bf:GetChildren() }) do if c.IsVisible and c:IsVisible() and c.GetObjectType and c:GetObjectType() == "Button" then back = c break end end end
        if back and not (back.IsVisible and back:IsVisible()) then back = nil end
    end
    if back then
        QG.qoDetailID = QG.qdetailID()
        aimKey("/click zenvciquestoptions", "ZenVCIQOptBack", back)
        local f = secureClicker("ZenVCIQOptBack")
        if not f.zvHooked then f.zvHooked = true; f:HookScript("PostClick", function() C_Timer.After(0.15, function() pcall(function()
            local id = QG.qoDetailID
            local l = QG.qlogLines()
            for k, e in ipairs(l) do if id and e.questID == id then mark.kind, mark.i = "qlog", k; lightUp(l); QG.qoptsAim() return end end
        end) end) end) end
    else aimKey("/click zenvciquestoptions") end
    local menuLine = fr
    if menuLine then
        local key, id = keyFor("/click zenvciquestmenu")
        if key and key ~= "" and id then
            local f = secureClicker("ZenVCIQMenuopen")
            f:SetAttribute("clickbutton", menuLine)
            if not f.zvHooked then f.zvHooked = true; f:HookScript("PostClick", function() C_Timer.After(0.25, function() pcall(QG.qmenuStart, nil) end) end) end
            if GetBindingAction(key, true) ~= "CLICK ZenVCIQMenuopen:RightButton" then SetOverrideBindingClick(buttonOwner, true, key, "ZenVCIQMenuopen", "RightButton") end
        end
    else aimKey("/click zenvciquestmenu") end
    if QG.mapSel and mark.kind == nil then aimKey("/click zenvciselect"); QG.mapSel = nil end
end

-- v68: a quiet check twice a second. Reads only: which window is open and which vendor page shows. Nothing is pressed or set in the game's windows.
local lastPage
local mailLastSend   -- v95
C_Timer.NewTicker(0.5, function()
    pcall(QG.qoptsAim)   -- v141
    pcall(function()   -- v161 "create": the key presses the professions window's own Create button (the game's own click) while it shows and can be pressed
        if InCombatLockdown() then return end
        local cb = QG.profOpen() and ProfessionsFrame.CraftingPage.CreateButton
        if cb and cb.IsVisible and cb:IsVisible() and cb.IsEnabled and cb:IsEnabled() then aimKey("/click zenvcicreate", "ZenVCICreateGo", cb) else aimKey("/click zenvcicreate") end
    end)
    pcall(function()   -- v151 a loot roll: its buttons take the outline, once per roll; the roll keys press its own buttons
        local fr1 = QG.rollFrames()[1]
        local btns = fr1 and QG.rollButtons(fr1) or {}
        if not InCombatLockdown() then
            for _, w in ipairs({ "Need", "Greed", "Pass" }) do
                local target
                for _, e in ipairs(btns) do if e.kind == w and not e.off then target = e.fr end end
                if target then aimKey("/click zenvciroll" .. w:lower(), "ZenVCIRoll" .. w .. "Go", target) else aimKey("/click zenvciroll" .. w:lower()) end
            end
        end
        if #btns == 0 then QG.rollSeen = nil return end
        local key = tostring(fr1) .. tostring(fr1.rollID)
        if QG.rollSeen == key or mark.kind == "roll" or mark.kind == "popup" or InCombatLockdown() then return end
        QG.rollSeen = key
        mark.kind, mark.i = "roll", 1
        lightUp(btns)
        say1("loot roll: {Move Right:move right} through Need, Greed and Pass and say {Select:select}, or {Roll Need:roll need} / {Roll Greed:roll greed} / {Roll Pass:roll pass}")
    end)
    pcall(function()   -- v144 the game's own yes/no box: the outline goes on its buttons, once per box
        local l = QG.popupLines()
        if #l == 0 then QG.popSeen = nil return end
        local key = tostring(l[1].box) .. tostring(QG.popupText())
        if QG.popSeen == key or mark.kind == "popup" or InCombatLockdown() then return end
        QG.popSeen = key
        -- v236 (user: "if you decide no and you go back, your move box has left the building"): where the outline was, so "no" can put it back
        QG.popPrev = (mark.kind and mark.kind ~= "popup") and { kind = mark.kind, i = mark.i } or nil
        QG.popOpenedAt = GetTime and GetTime() or 0
        mark.kind, mark.i = "popup", 1
        lightUp(l)
        say1("the game asks: " .. tostring(QG.popupText() or "") .. " Say {Select:select} on the outlined button, {Move Right:move right} for the other one, or {Accept invite:yes select} / {Decline invite:no don't}")
    end)
    pcall(function()
        if armed.kind == "use" and isUp("MerchantFrame") then disarm() end   -- v74: a vendor opened, using would sell it
        if pad.frame and pad.frame:IsShown() and (mark.kind ~= "pad" or not (pad.box and pad.box:IsVisible())) then   -- v91
            pad.frame:Hide(); pad.box = nil
            if mark.kind == "pad" then mark.kind, mark.i = nil, 0; markerOff() end
        end
        -- v83: "select" stays aimed at the outlined Auction House row, "back" at the Auction House's Back button while one shows
        pcall(function()
            if ahSelTarget then
                if mark.kind == "ah" and ahOpen() then aimKey("/click zenvciselect", "ZenVCIAHSelect", ahSelTarget)
                else aimKey("/click zenvciselect"); ahSelTarget = nil end
            end
            -- v88: the flight map closed or the outline left it: select and accept go back to normal
            if taxiAimFr and not (mark.kind == "taxi" and taxiOpen()) then aimKey("/click zenvcitakeoff"); taxiAimFr = nil end   -- v90
            -- v85: the outline left the Auction House: accept and the move keys go back to normal
            if ahCurFr and not (mark.kind == "ah" and ahOpen()) then
                aimKey("/click questframeacceptbutton"); aimKey("/click zenvcimovedown"); aimKey("/click zenvcimoveup"); ahCurFr = nil
            end
            -- v85: after a scroll the same row on screen holds another item: show it (and re-aim) without a new spoken move
            if ahCurFr and mark.kind == "ah" and ahOpen() then
                local list = ahSlots()
                for k, e in ipairs(list) do
                    if e.fr == ahCurFr then
                        if e.name ~= ahCurName or (tostring(e.isFirst) .. tostring(e.isLast)) ~= ahCurFlags then mark.i = k; lightUp(list) end
                        break
                    end
                end
            end
            -- v94 "buy that" in the Auction House: the buying screen's Buy Now (a stack) or Buyout (one auction), the game's own click;
            -- the game asks its own "are you sure" (user chose this over a VCFI box: "if vcf asks ... then the game asks ... it just seems overdone")
            local bbtn
            pcall(function()
                local c = AuctionHouseFrame.CommoditiesBuyFrame
                local i2 = AuctionHouseFrame.ItemBuyFrame
                if c and c:IsVisible() and c.BuyDisplay and c.BuyDisplay.BuyButton and c.BuyDisplay.BuyButton:IsVisible() then bbtn = c.BuyDisplay.BuyButton
                elseif i2 and i2:IsVisible() and i2.BuyoutFrame and i2.BuyoutFrame.BuyoutButton and i2.BuyoutFrame.BuyoutButton:IsVisible() then bbtn = i2.BuyoutFrame.BuyoutButton end
            end)
            if bbtn and ahOpen() then aimKey("/click zenvcibuy", "ZenVCIAHBuy", bbtn); ahBuyAimed = true   -- v94: your Buy command ("buy that")
            elseif ahBuyAimed then aimKey("/click zenvcibuy"); ahBuyAimed = nil end
            -- v85 "search now": the Auction House's own Search button, the game's own click, while the Auction House is open
            local sbtn = ahOpen() and AuctionHouseFrame.SearchBar and AuctionHouseFrame.SearchBar.SearchButton
            if sbtn and sbtn:IsVisible() then aimKey("/click zenvcisearchnow", "ZenVCIAHSearch", sbtn); searchAimed = true
            elseif searchAimed then aimKey("/click zenvcisearchnow"); searchAimed = nil end
            local bb
            if ahOpen() then
                for _, k in ipairs({ "ItemBuyFrame", "CommoditiesBuyFrame" }) do
                    local fr = AuctionHouseFrame[k]
                    if fr and fr:IsVisible() and fr.BackButton and fr.BackButton:IsVisible() then bb = fr.BackButton end
                end
            end
            -- v84 (2026-11-09, user: "I need a way to accept invite or decline invite", screenshot of a GUILD invite): a guild invite is its own window,
            -- not the game's question box that "accept invite" / "decline invite" press for a party invite. While it shows, the two keys are aimed at
            -- its Join Guild and Decline Invitation buttons (the game's own click); afterwards they go back to the question box.
            local gf = _G.GuildInviteFrame
            if gf and gf:IsVisible() then
                local join = _G.GuildInviteFrameJoinButton or gf.JoinButton or gf.AcceptButton
                local decl = _G.GuildInviteFrameDeclineButton or gf.DeclineButton
                if join then aimKey("/click staticpopup1button1", "ZenVCIGuildJoin", join) end
                if decl then aimKey("/click staticpopup1button2", "ZenVCIGuildDecline", decl) end
                guildAimed = true
            elseif guildAimed then
                aimKey("/click staticpopup1button1"); aimKey("/click staticpopup1button2"); guildAimed = nil
            end
            if bb then aimKey("/click zenvciback", "ZenVCIAHBack", bb); ahBackAimed = true
            elseif ahBackAimed then aimKey("/click zenvciback"); ahBackAimed = nil end
        end)
        -- v95 mail: the outline left the mailbox (select back to normal); a waiting "send mail" is cancelled when the mail changes; the outline
        -- follows a change of tab
        if QG.profSel and not ((mark.kind == "prof" or mark.kind == "proftab" or mark.kind == "profbook") and QG.profAny()) then aimKey("/click zenvciselect"); QG.profSel = nil end   -- v130
        if QG.mapSel and not ((mark.kind == "qlog" and QG.qlogOpen()) or (mark.kind == "qmap" and QG.mapOpen()) or (mark.kind == "qdetail" and QG.qdetailOpen()) or (mark.kind == "qmenu" and QG.qmenuOpen()) or (mark.kind == "popup" and QG.popupOpen()) or (mark.kind == "roll" and QG.rollOpen())) then aimKey("/click zenvciselect"); QG.mapSel = nil end   -- v124
        if QG.charSideAim and not (mark.kind == "char" and QG.charOpen()) then aimKey("/click zenvciselect"); QG.charSideAim = nil end   -- v222
        if mailSelTarget and not ((mark.kind == "mail" and TM.mailOpen()) or (mark.kind == "bank" and TM.bankOpen()) or (mark.kind == "gbank" and TM.gbankOpen()) or (mark.kind == "qreward" and TM.qrewardOpen()) or ((mark.kind == "sbook" or mark.kind == "sbooktab") and QG.sbookOpen()) or (mark.kind == "taltab" and QG.talOpen())) then aimKey("/click zenvciselect"); mailSelTarget = nil end
        -- v231 the dictation box is forgotten once it no longer has the keyboard (stop dictation, send mail, Escape, a click elsewhere)
        if pad.dictBox and GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() ~= pad.dictBox then
            pad.dictBox = nil
            -- v231 (user: "still says it's dictating"): the tooltip box shows the outlined thing again as soon as dictation ends
            pcall(function()
                local tt = tip()
                if not tt.zvDict then return end
                if mark.kind == "mail" and TM.mailOpen() then lightUp(TM.mailSlots())
                elseif mark.kind == "ah" and ahOpen() then lightUp(ahSlots())
                else tt.zvDict = nil; if tt.zvLevel0 then tt:SetFrameStrata(tt.zvStrata0 or "TOOLTIP"); tt:SetFrameLevel(tt.zvLevel0); tt.zvLevel0 = nil end; tt:Hide() end
            end)
        end
        -- v342 Enter ends dictation: in a letter's text the game adds a new line instead, so that line is taken off and the box lets go of the keyboard
        if pad.dictBox then pcall(function()
            local tx = pad.dictBox:GetText() or ""
            if select(2, tx:gsub("\n", "")) > (pad.dictNl or 0) then   -- v344 wherever the cursor was, not only at the end
                local c = pad.dictBox.GetCursorPosition and pad.dictBox:GetCursorPosition() or #tx
                if tx:sub(c, c) ~= "\n" then c = #tx - (tx:reverse():find("\n") or 1) + 1 end
                local b = pad.dictBox
                b:SetText(tx:sub(1, c - 1) .. tx:sub(c + 1)); b:ClearFocus()
            end
        end) end
        if pad.dictBox and (pad.dictBox:GetText() or "") ~= pad.dictLast then TM.dictRefresh() end   -- v231 the tooltip follows the typed words
        -- v98 (user: "it should only do that once MOVE START or START MOVE is initiated")
        if (mark.kind == "mail" and TM.mailOpen()) or (mark.kind == "trade" and TM.tradeOpen()) or (mark.kind == "pad" and (pad.from == "mail" or pad.from == "trade")) then
            local fb = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
            local n = fb and fb.GetName and fb:GetName() or ""
            if fb and fb == pad.dictBox then   -- v231 (user: dictation into a mail never showed): the box "dictation" gave the keyboard keeps it
            elseif fb and fb.ClearFocus and (n:find("^SendMail") or n:find("^TradePlayerInputMoneyFrame")) then
                fb:ClearFocus()
            end
        end
        if mark.kind == "qreward" and TM.qrewardOpen() then   -- v106: show the choice once the game has marked it
            local ch = QuestInfoFrame and QuestInfoFrame.itemChoice or 0
            if ch ~= (TM.qrChosen or 0) then TM.qrChosen = ch; lightUp(TM.qrewardSlots()) end
        else TM.qrChosen = nil end
        if mailGetTarget and not (mark.kind == "mail" and TM.mailOpen()) then aimKey("/click zenvcigetthat"); mailGetTarget = nil end
        if armed.kind == "mail" then
            if not TM.mailSendOpen() then disarm()
            elseif TM.mailTerms() ~= armed.terms then
                disarm(); say1("the mail changed, so send mail was cancelled. " .. TM.mailTerms() .. ". Say {Send Mail:send mail} to see it again")
            end
        end
        if mark.kind == "mail" and TM.mailOpen() then
            local sv = (TM.mailSendOpen() and "send") or (isUp("OpenMailFrame") and ("open " .. tostring(InboxFrame and InboxFrame.openMailID))) or ("inbox " .. tostring(InboxFrame and InboxFrame.pageNum))
            -- v146 (user): switching between the Inbox and Send Mail pages hides the item cards (the add-on's own, from the last item outlined)
            if mailLastSend ~= nil and (sv == "send") ~= (mailLastSend == "send") then pcall(function() for _, f in ipairs(zvCmp or {}) do f:Hide() end end) end
            if mailLastSend ~= nil and sv ~= mailLastSend and armed.kind ~= "mail" then
                local l = TM.mailSlots(); mark.i = TM.mailFirst(l)
                -- v233 (user: "the helper tip should be telling me what I need to do here", "I needed to move right on the item"): an opened mail with
                -- items or money: the outline starts on the first of them, and the helper says what to say
                if sv:find("^open ") then
                    local n, first = 0, nil
                    for k, x in ipairs(l) do if x.mailTake then n = n + 1; first = first or k end end
                    if first then
                        mark.i = first
                        say1((n == 1 and "this mail has 1 thing to take" or ("this mail has " .. n .. " things to take")) .. ": the outline is on it. Say {Select:select} or {Get That:get that} to take it")
                    end
                end
                lightUp(l)
            end
            mailLastSend = sv
        else mailLastSend = nil end
        if mark.kind == "popup" and QG.popupOpen() then
            local l = QG.popupLines(); QG.popOnB = l[mark.i] and l[mark.i].popB
        elseif mark.kind == "popup" then   -- v236 the game's box closed
            local p, since = QG.popPrev, QG.popOpenedAt or 0
            local yes = ((ZenVCIPopYesAt or 0) > since) or (((ZenVCIPopSelectAt or 0) > since) and QG.popOnB == 1)
            QG.popPrev, QG.popOnB = nil, nil
            if p and not yes then   -- "no", Escape or the box went away: back where it was (after "yes" the outline stops, the user's fail-safe)
                local list = (p.kind == "ah" and ahOpen() and ahSlots()) or (p.kind == "mail" and TM.mailOpen() and TM.mailSlots())
                    or (p.kind == "merchant" and merchantOpen() and merchantSlots()) or (p.kind == "bags" and bagsOpen() and bagSlots())
                    or (p.kind == "trade" and TM.tradeOpen() and TM.tradeSlots()) or nil
                if list and #list > 0 then
                    mark.kind, mark.i = p.kind, math.min(math.max(p.i or 1, 1), #list)
                    lightUp(list)
                    say1("the outline is back where it was")
                    return
                end
            end
        end
        if not mark.kind then lastPage = nil return end
        local open = (mark.kind == "goto" and ZenVCIGoto.isOpen()) or (mark.kind == "merchant" and merchantOpen()) or (mark.kind == "bags" and bagsOpen()) or (mark.kind == "char" and QG.charOpen()) or ((mark.kind == "sbook" or mark.kind == "sbooktab") and QG.sbookOpen()) or ((mark.kind == "tal" or mark.kind == "taltab") and QG.talOpen()) or (mark.kind == "gossip" and isUp("GossipFrame")) or (mark.kind == "qgreet" and isUp("QuestFrameGreetingPanel")) or (mark.kind == "trainer" and QG.trainerOpen()) or ((mark.kind == "prof" or mark.kind == "proftab" or mark.kind == "profbook") and QG.profAny()) or (mark.kind == "qmenu" and QG.qmenuOpen()) or (mark.kind == "popup" and QG.popupOpen()) or (mark.kind == "roll" and QG.rollOpen()) or (mark.kind == "qlog" and QG.qlogOpen()) or (mark.kind == "qmap" and QG.mapOpen()) or (mark.kind == "qdetail" and QG.qdetailOpen()) or (mark.kind == "ah" and ahOpen()) or (mark.kind == "taxi" and taxiOpen()) or (mark.kind == "trade" and TM.tradeOpen()) or (mark.kind == "mail" and TM.mailOpen()) or (mark.kind == "bank" and TM.bankOpen()) or (mark.kind == "gbank" and TM.gbankOpen()) or (mark.kind == "qreward" and TM.qrewardOpen()) or (mark.kind == "pad" and pad.frame and pad.frame:IsShown() and pad.box and pad.box:IsVisible())   -- v93: the keypad counts as open
        if not open then mark.kind, mark.i = nil, 0; markerOff(); lastPage = nil return end
        if mark.kind == "sbook" or mark.kind == "sbooktab" then   -- v178 a new tab or page: the outline is drawn again on what is there now
            local l = QG.sbookSlots(); local sig = #l .. ":" .. tostring(l[QG.sbookFirst(l)] and l[QG.sbookFirst(l)].sbSlot)
            if QG.sbookSig and sig ~= QG.sbookSig then mark.kind = "sbook"; mark.i = QG.sbookFirst(l); lightUp(l); QG.sbookSig = sig; return end   -- a new tab: back on its first spell
            if QG.sbookSig and sig ~= QG.sbookSig then mark.i = math.min(math.max(mark.i, 1), #l); lightUp(l) end
            QG.sbookSig = sig
        else QG.sbookSig = nil end
        if mark.kind == "merchant" then
            local page = MerchantFrame and MerchantFrame.page
            if lastPage and page and page ~= lastPage then mark.i = 1; lightUp(merchantSlots()) end
            lastPage = page
        end
    end)
end)

-- v227 (2026-12-02, user: "it is supposed to select that and complete"; same fix as VCF's v282): choosing the outlined quest reward. In the game the aimed secure
-- click of select did not register on Forever (saved data: "2 of 2 choices, chosen 0" after two selects, then the game said "You must choose a reward"). So the
-- add-on now clicks the outlined reward ITSELF (a quest reward is an ordinary button, not a protected one): the button's own click, else the game's own
-- item-click function, else the choice is set directly. Called after select and before complete. Leaves a note in the saved data (_rewardPick).
function QG.rewardPick(why)
    local note = date("%H:%M:%S") .. " " .. tostring(why) .. ": "
    local ok, err = pcall(function()
        if not (mark.kind == "qreward" and TM.qrewardOpen()) then note = note .. "no outlined reward" return end
        local list = TM.qrewardSlots()
        local e = list[math.min(math.max(mark.i or 0, 1), #list)]
        if not (e and e.fr and e.qchoice) then note = note .. "nothing outlined" return end
        local function chosen() return QuestInfoFrame and QuestInfoFrame.itemChoice or 0 end
        note = note .. "reward " .. e.qchoice .. ", chosen before " .. chosen()
        if chosen() == e.qchoice then note = note .. ", already chosen" return end
        if e.fr.Click then local okc, errc = pcall(e.fr.Click, e.fr); note = note .. ", Click " .. (okc and "ok" or ("failed: " .. tostring(errc))) end
        if chosen() ~= e.qchoice and QuestInfoItem_OnClick then
            local okc, errc = pcall(QuestInfoItem_OnClick, e.fr); note = note .. ", QuestInfoItem_OnClick " .. (okc and "ok" or ("failed: " .. tostring(errc)))
        end
        if chosen() ~= e.qchoice and QuestInfoFrame then
            QuestInfoFrame.itemChoice = e.qchoice; note = note .. ", set directly"
        end
        note = note .. ", chosen after " .. chosen()
    end)
    if not ok then note = note .. "error: " .. tostring(err) end
    ZenVCIExportDB._rewardPick = note
    return ok
end
-- v139 the reward window opened from an NPC's quest list (select on the turn-in): the list's outline is gone, so a move starts on the rewards (true = done)
function QG.rewardStart()
    if not (mark.kind == nil or mark.kind == "qgreet" or mark.kind == "gossip") then return false end
    if not TM.qrewardOpen() or isUp("QuestFrameGreetingPanel") then return false end
    local list = TM.qrewardSlots()
    if #list == 0 then return false end
    mark.kind, mark.i = "qreward", 1
    lightUp(list)
    return true
end
-- v238 (2026-11-25, user: "a lighted path ... do all three horde major cities", "put Alliance major cities in here too", "it learns just as I play? rough idea
-- will over time correct itself?", "a drop down list because it needs fewer keys ... GO TO spoken might put up the list", "the game should just recognize what
-- city you are in and put her city locations in"): GO TO. "go to" opens a list (move up / down, select): World, Place, Person, Search ("Turn off the path" last, only while one is lit), then the places of the city
-- you are in (or, with the Control Panel's tick, World > Continent > Zone > City > Place). Choosing a place lights a path on the minimap (and the world map)
-- from your arrow to it. The path follows walkways the helper has LEARNED from where you walked in that city (your own positions, kept in this add-on's saved
-- data); where nothing is learned yet it is a straight line, so it gets better as you play. A place's spot: a built-in one (marked rough) or the one you set
-- with "Mark where I stand as ...". Drawing and reading only: nothing is clicked, moved or pressed for you.
do
    local GT = { lines = {}, rows = {} }
    ZenVCIGoto = GT
    local CITIES = {
        { id = 1456, name = "Thunder Bluff", zone = "Mulgore", cont = "Kalimdor", side = "Horde" },
        { id = 1454, name = "Orgrimmar", zone = "Durotar", cont = "Kalimdor", side = "Horde" },
        { id = 1458, name = "Undercity", zone = "Tirisfal Glades", cont = "Eastern Kingdoms", side = "Horde" },
        { id = 1453, name = "Stormwind City", zone = "Elwynn Forest", cont = "Eastern Kingdoms", side = "Alliance" },
        { id = 1455, name = "Ironforge", zone = "Dun Morogh", cont = "Eastern Kingdoms", side = "Alliance" },
        { id = 1457, name = "Darnassus", zone = "Teldrassil", cont = "Kalimdor", side = "Alliance" },
    }
    local PLACES = { "Bank", "Auction House", "Flight Master", "Inn", "Mailbox", "Repair", "Warrior Trainer", "Hunter Trainer", "Shaman Trainer", "Druid Trainer",
        "Mage Trainer", "Priest Trainer", "Rogue Trainer", "Warlock Trainer", "Paladin Trainer", "Weapon Master", "First Aid Trainer", "Cooking Trainer",
        "Fishing Trainer", "Blacksmithing Trainer", "Leatherworking Trainer", "Tailoring Trainer", "Mining Trainer", "Herbalism Trainer", "Alchemy Trainer",
        "Enchanting Trainer", "Engineering Trainer", "Skinning Trainer", "Riding Trainer", "Stable Master", "Battlemasters", "Guild Master" }
    -- built-in spots (map x, y from 0 to 1) are ROUGH until the player marks the real one; only a few are known
    local ROUGH = {
        [1456] = { ["Auction House"] = { 0.403, 0.520 }, ["Mailbox"] = { 0.450, 0.595 }, ["Inn"] = { 0.458, 0.646 }, ["Flight Master"] = { 0.470, 0.498 } },
    }
    -- v245 (user: "yes each release but having them checking to make their own, they are NOT using my pathing"): learning on = the player's own map only;
    -- learning off = the shared map that comes with VCFI (ZenVCIGotoBase.lua), read only
    -- v264 (user, 2026-11-30: "the data goes into a pool they can all go into if they choose to, or they can ignore it and only uncover bits as they explore ... no one keeps their
    -- data to themselves"): everything any character finds is written to ONE pool for the account (ZenVCIExportDB._goto) AND to that character's own record
    -- (ZenVCIExportDB._gotoOwn[id]). What a character SHOWS is its own choice: Show It All reads the pool, Show as I Go reads only its own record.
    local function sharedDb()
        ZenVCIExportDB._goto = ZenVCIExportDB._goto or { walk = {}, spots = {} }; return ZenVCIExportDB._goto
    end
    local function ownDb()
        local gid = UnitGUID and UnitGUID("player")
        if not gid then return nil end
        ZenVCIExportDB._gotoOwn = ZenVCIExportDB._gotoOwn or {}
        ZenVCIExportDB._gotoOwn[gid] = ZenVCIExportDB._gotoOwn[gid] or { walk = {}, spots = {} }
        return ZenVCIExportDB._gotoOwn[gid]
    end
    GT.ownDb = ownDb   -- v330 the itinerary reads this character's own flight points
    -- v257 (VCF 340) SAVED-FILE PACKING (user, 2026-12-21: "ok. fix"; "I NEED THIS FIXED AND WORKING"). The game's Lua refuses a saved file that holds more than about
    -- 262,000 different values (Lua 5.1: "constant table overflow"), and every walkway point is two of them. On 2026-12-19 the file passed that, the game could
    -- not read it at the next login, and the helper started empty and saved over it: the walkways were lost. Now, at logout (and /reload), each map's
    -- walkways ('lines'), the old pre-v317 'walk' and each character's 'seen' list are written as ONE text each (root.packed), and when the game loads the
    -- helper they are read back exactly as they were (numbers with 17 digits). Learning, leading and everything else work as before. A text that cannot be
    -- read back is kept as it is (root.packedBad) and never written over. Own reader, no loadstring.
    GT.PACKED = { "lines", "walk", "seen" }
    function GT.packSer(v, b)
        local t = type(v)
        if t == "number" then b[#b + 1] = "n" .. string.format("%.17g", v) .. ";"
        elseif t == "string" then b[#b + 1] = "s" .. #v .. ":" .. v
        elseif t == "boolean" then b[#b + 1] = v and "t" or "f"
        elseif t == "table" then
            b[#b + 1] = "{"
            for k, x in pairs(v) do
                local tk, tx = type(k), type(x)
                local okk = tk == "string" or (tk == "number" and k == k and k ~= math.huge and k ~= -math.huge)
                local okx = tx == "string" or tx == "boolean" or tx == "table" or (tx == "number" and x == x and x ~= math.huge and x ~= -math.huge)
                if okk and okx then GT.packSer(k, b); GT.packSer(x, b) end
            end
            b[#b + 1] = "}"
        end
    end
    function GT.packDe(s, i)
        local c = s:byte(i)
        if c == 110 then local j = s:find(";", i + 1, true); local n = tonumber(s:sub(i + 1, j - 1)); if n == nil then error("bad number at " .. i) end; return n, j + 1
        elseif c == 115 then local j = s:find(":", i + 1, true); local n = tonumber(s:sub(i + 1, j - 1)); return s:sub(j + 1, j + n), j + n + 1
        elseif c == 116 then return true, i + 1
        elseif c == 102 then return false, i + 1
        elseif c == 123 then
            local t = {}; i = i + 1
            while true do
                local d = s:byte(i)
                if d == 125 then return t, i + 1 end
                if d == nil then error("cut short") end
                local k, x
                k, i = GT.packDe(s, i); x, i = GT.packDe(s, i)
                t[k] = x
            end
        end
        error("bad text at " .. tostring(i))
    end
    function GT.packRoots()
        local r = {}
        if type(ZenVCIExportDB) ~= "table" then return r end
        if type(ZenVCIExportDB._goto) == "table" then r[#r + 1] = ZenVCIExportDB._goto end
        for _, o in pairs(type(ZenVCIExportDB._gotoOwn) == "table" and ZenVCIExportDB._gotoOwn or {}) do if type(o) == "table" then r[#r + 1] = o end end
        return r
    end
    function GT.unpackRoot(root)   -- returns how many texts were read back and how many could not be
        local P, B = root.packed, root.packedBad
        if type(P) ~= "table" and type(B) ~= "table" then return 0, 0 end
        root.packedBad = nil   -- v258 texts that could not be read last time are tried again; what still cannot be read goes back in
        local good, bad = 0, 0
        local function size(t) local n = 0; for _ in pairs(type(t.p) == "table" and t.p or t) do n = n + 1 end; return n end
        local function take(src)
            for part, maps in pairs(type(src) == "table" and src or {}) do
                if type(maps) == "table" then
                    if type(root[part]) ~= "table" then root[part] = {} end
                    for id, s in pairs(maps) do
                        local ok, t, j = pcall(GT.packDe, s, 1)
                        if ok and type(t) == "table" and j == #s + 1 then
                            local have = root[part][id]
                            if type(have) ~= "table" then root[part][id] = t
                            else
                                -- v258 two sets for one map: an older helper, which cannot read the texts, ran in between and started a new set.
                                -- The bigger one is used and the other is kept as a text (packedOld): nothing walked is thrown away.
                                local use, other = t, have
                                if size(have) >= size(t) then use, other = have, t end
                                local b = {}; GT.packSer(other, b)
                                local O = root.packedOld or {}; root.packedOld = O
                                O[part] = O[part] or {}; O[part][id] = O[part][id] or {}
                                O[part][id][#O[part][id] + 1] = table.concat(b)
                                root[part][id] = use
                            end
                            good = good + 1
                        else
                            root.packedBad = root.packedBad or {}; root.packedBad[part] = root.packedBad[part] or {}; root.packedBad[part][id] = s; bad = bad + 1
                        end
                    end
                end
            end
        end
        take(P); take(B)
        root.packed = nil; root.packedV = nil
        return good, bad
    end
    function GT.packRoot(root)   -- all or nothing: if any map cannot be written, this root stays as it was (the old way)
        local out, ok = {}, true
        for _, part in ipairs(GT.PACKED) do
            if type(root[part]) == "table" then
                out[part] = {}
                for id, t in pairs(root[part]) do
                    local good, s = pcall(function() local b = {}; GT.packSer(t, b); return table.concat(b) end)
                    if good and type(s) == "string" then out[part][id] = s else ok = false end
                end
            end
        end
        if not ok or next(out) == nil then return false end
        for part in pairs(out) do root[part] = nil end
        root.packed = out; root.packedV = 1
        return true
    end
    -- v257 (VCF 340) TINY-GAP JOINING (user, 2026-12-21: "I still want our arrow as often as possible"; "Yes, add it"): two separate pieces of a map's walkways whose
    -- points come within 2 yards of each other are joined by one link (the closest pair), so GO TO can lead across a small break with VCFI's own arrow.
    -- Never a point on a swum step or a drop, never across a height of 3 yards or more (when the game gives heights), never a bigger gap: overland
    -- between towns stays MapWise's (user, 2026-12-09).
    function GT.joinMap(m, w, h)
        if type(m) ~= "table" or type(m.p) ~= "table" or type(m.e) ~= "table" or not (w and h and w > 0 and h > 0) then return 0 end
        local bad = {}
        for k in pairs(type(m.swim) == "table" and m.swim or {}) do for s in tostring(k):gmatch("%d+") do bad[tonumber(s)] = true end end
        for k in pairs(type(m.drop) == "table" and m.drop or {}) do for s in tostring(k):gmatch("%d+") do bad[tonumber(s)] = true end end
        local comp, c = {}, 0
        for s in pairs(m.p) do
            if not comp[s] then
                c = c + 1; comp[s] = c
                local st = { s }
                while #st > 0 do
                    local u = st[#st]; st[#st] = nil
                    for v in pairs(m.e[u] or {}) do if m.p[v] and not comp[v] then comp[v] = c; st[#st + 1] = v end end
                end
            end
        end
        if c < 2 then return 0 end
        local grid = {}
        for i, q in pairs(m.p) do
            if type(q) == "table" and q[1] and q[2] then
                local k = math.floor(q[1] * w / 2) .. ":" .. math.floor(q[2] * h / 2)
                local cell = grid[k] or {}; grid[k] = cell; cell[#cell + 1] = i
            end
        end
        local best = {}
        for i, q in pairs(m.p) do
            if not bad[i] and type(q) == "table" and q[1] and q[2] then
                local X, Y = q[1] * w, q[2] * h
                local bx, by = math.floor(X / 2), math.floor(Y / 2)
                for ax = bx - 1, bx + 1 do for ay = by - 1, by + 1 do
                    for _, j in ipairs(grid[ax .. ":" .. ay] or {}) do
                        if j ~= i and not bad[j] and comp[j] ~= comp[i] then
                            local r = m.p[j]
                            if (q[4] == nil) == (r[4] == nil) and not (q[4] and math.abs(q[4] - r[4]) >= 3) then   -- v260 a tower floor never joins ground with no floor
                                local d = (r[1] * w - X) ^ 2 + (r[2] * h - Y) ^ 2
                                if d <= 4 then
                                    local a, b = math.min(comp[i], comp[j]), math.max(comp[i], comp[j])
                                    local key = a .. ":" .. b
                                    if not best[key] or d < best[key][1] then best[key] = { d, i, j, a, b } end
                                end
                            end
                        end
                    end
                end end
            end
        end
        local list = {}
        for _, v in pairs(best) do list[#list + 1] = v end
        table.sort(list, function(x, y) if x[1] ~= y[1] then return x[1] < y[1] end; return x[2] < y[2] end)
        local par, n = {}, 0
        local function top(a) while par[a] do a = par[a] end return a end
        for _, v in ipairs(list) do
            local a, b = top(v[4]), top(v[5])
            if a ~= b then
                par[a] = b; n = n + 1
                m.e[v[2]] = m.e[v[2]] or {}; m.e[v[3]] = m.e[v[3]] or {}
                m.e[v[2]][v[3]] = 1; m.e[v[3]][v[2]] = 1
            end
        end
        if n > 0 and GT.lver then GT.lver[m] = (GT.lver[m] or 0) + 1 end
        return n
    end
    function GT.joinAll()
        local g = type(ZenVCIExportDB) == "table" and ZenVCIExportDB._goto
        if type(g) ~= "table" or type(g.lines) ~= "table" then return 0 end
        local n = 0
        for id, m in pairs(g.lines) do
            local sz = type(g.sizes) == "table" and g.sizes[id]
            if type(sz) == "table" and sz[1] and sz[2] then local ok, k = pcall(GT.joinMap, m, sz[1], sz[2]); if ok then n = n + k end end
        end
        return n
    end
    -- v257 (VCF 340) THE WARNING: the values outside the packed parts are counted at login (every value counted, so the count is never lower than the real one).
    -- Over 150,000 of the game's limit of about 262,000, the VCFI messages say so, once a login. ZenVCIExportDB._svSize keeps the count for VCFI to read.
    function GT.svCount()
        local skip, seen, n = {}, {}, 0
        for _, root in ipairs(GT.packRoots()) do for _, part in ipairs(GT.PACKED) do if type(root[part]) == "table" then skip[root[part]] = true end end end
        local function walk(t)
            if seen[t] or skip[t] then return end
            seen[t] = true
            for k, v in pairs(t) do
                n = n + 1
                if type(v) == "table" then walk(v) else n = n + 1 end
            end
        end
        if type(ZenVCIExportDB) == "table" then walk(ZenVCIExportDB) end
        return n
    end
    GT.packFrame = CreateFrame("Frame")
    GT.packFrame:RegisterEvent("ADDON_LOADED"); GT.packFrame:RegisterEvent("PLAYER_LOGIN"); GT.packFrame:RegisterEvent("PLAYER_LOGOUT")
    GT.packFrame:SetScript("OnEvent", function(_, ev, name)
        if ev == "ADDON_LOADED" then
            if name ~= "ZenVCIExport" then return end
            local good, bad = 0, 0
            for _, root in ipairs(GT.packRoots()) do local ok, g2, b2 = pcall(GT.unpackRoot, root); if ok then good = good + g2; bad = bad + b2 end end
            local okj, joined = pcall(GT.joinAll)
            GT.packLoad = { good = good, bad = bad, joined = okj and joined or 0 }
        elseif ev == "PLAYER_LOGIN" then
            local L = GT.packLoad
            if L and L.bad > 0 then say1("VCFI Helper: " .. L.bad .. " saved GO TO map part(s) could not be read back. They are kept as they were (packedBad); tell the author.") end
            local ok, n = pcall(GT.svCount)
            if ok and type(ZenVCIExportDB) == "table" then
                ZenVCIExportDB._svSize = n
                if n > 150000 then say1("VCFI Helper: the saved data other than the GO TO walkways is getting large (" .. n .. " values; the game refuses a file of about 262,000). Tell the author before it grows further.") end
            end
        elseif ev == "PLAYER_LOGOUT" then
            if GT.twEnd then pcall(GT.twEnd, true) end   -- v260 inside a tower: what is certain is kept, and the floor you are on
            pcall(GT.joinAll)
            for _, root in ipairs(GT.packRoots()) do
                if root.packed then pcall(GT.unpackRoot, root) end   -- never write over texts that were not read back this session
                pcall(GT.packRoot, root)
            end
        end
    end)
    local function db()
        if GT.writing then return GT.writing end   -- inside a write pass: the table being written
        if GT.noLearn() and type(ZENVCI_GOTO_BASE) == "table" then
            ZENVCI_GOTO_BASE.walk = ZENVCI_GOTO_BASE.walk or {}; ZENVCI_GOTO_BASE.spots = ZENVCI_GOTO_BASE.spots or {}
            return ZENVCI_GOTO_BASE
        end
        if GT.ownMap() then local o = ownDb(); if o then return o end end   -- Show as I Go
        if GT.mixOn() then return GT.mixed() end   -- v328 Show It All with the map that comes with VCF
        return sharedDb()
    end
    -- runs a learning function twice, once into the pool and once into this character's own record
    local function writeAll(fn, ...)
        GT.writing = sharedDb(); local ok, e = pcall(fn, ...); GT.writing = nil; GT.mixDirty = true
        if not ok then pcall(say1, "go to: could not write the pool: " .. tostring(e):sub(1, 80)) end
        local o = ownDb()
        if o then GT.writing = o; ok, e = pcall(fn, ...); GT.writing = nil end
    end
    -- v328 (user, 2026-12-14: "MY map is not complete so yes, it needs both so they can get better coverage"): SHOW IT ALL shows the player's own pool AND
    -- the map that comes with VCF together, unless USE THE VCF MAP TOO is unticked (nobase), or the character shows only the places it found itself.
    -- The mix is made in memory only and never saved: every learning write goes through writeAll straight into the pool. Where both know the same name
    -- (a place, an NPC, an area, a map, a creature, an exit) the player's own wins. Walked lines are joined per map by GT.mixLines.
    function GT.mixOn()
        return type(ZENVCI_GOTO_BASE) == "table" and not (type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO.nobase) and not (GT.findAsIGo and GT.findAsIGo())
    end
    function GT.mixed()
        local pool, base = sharedDb(), ZENVCI_GOTO_BASE
        local now = GetTime and GetTime() or 0
        local M = GT.mixM
        if M and M.pool == pool and not (GT.mixDirty and now - M.at >= 2) then return M.t end
        local t = {}
        for k, v in pairs(base) do t[k] = v end
        for k, v in pairs(pool) do
            local b = base[k]
            if k == "lines" or k == "links" or type(v) ~= "table" or type(b) ~= "table" then t[k] = v
            else
                local c = {}
                for k1, b1 in pairs(b) do c[k1] = b1 end
                for k1, v1 in pairs(v) do
                    local b1 = b[k1]
                    if type(v1) == "table" and type(b1) == "table" then
                        local c1 = {}; for k2, x in pairs(b1) do c1[k2] = x end; for k2, x in pairs(v1) do c1[k2] = x end; c[k1] = c1
                    else c[k1] = v1 end
                end
                t[k] = c
            end
        end
        GT.mixM = { pool = pool, t = t, at = now }; GT.mixDirty = false
        return t
    end
    -- the walked lines of one map, the shipped ones and the player's own joined: a point the player walked within a yard of a shipped point IS that point,
    -- so a way can start on the player's streets and carry on along the shipped ones. The first time a map is needed the join is built a little each
    -- frame, so the game never stutters (a big city takes well under a second); until it is ready the player's own lines are used. New walking is added
    -- at most every 10 seconds, only the new points and links. Nothing of the shipped map or the player's own record is changed: the join has its own tables.
    function GT.mixLines(id)
        local pl = sharedDb().lines and sharedDb().lines[id]
        local bl = type(ZENVCI_GOTO_BASE.lines) == "table" and ZENVCI_GOTO_BASE.lines[id]
        if not (type(bl) == "table" and type(bl.p) == "table" and (bl.n or 0) > 0) then return pl end
        local own = type(pl) == "table" and type(pl.p) == "table" and (pl.n or 0) > 0
        GT.mixL = GT.mixL or {}
        local c = GT.mixL[id]
        if not c or c.bl ~= bl then
            c = { bl = bl, id = id }; GT.mixL[id] = c
            c.co = coroutine.create(function() GT.mixBuild(c) end)
            GT.mixStep(c)
        end
        if not c.ready then return own and (pl.n or 0) >= (bl.n or 0) and pl or bl end   -- v261 the fuller of the two for that moment (a new player's own map is nearly empty)
        local now = GetTime and GetTime() or 0
        if own and (c.pl ~= pl or c.pn ~= pl.n or c.pv ~= (GT.lver[pl] or 0)) and now - (c.at or 0) >= 10 then pcall(GT.mixAdd, c, pl, false) end
        return c.m
    end
    function GT.mixStep(c)
        if not c.co or coroutine.status(c.co) == "dead" then return end
        local ok = coroutine.resume(c.co)
        if not ok then c.co = nil; return end   -- the join could not be made: the player's own lines stay in use
        if coroutine.status(c.co) ~= "dead" and C_Timer and C_Timer.After then C_Timer.After(0, function() GT.mixStep(c) end) end
    end
    function GT.mixBuild(c)
        local bl = c.bl
        local w, h = GT.size(c.id)
        local P, E, G, n, k = {}, {}, {}, 0, 0
        for i, q in pairs(bl.p) do
            if i > n then n = i end
            if not q[4] then   -- v261 a tower's floors are not taken from here: GT.twSeed puts them in the player's pool, so they are there once
                P[i] = q
                local e = {}; for j, u in pairs((bl.e and bl.e[i]) or {}) do if bl.p[j] and not bl.p[j][4] then e[j] = u end end; E[i] = e
                local g = math.floor(q[1] * w) * 65536 + math.floor(q[2] * h)
                local cell = G[g]; if not cell then cell = {}; G[g] = cell end; cell[#cell + 1] = i
            end
            k = k + 1; if k % 400 == 0 then coroutine.yield() end
        end
        local sw, dr = {}, {}
        for s in pairs(bl.swim or {}) do sw[s] = true end
        for s in pairs(bl.drop or {}) do dr[s] = true end
        c.m = { p = P, e = E, n = n, swim = sw, drop = dr }
        c.G, c.w, c.h, c.map, c.done = G, w, h, {}, 0
        local pl = sharedDb().lines and sharedDb().lines[c.id]
        if type(pl) == "table" and type(pl.p) == "table" and (pl.n or 0) > 0 then GT.mixAdd(c, pl, true) end
        c.ready = true
    end
    -- adds the player's own points not added yet (each one welded to a point within a yard, or a new point), then every link of theirs between added points
    function GT.mixAdd(c, pl, slow)
        if c.pl ~= pl then c.pl, c.map, c.done = pl, {}, 0 end
        local m, G, w, h, map = c.m, c.G, c.w, c.h, c.map
        local P, E = m.p, m.e
        local k = 0
        for i = c.done + 1, pl.n or 0 do
            local q = pl.p[i]
            if type(q) == "table" then
                local X, Y = q[1] * w, q[2] * h
                local gx, gy = math.floor(X), math.floor(Y)
                local best, bd = nil, 1
                if not q[4] then for ax = gx - 1, gx + 1 do for ay = gy - 1, gy + 1 do   -- v260 a tower floor (q[4]) is never welded to ground with no floor
                    for _, j in ipairs(G[ax * 65536 + ay] or {}) do
                        local p = P[j]; local d = math.sqrt((p[1] * w - X) ^ 2 + (p[2] * h - Y) ^ 2)
                        if d <= bd and not p[4] then best, bd = j, d end
                    end
                end end end
                if not best then
                    m.n = m.n + 1; best = m.n; P[best] = q; E[best] = {}
                    local ix = GT.lidx and GT.lidx[m]   -- v260 the quick lookup learns the new point too (before, a way walked this session could not be the start of a route)
                    if ix then local kk = math.floor(X / 2) .. ":" .. math.floor(Y / 2); ix[kk] = ix[kk] or {}; ix[kk][best] = true end
                    local g = gx * 65536 + gy; local cell = G[g]; if not cell then cell = {}; G[g] = cell end; cell[#cell + 1] = best
                end
                map[i] = best
            end
            k = k + 1; if slow and k % 400 == 0 then coroutine.yield() end
        end
        c.done = math.max(c.done, pl.n or 0)
        for i, ei in pairs(pl.e or {}) do
            local a = map[i]
            if a then for j, u in pairs(ei) do
                local b = map[j]
                if b and b ~= a and (E[a][b] or 0) < u then E[a][b] = u end
            end end
            k = k + 1; if slow and k % 400 == 0 then coroutine.yield() end
        end
        for s in pairs(pl.swim or {}) do
            local a, b = s:match("^(%d+):(%d+)$"); a, b = map[tonumber(a or "")], map[tonumber(b or "")]
            if a and b and a ~= b then m.swim[math.min(a, b) .. ":" .. math.max(a, b)] = true end
        end
        for s in pairs(pl.drop or {}) do
            local a, b = s:match("^(%d+)>(%d+)$"); a, b = map[tonumber(a or "")], map[tonumber(b or "")]
            if a and b and a ~= b then m.drop[a .. ">" .. b] = true end
        end
        m.tw = pl.tw   -- v260 the towers the player has learned
        c.pn, c.pv, c.at = pl.n, GT.lver[pl] or 0, GetTime and GetTime() or 0
        GT.lver[m] = (GT.lver[m] or 0) + 1   -- routes are searched again
    end
    local function cityOf(id) for _, c in ipairs(CITIES) do if c.id == id then return c end end end
    -- v249 (user: "it only accepts paths in the major cities. We need to include the little locations now"): any zone or town map is a place go to knows;
    -- the six capitals keep their fixed names, every other map is described by the game and remembered once you have been in it
    local function mapRec(id)
        local c = cityOf(id); if c then return c end
        GT.dyn = GT.dyn or {}
        if GT.dyn[id] then return GT.dyn[id] end
        local info; pcall(function() info = C_Map.GetMapInfo(id) end)
        -- v237 (from VCF 310; user, 2026-12-09: dungeons are dark and hard to see; "if I die, I can catch back up to my party members much more easily if I have pathing"):
        -- dungeon maps (type 4, each floor its own map) are learned and led like any zone or town
        if not info or not (info.mapType == 3 or info.mapType == 4 or info.mapType == 5) or type(info.name) ~= "string" then return nil end
        local zone, cont, cur, guard = info.name, nil, info, 0
        while cur and cur.parentMapID and cur.parentMapID > 0 and guard < 6 do
            local par; pcall(function() par = C_Map.GetMapInfo(cur.parentMapID) end)
            if not par then break end
            if par.mapType == 2 then cont = par.name; break end
            if par.mapType == 3 then zone = par.name end
            cur = par; guard = guard + 1
        end
        local r = { id = id, name = info.name, zone = zone, cont = cont or "Other", side = "", dyn = true }
        GT.dyn[id] = r
        return r
    end
    function GT.noteMap(c)
        if not c or not c.dyn then return end
        local m = db().maps or {}; db().maps = m
        if not m[c.id] then m[c.id] = { name = c.name, zone = c.zone, cont = c.cont } end
    end
    function GT.allMaps()
        local out = {}
        for _, c in ipairs(CITIES) do out[#out + 1] = c end
        local extra = {}
        for id, r in pairs(db().maps or {}) do if not cityOf(id) and type(r) == "table" then extra[#extra + 1] = { id = id, name = r.name, zone = r.zone, cont = r.cont or "Other", side = "", dyn = true } end end
        table.sort(extra, function(a, b) return a.name < b.name end)
        for _, c in ipairs(extra) do out[#out + 1] = c end
        return out
    end
    function GT.nameOf(id) local c = mapRec(id); if c then return c.name end local m = (db().maps or {})[id]; return m and m.name or "there" end
    -- v242 (from VCF 315, user 2026-12-09: "only mapping places that have one or more of the following: an Inn, a bank, a flight master, a trainer (class and/or
    -- profession), an auctioneer, repair, a weapon master, a bat handler ... let mapwise do the overland travel lines"; dungeons: "its like a little city in them"):
    -- TOWNS. A capital city or a dungeon is a town as a whole map. Anywhere else a town is a named area (The Crossroads, Bloodhoof Village) where one of those
    -- services has been learned. GO TO leads, and learns walkways, only inside a town. Everything already saved is kept.
    function GT.isSvc(n)
        -- v322 (user, 2026-12-10: "we need to include battle master for pvp people"). Flight Master already covers bat handlers, wind rider, gryphon and
        -- hippogryph masters (they are all learned as Flight Master).
        return type(n) == "string" and (n == "Inn" or n == "Bank" or n == "Flight Master" or n == "Auction House" or n == "Repair" or n == "Weapon Master" or n == "Battlemasters" or n:find(" Trainer$") ~= nil)
    end
    function GT.isDungeon(id)
        GT.dtype = GT.dtype or {}
        if GT.dtype[id] == nil then local info; pcall(function() info = C_Map.GetMapInfo(id) end); GT.dtype[id] = (info and info.mapType == 4) and true or false end
        return GT.dtype[id]
    end
    function GT.wholeTown(id) return cityOf(id) ~= nil or GT.isDungeon(id) end
    function GT.townsIn(id, d)   -- the towns of a map: the named areas of its learned services (worked out again every 10 seconds)
        d = d or db()
        GT.tcache = GT.tcache or {}
        local ck = tostring(d) .. ":" .. tostring(id)
        local e, now = GT.tcache[ck], GetTime()
        if e and now - e.t < 10 then return e.s, e.p, e.a end
        -- v256 (VCF 339; user, 2026-12-20, Missus in Coldridge Valley: "HAD TRAINERS AND VENDORS AND REPAIR! THAT IS ABSOLUTELY SUPPOSED TO BE GO TO
        -- TRACKED"; "IT NEEDS TO COUNT GENERAL AND TRADE VENDORS"): a vendor (General Supplies, Trade Supplies, any NPC with a job, learned with its name in
        -- 'who') counts as a service too. a: EVERY service place of the map, also the ones saved with no named area (Anvilmar's trainers), for GT.svcNear.
        local s, p, a = {}, {}, {}
        for name, l in pairs((d.spots or {})[id] or {}) do
            if type(l) == "table" then
                local svc = GT.isSvc(name) or (type(name) == "string" and (name:find("Supplies$") or name:find("Vendor") or name:find("Merchant")) ~= nil)
                for _, q in ipairs(l) do
                    if name == "Mailbox" and type(q) == "table" and type(q[1]) == "number" and type(q[2]) == "number" then a[#a + 1] = q end   -- v263 (user: "the starter towns that have a mailbox")
                    if type(q) == "table" and (svc or type(q.who) == "string") then
                        if type(q.sub) == "string" then s[q.sub] = true; p[#p + 1] = q end
                        if type(q[1]) == "number" and type(q[2]) == "number" then a[#a + 1] = q end
                    end
                end
            end
        end
        GT.tcache[ck] = { t = now, s = s, p = p, a = a }
        return s, p, a
    end
    -- v256 true within 150 yards of a learned service of this map, named area or not: walkways are learned there (a starting area's trainers and vendors)
    function GT.svcNear(id, x, y, d)
        local _, _, a = GT.townsIn(id, d)
        if not (a and x and y) then return false end
        local w, h = GT.size(id)
        for _, q in ipairs(a) do if math.sqrt(((q[1] - x) * w) ^ 2 + ((q[2] - y) * h) ^ 2) < 150 then return true end end
        return false
    end
    function GT.townAt(id, sub, d)   -- the town at this map and named area, or nil
        if GT.wholeTown(id) then return GT.nameOf(id) end
        if type(sub) == "string" and sub ~= "" and GT.townsIn(id, d)[sub] then return sub end
    end
    function GT.townNear(id, x, y)   -- a spot with no named area of its own (one from Questie): the town of a learned service within 150 yards
        if GT.wholeTown(id) then return GT.nameOf(id) end
        local _, p = GT.townsIn(id)
        local w, h = GT.size(id)
        local best, bd
        for _, q in ipairs(p) do local d = math.sqrt(((q[1] - x) * w) ^ 2 + ((q[2] - y) * h) ^ 2); if d < 150 and (not bd or d < bd) then best, bd = q.sub, d end end
        return best
    end
    function GT.subNow() local s; pcall(function() s = GetSubZoneText() end); if type(s) ~= "string" or s == "" then return nil end return s end
    -- VCFI: each capital, its zone and its continent by the names the game shows in its own language (the English above if the game gives none)
    local function locNames()
        if GT._loc then return end
        GT._loc = true
        for _, c in ipairs(CITIES) do
            pcall(function()
                local i = C_Map.GetMapInfo(c.id)
                if not (i and type(i.name) == "string" and i.name ~= "") then return end
                c.name = i.name
                local z = i.parentMapID and i.parentMapID > 0 and C_Map.GetMapInfo(i.parentMapID)
                if not (z and type(z.name) == "string" and z.name ~= "") then return end
                c.zone = z.name
                local k = z.parentMapID and z.parentMapID > 0 and C_Map.GetMapInfo(z.parentMapID)
                if k and type(k.name) == "string" and k.name ~= "" then c.cont = k.name end
            end)
        end
    end
    -- VCFI: the level line of a tooltip in any language (the game's own word for Level)
    function GT.isLevel(tx)
        if tx:find("^Level") then return true end
        local w = type(LEVEL) == "string" and LEVEL or ""
        return w ~= "" and tx:sub(1, #w) == w
    end
    function GT.here()
        locNames()
        local id; pcall(function() id = C_Map.GetBestMapForUnit("player") end)
        local c = id and mapRec(id)
        if not c then return nil end
        local pos; pcall(function() pos = C_Map.GetPlayerMapPosition(id, "player") end)
        local x, y; if pos then x, y = pos:GetXY() end
        if not x or x <= 0 then return c, nil end
        return c, x, y
    end
    function GT.size(id)
        local w, h; pcall(function() w, h = C_Map.GetMapWorldSize(id) end)
        if not w or w <= 0 then w, h = 1000, 1000 end
        return w, h
    end
    function GT.spot(id, name, px, py)
        local s = db().spots[id] and db().spots[id][name]
        if type(s) == "table" and type(s[1]) == "number" then return s[1], s[2], false end   -- an older single spot
        if type(s) == "table" and s[1] then   -- v239 several (mailboxes, banks): the nearest to you
            local best, bd
            for _, q in ipairs(s) do local d = ((q[1] - (px or q[1])) ^ 2) + ((q[2] - (py or q[2])) ^ 2); if not bd or d < bd then best, bd = q, d end end
            return best[1], best[2], false, nil, best.sub
        end
        local fa = GT.findAsIGo()   -- v262 LET ME FIND IT AS I GO: only what the player has found
        local sh = not fa and type(ZENVCI_GOTO_NPCS) == "table" and ZENVCI_GOTO_NPCS.places and ZENVCI_GOTO_NPCS.places[id] and ZENVCI_GOTO_NPCS.places[id][name]
        if sh and sh[1] then   -- v249 the places that come with VCF (read from the QuestieDB add-on's data): the nearest to you
            local best, bd
            for _, q in ipairs(sh) do local d = ((q[1] - (px or q[1])) ^ 2) + ((q[2] - (py or q[2])) ^ 2); if not bd or d < bd then best, bd = q, d end end
            return best[1], best[2], false, "questie"
        end
        local r = not fa and ROUGH[id] and ROUGH[id][name]
        if r then return r[1], r[2], true end
    end
    -- learning: every walked cell, and the steps actually taken between cells (no jumps, so no cliff is ever crossed by the path)
    local function key(ix, iy) return ix .. ":" .. iy end
    -- v263 THE ROAD FROM A TOWN TO THE CITY (user, 2026-12-21: "some of these might even originate from the starter towns that have a mailbox"; "those paths will just be
    -- from that area to the big city, really"): outside towns nothing is learned, except this one way. It is held while you walk and kept only when you get from a town of
    -- this map to a way into a city, or back, fairly directly (at most 1.6 times as far as straight), on foot or mounted, not swimming, and no way is known yet.
    function GT.cityExit(map, X, Y, w, h)
        for _, d in ipairs({ sharedDb(), type(ZENVCI_GOTO_BASE) == "table" and ZENVCI_GOTO_BASE or {} }) do
            for to, e in pairs(type(d.exits) == "table" and type(d.exits[map]) == "table" and d.exits[map] or {}) do
                if cityOf(to) and type(e) == "table" and e[1] and math.sqrt((e[1] * w - X) ^ 2 + (e[2] * h - Y) ^ 2) < 200 then return true end
            end
        end
        return false
    end
    function GT.cityWay(map, X, Y, w, h)   -- is a way from here to one of the ways into a city known already?
        for _, d in ipairs({ sharedDb(), type(ZENVCI_GOTO_BASE) == "table" and ZENVCI_GOTO_BASE or {} }) do
            for to, e in pairs(type(d.exits) == "table" and type(d.exits[map]) == "table" and d.exits[map] or {}) do
                if cityOf(to) and type(e) == "table" and e[1] then
                    local r, rough = GT.route(map, X / w, Y / h, e[1], e[2])
                    local ok = not rough
                    for _, q in ipairs(r or {}) do if q.gap then ok = false end end
                    if ok then return true end
                end
            end
        end
        return false
    end
    function GT.road(c, X, Y, w, h, inTown, falling, swim, left)
        local R = GT.rd
        if left then
            if R and R.map == left.id and cityOf(c.id) then local lw, lh = GT.size(left.id); GT.roadKeep(R, left.x * lw, left.y * lh, lw, lh, true) end
            GT.rd = nil; R = nil
        end
        if cityOf(c.id) or GT.isDungeon(c.id) then GT.rd = nil return end
        local gate = GT.cityExit(c.id, X, Y, w, h)
        if R and R.map == c.id then
            local q = R.ps[#R.ps]
            local d = math.sqrt((q[1] - X) ^ 2 + (q[2] - Y) ^ 2)
            if d > 12 or swim or R.len > 6000 then GT.rd = nil; R = nil
            elseif d >= 2 and not falling then R.ps[#R.ps + 1] = { X, Y }; R.len = R.len + d end
        end
        if not R and left and cityOf(left.id) then GT.rd = { map = c.id, gate = true, ps = { { X, Y } }, len = 0 } end   -- out of the city
        if inTown then
            if R and R.map == c.id and R.len > 100 then GT.roadKeep(R, X, Y, w, h, gate) end
            GT.rd = { map = c.id, gate = gate, ps = { { X, Y } }, len = 0 }
        end
    end
    function GT.roadKeep(R, X, Y, w, h, gate)
        GT.rd = nil
        if (R.gate and gate) or #R.ps < 10 then return end
        local A = R.ps[1]
        local st = math.sqrt((A[1] - X) ^ 2 + (A[2] - Y) ^ 2)
        if st < 100 or R.len > 1.6 * st + 60 then return end
        local r, rough = GT.route(R.map, A[1] / w, A[2] / h, X / w, Y / h)
        local known = not rough
        for _, q in ipairs(r or {}) do if q.gap then known = false end end
        if known then return end
        if not (R.gate or gate or GT.cityWay(R.map, A[1], A[2], w, h) or GT.cityWay(R.map, X, Y, w, h)) then return end   -- neither end leads on to a city
        -- straight stretches thinned (half a yard), at most 8 yards from point to point: a road costs little
        local ps, keep = R.ps, { [1] = true, [#R.ps] = true }
        local st2 = { { 1, #ps } }
        while #st2 > 0 do
            local v = table.remove(st2); local a, b = ps[v[1]], ps[v[2]]
            local dx, dy = b[1] - a[1], b[2] - a[2]; local ll = dx * dx + dy * dy
            local bi, bd = nil, 0.5
            for i = v[1] + 1, v[2] - 1 do
                local t = ll > 0 and math.max(0, math.min(1, ((ps[i][1] - a[1]) * dx + (ps[i][2] - a[2]) * dy) / ll)) or 0
                local d = math.sqrt((ps[i][1] - a[1] - t * dx) ^ 2 + (ps[i][2] - a[2] - t * dy) ^ 2)
                if d > bd then bi, bd = i, d end
            end
            if not bi and ll > 6.25 --[[ v263, 64 before ]] and v[2] - v[1] > 1 then bi = math.floor((v[1] + v[2]) / 2) end
            if bi then keep[bi] = true; st2[#st2 + 1] = { v[1], bi }; st2[#st2 + 1] = { bi, v[2] } end
        end
        local d = sharedDb(); d.lines = d.lines or {}
        local m = d.lines[R.map] or { p = {}, e = {}, n = 0 }; d.lines[R.map] = m
        local ix = GT.lineIndex(m, w, h)
        local function near(q)   -- the learned walkway it starts from or ends at
            local best, bd
            local bx, by = math.floor(q[1] / 2), math.floor(q[2] / 2)
            for ax = bx - 6, bx + 6 do for ay = by - 6, by + 6 do for i in pairs(ix[ax .. ":" .. ay] or {}) do
                local p = m.p[i]; local e = math.sqrt((p[1] * w - q[1]) ^ 2 + (p[2] * h - q[2]) ^ 2)
                if not p[4] and e <= 10 and (not bd or e < bd) then best, bd = i, e end
            end end end
            return best
        end
        local a0, b0 = near(ps[1]), near(ps[#ps])
        local ids, prev = {}, nil
        for i = 1, #ps do if keep[i] then
            local id = GT.linePoint(m, ps[i][1], ps[i][2], nil, w, h, prev)
            if id then ids[#ids + 1] = id; if prev then GT.twLink(m, w, h, prev, id, 14) end; prev = id end
        end end
        if a0 then GT.twLink(m, w, h, a0, ids[1], 14) end
        if b0 then GT.twLink(m, w, h, ids[#ids], b0, 14) end
        GT.rdEnd = { m = m, id = ids[#ids] }   -- the town's own walkway starts with the very next breadcrumb: joined there
        GT.lver[m] = (GT.lver[m] or 0) + 1
        local o = GT.ownDb and GT.ownDb()
        if o and o ~= d then o.seen = o.seen or {}; o.seen[R.map] = o.seen[R.map] or {}; for _, id in ipairs(ids) do o.seen[R.map][id] = true end end
        GT.roadLast = { map = R.map, yards = R.len, points = #ids }
    end
    function GT.learn()
        local c, x, y = GT.here()
        if not (c and x) then GT.lastPt = nil return end
        -- v249 the way from one map to the next: where you stood when you left a map, and where you came in
        local taxi = false; pcall(function() taxi = UnitOnTaxi("player") end)
        local nowT = GetTime()
        local w, h = GT.size(c.id)
        -- v309 (user, 2026-12-09, the shipped map's tidy): each zone's real size in yards, kept once, so the release tool can find the places on the walkways
        if not (GT.sizeSaved and GT.sizeSaved[c.id]) then
            pcall(function()
                local rw, rh = C_Map.GetMapWorldSize(c.id)
                if rw and rw > 0 and rh and rh > 0 then local sz = sharedDb().sizes or {}; sharedDb().sizes = sz; sz[c.id] = { rw, rh } end
            end)
            GT.sizeSaved = GT.sizeSaved or {}; GT.sizeSaved[c.id] = true
        end
        -- v302 (user, 2026-12-08, walking to the Cooking Trainer: "that's through a lake", "it's a dead end wall"; then "only flight is the way we cannot path
        -- ourselves", "only include swimming IF the player swam it", "link the flight paths and zeppelins and boats ... a to b and a to c and b to c"):
        -- walkways are what you walked or swam yourself. A flight path, or anything faster than feet or a mount (a zeppelin, a boat, being flung), is
        -- never a walkway: the steps break there, and a flight, zeppelin or boat is kept as a LINK between two stops instead (GT.noteRide).
        local fast = false
        local lp = GT.lastPos
        if lp and lp.id == c.id and nowT > lp.t then
            local d = math.sqrt(((x - lp.x) * w) ^ 2 + ((y - lp.y) * h) ^ 2)
            if d / (nowT - lp.t) > 26 then fast = true end   -- yards a second: running about 7, a fast mount about 14, Plainsrunning on one about 22
        end
        GT.lastPos = { id = c.id, x = x, y = y, t = nowT }
        pcall(GT.noteRide, c, x, y, taxi, fast, nowT)
        if taxi then GT.twTaxi = nowT end
        if taxi or fast then GT.fastT = GT.fastT or nowT; if taxi or nowT - GT.fastT > 2 then GT.dk = nil; GT.rode = true end; GT.rd = nil; pcall(GT.twEnd); GT.lastPt = nil; GT.fallT0 = nil; GT.fallSteps = nil; GT.fallF = nil return end   -- (map positions are level: a fall itself is never "fast")
        GT.fastT = nil
        local swim = false
        pcall(function() swim = IsSwimming and IsSwimming() or false end)
        local left = (GT.lastMap and GT.lastMap.id ~= c.id and nowT - GT.lastMap.t < 12) and GT.lastMap or nil
        -- v241 (user: "can we detect elevation changes ... I have very bad depth perception", "if it is a ramp, the line hue color changes"): the height,
        -- if this game gives it to add-ons (DB._goto.zLook says)
        local z
        pcall(function() local _, _, zz = UnitPosition("player"); z = zz end)
        if z == 0 then z = nil end
        local falling = IsFalling and IsFalling() or false
        -- v302 a DROP is a fall of a second or more (about 10 yards; a jump is shorter), timed from leaving the ground to landing. The steps taken
        -- while in the air are kept until you land, and only then marked as a drop (a way down only), or as ordinary steps after a jump.
        if falling and not GT.fallT0 then GT.fallT0 = nowT; GT.fallSteps = {}; GT.fallF = {}; local S0 = GT.twS; if S0 then local gw, gh = GT.size(c.id); GT.fallF.r0 = GT.twDist(x * gw, y * gh, S0.t.x, S0.t.y) end end
        local landed = (not falling) and GT.fallT0
        local inTown = GT.townAt(c.id, GT.subNow(), sharedDb()) ~= nil or GT.svcNear(c.id, x, y, sharedDb()) or (GT.mixOn() and GT.svcNear(c.id, x, y, ZENVCI_GOTO_BASE))   -- v315) towns and dungeons only; v339 or near a learned service
        -- v317 WALKED LINES (user, 2026-12-10: "throw out known pathing. keep the locations for the npcs and such but we need to rework this pathing in a
        -- better way. it needs to be precise as the capital cities and dungeons will be and are intentionally maze-like"; "a 4 square sized donut still has a
        -- hole in the middle"). The 4-yard squares are gone, and so is everything learned with them (the old 'walk' data is no longer read; it is not deleted).
        -- Now: while you move freely, a BREADCRUMB about every yard, at the exact position the game gives. Two breadcrumbs are joined only because you
        -- walked from one to the other, so two corridors side by side never join. A breadcrumb that lands within a yard of a known one (at the same height)
        -- merges into it and their positions are AVERAGED, so walking a way again makes it more exact. SUCCESS MOMENTUM: a stretch where you are pushing on
        -- but barely moving (against a wall, stuck on a pole) drops nothing; the line breaks there unless it is under 3 yards.
        local X, Y = x * w, y * h
        if not (GT.twCleaned and GT.twCleaned[c.id]) then
            GT.twCleaned = GT.twCleaned or {}; GT.twCleaned[c.id] = true
            local m0 = sharedDb().lines and sharedDb().lines[c.id]
            if m0 and m0.tw then pcall(GT.twClean, m0, GT.size(c.id)) end
        end
        if GT.twSeeded[c.id] == nil then pcall(GT.twSeed, c.id) end   -- v260 the shipped towers of this map, before the first step in it is written
        pcall(GT.road, c, X, Y, w, h, inTown, falling, swim, left)
        local L = GT.lastPt
        if left or not inTown or (L and L.id ~= c.id) then pcall(GT.twEnd); L = nil; GT.lastPt = nil end
        local dt = (GT.learnT and nowT - GT.learnT < 0.5) and (nowT - GT.learnT) or 0
        GT.learnT = nowT
        local crumb = false
        if inTown and not L then
            L = { id = c.id, X = X, Y = Y, exp = 0, pid = setmetatable({}, { __mode = "k" }) }; GT.lastPt = L; crumb = true
        elseif L then
            local v = 0; pcall(function() v = GetUnitSpeed("player") or 0 end)
            L.exp = L.exp + v * dt   -- how far your speed says you went since the last breadcrumb
            local d = math.sqrt((X - L.X) ^ 2 + (Y - L.Y) ^ 2)
            if d >= 1 then
                if falling or L.exp <= 0 or d / L.exp >= 0.7 then crumb = true
                else L.blocked = true end   -- pushing, barely moving: nothing learned from this stretch
                L.X, L.Y, L.exp = X, Y, 0
            end
        end
        writeAll(function()
            GT.noteMap(c)
            local A, B; if left then A, B = GT.wpos(left.id, left.x, left.y), GT.wpos(c.id, x, y) end
            -- v263 (rule 2 needs the real way out): only when the two spots are the same place in the world, within 80 yards. A hearthstone made the inn "the way out"
            if left and not (A and B and (A.c ~= B.c or (A.x - B.x) ^ 2 + (A.y - B.y) ^ 2 > 6400)) then
                local ex = db().exits or {}; db().exits = ex
                ex[left.id] = ex[left.id] or {}; ex[left.id][c.id] = { left.x, left.y }
                ex[c.id] = ex[c.id] or {}; ex[c.id][left.id] = { x, y }
            end
            if not crumb then return end
            local tb = GT.writing
            -- v321 ONE SHARED MAP (user, 2026-11-30: "the data goes into a pool they can all go into if they chose to, or they can ignore it and only uncover
            -- bits as they explore"; 2026-12-10: "THERE IS ONLY THE SHARED MAP AND WHETHER OR NOT A PLAYER UNHIDES THE PARTS THEY HAVE WALKED"): a character's
            -- own record no longer gets a copy of the walk, only the numbers of the shared points it has walked (for SHOW AS I GO). The pool is written first.
            if tb ~= sharedDb() then
                local sid = L.pid[sharedDb()]
                if sid then
                    local se = tb.seen or {}; tb.seen = se
                    local s1 = se[c.id] or {}; se[c.id] = s1
                    if not s1[sid] then
                        s1[sid] = true
                        local pm = sharedDb().lines and sharedDb().lines[c.id]
                        if pm then GT.lver[pm] = (GT.lver[pm] or 0) + 1 end
                    end
                end
                GT.twMarkSeen(tb, c.id)
                return
            end
            local ln = db().lines or {}; db().lines = ln
            local m = ln[c.id] or { p = {}, e = {}, n = 0 }; ln[c.id] = m
            if z then
                local zl = db().zLook or { seen = 0, real = 0 }; db().zLook = zl
                zl.real = zl.real + 1; zl.min = math.min(zl.min or z, z); zl.max = math.max(zl.max or z, z)
            end
            if GT.twStep(m, c.id, w, h, X, Y, falling and GT.fallF or nil, L, tb, x, y) then return end   -- v260 inside a tower: held back until its floor is certain
            local dz = GT.deckAt(m, c.id, X, Y)
            if dz and (dz == "?" or falling) then L.pid[tb] = nil; L.tr = nil return end   -- v263
            local id = GT.linePoint(m, X, Y, z or dz, w, h, L.pid[tb])
            if GT.rdEnd then if GT.rdEnd.m == m and id and not dz then GT.twLink(m, w, h, GT.rdEnd.id, id, 14) end; GT.rdEnd = nil end
            if not dz then GT.twTrail(m, c.id, w, h, X, Y, falling and GT.fallF or nil, id, L, tb) end
            if L.pid[tb] == nil and GT.twS then return end   -- a tower was found right here
            local prev = L.pid[tb]
            L.pid[tb] = id
            if not (id and prev and prev ~= id) then return end
            local a, b = m.p[prev], m.p[id]
            if not (a and b) then return end
            local gap = math.sqrt((a[1] * w - b[1] * w) ^ 2 + (a[2] * h - b[2] * h) ^ 2)
            if gap > (L.blocked and 3 or 4) then return end   -- a blocked stretch or a jump across: not a known way
            m.e[prev] = m.e[prev] or {}; m.e[id] = m.e[id] or {}
            local use = math.min(50, (m.e[prev][id] or 0) + 1)
            if use == 1 then GT.lver[m] = (GT.lver[m] or 0) + 1 end   -- a new link: routes are searched again
            m.e[prev][id] = use; m.e[id][prev] = use   -- v302 how often each link is walked: of two ways about as long, the one you use wins
            local lo, hi = math.min(prev, id), math.max(prev, id)
            local uk = lo .. ":" .. hi
            if falling or L.wasFalling then
                if GT.fallSteps then GT.fallSteps[#GT.fallSteps + 1] = { m, prev, id } end
            elseif m.drop then m.drop[prev .. ">" .. id] = nil; m.drop[id .. ">" .. prev] = nil end   -- walked on foot: not a drop after all
            -- v302 swum: a step taken swimming is marked as water, so GO TO can offer an all-on-land way. Walked on foot later, it is not water.
            if swim then m.swim = m.swim or {}; m.swim[uk] = true
            elseif m.swim then m.swim[uk] = nil end
        end)
        if crumb and L then L.blocked = nil; L.wasFalling = falling end
        if landed then
            -- v261 (the user's own hop off the inside of Thunder Bluff's ramp, 2026-12-21): a short fall toward the middle of a tower is a drop to another floor too
            local S0, F0 = GT.twS, GT.fallF
            local r1 = S0 and GT.twDist(X, Y, S0.t.x, S0.t.y)
            local inward = F0 and r1 and F0.r0 and nowT - GT.fallT0 >= 0.35 and F0.r0 - r1 > 1 and r1 < 0.45 * S0.t.r
            if GT.fallF and (inward or nowT - GT.fallT0 >= 0.95) then GT.fallF.real = true; if GT.twS then GT.twS.cut = true; GT.twS.shift = nil end end   -- v260 jumped down: which floor is not known
            GT.fallF = nil
            if nowT - GT.fallT0 >= 0.95 and GT.dk and type(GT.dk.z) == "number" then GT.dk.z = false; if L then L.pid = setmetatable({}, { __mode = "k" }); L.tr = nil end end   -- v263 off the platform: on the ground, not joined to it
            if GT.fallSteps and nowT - GT.fallT0 >= 1.0 then
                for _, st in ipairs(GT.fallSteps) do st[1].drop = st[1].drop or {}; st[1].drop[st[2] .. ">" .. st[3]] = true end
            end
            GT.fallT0 = nil; GT.fallSteps = nil
        end
        GT.lastMap = { id = c.id, x = x, y = y, t = nowT }
    end
    -- v317 a breadcrumb into a map's walked lines: merged (and averaged) into a known one within a yard at the same height, else a new one. Returns its number.
    -- The quick lookup (2-yard buckets) is built when first needed and never saved.
    GT.lidx = setmetatable({}, { __mode = "k" })
    GT.lver = setmetatable({}, { __mode = "k" })
    GT.rc = setmetatable({}, { __mode = "k" })     -- the last search per map's lines (the search from the place does not depend on where you stand)
    function GT.lineIndex(m, w, h)   -- 2-yard buckets of a map's points, built once and kept up to date by GT.linePoint
        local ix = GT.lidx[m]
        if not ix then
            ix = {}; GT.lidx[m] = ix
            for i, q in pairs(m.p) do local k = math.floor(q[1] * w / 2) .. ":" .. math.floor(q[2] * h / 2); ix[k] = ix[k] or {}; ix[k][i] = true end
        end
        return ix
    end
    function GT.linePoint(m, X, Y, z, w, h, prev)
        local ix = GT.lineIndex(m, w, h)
        local bx, by = math.floor(X / 2), math.floor(Y / 2)
        local best, bd
        for ax = bx - 1, bx + 1 do for ay = by - 1, by + 1 do
            for i in pairs(ix[ax .. ":" .. ay] or {}) do
                local q = m.p[i]
                local d = (q[1] * w - X) ^ 2 + (q[2] * h - Y) ^ 2
                if d <= 1 and ((z and q[4] and math.abs(q[4] - z) < 3) or (not z and not q[4])) and (not bd or d < bd) then best, bd = i, d end
            end
        end end
        -- v322 SAME PATH WITHIN 2 YARDS (user, 2026-12-10: "just rely on same path used x times and it becomes the path to use", "sure 3"): when you are
        -- walking along a known line (the point you just passed, or one or two links on from it) and pass within 2 yards of it, the walk counts as that
        -- line again, so a path you follow (MapWise's route, for one) adds up instead of leaving a second line beside the first. Only along the line you are
        -- on: a corridor behind a wall is not linked to it close by, so it is never merged.
        if not best and prev and m.p[prev] then
            local cand = { }
            for j in pairs(m.e[prev] or {}) do cand[j] = true; for k2 in pairs(m.e[j] or {}) do cand[k2] = true end end
            cand[prev] = nil
            local fd
            for i in pairs(cand) do
                local q = m.p[i]
                if q then
                    local d = (q[1] * w - X) ^ 2 + (q[2] * h - Y) ^ 2
                    if d <= 4 and ((z and q[4] and math.abs(q[4] - z) < 3) or (not z and not q[4])) and (not fd or d < fd) then best, fd = i, d end
                end
            end
            if best then
                local pq = m.p[prev]
                if (pq[1] * w - X) ^ 2 + (pq[2] * h - Y) ^ 2 < fd then return prev end   -- still nearer the point you just passed
            end
        end
        if best then
            local q = m.p[best]
            local ok = math.floor(q[1] * w / 2) .. ":" .. math.floor(q[2] * h / 2)
            local n = q[3] or 1
            q[1] = (q[1] * n + X / w) / (n + 1); q[2] = (q[2] * n + Y / h) / (n + 1)
            if z then q[4] = q[4] and (q[4] * n + z) / (n + 1) or z end
            q[3] = math.min(n + 1, 50)
            local nk = math.floor(q[1] * w / 2) .. ":" .. math.floor(q[2] * h / 2)
            if nk ~= ok then if ix[ok] then ix[ok][best] = nil end; ix[nk] = ix[nk] or {}; ix[nk][best] = true end
            return best
        end
        if m.n >= 40000 then return nil end
        m.n = m.n + 1
        m.p[m.n] = { X / w, Y / h, 1, z }
        GT.lver[m] = (GT.lver[m] or 0) + 1
        local k = bx .. ":" .. by; ix[k] = ix[k] or {}; ix[k][m.n] = true
        return m.n
    end
    -- v260 TOWERS AND SPIRAL RAMPS (user, 2026-12-21: "there are lots of ramps, stairs, spirals that are vertical"; "guard towers, other cities, watch towers";
    -- Thunder Bluff's flight tower "has egress points"; "Yes, VCF first"). The game gives add-ons no height, so every turn of a ramp was merged into the one
    -- under it and GO TO drew straight across. Now a walk that comes round over itself (a ring 3 to 15 yards in radius) makes a TOWER (m.tw), and inside it
    -- the TURNS stand in for height: a breadcrumb's fourth value is 10 for each whole turn. A pass through a tower is held back until its floor is certain: it
    -- came in or went out by a way already known (a door), which the path outside is joined to. In and out by known doors must agree: on a ramp the turns
    -- cancel out, on flat ground (round a bonfire) they do not, and then it is no tower. A jump down is a way down only. What was learned before with no
    -- floor is kept, but inside a tower it costs 20 times, so it is used only when nothing better is known. Turns do not say which way is up.
    function GT.twDist(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end
    function GT.twArc(a, b) return (b - a + math.pi) % (2 * math.pi) - math.pi end
    function GT.twAt(m, X, Y) for _, t in ipairs(type(m) == "table" and m.tw or {}) do if GT.twDist(X, Y, t.x, t.y) <= t.r + 0.5 then return t end end end
    function GT.twNear(m, X, Y) for _, t in ipairs(m.tw or {}) do if GT.twDist(X, Y, t.x, t.y) <= t.r + 6 then return t end end end
    function GT.twLoop(tr)   -- the newest full loop at the end of a walk, or nil
        local n, len = #tr, 0
        for k = n - 1, 1, -1 do
            if (tr[k][3] and tr[k][3].real) or (tr[k + 1][3] and tr[k + 1][3].real) then return nil end
            local st = GT.twDist(tr[k][1], tr[k][2], tr[k + 1][1], tr[k + 1][2])
            len = len + st
            if len > 95 or st > 6 then return nil end
            if len > 15 and GT.twDist(tr[k][1], tr[k][2], tr[n][1], tr[n][2]) <= 2.5 then
                local x0, x1, y0, y1 = 1e9, -1e9, 1e9, -1e9
                for i = k, n do x0 = math.min(x0, tr[i][1]); x1 = math.max(x1, tr[i][1]); y0 = math.min(y0, tr[i][2]); y1 = math.max(y1, tr[i][2]) end
                local cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
                local rot, lo, hi, a = 0, 1e9, 0, nil
                for i = k, n do
                    local r = GT.twDist(tr[i][1], tr[i][2], cx, cy); lo = math.min(lo, r); hi = math.max(hi, r)
                    local b = math.atan2(tr[i][2] - cy, tr[i][1] - cx); if a then rot = rot + GT.twArc(a, b) end; a = b
                end
                if math.abs(rot) / (2 * math.pi) > 0.85 and hi >= 3 and hi <= 15 and lo >= 0.4 * hi then return { x = cx, y = cy, r = hi + 0.5, doors = {}, ok = 0, bad = 0 } end
                return nil
            end
        end
    end
    function GT.twLink(m, w, h, a, b, far, drop)
        if not (a and b) or a == b or not (m.p[a] and m.p[b]) then return end
        local p, q = m.p[a], m.p[b]
        if GT.twDist(p[1] * w, p[2] * h, q[1] * w, q[2] * h) > far then return end
        if not drop and p[4] and q[4] and math.abs(p[4] - q[4]) > 4 then return end   -- v263 one step is never a floor
        m.e[a] = m.e[a] or {}; m.e[b] = m.e[b] or {}
        local u = math.min(50, (m.e[a][b] or 0) + 1); m.e[a][b] = u; m.e[b][a] = u
        if drop then m.drop = m.drop or {}; m.drop[a .. ">" .. b] = true
        elseif m.drop then m.drop[a .. ">" .. b] = nil; m.drop[b .. ">" .. a] = nil end
    end
    function GT.twJoined(m, w, h, out, z)   -- is this breadcrumb outside joined, within 15 yards of path, to that floor? (a way out can sit right above another)
        local far, q, i = { [out] = 0 }, { out }, 1
        while q[i] do
            local u = q[i]; i = i + 1
            local a = m.p[u]
            for j in pairs(m.e[u] or {}) do
                local b = m.p[j]
                if a and b and not far[j] then
                    if b[4] then if math.abs(b[4] - z) < 3 then return true end
                    else local d = far[u] + GT.twDist(a[1] * w, a[2] * h, b[1] * w, b[2] * h); if d <= 15 then far[j] = d; q[#q + 1] = j end end
                end
            end
        end
        return false
    end
    -- v261 WORKS THE FIRST TIME (user, 2026-12-21: "I'd rather people not have to deal with 'it'll work after this!' and have it work the first time. That's why I
    -- AM doing the testing"): the towers in the map that comes with VCFI (SHOW IT ALL with USE THE VCF MAP TOO) go into the player's pool before they are
    -- needed: the ramp, its doors and the first 15 yards of path outside. A tower the player learned with as many doors or more stays as it is.
    GT.twSeeded = {}
    -- v261 the same for hops learned before: on the ramp itself (more than most of a turn from its lowest and highest breadcrumb) nobody walks into the middle of a
    -- tower, so such a step is a way down only. Nothing is removed. Not where the middle is a floor (more than a few breadcrumbs there).
    function GT.twClean(m, w, h)
        for _, t in ipairs(m.tw or {}) do
            local lo, hi, inn, all = 1e9, -1e9, 0, 0
            local at = {}
            for i, q in pairs(m.p) do if q[4] then
                local r = GT.twDist(q[1] * w, q[2] * h, t.x, t.y)
                if r <= t.r + 1 then at[i] = r; lo = math.min(lo, q[4]); hi = math.max(hi, q[4]) end
            end end
            for i, r in pairs(at) do local z = m.p[i][4]; if z > lo + 8 and z < hi - 8 then all = all + 1; if r < 0.28 * t.r then inn = inn + 1 end end end
            if all > 20 and inn > 0 and inn < 0.1 * all then
                for i, r in pairs(at) do
                    local z = m.p[i][4]
                    if z > lo + 8 and z < hi - 8 and r >= 0.28 * t.r then
                        for j in pairs(m.e[i] or {}) do
                            if at[j] and at[j] < 0.28 * t.r and not (m.drop and m.drop[i .. ">" .. j]) then
                                m.drop = m.drop or {}; m.drop[i .. ">" .. j] = true; m.drop[j .. ">" .. i] = nil
                                GT.lver[m] = (GT.lver[m] or 0) + 1
                            end
                        end
                    end
                end
            end
        end
    end
    function GT.twSeed(map)
        if not GT.mixOn() then return end
        local bl = type(ZENVCI_GOTO_BASE.lines) == "table" and ZENVCI_GOTO_BASE.lines[map]
        if type(bl) ~= "table" or type(bl.tw) ~= "table" or GT.twSeeded[map] == bl or GT.twS then return end
        local w, h; pcall(function() w, h = C_Map.GetMapWorldSize(map) end)
        if not (w and h and w > 0 and h > 0) then return end
        GT.twSeeded[map] = bl
        local g = ZenVCIExportDB._goto
        g.lines = g.lines or {}
        local m = g.lines[map] or { p = {}, e = {}, n = 0 }
        local changed = false
        for _, bt in pairs(bl.tw) do
            local ids, floors = {}, 0
            for i, q in pairs(bl.p) do if q[4] and GT.twDist(q[1] * w, q[2] * h, bt.x, bt.y) <= math.max(bt.r + 1, type(bt.deck) == "table" and bt.deck.r or 0) then ids[#ids + 1] = i; floors = floors + 1 end end
            local nd = 0; for _ in pairs(bt.doors or {}) do nd = nd + 1 end
            local sig, take = nd .. ":" .. floors, floors > 0 and nd > 0 and (m.n or 0) < 38000
            for _, t in ipairs(m.tw or {}) do
                if GT.twDist(t.x, t.y, bt.x, bt.y) < t.r + bt.r and (t.sig == sig or #t.doors >= nd) then take = false end
            end
            if take then
                changed = true
                -- a tower learned here with fewer doors makes room, with the floors of the places in it (the two count their turns from different doors)
                local gone, old = {}, {}
                for k = #(m.tw or {}), 1, -1 do
                    local t = m.tw[k]
                    if GT.twDist(t.x, t.y, bt.x, bt.y) < t.r + bt.r then old[#old + 1] = t; table.remove(m.tw, k) end
                end
                for _, t in ipairs(old) do
                    for i, q in pairs(m.p) do if q[4] and GT.twDist(q[1] * w, q[2] * h, t.x, t.y) <= t.r + 1 then gone[i] = true end end
                    for _, kind in ipairs({ "spots", "npcs" }) do for _, l in pairs(type(g[kind]) == "table" and g[kind][map] or {}) do
                        if type(l) == "table" then
                            if l.z then l.z = nil end
                            for _, q in ipairs(l) do if type(q) == "table" and q.z and GT.twDist(q[1] * w, q[2] * h, t.x, t.y) <= t.r + 1 then q.z = nil end end
                        end
                    end end
                end
                for i in pairs(gone) do m.p[i] = nil; for j in pairs(m.e[i] or {}) do if m.e[j] then m.e[j][i] = nil end end; m.e[i] = nil end
                for _, part in ipairs({ "drop", "swim" }) do for k in pairs(m[part] or {}) do for x in tostring(k):gmatch("%d+") do if gone[tonumber(x)] then m[part][k] = nil break end end end end
                GT.lidx[m] = nil
                local ix = GT.lineIndex(m, w, h)
                -- the ramp, then the path outside its doors
                local far, k = {}, 1
                for _, i in ipairs(ids) do far[i] = 0 end
                while ids[k] do
                    local u = ids[k]; k = k + 1
                    local a = bl.p[u]
                    for j in pairs((bl.e or {})[u] or {}) do
                        local q = bl.p[j]
                        if q and not q[4] and not far[j] then
                            local d = far[u] + GT.twDist(a[1] * w, a[2] * h, q[1] * w, q[2] * h)
                            if d <= 15 then far[j] = d; ids[#ids + 1] = j end
                        end
                    end
                end
                local to = {}
                for _, i in ipairs(ids) do
                    local q = bl.p[i]
                    local X, Y = q[1] * w, q[2] * h
                    local bx, by = math.floor(X / 2), math.floor(Y / 2)
                    local best, bd
                    if not q[4] then for ax = bx - 1, bx + 1 do for ay = by - 1, by + 1 do for j in pairs(ix[ax .. ":" .. ay] or {}) do
                        local r = m.p[j]; local d = GT.twDist(r[1] * w, r[2] * h, X, Y)
                        if not r[4] and d <= 1 and (not bd or d < bd) then best, bd = j, d end
                    end end end end
                    if not best then
                        m.n = m.n + 1; best = m.n; m.p[best] = { q[1], q[2], q[3], q[4] }
                        local c = bx .. ":" .. by; ix[c] = ix[c] or {}; ix[c][best] = true
                    end
                    to[i] = best
                end
                for i, a in pairs(to) do for j, u in pairs((bl.e or {})[i] or {}) do
                    local b2 = to[j]
                    if b2 and b2 ~= a then m.e[a] = m.e[a] or {}; m.e[b2] = m.e[b2] or {}; local v = math.max(m.e[a][b2] or 0, u); m.e[a][b2] = v; m.e[b2][a] = v end
                end end
                for k2 in pairs(bl.drop or {}) do
                    local a, b2 = tostring(k2):match("^(%d+)>(%d+)$"); a, b2 = to[tonumber(a or "")], to[tonumber(b2 or "")]
                    if a and b2 and a ~= b2 then m.drop = m.drop or {}; m.drop[a .. ">" .. b2] = true end
                end
                local t = { x = bt.x, y = bt.y, r = bt.r, ok = math.max(1, bt.ok or 1), bad = 0, base = true, sig = sig, doors = {}, deck = type(bt.deck) == "table" and { z = bt.deck.z, r = bt.deck.r } or nil }
                for _, d in pairs(bt.doors) do t.doors[#t.doors + 1] = { x = d.x, y = d.y, turn = d.turn } end
                m.tw = m.tw or {}; m.tw[#m.tw + 1] = t
            end
        end
        if changed then
            g.lines[map] = m
            GT.lver[m] = (GT.lver[m] or 0) + 1; GT.rc[m] = nil; GT.mixDirty = true
            if GT.mixL then GT.mixL[map] = nil end
        end
    end
    -- v261 a character that does not learn (its own choice) is still told apart by floor in the shipped map's towers: only watched, nothing is kept
    function GT.twWatch()
        local c, x, y = GT.here()
        local m = c and x and type(ZENVCI_GOTO_BASE) == "table" and type(ZENVCI_GOTO_BASE.lines) == "table" and ZENVCI_GOTO_BASE.lines[c.id]
        local taxi = false; pcall(function() taxi = UnitOnTaxi("player") end)
        if taxi then GT.twTaxi = GetTime() end
        if type(m) ~= "table" or type(m.tw) ~= "table" or taxi then GT.twS = nil; GT.twW = nil return end
        local w, h = GT.size(c.id)
        local X, Y = x * w, y * h
        local falling = IsFalling and IsFalling() or false
        if falling then GT.fallT0 = GT.fallT0 or GetTime()
        elseif GT.fallT0 then if GetTime() - GT.fallT0 >= 1 and GT.twS then GT.twS.shift = nil end; GT.fallT0 = nil end
        local W = GT.twW
        if W and W.id == c.id and GT.twDist(W.X, W.Y, X, Y) < 1 then return end
        if W and (W.id ~= c.id or GT.twDist(W.X, W.Y, X, Y) > 30) then W = nil; GT.twS = nil end
        local t = GT.twAt(m, X, Y)
        local S = GT.twS
        if S then
            if t ~= S.t and GT.twDist(X, Y, S.t.x, S.t.y) > S.t.r + 4.5 then GT.twS = nil else GT.twAdd(S, X, Y) end
        elseif t then
            t.base = true
            S = GT.twBegin(m, c.id, w, h, t, W and -1 or nil); S.watch = true
            GT.twAdd(S, X, Y); GT.twSettle(S, X, Y)
        end
        GT.twW = { id = c.id, X = X, Y = Y }
    end
    function GT.twDoor(t, m, w, h, X, Y, turn, out)   -- the whole turns to add so that 'turn' agrees with a known door here; nil: none; false: two floors fit
        local s
        for _, d in ipairs(t.doors) do
            if GT.twDist(d.x, d.y, X, Y) <= 4 and GT.twJoined(m, w, h, out, 10 * d.turn) then
                local k = math.floor(d.turn - turn + 0.5)
                if s and s ~= k then return false end
                s = k
            end
        end
        if s == nil and t.base then   -- v261 a tower from the shipped map: all its doors are known, so the side you come in on is enough
            local a = math.atan2(Y - t.y, X - t.x)
            for _, d in ipairs(t.doors) do
                if math.abs(GT.twArc(math.atan2(d.y - t.y, d.x - t.x), a)) * t.r <= 5 then
                    local k = math.floor(d.turn - turn + 0.5)
                    if s and s ~= k then return false end
                    s = k
                end
            end
        end
        return s
    end
    function GT.twPut(m, w, h, ps, prev, z)   -- ordinary ground (no floor), or a tower's platform (v263)
        for _, p in ipairs(ps) do
            local id = GT.linePoint(m, p[1], p[2], z, w, h, prev)
            if id then GT.twIds[id] = true; if prev then GT.twLink(m, w, h, prev, id, 4) end; prev = id end
        end
        return prev
    end
    GT.twIds = {}   -- breadcrumbs laid down here, for this character's SHOW AS I GO list
    function GT.twMarkSeen(own, map)
        if next(GT.twIds) == nil then return end
        own.seen = own.seen or {}; own.seen[map] = own.seen[map] or {}
        for id in pairs(GT.twIds) do own.seen[map][id] = true end
        GT.twIds = {}
    end
    function GT.twNote(q) local S = GT.twS; if S and type(q) == "table" and q.z then S.places[#S.places + 1] = q end end
    function GT.twDrop(m, w, h, t)   -- not a tower after all: its breadcrumbs are ordinary ones again
        for i, x in ipairs(m.tw or {}) do if x == t then table.remove(m.tw, i) break end end
        if m.tw and #m.tw == 0 then m.tw = nil end
        for _, q in pairs(m.p) do if q[4] and GT.twDist(q[1] * w, q[2] * h, t.x, t.y) <= t.r + 1 then q[4] = nil end end
    end
    -- a pass is over. went: the breadcrumb outside, nil when it ended inside (a flight, a /reload, logging out)
    function GT.twFinish(S, went)
        local m, w, h, t = S.m, S.w, S.h, S.t
        local TAU = 2 * math.pi
        local parts, cur = {}, {}
        for _, p in ipairs(S.ps) do
            local fell = p[3] and p[3].real
            if (fell or p.cut) and #cur > 0 then parts[#parts + 1] = cur; cur = {} end
            if not fell then cur[#cur + 1] = p end
        end
        if #cur > 0 then parts[#parts + 1] = cur end
        local isNew = #t.doors == 0 and t.ok == 0
        local learned, flat, lastId = false, false, nil
        -- v263 (user, 2026-12-21, after falls had given a whole climb and the flight master a wrong floor): a step is kept only where its floor is certain: counted from
        -- someone you saw up close or a known door, and backwards from the door you left by. What lies between two sure points that do not agree is not learned.
        local function lay(q, prev, g, first0)
            local first, pz
            local lo, hi; if t.ok >= 3 then lo, hi = GT.twEnds(S) end
            for _, p in ipairs(q) do
                -- v263 walking round the ground room (or the top) turns you past the last floor: those steps are no ramp and are not learned as one
                if p.z and not (lo and hi and (p.z < lo - 1.2 or p.z > hi + 1.2)) then
                    if pz and math.abs(p.z - pz) > 3 then prev = nil end   -- one step is never a floor
                    pz = p.z
                    local id = GT.linePoint(m, p[1], p[2], p.z, w, h, prev)
                    if id then GT.twIds[id] = true; if prev then GT.twLink(m, w, h, prev, id, 4) end; first = first or id; prev = id; learned = true end
                else prev, pz = nil, nil end
            end
            if g and prev and q[#q].z then GT.twLink(m, w, h, prev, g, 4) end
            return first, q[#q].z and prev or nil
        end
        for i, q in ipairs(parts) do
            local c, g = i == 1 and S.came or nil, i == #parts and went or nil
            local tn, a = {}, nil
            for k, p in ipairs(q) do
                local b = math.atan2(p[2] - t.y, p[1] - t.x)
                tn[k] = a and tn[k - 1] + GT.twArc(a, b) / TAU or b / TAU; a = b
            end
            local A, B = q[1], q[#q]
            if isNew and i == 1 then
                if c and g and GT.twDist(A[1], A[2], B[1], B[2]) <= 4 and math.abs(tn[1] - tn[#q]) > 0.5 then flat = true break end
                for k, p in ipairs(q) do p.z = 10 * tn[k] end
            end
            local s2 = g and not isNew and GT.twDoor(t, m, w, h, B[1], B[2], tn[#q], g)
            if s2 then
                local zz = 10 * (tn[#q] + s2)
                if not B.z or math.abs(B.z - zz) >= 4 then   -- the door you left by is sure: counted back from it, to the last sure point, a fall, or the middle of the tower
                    for k = #q, 1, -1 do
                        local p = q[k]
                        if p.sure or (p.z and math.abs(p.z - 10 * (tn[k] + s2)) < 2) then break end
                        if GT.twDist(p[1], p[2], t.x, t.y) < 0.3 * t.r then for j = k, 1, -1 do if q[j].sure then break end; q[j].z = nil end break end
                        p.z = 10 * (tn[k] + s2)
                    end
                end
            end
            local prev = c and A.z and c or nil
            local first, last = lay(q, prev, g)
            if lastId and first and A.z then GT.twLink(m, w, h, lastId, first, 15, true) end   -- the jump: a way down only
            lastId = last
            local function door(p, k)
                for _, d in ipairs(t.doors) do if GT.twDist(d.x, d.y, p[1], p[2]) <= 4 and math.abs(10 * d.turn - p.z) < 4 then return end end
                t.doors[#t.doors + 1] = { x = p[1], y = p[2], turn = p.z / 10 }
            end
            if c and A.z then door(A) end
            if g and B.z then door(B) end
        end
        t.many = nil
        if learned and not flat and not S.clash then t.ok = t.ok + 1 end
        if flat then
            for _, q in ipairs(S.places) do q.z = nil end
            GT.twDrop(m, w, h, t); GT.twPut(m, w, h, S.ps, S.came)
        elseif isNew and not learned then GT.twDrop(m, w, h, t)
        end
        -- a ring once walked round and since only passed straight through (a bonfire): its two doors disagree with the plain walk between them
        if not flat and not t.base and S.clash then
            t.bad = t.bad + 1
            if t.bad >= 2 and t.ok < 3 and GT.twSpan(m, w, h, t) < 1.9 then GT.twDrop(m, w, h, t); S.said = "not a tower" end
        end
        GT.lver[m] = (GT.lver[m] or 0) + 1; GT.mixDirty = true
        S.said = S.said or (flat and "flat" or learned and "learned" or "not sure")
        GT.twLast = S.said   -- for checking it works
    end
    function GT.twSpan(m, w, h, t)   -- how many turns of ramp are known in a tower
        local lo, hi
        for _, q in pairs(m.p) do if q[4] and GT.twDist(q[1] * w, q[2] * h, t.x, t.y) <= t.r + 1 then lo = math.min(lo or q[4], q[4]); hi = math.max(hi or q[4], q[4]) end end
        return lo and (hi - lo) / 10 or 0
    end
    function GT.twBegin(m, map, w, h, t, came) local S = { m = m, map = map, w = w, h = h, t = t, ps = {}, came = came, places = {} }; GT.twS = S; return S end
    -- v263 the foot of the ramp can lie inside the tower (Orgrimmar's flight tower: 5 yards in). Come in on foot over the ground, you are on the ground floor until you reach
    -- it, and there the ramp begins. (Only a tower with a known platform: its other doors are up there)
    function GT.twFoot(S, X, Y, far)
        if type(S.t.deck) ~= "table" then return nil end
        for _, d in ipairs(S.t.doors) do if math.abs(10 * d.turn - S.t.deck.z) >= 12 and GT.twDist(X, Y, d.x, d.y) <= far then return d end end
    end
    function GT.twAdd(S, X, Y, F)
        local p = { X, Y, F }
        if S.cut then p.cut = true; S.cut = nil; S.way = nil end
        local b = math.atan2(Y - S.t.y, X - S.t.x)
        local r = GT.twDist(X, Y, S.t.x, S.t.y)
        local L = S.lp
        local step = L and GT.twDist(L[1], L[2], X, Y) or 0
        S.turn = S.turn and S.turn + GT.twArc(S.ang, b) / (2 * math.pi) or b / (2 * math.pi)
        -- v263 the second opinion (user: "can you tell just by steps taken how many steps between floors"; "even if not exact, it will be close"): the yards walked round the
        -- tower. Crossing its middle turns you half round in a few steps: those turns are no ramp, and the count is not sure again until a door or someone you see
        S.ang = b; S.lp = p
        GT.twFollow(S, X, Y)
        -- (a learned way of its own goes through there, like the narrow foot of Orgrimmar's ramp: then you are followed along it)
        if S.shift and L and not F and r < 0.22 * S.t.r and S.t.ok >= 1 and not S.cr then S.mid = true end
        if S.mid and r > 0.45 * S.t.r then
            S.mid = nil
            S.shift = nil; S.cr = nil   -- which side of the middle you came round is anyone's guess
        end
        if S.shift and not S.mid and S.t.ok >= 1 then
            -- nobody is above the flight master or below the lowest door (user: "flight masters if on a tower are always at the top"): walking round the top or the bottom
            -- floor turns you, but the floor stays
            local lo, hi = GT.twEnds(S)
            if lo then
                local z, fl = 10 * (S.turn + S.shift), 4.5
                while hi and z > hi + fl do S.shift = S.shift - 1; z = z - 10; S.cr = nil end
                while z < lo - fl do S.shift = S.shift + 1; z = z + 10; S.cr = nil end
                if hi and z > hi + fl then S.shift = nil end
            end
            -- counted as on the ramp, but for 6 yards not on the ramp's own path (circling the ground floor): not sure any more
            S.off = S.cr and 0 or (S.off or 0) + step
            if S.off > 6 and S.t.ok >= 2 then S.shift = nil; S.off = 0 end
            -- the yards for each turn, against the ramp's own (user: "can you tell just by steps taken"): a circle on the floor inside the ramp is much shorter
            local yt = S.shift and L and not S.cr and GT.twYards(S)
            if yt then   -- over the last 26 yards
                local yd, tt, lx, ly, la = 0, 0, X, Y, b
                for k = #S.ps, math.max(1, #S.ps - 40), -1 do
                    local q = S.ps[k]
                    if q ~= p then
                        local a = math.atan2(q[2] - S.t.y, q[1] - S.t.x)
                        yd = yd + GT.twDist(q[1], q[2], lx, ly); tt = tt + GT.twArc(a, la) / (2 * math.pi)
                        if q.sure or q.cut or yd > 26 then break end
                        lx, ly, la = q[1], q[2], a
                    end
                end
                if yd > 12 and math.abs(tt) > yd / (0.62 * yt) then S.shift = nil; S.cr = nil end
            end
        end
        if F then S.ground = nil end
        if S.ground and not S.shift then
            local d = GT.twFoot(S, X, Y, 2.5)
            if d then
                local e = d.turn - S.turn; local r = math.floor(e + 0.5)
                if math.abs(e - r) < 0.35 then S.shift = r; S.known = r; S.ground = nil; S.mid = nil; S.cr = nil; p.sure = true; p.cut = true end
            end
        end
        if S.shift and not S.mid then p.z = 10 * (S.turn + S.shift) end
        p.turn = S.turn
        return p
    end
    function GT.twYards(S)   -- yards of ramp for one turn, from its own breadcrumbs (worked out once a pass)
        if S.yt == nil then
            S.yt = false
            local len, dz = 0, 0
            for i, q in pairs(S.m.p) do if q[4] and GT.twDist(q[1] * S.w, q[2] * S.h, S.t.x, S.t.y) <= S.t.r + 1 then
                for j in pairs(S.m.e[i] or {}) do local r = S.m.p[j]; if r and r[4] and i < j and not (S.m.drop and (S.m.drop[i .. ">" .. j] or S.m.drop[j .. ">" .. i])) then
                    len = len + GT.twDist(q[1] * S.w, q[2] * S.h, r[1] * S.w, r[2] * S.h); dz = dz + math.abs(q[4] - r[4])
                end end
            end end
            if dz > 5 then S.yt = 10 * len / dz end
        end
        return S.yt or nil
    end
    function GT.twEnds(S)   -- the lowest and highest floor of a tower: its doors, and the flight master when he is past all of them
        local t = S.t
        if #t.doors == 0 then return nil end
        local lo, hi
        for _, d in ipairs(t.doors) do local z = 10 * d.turn; lo = math.min(lo or z, z); hi = math.max(hi or z, z) end
        local fz
        for _, sp in ipairs(GT.twSpots()) do for _, q in ipairs(sp[S.map] and sp[S.map]["Flight Master"] or {}) do
            if not fz and type(q) == "table" and q.z and GT.twDist(q[1] * S.w, q[2] * S.h, t.x, t.y) <= t.r + 1 then fz = q.z end
        end end
        if not fz then return nil end   -- the top is not known: no limits
        local e = { math.min(lo, fz), math.max(hi, fz) }
        return e[1], e[2]
    end
    -- v263 SOMEONE YOU SEE BEATS EVERYTHING (user: "VCF just needs to be agile enough to say, hey I just saw this npc so you are here"): an NPC who stays put and whose floor
    -- is known, within about 10 yards of you. z: that floor. Steps since the last sure point that do not fit are not kept; when nothing was known, they are counted back
    function GT.twSee(z)
        local D = GT.dk   -- v263 someone who stands on the platform
        if z and D and D.z == "?" and not GT.twS then for _, t in ipairs(D.m.tw or {}) do if type(t.deck) == "table" and math.abs(t.deck.z - z) < 1 then D.z = t.deck.z end end end
        local S = GT.twS
        if not S or not z or not S.turn then return end
        local k = math.floor(z / 10 - S.turn + 0.5)
        local now = S.shift and 10 * (S.turn + S.shift)
        if now and math.abs(now - z) < 6 then if S.lp then S.lp.sure = true end return end
        S.shift = k; S.mid = nil; S.cr = nil
        for i = #S.ps, 1, -1 do
            local p = S.ps[i]
            if p.sure or p.cut or (p[3] and p[3].real) then break end
            if now then p.z = nil else
                if GT.twDist(p[1], p[2], S.t.x, S.t.y) < 0.3 * S.t.r then break end
                p.z = 10 * (p.turn + k)
            end
        end
        if S.lp then S.lp.z = 10 * (S.lp.turn + k); S.lp.sure = true end
        GT.lver[S.m] = (GT.lver[S.m] or 0) + 1
    end
    -- v260 on a ramp that is known, you are followed along its own breadcrumbs, link by link: crossing the middle of the bottom floor on the other side than the
    -- one who learned it would else count one turn too many or too few
    function GT.twFollow(S, X, Y)
        local m, w, h = S.m, S.w, S.h
        if not S.shift then S.cr = nil return end
        local z = 10 * (S.turn + S.shift)
        local best, bd
        if S.cr and m.p[S.cr] then
            local far, q, i = { [S.cr] = 0 }, { S.cr }, 1
            while q[i] do
                local u = q[i]; i = i + 1
                local a = m.p[u]
                if a[4] then local d = GT.twDist(a[1] * w, a[2] * h, X, Y); if d <= 2.2 and (not bd or d < bd) then best, bd = u, d end end
                for j in pairs(m.e[u] or {}) do
                    local b = m.p[j]
                    if b and b[4] and a[4] and math.abs(b[4] - a[4]) <= 3 and not far[j] and not (m.drop and m.drop[u .. ">" .. j]) then
                        local d = far[u] + GT.twDist(a[1] * w, a[2] * h, b[1] * w, b[2] * h)
                        if d <= 7 then far[j] = d; q[#q + 1] = j end
                    end
                end
            end
        end
        if not best then
            local ix = GT.lineIndex(m, w, h)
            local bx, by = math.floor(X / 2), math.floor(Y / 2)
            for ax = bx - 1, bx + 1 do for ay = by - 1, by + 1 do for i in pairs(ix[ax .. ":" .. ay] or {}) do
                local q = m.p[i]
                if q and q[4] and math.abs(q[4] - z) < 3 then local d = GT.twDist(q[1] * w, q[2] * h, X, Y); if d <= 2 and (not bd or d < bd) then best, bd = i, d end end
            end end end
        end
        S.cr = best
        if best then
            -- the same side of the tower: the whole turns come from the breadcrumb (near the middle the side means nothing)
            if GT.twDist(X, Y, S.t.x, S.t.y) >= 3 then S.shift = math.floor(m.p[best][4] / 10 - S.turn + 0.5) end
        end
    end
    function GT.twSettle(S, X, Y, x, y)   -- which floor you come in on, when it can be told at once
        local t = S.t
        if S.came then
            S.shift = GT.twDoor(t, S.m, S.w, S.h, X, Y, S.turn, S.came) or nil
            if S.shift and S.lp then S.lp.z = 10 * (S.turn + S.shift); S.lp.sure = true end
        else
            local z
            local o = GT.ownDb and GT.ownDb()
            local k = o and o.twSpot
            if type(k) == "table" and k.map == S.map and GT.twDist(k.x, k.y, X, Y) <= 3 then z = k.z   -- after a /reload or logging in, where you logged out
            elseif GT.twTaxi and GetTime() - GT.twTaxi < 5 then   -- you just landed: the flight master's floor
                for _, sp in ipairs(GT.twSpots()) do
                    for _, q in ipairs(sp[S.map] and sp[S.map]["Flight Master"] or {}) do
                        if not z and type(q) == "table" and type(q[1]) == "number" and GT.twDist(q[1] * S.w, q[2] * S.h, X, Y) <= 10 then z = q.z or GT.placeZ(S.map, q[1], q[2]) end
                    end
                end
            end
            if o then o.twSpot = nil end
            if z then local d = z / 10 - S.turn; local r = math.floor(d + 0.5); if math.abs(d - r) < 0.35 then S.shift = r; S.known = r; if S.lp then S.lp.z = 10 * (S.turn + r); S.lp.sure = true end end end
        end
    end
    -- one breadcrumb of the walk, before it is written: true when it belongs to a tower and is held back
    function GT.twStep(m, map, w, h, X, Y, F, L, tb, x, y)
        local S = GT.twS
        if S and S.m ~= m then GT.twEnd(); S = nil end
        local t = GT.twAt(m, X, Y)
        if S then
            -- v263 a tower known well does not grow for good: out of a door and straight back in is no wider ramp (Thunder Bluff grew from 10 to 14 yards in one evening, and the
            -- line at its lowest door then led a few steps back in). It is only wider for the climb you are on
            if t == S.t or (S.wide and GT.twDist(X, Y, S.t.x, S.t.y) <= S.wide) then
                t = S.t
                if S.out and t.ok >= 3 then
                    for _, p in ipairs(S.out) do S.ps[#S.ps + 1] = p; S.wide = math.min(t.r + 5, math.max(S.wide or t.r, GT.twDist(p[1], p[2], t.x, t.y) + 0.5)) end
                    S.out = nil
                elseif S.out then   -- past the edge and straight back: the ramp is wider here, the tower grows
                    for _, p in ipairs(S.out) do S.ps[#S.ps + 1] = p; t.r = math.min(20, math.max(t.r, GT.twDist(p[1], p[2], t.x, t.y) + 0.5)) end
                    S.out = nil
                end
                S.ps[#S.ps + 1] = GT.twAdd(S, X, Y, F)
                return true
            end
            S.out = S.out or {}; S.out[#S.out + 1] = GT.twAdd(S, X, Y, F)
            local n = 0
            for k = 2, #S.out do n = n + GT.twDist(S.out[k][1], S.out[k][2], S.out[k - 1][1], S.out[k - 1][2]) end
            local new = S.t.ok == 0   -- its first climb: the first ring found may be the narrow one, so it has more room to grow
            if not t and n < (new and 25 or 14) and GT.twDist(X, Y, S.t.x, S.t.y) <= S.t.r + (new and 8 or 4.5) then return true end
            local last = GT.twLeave(S)
            L.pid[tb] = last; L.tr = { { X, Y, F, last } }
            return true
        end
        if not t then return false end
        local dk = GT.dk
        S = GT.twBegin(m, map, w, h, t, L.pid[tb])
        S.ps[1] = GT.twAdd(S, X, Y, F)
        GT.twSettle(S, X, Y, x, y)
        S.ground = S.came and not S.shift and type(t.deck) == "table" and dk and dk.m == m and dk.z == false or nil
        if S.ground then S.came = nil end   -- v263 in over the ground room: that side is no door either
        L.pid[tb] = nil; L.tr = nil
        return true
    end
    function GT.twLeave(S)   -- out: the path outside goes down first, so it can tell which floor this way out is on
        local dz
        if type(S.t.deck) == "table" then   -- v263 which of the two you walked out on
            local q = S.ps[#S.ps]
            local z = q and q.z
            if not z then GT.dk = { m = S.m, map = S.map, z = "?" }; GT.twS = nil; GT.twFinish(S, nil) return nil end
            dz = math.abs(z - S.t.deck.z) < 12 and S.t.deck.z or nil
            if not dz and not GT.twFoot(S, q[1], q[2], 4) then   -- v263 left over the side: the ground outside is learned, not joined to the ramp
                GT.dk = { m = S.m, map = S.map, z = false }
                local out = S.out; GT.twS = nil; S.out = nil; GT.twFinish(S, nil)
                return GT.twPut(S.m, S.w, S.h, out, nil, nil)
            end
            GT.dk = { m = S.m, map = S.map, z = dz or false }
        end
        local first = GT.linePoint(S.m, S.out[1][1], S.out[1][2], dz, S.w, S.h, nil)
        local rest = {}; for i = 2, #S.out do rest[#rest + 1] = S.out[i] end
        if first then GT.twIds[first] = true end
        local last = GT.twPut(S.m, S.w, S.h, rest, first, dz)
        local L0 = S.ps[#S.ps]
        if first and L0 and L0.z and S.came and #S.ps > 1 and S.ps[1].z then
            local d0 = GT.twDoor(S.t, S.m, S.w, S.h, L0[1], L0[2], L0.z / 10, first)
            if d0 and d0 ~= 0 then S.clash = true end
        end
        GT.twS = nil
        GT.twFinish(S, first)
        return last
    end
    function GT.twTrail(m, map, w, h, X, Y, F, id, L, tb)   -- after an ordinary breadcrumb: has the walk come round over itself?
        L.tr = L.tr or {}
        local tr = L.tr
        tr[#tr + 1] = { X, Y, F, id }
        if #tr > 110 then table.remove(tr, 1) end
        local t = not F and GT.twLoop(tr)
        if not t then return end
        for _, o in ipairs(m.tw or {}) do if GT.twDist(o.x, o.y, t.x, t.y) < o.r + t.r then return end end   -- never two over each other
        m.tw = m.tw or {}; m.tw[#m.tw + 1] = t
        local k = #tr
        while k >= 1 and GT.twDist(tr[k][1], tr[k][2], t.x, t.y) <= t.r + 0.5 do k = k - 1 end
        local S = GT.twBegin(m, map, w, h, t, k >= 1 and tr[k][4] or nil)
        for i = k + 1, #tr do S.ps[#S.ps + 1] = GT.twAdd(S, tr[i][1], tr[i][2], tr[i][3]) end
        S.shift = 0
        L.pid[tb] = nil; L.tr = nil
        GT.lver[m] = (GT.lver[m] or 0) + 1
    end
    function GT.twEnd(keep)   -- the walk stops inside: a flight, another map, logging out (keep: remember the floor for the next login)
        local S = GT.twS
        if not S then return end
        if keep and S.shift then
            local o = GT.ownDb and GT.ownDb(); local p = S.ps[#S.ps]
            if o and p then o.twSpot = { map = S.map, x = p[1], y = p[2], z = 10 * (S.turn + S.shift) } end
        end
        if S.watch then GT.twS = nil return end   -- v261 only watched
        if S.out then GT.twLeave(S) else GT.twS = nil; GT.twFinish(S, nil) end
        local o = GT.ownDb and GT.ownDb(); if o then GT.twMarkSeen(o, S.map) end
    end
    -- v263 (user, 2026-12-21, the zeppelin tower outside Orgrimmar): a platform wider than its tower lies right over the ground. t.deck = { z floor, r yards from the
    -- tower's middle }: out there you are on the platform or on the ground under it, never both, and the two never join. GT.dk = { m, map, z }: z a number (on the
    -- platform), false (on the ground) or "?" (just logged in there: nothing is learned until it is known)
    function GT.deckNear(m, X, Y) for _, t in ipairs(type(m) == "table" and m.tw or {}) do if type(t.deck) == "table" and GT.twDist(X, Y, t.x, t.y) <= t.deck.r then return t end end end
    function GT.deckAt(m, map, X, Y)
        local t, D = GT.deckNear(m, X, Y), GT.dk
        local rode = GT.rode; GT.rode = nil
        if not t then GT.dk = { m = m, map = map, out = true, z = false } return nil end
        if not D or D.m ~= m then GT.dk = { m = m, map = map, z = rode and t.deck.z or "?" }   -- off a zeppelin: on its platform
        elseif D.out then GT.dk = { m = m, map = map, z = false } end   -- walked in over the ground
        if GT.dk.z == "?" then   -- v263 after a reload: steps of only one of the two close by say which it is
            local w, h = GT.size(map)
            local up, dn = 99, 99
            local bl = GT.mixOn() and type(ZENVCI_GOTO_BASE) == "table" and type(ZENVCI_GOTO_BASE.lines) == "table" and ZENVCI_GOTO_BASE.lines[map] or nil
            for _, m1 in ipairs({ m, bl }) do
                for _, i in ipairs(GT.around(m1, w, h, X, Y, 4)) do local q = m1.p[i]; local d = GT.twDist(q[1] * w, q[2] * h, X, Y); if q[4] then up = math.min(up, d) else dn = math.min(dn, d) end end
            end
            if up <= 1.5 and dn > 4 then GT.dk.z = t.deck.z elseif dn <= 1.5 and up > 4 then GT.dk.z = false end
        end
        return GT.dk.z or nil
    end
    function GT.around(m, w, h, X, Y, r)   -- the breadcrumbs within r yards
        local out, ix = {}, GT.lineIndex(m, w, h)
        local bx, by, n = math.floor(X / 2), math.floor(Y / 2), math.ceil(r / 2)
        for ax = bx - n, bx + n do for ay = by - n, by + n do for i in pairs(ix[ax .. ":" .. ay] or {}) do
            local q = m.p[i]; if q and GT.twDist(q[1] * w, q[2] * h, X, Y) <= r then out[#out + 1] = i end
        end end end
        return out
    end
    function GT.under(map, x, y, tz)   -- v263 the place is up on a tower's platform, and you are not known to be up there: under it you have not arrived
        local D = GT.dk
        if not (tz and D and D.map == map) or GT.floorZ(map, x, y) then return false end
        local w, h = GT.size(map)
        local t = GT.deckNear(D.m, x * w, y * h)
        return t ~= nil and math.abs(tz - t.deck.z) < 12
    end
    function GT.dkOn(map, x, y)   -- on a platform now: its floor
        local D = GT.dk
        local S = GT.twS
        if S and S.out and S.map == map and type(S.t.deck) == "table" then   -- v263 a step or two out on the platform already
            local q = S.ps[#S.ps]
            if q and q.z and math.abs(q.z - S.t.deck.z) < 12 and GT.twDist(x * S.w, y * S.h, S.t.x, S.t.y) > S.t.r + 0.5 then return S.t.deck.z end
        end
        if not (D and D.map == map and type(D.z) == "number") or S then return nil end
        local w, h = GT.size(map)
        return GT.deckNear(D.m, x * w, y * h) and D.z or nil
    end
    function GT.floorZ(map, x, y)   -- the floor you are on: a number, false (in a tower, floor not known) or nil (not in a tower)
        local S = GT.twS
        if not S or S.map ~= map then return GT.dkOn(map, x, y) end
        if S.out and GT.twDist(x * S.w, y * S.h, S.t.x, S.t.y) > S.t.r + 0.5 then return GT.dkOn(map, x, y) end   -- past its edge: ordinary ground, or its platform
        if not S.shift then return false end
        local b = math.atan2(y * S.h - S.t.y, x * S.w - S.t.x)
        return 10 * (S.turn + GT.twArc(S.ang, b) / (2 * math.pi) + S.shift)
    end
    function GT.twSpots()   -- the places that can have a floor: the player's own first, then the shipped ones
        local out = {}
        local d = type(ZenVCIExportDB) == "table" and ZenVCIExportDB._goto
        if type(d) == "table" and type(d.spots) == "table" then out[1] = d.spots end
        if type(ZENVCI_GOTO_BASE) == "table" and type(ZENVCI_GOTO_BASE.spots) == "table" and (GT.noLearn() or GT.mixOn()) then out[#out + 1] = ZENVCI_GOTO_BASE.spots end
        return out
    end
    -- v261 are you on another floor than the place? Past the place on the side away from every door there is only its own floor walked round (a top platform)
    function GT.twOther(fz, tz)
        if not (fz and tz) or math.abs(fz - tz) < 4 then return false end
        local S = GT.twS
        if not S or #S.t.doors == 0 then return true end
        for _, d in ipairs(S.t.doors) do if (10 * d.turn - tz) * (fz - tz) >= 0 then return true end end
        return false
    end
    function GT.placeZ(map, x, y, who)   -- the floor of a place in a tower, when it was learned. who: the NPC there (v263)
        if who then
            local w, h = GT.size(map)
            for _, sp in ipairs(GT.twSpots()) do for _, l in pairs(sp[map] or {}) do if type(l) == "table" then for _, q in ipairs(l) do
                if type(q) == "table" and q.z and q.who == who and GT.twDist(q[1] * w, q[2] * h, x * w, y * h) <= 15 then return q.z end
            end end end end
            return nil
        end
        local same = function(q) return type(q) == "table" and type(q[1]) == "number" and math.abs(q[1] - x) < 1e-5 and math.abs(q[2] - y) < 1e-5 end
        local d = type(ZenVCIExportDB) == "table" and ZenVCIExportDB._goto
        for _, q in pairs(type(d) == "table" and type(d.npcs) == "table" and d.npcs[map] or {}) do if same(q) and q.z then return q.z end end
        local name
        for _, sp in ipairs(GT.twSpots()) do
            for n, l in pairs(sp[map] or {}) do
                if type(l) == "table" then for _, q in ipairs(l) do if same(q) then if q.z then return q.z end; name = n end end end
            end
        end
        if not name then return nil end
        local w, h = GT.size(map)   -- v261 the same place, known without its floor: the floor it has in the other map
        for _, sp in ipairs(GT.twSpots()) do
            for _, q in ipairs(sp[map] and sp[map][name] or {}) do if type(q) == "table" and q.z and GT.twDist(q[1] * w, q[2] * h, x * w, y * h) <= 12 then return q.z end end
        end
        -- v263 (user: "unless based on the ground, flight masters if on a tower are always at the top"): not seen yet since the tower was learned: the floor near him that is
        -- furthest from every door, when it is most of a turn away from the lowest one
        if name == "Flight Master" then
            local m = type(d) == "table" and type(d.lines) == "table" and d.lines[map]
            local t
            for _, o in ipairs(m and m.tw or {}) do if GT.twDist(o.x, o.y, x * w, y * h) <= o.r + 4 then t = o end end   -- (his ledge can stick out a little)
            if t and #t.doors > 0 then
                local best, far
                for _, q in pairs(m.p) do if q[4] and GT.twDist(q[1] * w, q[2] * h, x * w, y * h) <= 6 then
                    local n
                    for _, e in ipairs(t.doors) do local c = math.abs(q[4] - 10 * e.turn); n = math.min(n or c, c) end
                    if not far or n > far then best, far = q[4], n end
                end end
                if far and far > 7 then return best end
            end
        end
    end
    -- v322 (user, 2026-12-10, after the pros and cons): old lines are NOT deleted. A cleanup was built and tested: it cut through the maze wall (the
    -- game gives add-ons no walls, so an old sloppy line and a corridor behind a thin wall look the same). Settled paths (walked 3 times) cost half of
    -- anything walked once, so old lines lose and never lead you; and lines are learned only in towns and dungeons, so the file stops growing.
    -- v302 LINKS: a flight, zeppelin or boat you took, kept as a link between the two stops (both ways: flight masters, zeppelins and boats go back and
    -- forth). GO TO plans with them across maps, one link after another (A to B, then B to C).
    -- A flight is from where the flight path starts to where it ends. A zeppelin or boat is from the learned Zeppelin or Boat spot you stood at (within
    -- 30 yards, in the last 3 minutes) when you began moving faster than feet can, to where you were moving at walking speed again for 3 seconds.
    function GT.stopNear(c, x, y)
        local w, h = GT.size(c.id)
        local sp = db().spots[c.id]
        if not sp then return end
        for _, kind in ipairs({ "Zeppelin", "Boat" }) do
            local l = sp[kind]
            if type(l) == "table" then
                local list = type(l[1]) == "number" and { l } or l
                for _, q in ipairs(list) do
                    if type(q) == "table" and type(q[1]) == "number" and math.sqrt(((q[1] - x) * w) ^ 2 + ((q[2] - y) * h) ^ 2) < 30 then return kind end
                end
            end
        end
    end
    function GT.noteRide(c, x, y, taxi, fast, nowT)
        local R = GT.ride
        if taxi then
            if not (R and R.kind == "Flight") then GT.ride = { kind = "Flight", m = GT.lastFoot and GT.lastFoot.m or c.id, x = GT.lastFoot and GT.lastFoot.x or x, y = GT.lastFoot and GT.lastFoot.y or y, sub = GT.lastFoot and GT.lastFoot.sub } end
            return
        end
        if R and R.kind == "Flight" then GT.addLink(R, c, x, y); GT.ride = nil end
        if fast then
            if not GT.ride and GT.nearStop and nowT - GT.nearStop.t < 180 then
                GT.ride = { kind = GT.nearStop.kind, m = GT.nearStop.m, x = GT.nearStop.x, y = GT.nearStop.y, sub = GT.nearStop.sub }
            end
            if GT.ride then GT.ride.slowSince = nil end
            return
        end
        if GT.ride then
            GT.ride.slowSince = GT.ride.slowSince or nowT
            if nowT - GT.ride.slowSince >= 3 then
                local w, h = GT.size(c.id)
                local far = (GT.ride.m ~= c.id) or math.sqrt(((GT.ride.x - x) * w) ^ 2 + ((GT.ride.y - y) * h) ^ 2) > 200
                if far then GT.addLink(GT.ride, c, x, y) end
                GT.ride = nil
            end
            return
        end
        GT.nsAcc = (GT.nsAcc or 0) + 1
        if GT.nsAcc >= 10 or not GT.lastFoot then
            GT.nsAcc = 0
            local sub; pcall(function() sub = GetSubZoneText() end)
            if type(sub) ~= "string" or sub == "" then sub = c.name end
            GT.lastFoot = { m = c.id, x = x, y = y, sub = sub }
            local kind = GT.stopNear(c, x, y)
            if kind then GT.nearStop = { kind = kind, m = c.id, x = x, y = y, t = nowT, sub = sub } end
        else
            GT.lastFoot.m, GT.lastFoot.x, GT.lastFoot.y = c.id, x, y
        end
    end
    function GT.addLink(R, c, x, y)
        local sub; pcall(function() sub = GetSubZoneText() end)
        if type(sub) ~= "string" or sub == "" then sub = c.name end
        writeAll(function()
            local L = db().links or {}; db().links = L
            local w1, h1 = GT.size(R.m); local w2, h2 = GT.size(c.id)
            for _, l in ipairs(L) do
                local same = l.k == R.kind and l.fm == R.m and l.tm == c.id
                    and math.sqrt(((l.fx - R.x) * w1) ^ 2 + ((l.fy - R.y) * h1) ^ 2) < 40 and math.sqrt(((l.tx - x) * w2) ^ 2 + ((l.ty - y) * h2) ^ 2) < 40
                local back = l.k == R.kind and l.tm == R.m and l.fm == c.id
                    and math.sqrt(((l.tx - R.x) * w1) ^ 2 + ((l.ty - R.y) * h1) ^ 2) < 40 and math.sqrt(((l.fx - x) * w2) ^ 2 + ((l.fy - y) * h2) ^ 2) < 40
                if same or back then l.n = (l.n or 1) + 1; if same then l.tn = sub end; if back then l.fn = sub end; return end
            end
            if #L >= 1000 then return end   -- v305 (was 300)
            L[#L + 1] = { k = R.kind, fm = R.m, fx = R.x, fy = R.y, tm = c.id, tx = x, ty = y, tn = sub, fn = R.sub or GT.nameOf(R.m), n = 1 }
        end)
        pcall(say1, "go to learned: the " .. (R.kind == "Flight" and "flight" or R.kind:lower()) .. " to " .. sub)
    end
    -- v239 (user: "can the helper ... note the locations ... as I get to them? ... I dont want to have to micro manage this map learning thing"): a place is
    -- learned when you use it (mailbox, bank, Auction House, flight master, stable, or talking to an NPC with a title such as Warrior Trainer or Innkeeper),
    -- at the spot you stand on then; an area (Hunter Rise ...) is learned at the middle of where you walked in it
    local TITLE = { ["Innkeeper"] = "Inn", ["Banker"] = "Bank", ["Auctioneer"] = "Auction House", ["Flight Master"] = "Flight Master", ["Wind Rider Master"] = "Flight Master",
        ["Gryphon Master"] = "Flight Master", ["Hippogryph Master"] = "Flight Master", ["Bat Handler"] = "Flight Master", ["Stable Master"] = "Stable Master",
        ["Battlemaster"] = "Battlemasters", ["Guild Master"] = "Guild Master", ["Weapon Master"] = "Weapon Master",
        ["Zeppelin Master"] = "Zeppelin", ["Harbor Master"] = "Boat", ["Harbormaster"] = "Boat", ["Ferryman"] = "Boat" }
    -- v247 (from VCF 327; user, 2026-12-14: "in mark my spot, please save the location data in the description, including the minimap coords"): "Mulgore,
    -- Bloodhoof Village, 46.2 58.7". The coordinates are the zone map's, from 0 to 100, as the game and coordinate add-ons show them. Zone names come from the game.
    function GT.coordText(x, y) return string.format("%.1f %.1f", (x or 0) * 100, (y or 0) * 100) end
    function GT.locText(c, x, y, sub) return (c and c.name or "?") .. (sub and (", " .. sub) or "") .. ", " .. GT.coordText(x, y) end
    function GT.learnPlace(name, quiet, who, own)   -- v316 own: a mark the player named themselves (hot and cold leads to these)
        local c, x, y = GT.here()
        if not (c and x and type(name) == "string" and name ~= "") then return end
        local s = db().spots; s[c.id] = s[c.id] or {}
        local l = s[c.id][name]
        if type(l) ~= "table" or type(l[1]) == "number" then l = {} end
        local sub; pcall(function() sub = GetSubZoneText() end)   -- v265 where it is: the town or area the player stands in (The Crossroads), kept with the spot
        if type(sub) ~= "string" or sub == "" or sub == c.name then sub = nil end
        local fz = GT.floorZ(c.id, x, y) or nil   -- v260 the floor of a tower, when it is known
        for _, q in ipairs(l) do
            local w, h = GT.size(c.id)
            if math.sqrt(((q[1] - x) * w) ^ 2 + ((q[2] - y) * h) ^ 2) < 15 then q[1], q[2] = x, y; if q.z then GT.twSee(q.z) else q.z = fz; GT.twNote(q) end; q.sub = sub or q.sub; q.who = who or q.who; q.own = own or q.own; if q.own then q.loc = GT.locText(c, x, y, q.sub) end; s[c.id][name] = l; return end   -- the same one: the newest spot
        end
        if #l >= 50 then table.remove(l, 1) end   -- v305 (was 5: a zone with more mailboxes than that forgot the oldest)
        l[#l + 1] = { x, y, sub = sub, who = who, own = own or nil, loc = own and GT.locText(c, x, y, sub) or nil, z = fz }; GT.twNote(l[#l]); s[c.id][name] = l   -- v247 loc: the zone and map coordinates of your own mark
        if not GT.toldNew then GT.toldNew = {} end
        if not quiet and not GT.toldNew[c.id .. name] then GT.toldNew[c.id .. name] = true; pcall(say1, "go to learned: the " .. name .. " of " .. c.name) end
    end
    function GT.npcTitle()
        local title
        pcall(function()
            -- v226 (2026-12-02, same as VCF helper 281): the NPC you are talking to is read as plain data too (GT.unitLine), never through a hidden tooltip
            -- with a health bar, so talking to an NPC cannot raise the same "secret number value" error the target did
            for i = 2, 3 do
                local tx = GT.unitLine("npc", i)
                if type(tx) == "string" and tx ~= "" and not GT.isLevel(tx) then title = tx:gsub("^<", ""):gsub(">$", ""); break end
            end
        end)
        return title
    end
    local EVT = { MAIL_SHOW = "Mailbox", BANKFRAME_OPENED = "Bank", AUCTION_HOUSE_SHOW = "Auction House", TAXIMAP_OPENED = "Flight Master", PET_STABLE_SHOW = "Stable Master" }
    local ev = CreateFrame("Frame")
    for e in pairs(EVT) do pcall(ev.RegisterEvent, ev, e) end
    for _, e in ipairs({ "GOSSIP_SHOW", "TRAINER_SHOW", "MERCHANT_SHOW" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function(_, e)
        if GT.off() or GT.noLearn() then return end
        pcall(function()
            if EVT[e] then if e == "TAXIMAP_OPENED" then pcall(GT.noteFlightPoints) end GT.learnPlace(EVT[e]) return end
            if e == "MERCHANT_SHOW" and CanMerchantRepair and CanMerchantRepair() then GT.learnPlace("Repair", true) end   -- v249 repair NPCs
            local t2 = GT.npcTitle()
            if not t2 then return end
            GT.learnPlace(TITLE[t2] or t2)
        end)
    end)
    -- v263 GUARDS (user, 2026-12-21: "if the Grunts ... give a help to direct player to it, the pathing needs to have a path to it"): ask any city guard the way and the
    -- game puts a mark on the map. GO TO leads there at once, and the place is kept (unless a place is known there already).
    -- v263 rule 3 (see THE RULE FOR LEADING above GT.setGoal): the mark comes in the coordinates of the map it was asked for; the place may be on the next one.
    function GT.onMap(from, x, y, to)   -- the same spot in another map's coordinates, or nil
        if from == to then return x, y end
        local p, a, b2, c2 = GT.wpos(from, x, y), GT.wpos(to, 0, 0), GT.wpos(to, 1, 0), GT.wpos(to, 0, 1)
        if not (p and a and b2 and c2) or p.c ~= a.c then return nil end
        local ux, uy, vx, vy = b2.x - a.x, b2.y - a.y, c2.x - a.x, c2.y - a.y
        local det = ux * vy - uy * vx; if math.abs(det) < 1 then return nil end
        local qx, qy = p.x - a.x, p.y - a.y
        local mx, my = (qx * vy - qy * vx) / det, (ux * qy - uy * qx) / det
        if mx < 0 or mx > 1 or my < 0 or my > 1 then return nil end
        return mx, my
    end
    function GT.markMap(id, x, y)   -- the map this mark belongs to: the one with a walked step nearest to it (30 yards at most), else the one it came on
        local bi, bx, by, bd = id, x, y, nil
        local all = { id }; for _, n in ipairs(GT.neighbours(id)) do all[#all + 1] = n end
        for _, n in ipairs(all) do
            local mx, my = GT.onMap(id, x, y, n)
            if mx then
                local w, h = GT.size(n)
                local d = GT.stepNear(n, mx * w, my * h, 30)
                if d and (not bd or d < bd - 1) then bi, bx, by, bd = n, mx, my, d end
            end
        end
        return bi, bx, by
    end
    function GT.markPlace(id, name, x, y)   -- a place already known by (part of) the mark's name within 60 yards: its own spot is exact ("Orgrimmar Inn" -> Inn)
        local w, h = GT.size(id)
        local best, bl, bd
        for n, l in pairs((db().spots or {})[id] or {}) do
            if type(n) == "string" and #n >= 3 and type(l) == "table" and n ~= GT.nameOf(id) and (name:lower():find(n:lower(), 1, true) or name:lower():find(QG.tr(n):lower(), 1, true)) then   -- VCFI: the mark's name is in the game's language
                local city = false; for _, c in ipairs(CITIES) do if c.name == n then city = true end end
                for _, q in ipairs(city and {} or l) do
                    if type(q) == "table" and type(q[1]) == "number" then
                        local d = GT.twDist(q[1] * w, q[2] * h, x * w, y * h)
                        if d <= 60 and (not best or #n > bl or (#n == bl and d < bd)) then best, bl, bd = q, #n, d end
                    end
                end
            end
        end
        return best
    end
    function GT.guardMark(fresh)
        if GT.off() then return end
        local c = GT.here()
        if not (c and C_GossipInfo and C_GossipInfo.GetPoiForUiMapID and C_GossipInfo.GetPoiInfo) then return end
        local i, on, x, y
        local all = { c.id }; for _, n in ipairs(GT.neighbours(c.id)) do all[#all + 1] = n end   -- the map you are on first; a mark past its edge is on the next one
        for _, m in ipairs(all) do
            local id; pcall(function() id = C_GossipInfo.GetPoiForUiMapID(m) end)
            local r; if id then pcall(function() r = C_GossipInfo.GetPoiInfo(m, id) end) end
            if type(r) == "table" and type(r.name) == "string" and r.name ~= "" and type(r.position) == "table" then
                x, y = r.position.x, r.position.y
                if not (x and y) and r.position.GetXY then x, y = r.position:GetXY() end
                if type(x) == "number" and type(y) == "number" and x > 0 and y > 0 and x < 1 and y < 1 then i, on = r, m break end
            end
        end
        if not i then return end
        local key = i.name .. string.format(":%d:%.4f:%.4f", on, x, y)
        local now = GetTime()
        if GT.gmKey == key and (not fresh or now - (GT.gmAt or 0) < 5) then return end   -- an old mark is not a new answer
        GT.gmKey, GT.gmAt = key, now
        local id; id, x, y = GT.markMap(on, x, y)
        local at = GT.markPlace(id, i.name, x, y)
        if not at and not GT.noLearn() then
            local w, h = GT.size(id)
            local near = false
            for _, l in pairs((sharedDb().spots or {})[id] or {}) do if type(l) == "table" then for _, q in ipairs(l) do
                if type(q) == "table" and type(q[1]) == "number" and GT.twDist(q[1] * w, q[2] * h, x * w, y * h) < 15 then near = true end
            end end end
            if not near then writeAll(function() local s = db().spots or {}; db().spots = s; s[id] = s[id] or {}; if type(s[id][i.name]) ~= "table" then s[id][i.name] = { { x, y } } end end) end
        end
        if at then x, y = at[1], at[2] end
        GT.setGoal({ id = id, name = i.name, city = GT.nameOf(id), x = x, y = y, said = 0, sub = at and at.sub or nil, guard = true }, "the guard marked " .. i.name .. ": path to it")
    end
    GT.gmFrame = CreateFrame("Frame")
    for _, e in ipairs({ "DYNAMIC_GOSSIP_POI_UPDATED", "GOSSIP_CLOSED" }) do pcall(GT.gmFrame.RegisterEvent, GT.gmFrame, e) end
    GT.gmFrame:SetScript("OnEvent", function(_, e) pcall(GT.guardMark, e == "DYNAMIC_GOSSIP_POI_UPDATED") end)
    -- v315, user 2026-12-09: "plot them on the minimap as they get learned"): DUNGEONS. The entrance is where you stood outside just before the
    -- dungeon came up; the Way out is the first spot inside; a boss is marked where its fight starts (the game says which boss).
    function GT.noteDungeon()
        local inst, it = false, nil
        pcall(function() inst, it = IsInInstance() end)
        local now = GetTime()
        if not (inst and (it == "party" or it == "raid")) then
            local c, x, y = GT.here()
            if c and x then GT.outPos = { id = c.id, x = x, y = y, sub = GT.subNow(), t = now } end
            GT.dunState = "out"; return
        end
        if GT.dunState == "out" then
            local nm; pcall(function() nm = GetInstanceInfo() end)
            local o = GT.outPos
            if type(nm) == "string" and nm ~= "" and o and now - o.t < 120 then
                writeAll(function() local d = db(); d.dungeons = d.dungeons or {}; d.dungeons[nm] = { m = o.id, x = o.x, y = o.y, sub = o.sub } end)
                pcall(say1, "go to learned: the entrance of " .. nm)
            end
            GT.dunState, GT.dunAt = "entering", now
        end
        if GT.dunState == "entering" then
            local c, x = GT.here()
            if c and x and GT.isDungeon(c.id) then GT.learnPlace("Way out", true); GT.dunState = "in"
            elseif now - (GT.dunAt or now) > 30 then GT.dunState = "in" end
        end
        if GT.dunState == nil then GT.dunState = "in" end
    end
    function GT.learnBoss(name)
        local c, x = GT.here()
        if not (c and x and GT.isDungeon(c.id) and type(name) == "string" and name ~= "") then return end
        GT.learnPlace(name, true)
        writeAll(function() local d = db(); d.bossN = d.bossN or {}; d.bossN[c.id] = d.bossN[c.id] or {}; d.bossN[c.id][name] = true end)
        pcall(say1, "go to learned: " .. name .. ", in " .. c.name)
    end
    GT.bossFrame = CreateFrame("Frame")
    pcall(GT.bossFrame.RegisterEvent, GT.bossFrame, "ENCOUNTER_START")
    GT.bossFrame:SetScript("OnEvent", function(_, _, _, name) if GT.off() or GT.noLearn() then return end; pcall(GT.learnBoss, name) end)
    -- v240 (user: "cant this actually learn EVERYTHING? ... Why not learn everything?"): every NPC you come within about 10 yards of (target, mouse-over or
    -- soft target), by name and by title, and every thing the soft target picks up near you (forge, anvil, mailbox ...); the newest spot wins
    function GT.learnKind(kind, name, extra)
        local c, x, y = GT.here()
        if not (c and x and type(name) == "string" and name ~= "") then return end
        -- v307 (user, 2026-12-09: "players move... the guildmate and friend list really are temporary uses, and dont need to be saved perm"; "it just helps
        -- to find them in a crowd"): friends and guild mates are kept only while you play (a reload or logout clears them), never in the saved file
        if kind == "friends" or kind == "guild" or kind == "group" then
            GT.tmp = GT.tmp or {}; GT.tmp[kind] = GT.tmp[kind] or {}
            local t = GT.tmp[kind]; t[c.id] = t[c.id] or {}
            t[c.id][name] = { x, y, g = extra and extra.g, guild = extra and extra.guild, sub = extra and extra.sub }
            return
        end
        local k = db()[kind] or {}; db()[kind] = k
        k[c.id] = k[c.id] or {}
        local old = k[c.id][name]
        k[c.id][name] = { x, y, g = extra and extra.g, guild = extra and extra.guild, cr = extra and extra.cr or (old and old.cr), eh = extra and extra.eh or (old and old.eh), ea = extra and extra.ea or (old and old.ea), sub = extra and extra.sub or (old and old.sub), z = old and old.z or nil, mv = old and old.mv or nil }
        -- v263 where an NPC stands: seen more than 15 yards from where it stood before, it walks about (a guard) and says nothing about floors
        if kind == "npcs" and not (extra and extra.cr) then
            local e = k[c.id][name]
            local w0, h0 = GT.size(c.id)
            if old and type(old[1]) == "number" and GT.twDist(old[1] * w0, old[2] * h0, x * w0, y * h0) > 15 then e.mv = true end
            if e.mv then e.z = nil
            elseif e.z then GT.twSee(e.z)
            elseif GT.writing == sharedDb() or not GT.writing then e.z = GT.floorZ(c.id, x, y) or nil; GT.twNote(e) end
            if not e.z and not e.mv then local z1 = GT.placeZ(c.id, x, y, name); if z1 then GT.twSee(z1) end end
        end
        -- v309 (user, 2026-12-09: "Plainstriders. First, what level and what zone? they exist in numerous spots? give yards away options and player picks one";
        -- "knowing they are seen at spot X and Y helps"): a creature keeps up to 10 spots in each zone where you saw it, each with the levels seen there. Sightings
        -- closer than 100 yards are one spot (a herd). The 11th spot replaces the oldest.
        local rec = k[c.id][name]
        if rec.cr then
            rec.s = old and old.s or {}
            local w, h = GT.size(c.id)
            local lv = extra and type(extra.lvl) == "number" and extra.lvl > 0 and extra.lvl or nil
            -- (user: "sometimes a level will be a skull until player is at right level to know the level"; "skull sighted by Me at Level X"): a skull keeps the
            -- highest level of the character who saw it as a skull
            local sk = extra and extra.lvl == -1 and (type(extra.me) == "number" and extra.me or 0) or nil
            local hit
            for _, q in ipairs(rec.s) do if math.sqrt(((q[1] - x) * w) ^ 2 + ((q[2] - y) * h) ^ 2) < 100 then hit = q break end end
            if hit then
                if lv then hit.lo = math.min(hit.lo or lv, lv); hit.hi = math.max(hit.hi or lv, lv) end
                if sk then hit.sk = math.max(type(hit.sk) == "number" and hit.sk or 0, sk) end
                hit.sub = (extra and extra.sub) or hit.sub
            else
                if #rec.s >= 10 then table.remove(rec.s, 1) end
                rec.s[#rec.s + 1] = { x, y, lo = lv, hi = lv, sk = sk or nil, sub = extra and extra.sub }
            end
        end
        if not old and kind == "npcs" and GT.peopleNew then GT.peopleNew = GT.peopleNew + 1 end
    end
    -- v249 (user: "I dont want the people I dont have on my list"): only NPCs, friends and guild mates are learned. Players who are neither, and every
    -- pet, companion, minion and guardian, are skipped. (Kind "npcs" replaces the old "people" list, which is no longer shown and is left untouched.)
    function GT.isFriend(g)
        if not g then return false end
        local f = false
        pcall(function() f = C_FriendList and C_FriendList.IsFriend and C_FriendList.IsFriend(g) and true or false end)
        if not f then pcall(function() f = C_BattleNet and C_BattleNet.GetAccountInfoByGUID and C_BattleNet.GetAccountInfoByGUID(g) ~= nil end) end
        return f and true or false
    end
    function GT.myGuild() local n; pcall(function() n = GetGuildInfo("player") end); return n end
    local function bare(n) return (tostring(n or ""):gsub("%-.*$", "")) end
    function GT.rosterHas(name)   -- true when the guild roster is loaded and lists the name, or when it is not loaded (cannot tell)
        local n = 0; pcall(function() n = GetNumGuildMembers() or 0 end)
        if n <= 0 then return true end
        for i = 1, n do
            local rn; pcall(function() rn = GetGuildRosterInfo(i) end)
            if rn and bare(rn) == name then return true end
        end
        return false
    end
    -- a learned friend or guild mate is shown only while still one
    function GT.valid(kind, name, r)
        if kind == "friends" then return GT.isFriend(r.g) end
        if kind == "group" then local yes = false; pcall(function() yes = (UnitInParty and UnitInParty(name)) or (UnitInRaid and UnitInRaid(name) ~= nil) end); return yes and true or false end
        if kind == "guild" then local mine = GT.myGuild(); return mine ~= nil and r.guild == mine and GT.rosterHas(name) end
        return true
    end
    -- v249 (user: "why cant you use the data you already have? thats a weeks worth of work"): everything already learned as "people" still counts as NPCs,
    -- minus the names that are plainly animals, totems and pets (the old list learned those too)
    -- the game's own animals (the cat in Orgrimmar, bears, wolves) STAY: they are NPCs. Only a player's pet (an owner's name on it, or a totem) and names a
    -- player gave their own companion are dropped
    local CRITTER = { Mittens = 1, Teddy = 1, Schnitzel = 1, VenomFang = 1, WildTail = 1, Zergling = 1, Buddy = 1, BabyBilly = 1, Kitty = 1, Unknown = 1 }
    local function petLike(n)
        if CRITTER[n] then return true end
        if n:find("Totem$") or n:find("Totem [IVX]+$") then return true end
        if n:find("'s [%a ]+$") and (n:find("Felhunter") or n:find("Imp$") or n:find("Voidwalker") or n:find("Succubus") or n:find("Pet$") or n:find("Wolf$") or n:find("Cat$") or n:find("Bear$") or n:find("Companion")) then return true end
        return false
    end
    -- v357 a foe of the side you play: what that side saw decides; not met by that side yet: anyone any character could attack (nobody is left out)
    function GT.foe(r)
        if type(r) ~= "table" then return false end
        local sd; pcall(function() sd = UnitFactionGroup("player") end)
        local v; if sd == "Horde" then v = r.eh elseif sd == "Alliance" then v = r.ea end
        if v == 1 then return true elseif v == 0 then return false end
        return r.cr and true or false
    end
    function GT.kindTable(kind, id)
        local out = {}
        if kind == "friends" or kind == "guild" or kind == "group" then   -- v307 this session only (v308 and the party or raid)
            for n, r in pairs(((GT.tmp or {})[kind] or {})[id] or {}) do out[n] = r end
            return out
        end
        local known = {}
        if kind == "npcs" then
            -- the NPCs Questie lists for this city (quest givers, and everyone with a title) come with VCF
            for _, row in ipairs(not (GT.findAsIGo()) and type(ZENVCI_GOTO_NPCS) == "table" and ZENVCI_GOTO_NPCS.names and ZENVCI_GOTO_NPCS.names[id] or {}) do out[row[1]] = { row[3], row[4] }; known[row[1]] = true end
            for n, r in pairs(((db().people or {})[id]) or {}) do if type(r) == "table" and (known[n] or not petLike(n)) then out[n] = r end end
        end
        for n, r in pairs(((db()[kind] or {})[id]) or {}) do if type(r) == "table" and (known[n] or not (kind == "npcs" and petLike(n))) then out[n] = r end end
        return out
    end
    -- v307 (user: "we dont necessarily need to keep thousands of other players' and pets' names"): once, the saved file loses every friend and guild mate
    -- spot, the places learned from other players' pets ("Name's Pet"), and pet and totem names in the NPC and old people lists. NPCs, places and paths stay.
    function GT.clean307()
        if ZenVCIExportDB._gotoClean307 then return end
        local roots = { ZenVCIExportDB._goto }
        for _, o in pairs(ZenVCIExportDB._gotoOwn or {}) do roots[#roots + 1] = o end
        local n = 0
        for _, r in ipairs(roots) do
            if type(r) == "table" then
                if r.friends then r.friends = nil; n = n + 1 end
                if r.guild then r.guild = nil; n = n + 1 end
                for _, m in pairs(r.spots or {}) do
                    if type(m) == "table" then
                        for name in pairs(m) do
                            if type(name) == "string" and (name:find("'s Pet$") or name:find("'s Minion$") or name:find("'s Companion$") or name:find("'s Guardian$")) then m[name] = nil; n = n + 1 end
                        end
                    end
                end
                for _, key in ipairs({ "npcs", "people" }) do
                    for _, m in pairs(r[key] or {}) do
                        if type(m) == "table" then for name in pairs(m) do if type(name) == "string" and petLike(name) then m[name] = nil; n = n + 1 end end end
                    end
                end
            end
        end
        ZenVCIExportDB._gotoClean307 = date("%Y-%m-%d %H:%M:%S") .. " removed " .. n
    end
    do local f = CreateFrame("Frame"); f:RegisterEvent("PLAYER_LOGIN"); f:SetScript("OnEvent", function() pcall(GT.clean307) end) end
    -- v225 (2026-12-02, same fix as VCF helper 280; user: a BUZZING noise only while something is targeted; the game's tooltip HealthBar failed with "a secret number
    -- value, while execution tainted by" this add-on): about once a second learnNear put the TARGET into a hidden tooltip of our own built from the game's template
    -- (GT.scan:SetUnit). That template carries a health bar, and filling it from add-on code makes the game's health code fail. The unit's tooltip lines are now read
    -- as plain data (C_TooltipInfo.GetUnit): no frame, no health bar. If the game has no such call, nothing is read.
    function GT.unitLine(u, i)   -- (a field, not a local: the main chunk is near Lua's 200-local limit)
        local tx
        pcall(function()
            if not (C_TooltipInfo and C_TooltipInfo.GetUnit) then return end
            local d = C_TooltipInfo.GetUnit(u)
            local ln = d and d.lines and d.lines[i]
            if ln and type(ln.leftText) == "string" then tx = ln.leftText end
        end)
        return tx
    end
    local function isCompanion(u)
        local bad = false
        pcall(function()
            if UnitPlayerControlled and UnitPlayerControlled(u) then bad = true return end
            local ct = UnitCreatureType and UnitCreatureType(u)
            if ct == "Totem" then bad = true return end   -- (the game's own critters are "Non-combat Pet" too: they are kept)
            if UnitIsOtherPlayersPet and UnitIsOtherPlayersPet(u) then bad = true return end
            for i = 2, 4 do
                local tx = GT.unitLine(u, i)
                if type(tx) == "string" and (tx:find("'s Pet") or tx:find("'s Companion") or tx:find("'s Minion") or tx:find("'s Guardian")) then bad = true return end
            end
        end)
        return bad
    end
    function GT.learnNear()
        local c = GT.here()
        if not c then return end
        for _, u in ipairs({ "target", "mouseover", "softinteract", "softfriend" }) do
            pcall(function()
                if not UnitExists(u) then return end
                -- v238 (from VCF 311, 2026-12-09: the game forbids CheckInteractDistance in combat; asking it set off three blocks in the Barrens (taint log 17:41, 17:43,
                -- 17:44). In combat it is not asked: only the creature you target is learned (seen where you stand), and NPCs and players wait until the fight ends.
                local fight = InCombatLockdown and InCombatLockdown()
                local near = (not fight) and CheckInteractDistance and CheckInteractDistance(u, 3)
                local g = UnitGUID(u) or ""
                if UnitIsPlayer(u) then   -- v249 players: only friends and guild mates, and only while they are close
                    if not near or UnitIsUnit(u, "player") then return end
                    local psub; pcall(function() psub = GetSubZoneText() end)
                    if type(psub) ~= "string" or psub == "" or psub == c.name then psub = nil end
                    local ex = { g = g, sub = psub }
                    if GT.isFriend(g) then GT.learnKind("friends", UnitName(u), ex) end
                    local mine, theirs; pcall(function() mine = GetGuildInfo("player"); theirs = GetGuildInfo(u) end)
                    if mine and theirs == mine then GT.learnKind("guild", UnitName(u), { g = g, guild = mine, sub = psub }) end
                    return
                end
                if g:find("^GameObject") then
                    if u == "softinteract" then GT.learnKind("things", UnitName(u)) end   -- the soft target only reaches things close by
                    return
                end
                if not near and not (fight and u == "target" and UnitCanAttack and UnitCanAttack("player", u)) then return end
                if isCompanion(u) then return end   -- v249 no pets, companions, minions or guardians
                -- v234 (from VCF helper 306) (user: "THEN list the creatures ... and THEN the named npcs", "I also want the town"): creature = one you can attack; the town is where you met it
                local cr = UnitCanAttack and UnitCanAttack("player", u) and true or nil
                local sub; pcall(function() sub = GetSubZoneText() end)
                if type(sub) ~= "string" or sub == "" or sub == c.name then sub = nil end
                local lvl, me; pcall(function() lvl = UnitLevel(u); me = UnitLevel("player") end)
                -- v357 (user: "some are enemy to horde but not alliance and also the reverse"): kept for each side by itself, eh for the Horde, ea for the Alliance: 1 a foe, 0 not
                local sd; pcall(function() sd = UnitFactionGroup("player") end)
                local fo = cr and 1 or 0
                GT.learnKind("npcs", UnitName(u), { cr = cr, sub = sub, lvl = lvl, me = me, eh = sd == "Horde" and fo or nil, ea = sd == "Alliance" and fo or nil })
                local tx = GT.unitLine(u, 2)   -- v225 read as data, never through a tooltip frame (see GT.unitLine)
                if type(tx) == "string" and tx ~= "" and not GT.isLevel(tx) then local tl = tx:gsub("^<", ""):gsub(">$", ""); GT.learnPlace(TITLE[tl] or tl, true, UnitName(u)) end
            end)
        end
    end
    -- v308 (user: "OH, and party or raid groups"): your party or raid members, wherever the game puts them on the map you are in, about once a second
    function GT.learnGroup()
        local c = GT.here()
        if not c then return end
        local units = {}
        local raid = IsInRaid and IsInRaid()
        if raid then for i = 1, 40 do units[#units + 1] = "raid" .. i end elseif IsInGroup and IsInGroup() then for i = 1, 4 do units[#units + 1] = "party" .. i end end
        for _, u in ipairs(units) do
            pcall(function()
                if not UnitExists(u) or UnitIsUnit(u, "player") then return end
                local v = C_Map.GetPlayerMapPosition(c.id, u)
                if not (v and v.GetXY) then return end
                local x, y = v:GetXY()
                if not (x and y) or (x == 0 and y == 0) then return end
                GT.tmp = GT.tmp or {}; GT.tmp.group = GT.tmp.group or {}; GT.tmp.group[c.id] = GT.tmp.group[c.id] or {}
                GT.tmp.group[c.id][UnitName(u)] = { x, y }
            end)
        end
    end
    function GT.learnArea()
        local c, x, y = GT.here()
        if not (c and x) then return end
        local sub; pcall(function() sub = GetSubZoneText() end)
        if type(sub) ~= "string" or sub == "" or sub == c.name then return end
        local a = db().areas or {}; db().areas = a
        a[c.id] = a[c.id] or {}
        local r = a[c.id][sub] or { 0, 0, 0 }
        if r[3] < 400 then r[1], r[2], r[3] = r[1] + x, r[2] + y, r[3] + 1 end
        a[c.id][sub] = r
    end
    do   -- v264 places, NPCs and areas go into the pool AND this character's own record
        local lp, lk, la = GT.learnPlace, GT.learnKind, GT.learnArea
        GT.learnPlace = function(...) writeAll(lp, ...) end
        GT.learnKind = function(...) writeAll(lk, ...) end
        GT.learnArea = function(...) writeAll(la, ...) end
    end
    -- v317 the route along WALKED LINES: searched outward from the known point nearest the place, through every link you walked, so the start is always a
    -- point that really connects (the one you stand on when it is known, else the nearest within 100 yards). The way is drawn through the exact averaged
    -- points; straight stretches are thinned to their ends (within a quarter yard), every corner is kept exactly.
    -- v302 avoid: the ALL-ON-LAND way (no drop, no swim), offered when the best way has one; the third answer says what the way found has
    -- v263 THE MOST WALKED PATH (user, 2026-12-21: "the path most traveled is the winner yes and turns need to be kept in if they are on the winning path. ideally you'd find
    -- the middle line of the paths ... and include the turns where they are and you dont try to skip a turn"). Nobody steps in the same place twice, so eight walks are eight thin
    -- lines side by side. What counts is how many walks go along the same strip of street the same way (either direction), not how often one thin line was hit. Worked out for a
    -- map a little each frame; until then the old count of each line is used.
    GT.st = setmetatable({}, { __mode = "k" })
    function GT.stripBuild(m, w, h, D)
        local P, E, T = m.p, m.e, D.T
        local k = 0
        for i, nb in pairs(E) do
            local a = P[i]
            if a then
                local xx, xy, yy = 0, 0, 0
                for j, u in pairs(nb) do
                    local b = P[j]
                    if b and not (m.drop and (m.drop[i .. ">" .. j] or m.drop[j .. ">" .. i])) then   -- (a fall is no walk)
                        local dx, dy = (b[1] - a[1]) * w, (b[2] - a[2]) * h
                        local L = math.sqrt(dx * dx + dy * dy)
                        if L > 0.01 then xx = xx + u * dx * dx / L; xy = xy + u * dx * dy / L; yy = yy + u * dy * dy / L end
                    end
                end
                T[i] = { xx / 2, xy / 2, yy / 2 }
            end
            k = k + 1; if k % 500 == 0 then coroutine.yield() end
        end
        local ix = GT.lineIndex(m, w, h)
        for i, nb in pairs(E) do
            local a = P[i]
            if a then for j in pairs(nb) do
                local b = P[j]
                if b and i < j then D.d[i * 131072 + j] = GT.stripAt(m, w, h, D, ix, a, b) end
            end end
            k = k + 1; if k % 60 == 0 then coroutine.yield() end
        end
        D.ready = true
        GT.lver[m] = (GT.lver[m] or 0) + 1   -- routes are searched again, now by the strips
    end
    function GT.stripAt(m, w, h, D, ix, a, b)   -- how many walks go through here in this direction, the middle of the strip counting most
        local ax, ay, bx, by = a[1] * w, a[2] * h, b[1] * w, b[2] * h
        local x, y, dx, dy = (ax + bx) / 2, (ay + by) / 2, bx - ax, by - ay
        local L = math.sqrt(dx * dx + dy * dy); if L < 0.01 then return 0 end
        dx, dy = dx / L, dy / L
        local s, cx, cy, z = 0, math.floor(x / 2), math.floor(y / 2), a[4]
        for gx = cx - 2, cx + 2 do for gy = cy - 2, cy + 2 do for k in pairs(ix[gx .. ":" .. gy] or {}) do
            local p, t = m.p[k], D.T[k]
            if p and t and (z == nil) == (p[4] == nil) and (z == nil or math.abs(z - p[4]) <= 3) then
                local ex, ey = p[1] * w - x, p[2] * h - y
                local al, la = ex * dx + ey * dy, -ex * dy + ey * dx
                if al >= -2 and al <= 2 and la >= -3 and la <= 3 then s = s + (t[1] * dx * dx + 2 * t[2] * dx * dy + t[3] * dy * dy) * math.exp(-la * la / 3.38) end
            end
        end end end
        return s / 4
    end
    function GT.strips(m, w, h)   -- the strips of a map: ready, or being worked out
        local D = GT.st[m]
        local now = GetTime()
        if not D or (D.ready and (m.n or 0) > D.n + 400 and now - D.at > 120) then
            local D2 = { T = {}, d = {}, n = m.n or 0, at = now }
            D2.co = coroutine.create(function() GT.stripBuild(m, w, h, D2) end)
            local function go()
                local ok = coroutine.resume(D2.co)
                if ok and coroutine.status(D2.co) ~= "dead" then C_Timer.After(0, go) elseif ok then GT.st[m] = D2 end
            end
            if not D then GT.st[m] = D2 else D.n = m.n or 0 end   -- (the old ones stay in use until the new ones are there)
            go()
            D = GT.st[m]
        end
        return D and D.ready and D or nil
    end
    -- each point of the way moved sideways to the middle of the walks that go the same way through it (2 yards at most, never along it: a turn stays where it is)
    function GT.middle(m, w, h, D, chain)
        local P, ix, X, Y = m.p, GT.lineIndex(m, w, h), {}, {}
        local n = #chain
        for i = 1, n do X[i], Y[i] = P[chain[i]][1] * w, P[chain[i]][2] * h end
        local mx, my, fav = {}, {}, {}
        for i = 1, n - 1 do local a, b = chain[i], chain[i + 1]; fav[i] = (D.d[math.min(a, b) * 131072 + math.max(a, b)] or 0) >= 4 end   -- (a street walked once or twice has no middle: the walk itself is the line)
        for i = 1, n do
            mx[i], my[i] = X[i], Y[i]
            local z = P[chain[i]][4]
            if i > 1 and i < n and not z and fav[i - 1] and fav[i] then
                local a, b = math.max(1, i - 2), math.min(n, i + 2)
                local dx, dy = X[b] - X[a], Y[b] - Y[a]
                local L = math.sqrt(dx * dx + dy * dy)
                if L > 0.3 then
                    dx, dy = dx / L, dy / L
                    local s, t, cx, cy = 0, 0, math.floor(X[i] / 2), math.floor(Y[i] / 2)
                    for gx = cx - 1, cx + 1 do for gy = cy - 1, cy + 1 do for k in pairs(ix[gx .. ":" .. gy] or {}) do
                        local p, q = P[k], D.T[k]
                        if p and q and not p[4] then
                            local ex, ey = p[1] * w - X[i], p[2] * h - Y[i]
                            local al, la = ex * dx + ey * dy, -ex * dy + ey * dx
                            if al >= -1 and al <= 1 and la >= -2 and la <= 2 then local v = q[1] * dx * dx + 2 * q[2] * dx * dy + q[3] * dy * dy; s = s + v; t = t + v * la end
                        end
                    end end end
                    if s > 0 then local o = t / s; mx[i], my[i] = X[i] - dy * o, Y[i] + dx * o end
                end
            end
        end
        local ox, oy = {}, {}
        for i = 1, n do
            ox[i], oy[i] = mx[i], my[i]
            if i > 1 and i < n and fav[i - 1] and fav[i] then
                local ax, ay, bx, by = mx[i] - mx[i - 1], my[i] - my[i - 1], mx[i + 1] - mx[i], my[i + 1] - my[i]
                if math.abs(math.deg(math.atan2(ax * by - ay * bx, ax * bx + ay * by))) <= 60 then ox[i], oy[i] = (mx[i - 1] + 2 * mx[i] + mx[i + 1]) / 4, (my[i - 1] + 2 * my[i] + my[i + 1]) / 4 end
            end
        end
        return ox, oy
    end
    function GT.route(id, px, py, tx, ty, avoid)
        if not GT.noLearn() and GT.twSeeded[id] == nil then pcall(GT.twSeed, id) end   -- v261
        local w, h = GT.size(id)
        local has = {}
        local m, vis
        if not GT.noLearn() and GT.ownMap() then   -- v321 SHOW AS I GO: the shared map, only the points this character has walked
            local o = ownDb()
            m = sharedDb().lines and sharedDb().lines[id]
            vis = (o and o.seen and o.seen[id]) or {}
        elseif not GT.noLearn() and GT.mixOn() then   -- v328 SHOW IT ALL: the player's own walkways joined with the shipped ones
            m = GT.mixLines(id)
        else
            m = db().lines and db().lines[id]
        end
        local pts = { { px, py } }
        local rough = true
        local alt   -- v321 the hop way, when there is one (drawn only)
        if m and m.n > 0 then
            local P, E = m.p, m.e
            local PX, PY, TX, TY = px * w, py * h, tx * w, ty * h
            local SD = GT.strips(m, w, h)
            -- v317 efficient: the search from the place is kept and used again while the lines have not changed (or for 10 seconds while you are learning)
            -- v260 TOWERS: fz the floor you are on (false: in a tower, not known; nil: not in one), tz the place's floor
            local fz, tz = GT.floorZ(id, px, py), GT.placeZ(id, tx, ty)
            local here = fz ~= nil and GT.twAt(m, PX, PY) or nil
            local key = string.format("%.5f:%.5f:%s", tx, ty, avoid and "1" or "0") .. (vis and ":own" or "") .. (tz and string.format(":%.1f", tz) or "") 
            local C = GT.rc[m]
            local ver = GT.lver[m] or 0
            local now = GetTime()
            local cost, nxt, done, g, gd
            if C and C.key == key and (C.ver == ver or now - C.at < 10) then cost, nxt, done, g = C.cost, C.nxt, C.done, C.g end
            if not g then
                for i, q in pairs(P) do
                    if E[i] and (not vis or vis[i]) then local b = (q[1] * w - TX) ^ 2 + (q[2] * h - TY) ^ 2; if b <= 576 and (not gd or b < gd) then g, gd = i, b end end
                end
                if tz then   -- v260 a place whose floor is known: the nearest breadcrumb of that floor
                    local g2, d2
                    for i, q in pairs(P) do
                        if q[4] and math.abs(q[4] - tz) < 4 and E[i] and (not vis or vis[i]) then local b = (q[1] * w - TX) ^ 2 + (q[2] * h - TY) ^ 2; if b <= 144 and (not d2 or b < d2) then g2, d2 = i, b end end
                    end
                    g = g2 or g
                end
            end
            -- v323 GAPS (user, 2026-12-11: "takes me as far as it can, okay, then why not straight line to the closest place that reconnects to a line
            -- that leads to destination?", preferred over aiming anywhere within 24 yards: "which is just losing accuracy"). The search runs on walked lines
            -- only. Only when none of them joins you to the place, it runs again allowing GAPS: the shortest straight piece (30 yards at most) between two walked
            -- ways that are not joined at all. A guessed yard costs ten walked yards, so it guesses as little as it can. Inside one walked way nothing is ever
            -- crossed, so a maze stays a maze. Gap pieces are drawn in the guess colour.
            local function flat(q)   -- v260 learned before with no floor, inside a tower that is known: costs 20 times
                if q[4] or not m.tw then return false end
                local t = GT.twAt(m, q[1] * w, q[2] * h)
                if not t or t.ok < 1 then return false end
                -- v263 two ways out on different floors known: the ramp between them is, and is the way. Only one: the walks from before are still a way through
                if t.many == nil then t.many = false; for a = 1, #t.doors do for c = a + 1, #t.doors do if math.abs(t.doors[a].turn - t.doors[c].turn) > 0.4 then t.many = true end end end end
                return t.many and 20 or 3
            end
            local function search(GAP)
                -- Dijkstra from the place outward (a small heap). The cost of each link is in the direction you would walk it (toward the place).
                local cost, nxt, done = { [g] = 0 }, {}, {}
                local H = { g }
                local function push(i) H[#H + 1] = i; local k = #H; while k > 1 do local pk = math.floor(k / 2); if cost[H[pk]] <= cost[H[k]] then break end; H[pk], H[k] = H[k], H[pk]; k = pk end end
                local function pop()
                    local top = H[1]; local last = table.remove(H); if #H == 0 then return top end
                    H[1] = last; local k = 1
                    while true do
                        local l, r, s = 2 * k, 2 * k + 1, k
                        if H[l] and cost[H[l]] < cost[H[s]] then s = l end
                        if H[r] and cost[H[r]] < cost[H[s]] then s = r end
                        if s == k then break end
                        H[s], H[k] = H[k], H[s]; k = s
                    end
                    return top
                end
                local pops = 0
                while #H > 0 and pops < 60000 do
                    local cur = pop(); pops = pops + 1
                    if not done[cur] then
                        done[cur] = true
                        local cq = P[cur]
                        local cflat = flat(cq)
                        for n, use in pairs(E[cur] or {}) do
                            local nq = P[n]
                            if nq and not done[n] and (not vis or vis[n]) then
                                -- you walk n -> cur. v302: a link walked once costs a quarter more than one walked often; back UP a drop you only ever came down
                                -- costs 1000 times (used only if there is no other way at all)
                                local len = math.sqrt(((nq[1] - cq[1]) * w) ^ 2 + ((nq[2] - cq[2]) * h) ^ 2)
                                -- v322 SETTLED: a link walked 3 times or more is the path to use; walked twice costs half again, once costs double
                                local mul = (use >= 3) and 1 or ((use == 2) and 1.5 or 2)
                                local sd = SD and SD.d[math.min(n, cur) * 131072 + math.max(n, cur)]
                                if sd and sd >= 4 then mul = 0.62 * (1 + 3 / (sd + 0.3)) end   -- v263 a strip with four walks or more is the winner; else chosen as before
                                local dr = m.drop
                                if dr and dr[cur .. ">" .. n] and not dr[n .. ">" .. cur] then mul = 1000 end
                                local fl = cflat or flat(nq)
                                if fl then mul = mul * fl end
                                local uk = math.min(n, cur) .. ":" .. math.max(n, cur)
                                local skip = avoid and ((dr and (dr[cur .. ">" .. n] or dr[n .. ">" .. cur])) or (m.swim and m.swim[uk]))
                                local nc = cost[cur] + len * mul
                                if not skip and (not cost[n] or nc < cost[n]) then cost[n] = nc; nxt[n] = cur; push(n) end
                            end
                        end
                        for n, len in pairs(GAP and GAP[cur] or {}) do   -- v323 a gap between two walked ways: a guessed yard costs ten walked ones
                            if not done[n] then
                                local nc = cost[cur] + len * 10
                                if not cost[n] or nc < cost[n] then cost[n] = nc; nxt[n] = cur; push(n) end
                            end
                        end
                    end
                end
                return cost, nxt, done
            end
            if g and not done then
                cost, nxt, done = search(nil)
                GT.rc[m] = { key = key, ver = ver, at = now, cost = cost, nxt = nxt, done = done, g = g }
            end
            if g and done and not (C and C.key == key and C.gap ~= nil and C.cost == cost) then
                -- does the walked way nearest you (within 100 yards) lead to the place? (no walked way near you at all: nothing to join)
                local ix = GT.lineIndex(m, w, h)
                local bx, by = math.floor(PX / 2), math.floor(PY / 2)
                local p0, pd
                for rr = 0, 50 do   -- (v260 in a tower this is any floor: they are all joined by the ramp)
                    if pd and (rr - 1) * 2 > math.sqrt(pd) then break end
                    for ax = bx - rr, bx + rr do
                        for ay = by - rr, by + rr do
                            if rr == 0 or ax == bx - rr or ax == bx + rr or ay == by - rr or ay == by + rr then
                                for i2 in pairs(ix[ax .. ":" .. ay] or {}) do
                                    if E[i2] and (not vis or vis[i2]) then
                                        local q = P[i2]; local a2 = (q[1] * w - PX) ^ 2 + (q[2] * h - PY) ^ 2
                                        if a2 <= 10000 and (not pd or a2 < pd) then p0, pd = i2, a2 end
                                    end
                                end
                            end
                        end
                    end
                end
                local near = (not p0) or done[p0]
                local R = GT.rc[m]
                if not near then
                    -- the walked ways, each its own group (the ones you may see, in SHOW AS I GO)
                    local grp, sizes, gn = {}, {}, 0
                    for i2 in pairs(P) do
                        if E[i2] and (not vis or vis[i2]) and not grp[i2] then
                            gn = gn + 1; grp[i2] = gn; local st, cnt = { i2 }, 0
                            while #st > 0 do
                                local a = table.remove(st); cnt = cnt + 1
                                for b in pairs(E[a] or {}) do if P[b] and not grp[b] and (not vis or vis[b]) then grp[b] = gn; st[#st + 1] = b end end
                            end
                            sizes[gn] = cnt
                        end
                    end
                    local big, bs = nil, -1
                    for k2, n2 in pairs(sizes) do if n2 > bs then big, bs = k2, n2 end end
                    -- for every two ways, their closest two points within 30 yards (found from the smaller ways, so it stays cheap)
                    local best = {}
                    for i2, gi in pairs(grp) do
                        if gi ~= big then
                            local q = P[i2]
                            local qx, qy = q[1] * w, q[2] * h
                            local cx, cy = math.floor(qx / 2), math.floor(qy / 2)
                            for ax = cx - 15, cx + 15 do
                                for ay = cy - 15, cy + 15 do
                                    for j2 in pairs(ix[ax .. ":" .. ay] or {}) do
                                        local gj = grp[j2]
                                        if gj and gj ~= gi then
                                            local r = P[j2]
                                            local d = math.sqrt((r[1] * w - qx) ^ 2 + (r[2] * h - qy) ^ 2)
                                            if d <= 30 and (q[4] == nil) == (r[4] == nil) and (not q[4] or math.abs(q[4] - r[4]) < 4) then   -- v260 never guessed from one floor to another
                                                local pk = math.min(gi, gj) .. ":" .. math.max(gi, gj)
                                                if not best[pk] or d < best[pk][3] then best[pk] = { i2, j2, d } end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    local GAP, any = {}, false
                    for _, b in pairs(best) do
                        local a2, b2, d = b[1], b[2], math.max(b[3], 0.1)
                        GAP[a2] = GAP[a2] or {}; GAP[b2] = GAP[b2] or {}
                        GAP[a2][b2] = d; GAP[b2][a2] = d; any = true
                    end
                    if any then
                        cost, nxt, done = search(GAP)
                        if R then R.cost, R.nxt, R.done, R.gap = cost, nxt, done, GAP end
                    elseif R then R.gap = false end
                elseif R then R.gap = R.gap or false end
            end
            if g and done then
                -- v320 THE START: where you join the way. Of the known points within 1.5 yards of you, the one nearest the place (so a corner is never cut by
                -- more than that); else the nearest known point within 100 yards. ALWAYS ALONG WALKED LINES (user, 2026-12-10, choosing this over a hop to a
                -- nearby road: "the loops was likely on an uncommon path and I only ended up there because of BAD directions"): no hop across ground nobody
                -- walked, so a maze stays a maze (a hop allowed everywhere went through a 2.5-yard wall in the test).
                -- Only the points near you are looked at (rings of 2-yard buckets), so this is cheap enough to do every yard you move.
                local s, sd
                local ix = GT.lineIndex(m, w, h)
                local bx, by = math.floor(PX / 2), math.floor(PY / 2)
                local fn2 = function() return true end
                local function ring(rr, fn)
                    for ax = bx - rr, bx + rr do
                        for ay = by - rr, by + rr do
                            if rr == 0 or ax == bx - rr or ax == bx + rr or ay == by - rr or ay == by + rr then
                                for i in pairs(ix[ax .. ":" .. ay] or {}) do if done[i] then local q = P[i]; if fn2(q) then fn(i, (q[1] * w - PX) ^ 2 + (q[2] * h - PY) ^ 2) end end end
                            end
                        end
                    end
                end
                -- v260 in a tower: only breadcrumbs of the floor you are on, when there are any near you
                local onDeck = not here and GT.dkOn(id, px, py)
                if (here or onDeck) and fz then
                    local any = false
                    -- v263 at the foot of the ramp the ground floor counts too, or the line at the bottom led a few steps back up
                    local S1 = here and GT.twS
                    local ft = S1 and S1.t == here and GT.twFoot(S1, PX, PY, 9)
                    ft = ft and math.abs(10 * ft.turn - fz) < 6
                    fn2 = function(q) if q[4] then return math.abs(q[4] - fz) < 4 end return ft or false end
                    for rr = 0, 4 do ring(rr, function(_, a) if a <= 36 then any = true end end) end
                    if not any then fn2 = function() return true end end
                elseif not here then   -- v263
                    local any = false
                    fn2 = function(q) return not q[4] end
                    for rr = 0, 4 do ring(rr, function(_, a) if a <= 64 then any = true end end) end
                    if not any then fn2 = function() return true end end
                end
                local nc
                for rr = 0, 1 do ring(rr, function(i, a) if a <= 2.25 and (not nc or cost[i] < nc) then s, nc = i, cost[i] end end) end
                if not s then
                    for rr = 0, 50 do
                        if sd and (rr - 1) * 2 > math.sqrt(sd) then break end
                        ring(rr, function(i, a) if a <= 10000 and (not sd or a < sd) then s, sd = i, a end end)
                    end
                end
                -- v321 THE HOP (user, 2026-12-10: "why not show me fucking both in differrent highly contrasted from one another colours?", then "I want it red but
                -- it should be changeable! consistent with the rest of the fucking app!"): when a point of another walked way within 15 yards of you saves more than
                -- 10 yards plus three times the hop to it, that way is drawn too, in its own colour (the hop colour, a picker in the Control Panel), from you across
                -- the hop to where it joins the safe way. It crosses ground nobody walked and may cross a wall, so it is only shown: the tings, the glow and the
                -- distance follow the safe way.
                local hop
                if s and nc and not here and not onDeck then   -- (v260 never a hop inside a tower: it would be another floor)
                    local fs
                    for rr = 0, 8 do
                        ring(rr, function(i, a)
                            if a <= 225 and i ~= s then local sc = cost[i] + 3 * math.sqrt(a) + 10; if sc < nc and (not fs or sc < fs) then hop, fs = i, sc end end
                        end)
                    end
                end
                -- v320 the drawn way is built once per route and kept: while you walk along it, the way from where you join it is just the rest of it
                local C2 = GT.rc[m]
                local function build(s0, slot)
                    local Bt = C2 and C2[slot]
                    if Bt and Bt.pos[s0] then return Bt end
                    local chain, k = {}, s0
                    while k do chain[#chain + 1] = k; k = nxt[k] end
                    local pos, cum, sdrop, sswim = {}, { 0 }, {}, {}
                    local mx, my
                    if SD then local ok, a1, b1 = pcall(GT.middle, m, w, h, SD, chain); if ok then mx, my = a1, b1 end end
                    if not mx then mx, my = {}, {}; for jj = 1, #chain do mx[jj], my[jj] = P[chain[jj]][1] * w, P[chain[jj]][2] * h end end
                    for jj = 1, #chain do pos[chain[jj]] = jj end
                    for jj = 1, #chain - 1 do cum[jj + 1] = cum[jj] + math.sqrt((mx[jj + 1] - mx[jj]) ^ 2 + (my[jj + 1] - my[jj]) ^ 2) end
                    local dr, sw = false, false
                    for jj = #chain - 1, 1, -1 do
                        local a, b = chain[jj], chain[jj + 1]
                        if m.drop and m.drop[a .. ">" .. b] then dr = true end
                        if m.swim and m.swim[math.min(a, b) .. ":" .. math.max(a, b)] then sw = true end
                        sdrop[jj], sswim[jj] = dr, sw
                    end
                    -- thin the straight stretches (Douglas-Peucker, a quarter yard): every corner stays where you really turned; drops kept
                    local isDrop = {}
                    if m.drop then for jj = 1, #chain - 1 do if m.drop[chain[jj] .. ">" .. chain[jj + 1]] then isDrop[jj] = true; isDrop[jj + 1] = true end end end
                    for jj = 1, #chain - 1 do if not (E[chain[jj]] and E[chain[jj]][chain[jj + 1]]) then isDrop[jj] = true; isDrop[jj + 1] = true end end   -- v323 gap ends kept
                    local keep = { [1] = true, [#chain] = true }
                    local function thin(i1, j1)
                        if j1 <= i1 + 1 then return end
                        local ax, ay = mx[i1], my[i1]
                        local dx, dy = mx[j1] - ax, my[j1] - ay
                        local ll = math.sqrt(dx * dx + dy * dy)
                        local far, fd = nil, 0.25
                        for k2 = i1 + 1, j1 - 1 do
                            local qx, qy = mx[k2] - ax, my[k2] - ay
                            local dd = isDrop[k2] and 99 or ((ll > 0.01) and math.abs(qx * dy - qy * dx) / ll or math.sqrt(qx * qx + qy * qy))
                            if dd > fd then far, fd = k2, dd end
                        end
                        if far then keep[far] = true; thin(i1, far); thin(far, j1) end
                    end
                    thin(1, #chain)
                    local kept = {}
                    for jj = 1, #chain do if keep[jj] then kept[#kept + 1] = jj end end
                    Bt = { chain = chain, pos = pos, cum = cum, sdrop = sdrop, sswim = sswim, kept = kept, mx = mx, my = my }
                    if C2 then C2[slot] = Bt end
                    return Bt
                end
                local function emit(Bt, j0, upto, out)   -- the kept points from j0 on (to upto), into out
                    local chain = Bt.chain
                    local function add(jj)
                        local q0 = P[chain[jj]]
                        local q = { Bt.mx[jj] / w, Bt.my[jj] / h, k = chain[jj] }
                        if q0[4] then   -- v260 a tower: turns are no height, so no up or down; drawn as arrowheads, or as a guess while your floor is not known
                            local tt = GT.twAt(m, q0[1] * w, q0[2] * h)
                            q.tw = true; q.r = tt and tt.r or 8
                        end
                        if m.drop and chain[jj + 1] and m.drop[chain[jj] .. ">" .. chain[jj + 1]] then q.drop = true end
                        if chain[jj + 1] and not (E[chain[jj]] and E[chain[jj]][chain[jj + 1]]) then q.gap = true end   -- v323 a gap: guessed
                        out[#out + 1] = q
                    end
                    add(j0)
                    for _, jj in ipairs(Bt.kept) do if jj > j0 and jj < upto then add(jj) end end
                    if upto <= #chain then add(upto) end
                end
                if s then
                    local Bt = build(s, "built")
                    local j0 = Bt.pos[s]
                    has.len = Bt.cum[#Bt.chain] - Bt.cum[j0]
                    has.drop = Bt.sdrop[j0] or nil; has.swim = Bt.sswim[j0] or nil
                    emit(Bt, j0, #Bt.chain + 1, pts)
                    rough = false
                    if hop then
                        local hb = build(hop, "hopB")
                        local h0, join = hb.pos[hop], nil
                        for jj = h0, #hb.chain do local mp0 = Bt.pos[hb.chain[jj]]; if mp0 and mp0 >= j0 then join = jj break end end
                        if join then
                            alt = { { px, py } }
                            if join > h0 then emit(hb, h0, join, alt)
                            else local q0 = P[hop]; alt[2] = { q0[1], q0[2], k = hop } end   -- the hop lands on the safe way itself, further along (it skips a loop)
                            for _, q in ipairs(alt) do q.hop = true end
                        end
                    end
                end
            end
        end
        pts[#pts + 1] = { tx, ty }
        return pts, rough, has, alt
    end
    -- v261 (user, 2026-11-30: "exploration first ... IF the player has questie enabled, then anything GO TO can't find, it'll ask questie rather than return don't know yet"):
    -- QUESTIE AS THE FALLBACK. VCF always keeps learning its own places, NPCs and walkways. Only when a place or NPC is not known from your own exploration, and the QuestieDB
    -- add-on is loaded, GO TO asks Questie's data (read live in your game, nothing copied or shipped). Your own learning always wins over Questie.
    -- For the map you are in, the places and NPCs Questie knows are read once, a few hundred records per frame, into ZENVCI_GOTO_NPCS (names and places, the same shape the
    -- rest of GO TO already reads).
    local Q = { loading = {}, done = {} }
    GT.Q = Q
    local CLASS9 = { Warrior = 1, Hunter = 1, Shaman = 1, Druid = 1, Mage = 1, Priest = 1, Rogue = 1, Warlock = 1, Paladin = 1 }
    local PROFQ = { alchemist = "Alchemy", alchemy = "Alchemy", blacksmith = "Blacksmithing", blacksmithing = "Blacksmithing", cook = "Cooking", cooking = "Cooking",
        enchanter = "Enchanting", enchanting = "Enchanting", engineer = "Engineering", engineering = "Engineering", herbalist = "Herbalism", herbalism = "Herbalism",
        leatherworker = "Leatherworking", leatherworking = "Leatherworking", miner = "Mining", mining = "Mining", skinner = "Skinning", skinning = "Skinning",
        tailor = "Tailoring", tailoring = "Tailoring", fishing = "Fishing", ["first aid"] = "First Aid", riding = "Riding" }
    local FLIGHTQ = { ["Wind Rider Master"] = 1, ["Gryphon Master"] = 1, ["Hippogryph Master"] = 1, ["Bat Handler"] = 1 }
    local function placeOfQ(name, sub)
        name, sub = name or "", sub or ""
        if name:find("^Auctioneer ") then return "Auction House" end
        if sub == "Banker" then return "Bank" end
        if sub == "Innkeeper" then return "Inn" end
        if FLIGHTQ[sub] then return "Flight Master" end
        if sub == "Stable Master" then return "Stable Master" end
        if sub == "Battlemaster" then return "Battlemasters" end
        if sub == "Guild Master" then return "Guild Master" end
        if sub == "Weapon Master" then return "Weapon Master" end
        local cls = sub:match("^(%a+) Trainer$")
        if cls and CLASS9[cls] then return cls .. " Trainer" end
        local rest = sub:match("^Apprentice (.+)$") or sub:match("^Journeyman (.+)$") or sub:match("^Expert (.+)$") or sub:match("^Artisan (.+)$")
            or sub:match("^Grand Master (.+)$") or sub:match("^Master (.+)$") or sub
        rest = rest:gsub(" Trainer$", ""):gsub(" Instructor$", ""):lower()
        if PROFQ[rest] and (sub:find("Trainer") or sub:find("Instructor") or rest ~= sub:lower()) then return PROFQ[rest] .. " Trainer" end
    end
    function Q.off()
        if type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO.noquestie then return true end
        if GT.findAsIGo() then return true end
        if not (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("QuestieDB")) then return true end
        return not (_G.NpcDB and _G.NpcDB.GetAllIds and _G.NpcDB.Get)
    end
    local function nearEnough(list, px, py)
        for _, a in ipairs(list) do if (a[1] - px) ^ 2 + (a[2] - py) ^ 2 < 0.0004 then return false end end
        return true
    end
    local function qBuild(c, t0)
        local want = (c.name or ""):lower()
        local ids = _G.NpcDB.GetAllIds()
        local areaName, cand = {}, {}
        for i = 1, #ids do
            local id = ids[i]
            local z = (_G.NpcDB.GetRaw or _G.NpcDB.Get)(id, "zoneID")   -- GetRaw keeps nothing in Questie's own cache, so scanning every NPC leaves no memory behind
            if type(z) == "number" and z > 0 then
                local nm = areaName[z]
                if nm == nil then
                    local ok, v = pcall(C_Map.GetAreaInfo, z)
                    nm = (ok and type(v) == "string") and v:lower() or false
                    areaName[z] = nm
                end
                if nm == want then cand[#cand + 1] = { id, z } end
            end
            if i % 250 == 0 then coroutine.yield() end
        end
        local names, places, nn = {}, {}, 0
        local function eraTo(area, x, y)
            if _G.LibQuestieDB and _G.LibQuestieDB.EraToForever then local ok, fx, fy = pcall(_G.LibQuestieDB.EraToForever, area, x, y); if ok and fx then return fx, fy end end
            return x, y
        end
        for k, cd in ipairs(cand) do
            local id, area = cd[1], cd[2]
            local name, sub = _G.NpcDB.Get(id, "name"), _G.NpcDB.Get(id, "subName")
            local sp = _G.NpcDB.Get(id, "spawns")
            local pts = type(sp) == "table" and sp[area]
            if type(name) == "string" and type(pts) == "table" and pts[1] then
                local qs, qe = _G.NpcDB.Get(id, "questStarts"), _G.NpcDB.Get(id, "questEnds")
                local quest = (type(qs) == "table" and #qs > 0) or (type(qe) == "table" and #qe > 0)
                local x, y = eraTo(area, pts[1][1], pts[1][2])
                if quest or (type(sub) == "string" and sub ~= "") then names[#names + 1] = { name, sub or "", x / 100, y / 100, quest and 1 or 0 }; nn = nn + 1 end
                local pl = placeOfQ(name, sub)
                if pl then
                    local lst = places[pl] or {}; places[pl] = lst
                    for _, pt in ipairs(pts) do
                        if #lst >= 6 then break end
                        local px, py = eraTo(area, pt[1], pt[2]); px, py = px / 100, py / 100
                        if nearEnough(lst, px, py) then lst[#lst + 1] = { px, py } end
                    end
                end
            end
            if k % 120 == 0 then coroutine.yield() end
        end
        -- mailboxes are objects
        if _G.ObjectDB and _G.ObjectDB.GetAllIds then
            local oids = _G.ObjectDB.GetAllIds()
            for i = 1, #oids do
                local id = oids[i]
                local z = (_G.ObjectDB.GetRaw or _G.ObjectDB.Get)(id, "zoneID")
                if type(z) == "number" and z > 0 then
                    local nm = areaName[z]
                    if nm == nil then local ok, v = pcall(C_Map.GetAreaInfo, z); nm = (ok and type(v) == "string") and v:lower() or false; areaName[z] = nm end
                    if nm == want and _G.ObjectDB.Get(id, "name") == "Mailbox" then
                        local sp = _G.ObjectDB.Get(id, "spawns"); local pts = type(sp) == "table" and sp[z]
                        if type(pts) == "table" then
                            local lst = places["Mailbox"] or {}; places["Mailbox"] = lst
                            for _, pt in ipairs(pts) do
                                if #lst >= 8 then break end
                                local px, py = eraTo(z, pt[1], pt[2]); px, py = px / 100, py / 100
                                if nearEnough(lst, px, py) then lst[#lst + 1] = { px, py } end
                            end
                        end
                    end
                end
                if i % 250 == 0 then coroutine.yield() end
            end
        end
        ZENVCI_GOTO_NPCS = type(ZENVCI_GOTO_NPCS) == "table" and ZENVCI_GOTO_NPCS or { names = {}, places = {} }
        ZENVCI_GOTO_NPCS.names = ZENVCI_GOTO_NPCS.names or {}; ZENVCI_GOTO_NPCS.places = ZENVCI_GOTO_NPCS.places or {}
        ZENVCI_GOTO_NPCS.names[c.id], ZENVCI_GOTO_NPCS.places[c.id] = names, places
        local np = 0; for _ in pairs(places) do np = np + 1 end
        if type(ZenVCIExportDB) == "table" then
            ZenVCIExportDB._qlook = { at = date("%H:%M:%S"), map = c.name, id = c.id, npcs = nn, placeKinds = np, candidates = #cand, seconds = math.floor((GetTime() - t0) * 10) / 10 }
        end
    end
    -- called about once a second: reads Questie's data for the map you are in, once, if Questie is there and the tick box is on
    function GT.qEnsure()
        if Q.off() then return end
        local c = GT.here()
        if not c or Q.done[c.id] or Q.loading[c.id] then return end
        local t0 = GetTime()
        Q.loading[c.id] = coroutine.create(function() qBuild(c, t0) end)
        Q.run = true
    end
    do
        local qf = CreateFrame("Frame")
        qf:SetScript("OnUpdate", function()
            if not Q.run then return end
            for id, co in pairs(Q.loading) do
                local ok, err = coroutine.resume(co)
                if not ok then
                    Q.loading[id] = nil; Q.done[id] = true
                    if type(ZenVCIExportDB) == "table" then ZenVCIExportDB._qlook = { at = date("%H:%M:%S"), id = id, error = tostring(err):sub(1, 300) } end
                elseif coroutine.status(co) == "dead" then Q.loading[id] = nil; Q.done[id] = true end
            end
            if not next(Q.loading) then Q.run = false end
        end)
    end
    -- the list
    function GT.isOpen() return GT.frame and GT.frame:IsShown() or false end
    local function build(entries)
        if not GT.frame then
            GT.frame = CreateFrame("Frame", "ZenVCIGotoList", UIParent)
            GT.frame:SetFrameStrata("DIALOG")
            local bg = GT.frame:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.85)
            -- v257 (user, 2026-11-30: "the choices we make by voice also need to be usable via kbm"): the list works with the mouse (click a row) and the keyboard
            -- (Up and Down arrows, Enter to choose, Escape to close). Every other key goes on to the game as before.
            GT.frame:SetScript("OnKeyUp", function(_, key) if key == GT.held then GT.held = nil end end)
            GT.frame:SetScript("OnUpdate", function()   -- a held arrow repeats after a short wait, about 14 a second
                local k = GT.held
                if not k then return end
                if not (IsKeyDown and IsKeyDown(k)) or not GT.isOpen() then GT.held = nil return end
                local now = GetTime()
                local atEnd = (k == "DOWN" and mark.i >= #GT.lines and GT.page * 14 >= #(GT.all or {})) or (k == "UP" and mark.i <= 1 and GT.page <= 1)
                if atEnd then GT.held = nil return end   -- no "end of the list" said fourteen times a second
                if now - GT.heldAt > 0.35 and now - GT.heldLast > 0.07 then GT.heldLast = now; GT.move(k == "UP" and "up" or "down") end
            end)
            GT.frame:EnableMouseWheel(true)
            GT.frame:SetScript("OnMouseWheel", function(_, delta) GT.move(delta > 0 and "up" or "down") end)
            GT.frame:EnableKeyboard(true)
            GT.frame:SetScript("OnKeyDown", function(self, key)
                if InCombatLockdown() then self:SetPropagateKeyboardInput(true) return end
                if key == "UP" or key == "DOWN" then
                    self:SetPropagateKeyboardInput(false); GT.move(key == "UP" and "up" or "down")
                    GT.held, GT.heldAt, GT.heldLast = key, GetTime(), GetTime()   -- v258 (user: "held arrow up down to continuously scroll")
                elseif key == "ENTER" or key == "NUMPADENTER" then self:SetPropagateKeyboardInput(false); GT.pick()
                elseif key == "ESCAPE" then self:SetPropagateKeyboardInput(false); GT.close(); say1("go to closed")
                else self:SetPropagateKeyboardInput(true) end
            end)
        end
        for _, r in ipairs(GT.rows) do r:Hide() end
        local per = 14
        if GT.restore then GT.page = GT.restore.page end   -- v241 (from VCF 314) Back: the page you left
        GT.page = math.max(1, math.min(GT.page or 1, math.ceil(#entries / per)))
        local first = (GT.page - 1) * per + 1
        GT.lines = {}
        local y = -6
        for n = first, math.min(#entries, first + per - 1) do
            local e = entries[n]
            local r = GT.rows[n - first + 1]
            if not r then
                r = CreateFrame("Button", nil, GT.frame); r:SetSize(360, 30)
                r:RegisterForClicks("LeftButtonUp")
                r:SetScript("OnClick", function(self)   -- v258 (user: "click once to highlight, once again to choose"): the first click highlights the row, a click on the highlighted row chooses it
                    if not GT.lines[self.idx] then return end
                    if mark.kind == "goto" and mark.i == self.idx then GT.pick()
                    else mark.kind, mark.i = "goto", self.idx; lightUp(GT.lines); GT.stamp = GetTime() end
                end)
                r:EnableMouseWheel(true)   -- v258 the wheel moves the highlight
                r:SetScript("OnMouseWheel", function(_, delta) GT.move(delta > 0 and "up" or "down") end)
                r.t = r:CreateTexture(nil, "ARTWORK"); r.t:SetAllPoints(); r.t:SetColorTexture(0.18, 0.18, 0.18, 1)
                r.fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge"); r.fs:SetPoint("LEFT", 8, 0)
                GT.rows[n - first + 1] = r
            end
            r.idx = n - first + 1
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", GT.frame, "TOPLEFT", 6, y); r.fs:SetText(QG.tr(e.name)); r.fs:SetTextColor(unpack(e.col or { 1, 1, 1 })); r:Show()   -- VCFI: the list's own words translated
            y = y - 34
            GT.lines[#GT.lines + 1] = { fr = r, name = e.name, gotoHint = e.hint, go = e, x = 0, y = 0 }
        end
        GT.frame:SetSize(372, -y + 2)
        GT.frame:ClearAllPoints(); GT.frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 300)
        GT.frame:Show()
        GT.all = entries
        GT.stamp = GetTime()   -- v250 for the 25 second timeout
    end
    local function hintPlace(rough, known)
        if not known then return "Not known yet: it is learned the first time you use it or talk to it" end
        return "Say {Select:select} to light the path" .. (rough and " (a rough spot until you mark it)" or "")
    end
    -- v249 (user: "bank, inn, mailbox, repair npcs, class trainers, profession trainers at the TOP of the list, then npcs of that area, and then friends list
    -- people, the guild affiliated IF still a member"): the order of a city's list
    local TOPS = { "Bank", "Inn", "Mailbox", "Repair" }
    local CLASSES = { "Warrior Trainer", "Hunter Trainer", "Shaman Trainer", "Druid Trainer", "Mage Trainer", "Priest Trainer", "Rogue Trainer", "Warlock Trainer", "Paladin Trainer" }
    local PROFS = { "First Aid Trainer", "Cooking Trainer", "Fishing Trainer", "Blacksmithing Trainer", "Leatherworking Trainer", "Tailoring Trainer",
        "Mining Trainer", "Herbalism Trainer", "Alchemy Trainer", "Enchanting Trainer", "Engineering Trainer", "Skinning Trainer", "Riding Trainer" }
    -- v306 (user, 2026-12-09): the Place list. First the SERVICES this place has (inn, mailbox, auction house, bank, flight masters, trainers, repairs,
    -- tradesfolk: everything with a title), alphabetical by type, then the NPC's name, then the town. Then the CREATURES (ones you can attack), then the
    -- named NPCs, each alphabetical with its town. Friends and guild mates are their own sections ("friends in a category, guildmates in a category").
    -- v309 a creature's spots in a zone (an entry learned before v309 has one spot, its last sighting, with no level)
    function GT.critSpots(id, r)
        if type(r) ~= "table" then return {} end
        if type(r.s) == "table" and r.s[1] then return r.s end
        if type(r[1]) == "number" then return { { r[1], r[2], sub = r.sub } } end
        return {}
    end
    -- v240 (from VCF 313, user 2026-12-09: "if they are a TYPE, then group them then adjectives", then "find those with same nouns, like LIONS or PLAINSTRIDERS")
    GT.NOUNS = {   -- v240 (from VCF 313) what each creature IS, from its model in the game data (Savannah Highmane: Lion; Kolkar Wrangler: Centaur). Made by crnoun.py
        [ [=[Air Elemental]=] ] = [=[Dust Devil|Thundering Exile|Wind Howler]=],
        [ [=[Ancient]=] ] = [=[Blackened Ancient|Charred Ancient|Crazed Ancient|Vengeful Ancient|Withered Ancient]=],
        [ [=[Apothecary]=] ] = [=[Apothecary Falthis|Apothecary Helbrim|Apothecary Jorell]=],
        [ [=[Apprentice]=] ] = [=[Apprentice Honeywell|Apprentice Kryten|Apprentice Soren]=],
        [ [=[Archmage]=] ] = [=[Archmage Arugal|Archmage Ataeric|Archmage Malin|Archmage Tervosh]=],
        [ [=[Bael'dun]=] ] = [=[Bael'dun Appraiser|Bael'dun Digger|Bael'dun Excavator|Bael'dun Foreman|Bael'dun Officer|Bael'dun Rifleman|Bael'dun Soldier]=],
        [ [=[Banshee]=] ] = [=[Blind Mary|Cursed Highborne|Lost Soul|Melisara|Nightlash|Nissa Agamand|Sharlindra|Wailing Ancestor|Wailing Death|Wailing Highborne]=],
        [ [=[Baron]=] ] = [=[Baron Revilgaz|Baron Vardus]=],
        [ [=[Basilisk]=] ] = [=[Blackened Basilisk|Cold Eye Basilisk|Crystal Spine Basilisk|Gritjaw Basilisk|Hulking Gritjaw Basilisk|Ironjaw Basilisk|Jadespine Basilisk|Saltstone Basilisk|Saltstone Crystalhide|Saltstone Gazer|Scale Belly|Scorched Basilisk|Singed Basilisk|Stone Maw Basilisk|Thrashtail Basilisk]=],
        [ [=[Bat]=] ] = [=[Blind Hunter|Blood Seeker|Greater Kraul Bat|Kraul Bat|Riding Bat|Shrike Bat|Vile Bat]=],
        [ [=[Bear]=] ] = [=[Ashenvale Bear|Bjarn|Black Bear|Black Bear Patriarch|Diseased Black Bear|Diseased Grizzly|Elder Ashenvale Bear|Elder Black Bear|Elder Gray Bear|Ferocious Grizzled Bear|Giant Ashenvale Bear|Giant Grizzled Bear|Gray Bear|Grimclaw|Grizzled Black Bear|Grizzled Thistle Bear|Ice Claw Bear|Mangeclaw|Ol' Sooty|Rabid Thistle Bear|Thistle Bear|Vicious Gray Bear|Young Black Bear|Young Forest Bear]=],
        [ [=[Bishop]=] ] = [=[Bishop DeLavey|Bishop Farthing]=],
        [ [=[Blackrock]=] ] = [=[Blackrock Champion|Blackrock Gladiator|Blackrock Grunt|Blackrock Hunter|Blackrock Outrunner|Blackrock Renegade|Blackrock Scout|Blackrock Sentry|Blackrock Shadowcaster|Blackrock Summoner|Blackrock Tracker]=],
        [ [=[Bloodsail]=] ] = [=[Bloodsail Deckhand|Bloodsail Elder Magus|Bloodsail Mage|Bloodsail Raider|Bloodsail Sea Dog|Bloodsail Swabby|Bloodsail Swashbuckler|Bloodsail Warlock]=],
        [ [=[Bloodscalp]=] ] = [=[Bloodscalp Axe Thrower|Bloodscalp Beastmaster|Bloodscalp Berserker|Bloodscalp Headhunter|Bloodscalp Hunter|Bloodscalp Mystic|Bloodscalp Scavenger|Bloodscalp Scout|Bloodscalp Shaman|Bloodscalp Warrior|Bloodscalp Witch Doctor]=],
        [ [=[Boar]=] ] = [=[Agam'ar|Agathelos the Raging|Battleboar|Bellygrub|Bristleback Battleboar|Corrupted Mottled Boar|Crag Boar|Dire Mottled Boar|Elder Crag Boar|Elder Mottled Boar|Elder Mountain Boar|Goretusk|Great Goretusk|Large Crag Boar|Longsnout|Mangy Mountain Boar|Mottled Boar|Mountain Boar|Porcine Entourage|Princess|Raging Agam'ar|Rockhide Boar|Rotting Agam'ar|Scarred Crag Boar|Small Crag Boar|Stonetusk Boar|Tamed Battleboar|Thistle Boar|Young Goretusk|Young Thistle Boar]=],
        [ [=[Bog Beast]=] ] = [=[Blackmoss the Fetid|Bogling|Cleansed Timberling|Decaying Horror|Elder Lake Creeper|Elder Lake Skulker|Elder Timberling|Fen Creeper|Fen Dweller|Fen Lord|Lake Creeper|Lake Skulker|Mire Lord|Oakenscowl|Rethiel the Greenwarden|Rotting Behemoth|Shadethicket Bark Ripper|Shadethicket Moss Eater|Shadethicket Oracle|Shadethicket Raincaller|Shadethicket Stone Mover|Shadethicket Wood Shaper|Sloth|Sludge|Swampwalker|Swampwalker Elder|Tangled Horror|The Husk|Timberling|Timberling Bark Ripper|Timberling Mire Beast|Timberling Trampler|Withervine Bark Ripper|Withervine Creeper|Withervine Mire Beast|Withervine Rager]=],
        [ [=[Bonepaw]=] ] = [=[Magram Bonepaw|Maraudine Bonepaw|Rabid Bonepaw|Starving Bonepaw]=],
        [ [=[Brave]=] ] = [=[Brave Cloudmane|Brave Darksky|Brave Dawneagle|Brave Greathoof|Brave Ironhorn|Brave Leaping Deer|Brave Lightninghorn|Brave Proudsnout|Brave Rainchaser|Brave Rockhorn|Brave Running Wolf|Brave Strongbash|Brave Swiftwind|Brave Wildrunner|Brave Windfeather]=],
        [ [=[Brother]=] ] = [=[Brother Kristoff|Brother Neals|Brother Nimetz]=],
        [ [=[Brute]=] ] = [=[Mosshide Brute|Redridge Brute|Riverpaw Brute|Rot Hide Brute|Shadowhide Brute]=],
        [ [=[Burning]=] ] = [=[Burning Blade Acolyte|Burning Blade Adept|Burning Blade Apprentice|Burning Blade Augur|Burning Blade Bruiser|Burning Blade Cultist|Burning Blade Fanatic|Burning Blade Felsworn|Burning Blade Invoker|Burning Blade Neophyte|Burning Blade Reaver|Burning Blade Shadowmage|Burning Blade Summoner|Burning Blade Thug]=],
        [ [=[Buzzard]=] ] = [=[Buzzard|Elder Mesa Buzzard|Giant Buzzard|Mesa Buzzard|Mountain Buzzard|Starving Buzzard|Young Mesa Buzzard]=],
        [ [=[Cannoneer]=] ] = [=[Cannoneer Smythe|Cannoneer Whessan]=],
        [ [=[Captain]=] ] = [=[Captain Fairmount|Captain Garran Vimes|Captain Greenskin|Captain Hecklebury Smotts|Captain Ironhill|Captain Keelhaul|Captain Melrache|Captain Nials|Captain Perrine|Captain Rugelfuss|Captain Stillwater|Captain Stoutfist|Captain Vachon]=],
        [ [=[Captured]=] ] = [=[Captured Farmer|Captured Mountaineer|Captured Scarlet Zealot]=],
        [ [=[Caretaker]=] ] = [=[Caretaker Alaric|Caretaker Caice|Caretaker Folsom|Caretaker Nevlin|Caretaker Smithers|Caretaker Weston]=],
        [ [=[Cat]=] ] = [=[Bhag'thera|Broken Tooth|Crag Stalker|Frostsaber Companion|Ghost Saber|Jaguero Stalker|King Bangalash|Korra|Mist|Moonstalker|Moonstalker Matriarch|Moonstalker Runt|Moonstalker Sire|Nightsaber Stalker|Ridge Huntress|Ridge Stalker|Ridge Stalker Patriarch|Shadowclaw|Sin'Dall|Swamp Jaguar|Twilight Runner]=],
        [ [=[Cenarion]=] ] = [=[Cenarion Botanist|Cenarion Caretaker|Cenarion Druid|Cenarion Protector]=],
        [ [=[Centaur]=] ] = [=[Barak Kodobane|Galak Centaur|Galak Marauder|Galak Mauler|Galak Outrunner|Galak Scout|Galak Stormer|Galak Windchaser|Galak Wrangler|Gelkis Earthcaller|Gelkis Marauder|Gelkis Mauler|Gelkis Outrunner|Gelkis Scout|Gelkis Stamper|Gelkis Windchaser|Hezrul Bloodmark|Kolkar Battle Lord|Kolkar Bloodcharger|Kolkar Centaur|Kolkar Destroyer|Kolkar Drudge|Kolkar Marauder|Kolkar Mauler|Kolkar Outrunner|Kolkar Pack Runner|Kolkar Scout|Kolkar Stormer|Kolkar Windchaser|Kolkar Wrangler|Magram Marauder|Magram Mauler|Magram Outrunner|Magram Pack Runner|Magram Scout|Magram Stormer|Magram Windchaser|Magram Wrangler|Maraudine Marauder|Maraudine Mauler|Maraudine Scout|Maraudine Stormer|Maraudine Windchaser|Maraudine Wrangler|Verog the Dervish]=],
        [ [=[Chef]=] ] = [=[Chef Breanna|Chef Grual|Chef Jessen]=],
        [ [=[Chief]=] ] = [=[Chief Engineer Hinderweir VII|Chief Hawkwind]=],
        [ [=[Chimaera]=] ] = [=[Fledgling Chimaera|Young Chimaera]=],
        [ [=[Clerk]=] ] = [=[Clerk Daltry|Clerk Horrace Whitesteed|Clerk Lendry]=],
        [ [=[Combat]=] ] = [=[Combat Master Criton|Combat Master Szigeti]=],
        [ [=[Commander]=] ] = [=[Commander Aggro'gosh|Commander Amaren|Commander Samaul]=],
        [ [=[Consort]=] ] = [=[Highperch Consort|Pridewing Consort]=],
        [ [=[Corporal]=] ] = [=[Corporal Kaleb|Corporal Keeshan|Corporal Sethman]=],
        [ [=[Cougar]=] ] = [=[Flatland Cougar|Flatland Prowler|Mountain Cougar|Needles Cougar]=],
        [ [=[Courser]=] ] = [=[Antlered Courser|Great Courser]=],
        [ [=[Coyote]=] ] = [=[Coyote|Crag Coyote|Elder Crag Coyote|Feral Crag Coyote|Rabid Crag Coyote]=],
        [ [=[Crab]=] ] = [=[Barbed Crustacean|Silithid Protector|Skittering Crustacean|Snapping Crustacean]=],
        [ [=[Crawler]=] ] = [=[Clattering Crawler|Corrupted Surf Crawler|Encrusted Surf Crawler|Encrusted Tide Crawler|Monstrous Crawler|Pygmy Surf Crawler|Pygmy Tide Crawler|Raging Reef Crawler|Reef Crawler|Sand Crawler|Sea Crawler|Shore Crawler|Silt Crawler|Southern Sand Crawler|Spined Crawler|Surf Crawler|Tide Crawler|Young Reef Crawler]=],
        [ [=[Creeper]=] ] = [=[Darkfang Creeper|Deepmoss Creeper|Elder Moss Creeper|Forest Moss Creeper|Giant Moss Creeper|Giant Plains Creeper|Mist Creeper|Plains Creeper]=],
        [ [=[Crocolisk]=] ] = [=[Corrupted Dreadmaw Crocolisk|Deadmire|Deviate Crocolisk|Dreadmaw Crocolisk|Drywallow Crocolisk|Drywallow Daggermaw|Drywallow Snapper|Drywallow Vicejaw|Elder Saltwater Crocolisk|Giant Wetlands Crocolisk|Large Loch Crocolisk|Loch Crocolisk|Mottled Drywallow Crocolisk|River Crocolisk|Saltwater Crocolisk|Sawtooth Crocolisk|Sawtooth Snapper|Sewer Beast|Snapjaw Crocolisk|Wetlands Crocolisk|Young Sawtooth Crocolisk|Young Wetlands Crocolisk]=],
        [ [=[Dabyrie]=] ] = [=[Dabyrie Laborer|Dabyrie Militia]=],
        [ [=[Dalaran]=] ] = [=[Dalaran Apprentice|Dalaran Brewmaster|Dalaran Conjuror|Dalaran Mage|Dalaran Miner|Dalaran Protector|Dalaran Shield Guard|Dalaran Spellscribe|Dalaran Summoner|Dalaran Theurgist|Dalaran Warder|Dalaran Watcher|Dalaran Wizard|Dalaran Worker]=],
        [ [=[Dark]=] ] = [=[Dark Iron Ambusher|Dark Iron Bombardier|Dark Iron Demolitionist|Dark Iron Dwarf|Dark Iron Insurgent|Dark Iron Raider|Dark Iron Saboteur|Dark Iron Sapper|Dark Iron Shadowcaster|Dark Iron Supplier|Dark Iron Tunneler|Dark Strand Cultist|Dark Strand Fanatic|Dark Strand Voidcaller]=],
        [ [=[Darkhound]=] ] = [=[Cursed Darkhound|Decrepit Darkhound|Ravenous Darkhound]=],
        [ [=[Deathguard]=] ] = [=[Deathguard Abraham|Deathguard Bartholomew|Deathguard Bartrand|Deathguard Burgess|Deathguard Cyrus|Deathguard Dillinger|Deathguard Gavin|Deathguard Humbert|Deathguard Lawrence|Deathguard Linnea|Deathguard Morris|Deathguard Mort|Deathguard Oliver|Deathguard Phillip|Deathguard Randolph|Deathguard Royann|Deathguard Saltain|Deathguard Samsa|Deathguard Simmer|Deathguard Terrence]=],
        [ [=[Deathstalker]=] ] = [=[Deathstalker Adamant|Deathstalker Erland|Deathstalker Faerleia|Deathstalker Lesh|Deathstalker Vincent]=],
        [ [=[Deer]=] ] = [=[Deer|Fawn]=],
        [ [=[Defias]=] ] = [=[Defias Ambusher|Defias Bandit|Defias Blackguard|Defias Captive|Defias Conjurer|Defias Convict|Defias Cutpurse|Defias Digger|Defias Enchanter|Defias Evoker|Defias Footpad|Defias Henchman|Defias Highwayman|Defias Inmate|Defias Insurgent|Defias Knuckleduster|Defias Looter|Defias Magician|Defias Messenger|Defias Miner|Defias Night Blade|Defias Night Runner|Defias Overseer|Defias Pathstalker|Defias Pillager|Defias Pirate|Defias Prisoner|Defias Renegade Mage|Defias Rioter|Defias Rogue Wizard|Defias Smuggler|Defias Squallshaper|Defias Strip Miner|Defias Taskmaster|Defias Thug|Defias Trapper|Defias Watchman|Defias Wizard|Defias Worker]=],
        [ [=[Deputy]=] ] = [=[Deputy Feldon|Deputy Rainer|Deputy Willem]=],
        [ [=[Dragon]=] ] = [=[Blink Dragon|Fey Dragon|Wily Fey Dragon]=],
        [ [=[Dragonmaw]=] ] = [=[Dragonmaw Battlemaster|Dragonmaw Bonewarder|Dragonmaw Centurion|Dragonmaw Grunt|Dragonmaw Raider|Dragonmaw Scout|Dragonmaw Shadowwarder|Dragonmaw Swamprunner]=],
        [ [=[Dragonspawn]=] ] = [=[Blue Dragonspawn|Elder Dragonkin|Firemane Ash Tail|Firemane Flamecaller|Firemane Scout|Red Dragonspawn|Scalebane Captain|Scalebane Lieutenant|Scalebane Royal Guard|Wyrmkin Dreamwalker|Wyrmkin Firebrand]=],
        [ [=[Drake]=] ] = [=[Blacklash|Brimgore|Hematus|Jade|Narillasanz|Scorched Guardian]=],
        [ [=[Druid)]=] ] = [=[Aquatic Form (Night Elf Druid)|Aquatic Form (Tauren Druid)|Bear Form (Night Elf Druid)|Bear Form (Tauren Druid)]=],
        [ [=[Dryad]=] ] = [=[Anilia|Daughter of Cenarius|Illiyana|Laughing Sister|Mirkfallon Dryad|Shael'dryn|Tarindrella|Therylune|Therysil]=],
        [ [=[Dun]=] ] = [=[Dun Garok Mountaineer|Dun Garok Priest|Dun Garok Rifleman]=],
        [ [=[Duskbat]=] ] = [=[Duskbat|Greater Duskbat|Mangy Duskbat|Vampiric Duskbat]=],
        [ [=[Earth Elemental]=] ] = [=[Elemental Slave|Enraged Stone Spirit|Fam'retor Guardian|Furious Stone Spirit|Gelkis Rumbler|Prismatic Exile|Rok'Alim the Pounder|Rumbler|Rumbling Exile|Stone Fury|Stone Rumbler|Thundering Boulderkin]=],
        [ [=[Elemental]=] ] = [=[Befouled Water Elemental|Earth Elemental|Enraged Rock Elemental|Greater Rock Elemental|Lesser Rock Elemental|Lesser Water Elemental|Rock Elemental|Water Elemental]=],
        [ [=[Ent]=] ] = [=[Darnassian Protector|Force of Nature|Treant]=],
        [ [=[Executor]=] ] = [=[Executor Arren|Executor Zygand]=],
        [ [=[Farmer]=] ] = [=[Farmer Furlbrow|Farmer Getz|Farmer Kalaba|Farmer Kent|Farmer Ray|Farmer Saldean|Farmer Solliden]=],
        [ [=[Felhound]=] ] = [=[Felhunter|Felslayer|Felstalker|Mana Eater]=],
        [ [=[Fire Elemental]=] ] = [=[Ambassador Infernus|Burning Destroyer|Burning Exile|Burning Ravager|Fire Elemental|Living Flame|Rogue Flame Spirit]=],
        [ [=[Fizzle]=] ] = [=[Fizzle Brassbolts|Fizzle Darkstorm]=],
        [ [=[Flesh Golem]=] ] = [=[Flesh Golem|Minion of Morganth|Putridius]=],
        [ [=[Foreman]=] ] = [=[Foreman Bonds|Foreman Cozzle|Foreman Jerris|Foreman Marcrid|Foreman Oslow]=],
        [ [=[Forsaken]=] ] = [=[Forsaken Assassin|Forsaken Bodyguard|Forsaken Courier|Forsaken Dark Stalker|Forsaken Herbalist|Forsaken Infiltrator|Forsaken Intruder|Forsaken Scout|Forsaken Seeker|Forsaken Thug]=],
        [ [=[Frenzy]=] ] = [=[Coastal Frenzy|Loch Frenzy|Reef Frenzy|Sharptooth Frenzy]=],
        [ [=[Frostmane]=] ] = [=[Frostmane Headhunter|Frostmane Hideskinner|Frostmane Novice|Frostmane Seer|Frostmane Shadowcaster|Frostmane Snowstrider|Frostmane Troll|Frostmane Troll Whelp]=],
        [ [=[Furbolg]=] ] = [=[Agal|Blackwood Pathfinder|Blackwood Shaman|Blackwood Totemic|Blackwood Ursa|Blackwood Warrior|Blackwood Windtalker|Bloodtooth Guard|Carnivous the Breaker|Dal Bloodclaw|Foulweald Den Watcher|Foulweald Pathfinder|Foulweald Shaman|Foulweald Totemic|Foulweald Ursa|Foulweald Warrior|Gnarlpine Ambusher|Gnarlpine Augur|Gnarlpine Avenger|Gnarlpine Defender|Gnarlpine Gardener|Gnarlpine Pathfinder|Gnarlpine Shaman|Gnarlpine Totemic|Gnarlpine Ursa|Gnarlpine Warrior|Greenpaw|Krolg|Ran Bloodtooth|Thistlefur Avenger|Thistlefur Den Watcher|Thistlefur Pathfinder|Thistlefur Shaman|Thistlefur Totemic|Thistlefur Ursa|Ursal the Mauler]=],
        [ [=[Ghost]=] ] = [=[Haunting Vision|Lillith Nefara|Lordaeron Citizen|Ravenclaw Apparition|Spirit of Old|Unfettered Spirit|Unseen|Writhing Highborne]=],
        [ [=[Ghoul]=] ] = [=[Bone Chewer|Brain Eater|Chucky "Ten Thumbs"|Fetid Corpse|Flesh Eater|Foreman Thistlenettle|Foulmane|Freezing Ghoul|Ghoul|Gregor Agamand|Insane Ghoul|Ivar the Foul|Jon-Jon the Crow|Karrel Grayves|Leprithus|Lord Malathrom|Maury "Club Foot" Wilkins|Plague Spreader|Ravenclaw Drudger|Ravenclaw Servant|Ravenclaw Slave|Rotted One|Rotting Ghoul|Searing Ghoul|Slavering Ghoul|Soulless Ghoul|Undead Dynamiter|Undead Excavator|Zanzil Hunter|Zanzil Zombie]=],
        [ [=[Giant]=] ] = [=[Anathemus|Dagun the Ravenous|Deepstrider Giant|Deepstrider Searcher|Fozruk|Gorlash|Mok'rash|Negolash|Thenan]=],
        [ [=[Giraffe]=] ] = [=[Barrens Giraffe|Wandering Barrens Giraffe]=],
        [ [=[Gnoll]=] ] = [=[Ardo Dirtpaw|Fedfennel|Grimtooth|Gruff Swiftbite|Hogger|Lieutenant Fangore|Maggot Eye|Mosshide Alpha|Mosshide Fenrunner|Mosshide Gnoll|Mosshide Mistweaver|Mosshide Mongrel|Mosshide Mystic|Mosshide Trapper|Mudsnout Gnoll|Mudsnout Shaman|Palemane Poacher|Palemane Skinner|Palemane Tanner|Rabid Shadowhide Gnoll|Raging Rot Hide|Redridge Alpha|Redridge Basher|Redridge Drudger|Redridge Mongrel|Redridge Poacher|Redridge Thrasher|Riverpaw Bandit|Riverpaw Gnoll|Riverpaw Herbalist|Riverpaw Miner|Riverpaw Mongrel|Riverpaw Outrunner|Riverpaw Overseer|Riverpaw Runt|Riverpaw Scout|Riverpaw Shaman|Riverpaw Taskmaster|Rohh the Silent|Rot Hide Bruiser|Rot Hide Gladerunner|Rot Hide Gnoll|Rot Hide Graverobber|Rot Hide Mongrel|Rot Hide Plague Weaver|Rot Hide Savage|Sergeant Brashclaw|Shadowhide Assassin|Shadowhide Darkweaver|Shadowhide Gnoll|Shadowhide Slayer|Shadowhide Warrior|Snarlmane|Southsea Brigand|Venture Co. Builder|Venture Co. Deforester|Venture Co. Drudger|Venture Co. Hireling|Venture Co. Laborer|Venture Co. Logger|Venture Co. Peon|Venture Co. Taskmaster|Venture Co. Worker|Yowler]=],
        [ [=[Gnome]=] ] = [=[Gnome Pit Boss|Gnome Pit Crewman]=],
        [ [=[Goblin]=] ] = [=[Goblin Craftsman|Goblin Engineer|Goblin Pit Boss|Goblin Pit Crewman|Goblin Shipbuilder|Goblin Woodcarver|XT:4|XT:9]=],
        [ [=[Golem]=] ] = [=[Cracked Golem|Harvest Golem|Obsidian Golem|Rusty Harvest Golem|Siege Golem|Stone Golem|War Golem]=],
        [ [=[Gorilla]=] ] = [=[Elder Mistvale Gorilla|Enraged Silverback Gorilla|Jungle Thunderer|King Mukla|Konda|Mistvale Gorilla|Mokk the Savage|Silverback Patriarch|Skymane Gorilla]=],
        [ [=[Grand]=] ] = [=[Grand Admiral Jes-Tereth|Grand Inquisitor Isillien]=],
        [ [=[Grell]=] ] = [=[Grell|Grellkin|Licillin|Vicious Grell|Vile Familiar|Wild Grell]=],
        [ [=[Gryphon]=] ] = [=[Granistad|Kurdros|Razorbeak Gryphon|Razorbeak Skylord|Riding Gryphon|Trained Razorbeak|Wild Gryphon]=],
        [ [=[Guard]=] ] = [=[Guard Adams|Guard Ashlock|Guard Berton|Guard Byron|Guard Clarke|Guard Edward|Guard Hiett|Guard Howe|Guard Jarad|Guard Kahil|Guard Lana|Guard Lasiter|Guard Narrisha|Guard Parker|Guard Pearce|Guard Tark|Guard Thomas]=],
        [ [=[Guardian]=] ] = [=[Minor Water Guardian|Summoned Guardian]=],
        [ [=[Hammerfall]=] ] = [=[Hammerfall Grunt|Hammerfall Guardian|Hammerfall Peon]=],
        [ [=[Harpy]=] ] = [=[Bloodfeather Fury|Bloodfeather Harpy|Bloodfeather Matriarch|Bloodfeather Rogue|Bloodfeather Sorceress|Bloodfeather Wind Witch|Bloodfury Ambusher|Bloodfury Harpy|Bloodfury Roguefeather|Bloodfury Slayer|Bloodfury Storm Witch|Bloodfury Windcaller|Dustwind Harpy|Dustwind Pillager|Dustwind Savage|Dustwind Storm Witch|Grenka Bloodscreech|Screeching Harpy|Screeching Roguefeather|Screeching Windcaller|Serena Bloodfeather|Windfury Harpy|Windfury Matriarch|Windfury Sorceress|Windfury Wind Witch|Witchwing Ambusher|Witchwing Harpy|Witchwing Roguefeather|Witchwing Slayer|Witchwing Windcaller]=],
        [ [=[Harvest Golem]=] ] = [=[Compact Harvest Reaper|Foe Reaper 4000|Harvest Reaper|Harvest Watcher|Remote-Controlled Golem|Servo]=],
        [ [=[High]=] ] = [=[High Executor Darthalia|High Executor Hadrec|High Inquisitor Whitemane|High Priest Thel'danis|High Protector Lorik|High Protector Tarsen]=],
        [ [=[High Elf]=] ] = [=[Braelyn Firehand|Caledra Dawnbreeze|Captain Thalo'thas Brightsun|Dark Strand Adept|Dark Strand Assassin|Dark Strand Enforcer|Dark Strand Excavator|Fiora Longears|Garek|Gilthares Firebough|Highvale Marksman|Highvale Outrunner|Highvale Ranger|Highvale Scout|Theramore Infiltrator|Vyrin Swiftwind]=],
        [ [=[Hillsbrad]=] ] = [=[Hillsbrad Apprentice Blacksmith|Hillsbrad Councilman|Hillsbrad Farmer|Hillsbrad Farmhand|Hillsbrad Footman|Hillsbrad Foreman|Hillsbrad Miner|Hillsbrad Peasant|Hillsbrad Sentry|Hillsbrad Tailor]=],
        [ [=[Horse]=] ] = [=[Fel Steed|Horse|Old Blanchy|Riding Horse (Brown)|Riding Horse (Chestnut)|Riding Horse (Palomino)|Riding Horse (Pinto)|Shadow Charger]=],
        [ [=[Hunter]=] ] = [=[Ley Hunter|Mage Hunter]=],
        [ [=[Hydra]=] ] = [=[Aku'mai|Gesharahan|Mystlash Flayer|Mystlash Hydra|Strashaz Hydra|Trigore the Lasher]=],
        [ [=[Hyena]=] ] = [=[Bonepaw Hyena|Galak Packhound|Hecklefang Hyena|Hecklefang Snarler|Hecklefang Stalker|Kolkar Packhound|Pesterhide Hyena|Pesterhide Snarler|Scarlet Tracking Hound|Steelsnap|Tamed Hyena]=],
        [ [=[Infernal]=] ] = [=[Infernal|Lesser Infernal]=],
        [ [=[Jailor]=] ] = [=[Jailor Borhuin|Jailor Eston|Jailor Marlgen]=],
        [ [=[Keeper]=] ] = [=[Cenarion Vindicator|Gatekeeper Kordurus|Keeper Albagorm|Keeper Bel'dugur|Keeper Bel'varil|Keeper Ordanus|Mirkfallon Keeper|Son of Cenarius]=],
        [ [=[Kobold]=] ] = [=[Drywhisker Digger|Drywhisker Kobold|Drywhisker Surveyor|Feeboz|Geomancer Flintdagger|Goldtooth|Gravelsnout Digger|Gravelsnout Forager|Gravelsnout Kobold|Gravelsnout Surveyor|Gravelsnout Vermin|Grizlak|Kobold Digger|Kobold Geomancer|Kobold Laborer|Kobold Miner|Kobold Tunneler|Kobold Vermin|Kobold Worker|Master Digger|Narg the Taskmaster|Ruklar the Trapper|Sleeby|Tunnel Rat Digger|Tunnel Rat Forager|Tunnel Rat Geomancer|Tunnel Rat Kobold|Tunnel Rat Scout|Tunnel Rat Surveyor|Tunnel Rat Vermin|Windshear Digger|Windshear Geomancer|Windshear Overlord|Windshear Stonecutter|Windshear Tunnel Rat|Windshear Vermin|Znort]=],
        [ [=[Kodo]=] ] = [=[Aged Kodo|Ancient Kodo|Arra'chea|Barrens Kodo|Dying Kodo|Greater Barrens Kodo|Kodo Bull|Kodo Calf|Kodo Matriarch|Lakota'mani|Lost Barrens Kodo|Wooly Kodo]=],
        [ [=[Kul]=] ] = [=[Kul Tiras Marine|Kul Tiras Sailor]=],
        [ [=[Kurzen]=] ] = [=[Kurzen Commando|Kurzen Elite|Kurzen Headshrinker|Kurzen Jungle Fighter|Kurzen Medicine Man|Kurzen Shadow Hunter|Kurzen Subchief|Kurzen Witch Doctor|Kurzen Wrangler]=],
        [ [=[Leopard]=] ] = [=[Juvenile Snow Leopard|Snow Leopard]=],
        [ [=[Lieutenant]=] ] = [=[Lieutenant Benedict|Lieutenant Caldwell|Lieutenant Doren|Lieutenant Farren Orinelle|Lieutenant Valorcall]=],
        [ [=[Lion]=] ] = [=[Echeyakee|Feral Mountain Lion|Hulking Mountain Lion|Mountain Lion|Savannah Highmane|Savannah Huntress|Savannah Matriarch|Savannah Patriarch|Savannah Prowler|Starving Mountain Lion]=],
        [ [=[Lizard]=] ] = [=[Elder Thunder Lizard|Raging Thunder Lizard|Thunder Lizard]=],
        [ [=[Lobstrok]=] ] = [=[Makrura Clacker|Makrura Elder|Makrura Shellhide|Muckshell Clacker|Muckshell Pincer|Muckshell Razorclaw|Muckshell Scrabbler|Murkshallow Softshell]=],
        [ [=[Lord]=] ] = [=[Lord Aliden Perenolde|Lord Gregor Lescovar|Lord Maldazzar]=],
        [ [=[Lost One]=] ] = [=[Lost One Chieftain|Lost One Cook|Lost One Fisherman|Lost One Hunter|Lost One Muckdweller|Lost One Mudlurker|Lost One Riftseeker|Lost One Seer|Magtoor]=],
        [ [=[Lurker]=] ] = [=[Carrion Lurker|Cliff Lurker|Darkfang Lurker|Forest Lurker|Webwood Lurker|Wildthorn Lurker|Wood Lurker]=],
        [ [=[Magistrate]=] ] = [=[Magistrate Bluntnose|Magistrate Burnside|Magistrate Henry Maleb|Magistrate Sevren|Magistrate Solomon]=],
        [ [=[Marshal]=] ] = [=[Marshal Dughan|Marshal Haggard|Marshal Marris|Marshal McBride|Marshal Redpath]=],
        [ [=[Master]=] ] = [=[Master Gadrin|Master Vornal]=],
        [ [=[Menethil]=] ] = [=[Menethil Guard|Menethil Sentry]=],
        [ [=[Miner]=] ] = [=[Miner Grothor|Miner Grumnal|Miner Hackett|Miner Johnson]=],
        [ [=[Morgan]=] ] = [=[Morgan Pestle|Morgan Stern|Morgan the Collector]=],
        [ [=[Mountaineer]=] ] = [=[Mountaineer Angst|Mountaineer Barleybrew|Mountaineer Barn|Mountaineer Bludd|Mountaineer Brokk|Mountaineer Cobbleflint|Mountaineer Cragg|Mountaineer Dalk|Mountaineer Dokkin|Mountaineer Droken|Mountaineer Fazgard|Mountaineer Flint|Mountaineer Ganin|Mountaineer Gravelgaw|Mountaineer Grugelm|Mountaineer Gwarth|Mountaineer Haggil|Mountaineer Haggis|Mountaineer Hammerfall|Mountaineer Harn|Mountaineer Janha|Mountaineer Kadrell|Mountaineer Kalmir|Mountaineer Kamdar|Mountaineer Langarr|Mountaineer Luxst|Mountaineer Modax|Mountaineer Morlic|Mountaineer Morran|Mountaineer Naarh|Mountaineer Ozmok|Mountaineer Pebblebitty|Mountaineer Rharen|Mountaineer Rockgar|Mountaineer Roghan|Mountaineer Stenn|Mountaineer Stormpike|Mountaineer Swarth|Mountaineer Thalos|Mountaineer Thar|Mountaineer Tyraw|Mountaineer Uthan|Mountaineer Veek|Mountaineer Wallbang|Mountaineer Wuar|Mountaineer Yuttha|Mountaineer Zaren|Mountaineer Zwarn]=],
        [ [=[Murloc]=] ] = [=[Blindlight Muckdweller|Blindlight Murloc|Blindlight Oracle|Bluegill Forager|Bluegill Muckdweller|Bluegill Murloc|Bluegill Oracle|Bluegill Puddlejumper|Bluegill Raider|Bluegill Warrior|Brack|Deeb|Gobbler|Greymist Coastrunner|Greymist Hunter|Greymist Netter|Greymist Oracle|Greymist Raider|Greymist Seer|Greymist Tidehunter|Greymist Warrior|Marsh Flesheater|Marsh Inkspewer|Marsh Murloc|Marsh Oracle|Mirefin Coastrunner|Mirefin Muckdweller|Mirefin Murloc|Mirefin Oracle|Mirefin Puddlejumper|Mirefin Warrior|Muad|Murkgill Forager|Murkgill Hunter|Murkgill Lord|Murkgill Oracle|Murkgill Warrior|Murloc|Murloc Coastrunner|Murloc Flesheater|Murloc Forager|Murloc Hunter|Murloc Lurker|Murloc Minor Oracle|Murloc Minor Tidecaller|Murloc Netter|Murloc Nightcrawler|Murloc Oracle|Murloc Raider|Murloc Scout|Murloc Shorestriker|Murloc Streamrunner|Murloc Tidecaller|Murloc Tidehunter|Murloc Warrior|Mutanus the Devourer|Old Murk-Eye|Saltscale Forager|Saltscale Hunter|Saltscale Oracle|Saltscale Tide Lord|Saltscale Warrior|Saltspittle Muckdweller|Saltspittle Oracle|Saltspittle Puddlejumper|Saltspittle Warrior|Slark|Swamp Talker|Torn Fin Coastrunner|Torn Fin Muckdweller|Torn Fin Oracle|Torn Fin Tidehunter|Vile Fin Lakestalker|Vile Fin Minor Oracle|Vile Fin Muckdweller|Vile Fin Oracle|Vile Fin Puddlejumper|Vile Fin Shorecreeper|Vile Fin Shredder|Vile Fin Tidecaller|Vile Fin Tidehunter]=],
        [ [=[Myrmidon]=] ] = [=[Blackfathom Myrmidon|Slitherblade Myrmidon|Stormscale Myrmidon|Strashaz Myrmidon|Wrathtail Myrmidon]=],
        [ [=[Mystic]=] ] = [=[Redridge Mystic|Riverpaw Mystic|Rot Hide Mystic]=],
        [ [=[Naga]=] ] = [=[Blackfathom Oracle|Blackfathom Sea Witch|Blackfathom Tide Priestess|Daggerspine Marauder|Daggerspine Raider|Daggerspine Screamer|Daggerspine Shorehunter|Daggerspine Shorestalker|Daggerspine Siren|Lady Sarevess|Lord Sakrasis|Naga Explorer|Prince Nazjak|Ruuzel|Slitherblade Naga|Slitherblade Oracle|Slitherblade Razortail|Slitherblade Sea Witch|Slitherblade Tidehunter|Slitherblade Warrior|Stormscale Siren|Stormscale Warrior|Stormscale Wave Rider|Strashaz Serpent Guard|Strashaz Siren|Strashaz Warrior|Wrathtail Priestess|Wrathtail Razortail|Wrathtail Sea Witch|Wrathtail Wave Rider|Zanzil Naga]=],
        [ [=[Nightmare]=] ] = [=[Illusionary Nightmare|Riding Horse (Felsteed)]=],
        [ [=[Nightsaber]=] ] = [=[Elder Nightsaber|Feral Nightsaber|Mangy Nightsaber|Nightsaber|Young Nightsaber]=],
        [ [=[Novice]=] ] = [=[Novice Elreth|Novice Thaivand]=],
        [ [=[Ogre]=] ] = [=[Boss Tho'grun|Boulderfist Brute|Boulderfist Enforcer|Boulderfist Lord|Boulderfist Magus|Boulderfist Mauler|Boulderfist Ogre|Boulderfist Shaman|Chok'sul|Crushridge Brute|Crushridge Enforcer|Crushridge Mage|Crushridge Mauler|Crushridge Ogre|Crushridge Plunderer|Crushridge Warmonger|Do'gol|Draz'Zilb|Dustbelcher Brute|Dustbelcher Lord|Dustbelcher Mauler|Dustbelcher Mystic|Dustbelcher Ogre|Dustbelcher Ogre Mage|Dustbelcher Shaman|Dustbelcher Warrior|Dustbelcher Wyrmhunter|Foulbelly|Glommus|Grel'borg the Miser|Hamhock|Kor'gresh Coldrage|Kovork|Lo'Grosh|Mai'Zoth|Mo'grosh Brute|Mo'grosh Enforcer|Mo'grosh Mystic|Mo'grosh Ogre|Mo'grosh Shaman|Molok the Crusher|Mosh'Ogg Brute|Mosh'Ogg Butcher|Mosh'Ogg Lord|Mosh'Ogg Mauler|Mosh'Ogg Shaman|Mosh'Ogg Spellcrafter|Mosh'Ogg Warmonger|Mosh'Ogg Witch Doctor|Muckrake|Mudcrush Durtfeet|Mug'thol|Ogron|Or'Kalar|Overlord Mok'Morokk|Ruul Onestone|Splinter Fist Enslaver|Splinter Fist Fire Weaver|Splinter Fist Firemonger|Splinter Fist Ogre|Splinter Fist Taskmaster|Splinter Fist Warrior|Targ|Tharg|Venture Co. Enforcer|Zzarc' Vul]=],
        [ [=[Ol']=] ] = [=[Ol' Beasley|Ol' Emma]=],
        [ [=[Ooze]=] ] = [=[Acidic Swamp Ooze|Black Ooze|Bubbling Swamp Ooze|Corrosive Swamp Ooze|Crimson Ooze|Devouring Ooze|Emerald Ooze|Jade Ooze|Monstrous Ooze|Swamp Ooze]=],
        [ [=[Owl]=] ] = [=[Strigid Hunter|Strigid Owl|Strigid Screecher]=],
        [ [=[Owlbeast]=] ] = [=[Primitive Owlbeast|Savage Owlbeast|Vicious Owlbeast]=],
        [ [=[Panther]=] ] = [=[Elder Shadowmaw Panther|Kurzen War Panther|Panther|Shadow Panther|Shadowmaw Panther|Skullsplitter Panther|Young Panther]=],
        [ [=[Patriarch]=] ] = [=[Highperch Patriarch|Pridewing Patriarch]=],
        [ [=[Pilot]=] ] = [=[Pilot Bellowfiz|Pilot Hammerfoot|Pilot Stonegear|Pilot Wizzlecrank]=],
        [ [=[Plainstrider]=] ] = [=[Adult Plainstrider|Elder Plainstrider|Fleeting Plainstrider|Greater Plainstrider|Ornery Plainstrider|Plainstrider]=],
        [ [=[Prairie Dog]=] ] = [=[Prairie Dog|Snufflenose Gopher]=],
        [ [=[Private]=] ] = [=[Private Hallan|Private Hendel|Private Thorsen]=],
        [ [=[Privateer]=] ] = [=[Privateer Bloads|Privateer Groy]=],
        [ [=[Prospector]=] ] = [=[Prospector Ironband|Prospector Stormpike]=],
        [ [=[Pyrewood]=] ] = [=[Pyrewood Armorer|Pyrewood Elder|Pyrewood Leatherworker|Pyrewood Sentry|Pyrewood Tailor|Pyrewood Watcher]=],
        [ [=[Quilboar]=] ] = [=["Squealer" Thornmantle|Bristleback Geomancer|Bristleback Hunter|Bristleback Interloper|Bristleback Quilboar|Bristleback Shaman|Bristleback Thornweaver|Bristleback Water Seeker|Death's Head Acolyte|Death's Head Adept|Death's Head Priest|Death's Head Sage|Death's Head Seer|Death's Head Ward Keeper|Earthcaller Halmgar|Elder Mystic Razorsnout|Kreenig Snarlsnout|Kuz|Lok Orcbane|Mangletooth|Nak|Overlord Ramtusk|Quilguard Champion|Razorfen Beast Trainer|Razorfen Beastmaster|Razorfen Defender|Razorfen Dustweaver|Razorfen Earthbreaker|Razorfen Geomancer|Razorfen Groundshaker|Razorfen Handler|Razorfen Quilguard|Razorfen Spearhide|Razorfen Totemic|Razorfen Warden|Razorfen Warrior|Razormane Battleguard|Razormane Defender|Razormane Dustrunner|Razormane Geomancer|Razormane Hunter|Razormane Mystic|Razormane Pathfinder|Razormane Quilboar|Razormane Scout|Razormane Seer|Razormane Stalker|Razormane Thornweaver|Razormane Warfrenzy|Razormane Water Seeker|Ward Guardian]=],
        [ [=[Ram]=] ] = [=[Ram|Riding Ram (Black)|Riding Ram (Blue)|Riding Ram (Brown)|Riding Ram (Gray)|Riding Ram (White)]=],
        [ [=[Raptor]=] ] = [=[Bloodfen Lashtail|Bloodfen Raptor|Bloodfen Razormaw|Bloodfen Screecher|Bloodfen Scytheclaw|Bloodtalon Scythemaw|Bloodtalon Taillasher|Corrupted Bloodtalon Scythemaw|Deviate Creeper|Deviate Guardian|Deviate Ravager|Deviate Slayer|Deviate Stalker|Elder Razormaw|Highland Fleshstalker|Highland Lashtail|Highland Raptor|Highland Razormaw|Highland Scytheclaw|Highland Strider|Highland Thrasher|Ishamuhale|Jungle Stalker|Lashtail Raptor|Mottled Raptor|Mottled Razormaw|Mottled Screecher|Mottled Scytheclaw|Razormaw Matriarch|Sarltooth|Stranglethorn Raptor|Sunscale Lashtail|Sunscale Screecher|Sunscale Scytheclaw|Tethis|Young Jungle Stalker|Young Lashtail Raptor|Young Stranglethorn Raptor]=],
        [ [=[Sara]=] ] = [=[Sara Balloo|Sara Pierce|Sara Timberlain]=],
        [ [=[Satyr]=] ] = [=[Aligar the Tormentor|Balizar the Umbrage|Bleakheart Hellcaller|Bleakheart Satyr|Bleakheart Shadowstalker|Bleakheart Trickster|Caedakar the Vicious|Delmanis the Hated|Deth'ryll Satyr|Fallenroot Hellcaller|Fallenroot Rogue|Fallenroot Satyr|Fallenroot Shadowstalker|Felmusk Felsworn|Felmusk Rogue|Felmusk Satyr|Felmusk Shadowstalker|Geltharis|Hatefury Betrayer|Hatefury Felsworn|Hatefury Hellcaller|Hatefury Rogue|Hatefury Shadowstalker|Hatefury Trickster|Lord Melenas|Xavian Betrayer|Xavian Felsworn|Xavian Hellcaller|Xavian Rogue|Zenn Foulhoof]=],
        [ [=[Scalebane]=] ] = [=[Firemane Scalebane|Green Scalebane|Red Scalebane]=],
        [ [=[Scarlet]=] ] = [=[Scarlet Abbot|Scarlet Adept|Scarlet Augur|Scarlet Avenger|Scarlet Beastmaster|Scarlet Bodyguard|Scarlet Cavalier|Scarlet Centurion|Scarlet Champion|Scarlet Chaplain|Scarlet Commander Mograine|Scarlet Conjuror|Scarlet Convert|Scarlet Defender|Scarlet Disciple|Scarlet Diviner|Scarlet Evoker|Scarlet Executioner|Scarlet Friar|Scarlet Gallant|Scarlet Guardsman|Scarlet High Clerist|Scarlet Hunter|Scarlet Initiate|Scarlet Interrogator|Scarlet Invoker|Scarlet Judge|Scarlet Knight|Scarlet Lumberjack|Scarlet Mage|Scarlet Magician|Scarlet Magus|Scarlet Missionary|Scarlet Monk|Scarlet Myrmidon|Scarlet Neophyte|Scarlet Paladin|Scarlet Preserver|Scarlet Protector|Scarlet Scout|Scarlet Scryer|Scarlet Sentinel|Scarlet Sentry|Scarlet Smith|Scarlet Soldier|Scarlet Sorcerer|Scarlet Spellbinder|Scarlet Torturer|Scarlet Vanguard|Scarlet Warrior|Scarlet Wizard|Scarlet Worker|Scarlet Zealot]=],
        [ [=[Scorpid]=] ] = [=[Armored Scorpid|Clattering Scorpid|Corrupted Scorpid|Sarkoth|Scorpashi Lasher|Scorpashi Snapper|Scorpashi Venomlash|Scorpid Reaver|Scorpid Terror|Scorpid Worker|Silithid Creeper|Silithid Swarmer|Venomtail Scorpid]=],
        [ [=[Seer]=] ] = [=[Seer Graytongue|Seer Wiserunner]=],
        [ [=[Senator]=] ] = [=[Senator Barin Redstone|Senator Mehr Stonehallow]=],
        [ [=[Sentinel]=] ] = [=[Sentinel Arynia Cloudsbreak|Sentinel Elissa Starbreeze|Sentinel Glynda Nal'Shea|Sentinel Kyra Starsong|Sentinel Melyria Frostshadow|Sentinel Selarin|Sentinel Shayla Nightbreeze|Sentinel Thenysil|Sentinel Tysha Moonblade|Sentinel Velene Starstrike]=],
        [ [=[Sentry]=] ] = [=[Sentry Point Captain|Sentry Point Guard]=],
        [ [=[Sergeant]=] ] = [=[Sergeant Malthus|Sergeant Yohwa]=],
        [ [=[Serpent]=] ] = [=[Cloud Serpent|Dalaran Serpent|Deviate Adder|Elder Cloud Serpent|Venomous Cloud Serpent]=],
        [ [=[Shadow]=] ] = [=[Shadow Priest Allister|Shadow Priest Sarvis]=],
        [ [=[Shadowforge]=] ] = [=[Shadowforge Archaeologist|Shadowforge Chanter|Shadowforge Commander|Shadowforge Darkcaster|Shadowforge Darkweaver|Shadowforge Digger|Shadowforge Relic Hunter|Shadowforge Ruffian|Shadowforge Surveyor|Shadowforge Tunneler|Shadowforge Warrior]=],
        [ [=[Shredder]=] ] = [=[Venture Co. Shredder|Wizzlecrank's Shredder]=],
        [ [=[Silithid]=] ] = [=[Silithid Harvester|Silithid Hive Drone|Silithid Invader|Silithid Ravager|Silithid Searcher|Silithid Swarm]=],
        [ [=[Skeleton]=] ] = [=[Bloodmage Thalnos|Captain Dargol|Commander Felstrom|Cracked Skull Soldier|Darkeye Bonecaster|Devlin Agamand|Eliza's Guard|Hand of Ravenclaw|Mor'Ladim|Puppet of Helcular|Rattlecage Skeleton|Rattlecage Soldier|Ravenclaw Champion|Ravenclaw Guardian|Ravenclaw Raider|Ravenclaw Regent|Skeletal Acolyte|Skeletal Executioner|Skeletal Fiend|Skeletal Fiend (Enraged Form)|Skeletal Flayer|Skeletal Healer|Skeletal Horror|Skeletal Mage|Skeletal Miner|Skeletal Raider|Skeletal Sorcerer|Skeletal Terror|Skeletal Warder|Skeletal Warlord|Skeletal Warrior|Stephen Bhartec]=],
        [ [=[Skullsplitter]=] ] = [=[Skullsplitter Axe Thrower|Skullsplitter Beastmaster|Skullsplitter Berserker|Skullsplitter Headhunter|Skullsplitter Hunter|Skullsplitter Mystic|Skullsplitter Scout|Skullsplitter Spiritchaser|Skullsplitter Warrior|Skullsplitter Witch Doctor]=],
        [ [=[Slime]=] ] = [=[Black Slime|Blood of Agamaggan|Corrosive Sap Beast|Devouring Ectoplasm|Evolving Ectoplasm|Green Sludge|Jade Sludge|Rotting Slime|Sap Beast|Sludge Beast|Vile Slime]=],
        [ [=[Snake]=] ] = [=[Adder|Moccasin|Serpentbloom Snake|Snake]=],
        [ [=[Snapclaw]=] ] = [=[Makrura Snapclaw|Muckshell Snapclaw|Murkshallow Snapclaw]=],
        [ [=[Snapjaw]=] ] = [=[Aku'mai Snapjaw|Mudrock Snapjaw|Oasis Snapjaw|Saltwater Snapjaw|Snapjaw]=],
        [ [=[Sorceress]=] ] = [=[Daggerspine Sorceress|Slitherblade Sorceress|Stormscale Sorceress|Strashaz Sorceress|Wrathtail Sorceress]=],
        [ [=[Southsea]=] ] = [=[Southsea Cannoneer|Southsea Cutthroat|Southsea Privateer]=],
        [ [=[Southshore]=] ] = [=[Southshore Crier|Southshore Guard]=],
        [ [=[Spider]=] ] = [=[Black Widow Hatchling|Carrion Recluse|Cave Stalker|Chatter|Darkfang Spider|Darkfang Venomspitter|Darkmist Lurker|Darkmist Recluse|Darkmist Silkspinner|Darkmist Spider|Darkmist Widow|Deathstrike Tarantula|Deepmoss Hatchling|Deepmoss Matriarch|Deepmoss Venomspitter|Deepmoss Webspinner|Forest Spider|Giant Darkfang Spider|Giant Webwood Spider|Githyiss the Vile|Greater Tarantula|Green Recluse|Leech Stalker|Leech Widow|Mine Spider|Moss Stalker|Mother Fang|Naraxis|Night Web Matriarch|Night Web Spider|Plague Lurker|Pygmy Venom Web Spider|Sorrow Spinner|Tarantula|Venom Mist Lurker|Venom Web Spider|Vicious Night Web Spider|Webwood Silkspinner|Webwood Spider|Webwood Venomfang|Wildthorn Stalker|Wildthorn Venomspitter|Witherbark Broodguard|Young Night Web Spider]=],
        [ [=[Spirit]=] ] = [=[Forlorn Spirit|Haunting Spirit|Tormented Spirit]=],
        [ [=[Sprite]=] ] = [=[Dark Sprite|Rascal Sprite|Shadow Sprite|Vile Sprite]=],
        [ [=[Stag]=] ] = [=[Elder Shadowhorn Stag|Shadowhorn Stag|Wild Buck]=],
        [ [=[Stallion)]=] ] = [=[Riding Horse (Black Stallion)|Riding Horse (White Stallion)]=],
        [ [=[Stonard]=] ] = [=[Stonard Cartographer|Stonard Explorer|Stonard Grunt|Stonard Hunter|Stonard Orc|Stonard Scout|Stonard Shaman|Stonard Wayfinder]=],
        [ [=[Stone Golem]=] ] = [=[Brutus|Stone Behemoth|Stone Keeper|Stone Steward]=],
        [ [=[Stormwind]=] ] = [=[Stormwind City Guard|Stormwind City Patroller|Stormwind Guard|Stormwind Royal Guard]=],
        [ [=[Stromgarde]=] ] = [=[Stromgarde Cavalryman|Stromgarde Defender|Stromgarde Troll Hunter|Stromgarde Vindicator]=],
        [ [=[Supervisor]=] ] = [=[Supervisor Fizsprocket|Supervisor Lugwizzle]=],
        [ [=[Syndicate]=] ] = [=[Syndicate Assassin|Syndicate Conjuror|Syndicate Enforcer|Syndicate Footpad|Syndicate Highwayman|Syndicate Magus|Syndicate Mercenary|Syndicate Pathstalker|Syndicate Prowler|Syndicate Rogue|Syndicate Saboteur|Syndicate Sentry|Syndicate Shadow Mage|Syndicate Spy|Syndicate Thief|Syndicate Watchman|Syndicate Wizard]=],
        [ [=[Tallstrider]=] ] = [=[Foreststrider|Foreststrider Fledgling|Giant Foreststrider|Mazzranache|Strider Clutchmother]=],
        [ [=[Theramore]=] ] = [=[Theramore Deserter|Theramore Guard|Theramore Lieutenant|Theramore Marine|Theramore Practicing Guard|Theramore Preserver|Theramore Skirmisher]=],
        [ [=[Thomas]=] ] = [=[Thomas Arlento|Thomas Booker]=],
        [ [=[Threshadon]=] ] = [=[Deep Pool Threshfin|Deep Sea Threshadon|Deviate Lurker|Isha Awak|Old Serra'kis|Young Threshadon]=],
        [ [=[Thresher]=] ] = [=[Darkshore Thresher|Elder Darkshore Thresher|Elder Murk Thresher|Murk Thresher|Young Murk Thresher]=],
        [ [=[Thunder Lizard]=] ] = [=[Cliff Stormer|Lightning Hide|Owatanka|Raging Cliff Stormer|Skum|Stormhide|Stormsnout|Thunderhead]=],
        [ [=[Tiger]=] ] = [=[Bloodscalp Tiger|Durotar Tiger|Elder Stranglethorn Tiger|Kurzen War Tiger|Stranglethorn Tiger|Stranglethorn Tigress|Young Stranglethorn Tiger]=],
        [ [=[Tirisfal]=] ] = [=[Tirisfal Farmer|Tirisfal Farmhand]=],
        [ [=[Troglodyte]=] ] = [=[Berserk Trogg|Brawler|Burly Rockjaw Trogg|Gnasher|Gravelflint Bonesnapper|Gravelflint Geomancer|Gravelflint Scout|Grawmug|Hammerspine|Murdaloc|Rockjaw Ambusher|Rockjaw Backbreaker|Rockjaw Bonesnapper|Rockjaw Raider|Rockjaw Skullthumper|Rockjaw Trogg|Stonesplinter Bonesnapper|Stonesplinter Digger|Stonesplinter Geomancer|Stonesplinter Scout|Stonesplinter Seer|Stonesplinter Shaman|Stonesplinter Skullthumper|Stonesplinter Trogg|Stonevault Bonesnapper|Stonevault Brawler|Stonevault Cave Hunter|Stonevault Cave Lurker|Stonevault Geomancer|Stonevault Oracle|Stonevault Rockchewer|Stonevault Seer|Stonevault Shaman]=],
        [ [=[Troll]=] ] = [=[Zanzil Witch Doctor|Zanzil the Outcast]=],
        [ [=[Turtle]=] ] = [=[Aku'mai Fisher|Ghamoo-ra|Kresh|Mudrock Borer|Mudrock Burrower|Mudrock Spikeshell|Mudrock Tortoise|Sparkleshell Borer|Sparkleshell Snapper|Sparkleshell Tortoise]=],
        [ [=[Twilight]=] ] = [=[Twilight Acolyte|Twilight Aquamancer|Twilight Disciple|Twilight Elementalist|Twilight Lord Kelris|Twilight Loreseeker|Twilight Reaver|Twilight Shadowmage|Twilight Thug]=],
        [ [=[Venture]=] ] = [=[Venture Co. Engineer|Venture Co. Foreman|Venture Co. Geologist|Venture Co. Lumberjack|Venture Co. Machine Smith|Venture Co. Mechanic|Venture Co. Mercenary|Venture Co. Miner|Venture Co. Operator|Venture Co. Overseer|Venture Co. Strip Miner|Venture Co. Supervisor|Venture Co. Surveyor|Venture Co. Tinkerer|Venture Co. Workboss]=],
        [ [=[Vilebranch]=] ] = [=[Vilebranch Aman'zasi Guard|Vilebranch Axe Thrower|Vilebranch Berserker|Vilebranch Blood Drinker|Vilebranch Headhunter|Vilebranch Hideskinner|Vilebranch Scalper|Vilebranch Shadow Hunter|Vilebranch Shadowcaster|Vilebranch Soothsayer|Vilebranch Soul Eater|Vilebranch Warrior|Vilebranch Witch Doctor]=],
        [ [=[Vulture]=] ] = [=[Carrion Horror|Carrion Vulture|Dire Condor|Dread Flyer|Dread Ripper|Dread Swoop|Fleshripper|Freed Druid of the Talon|Greater Fleshripper|Salt Flats Scavenger|Salt Flats Vulture|Swoop|Taloned Swoop|Vultros|Wiry Swoop|Young Fleshripper|Zaricotl]=],
        [ [=[Warden]=] ] = [=[Warden Belamoore|Warden Thelwater]=],
        [ [=[Water Elemental]=] ] = [=[Aku'mai Servant|Cresting Exile|Vengeful Surge]=],
        [ [=[Wendigo]=] ] = [=[Edan the Howler|Frostmaw|Old Icebeard|Skhowl|Vagash|Wendigo|Young Wendigo]=],
        [ [=[Wharfmaster]=] ] = [=[Wharfmaster Dizzywig|Wharfmaster Lozgil]=],
        [ [=[Whelp]=] ] = [=[Adolescent Whelp|Black Dragon Whelp|Crimson Whelp|Dreaming Whelp|Flamesnorting Whelp|Lost Whelp|Mechanical Dragonling|Red Whelp|Scalding Whelp|Searing Hatchling|Searing Whelp|Singe]=],
        [ [=[Wind Serpent]=] ] = [=[Deviate Coiler|Deviate Dreadfang|Deviate Stinglash|Greater Thunderhawk|Noxious Flayer|Noxious Reaver|Noxious Shredder|Serpent Messenger|Thunderhawk Cloudscraper|Thunderhawk Hatchling|Washte Pawne]=],
        [ [=[Witch]=] ] = [=[Witch Doctor Jin'Zil|Witch Doctor Unbagwa]=],
        [ [=[Witherbark]=] ] = [=[Witherbark Axe Thrower|Witherbark Berserker|Witherbark Caller|Witherbark Headhunter|Witherbark Hideskinner|Witherbark Sadist|Witherbark Scalper|Witherbark Shadow Hunter|Witherbark Shadowcaster|Witherbark Troll|Witherbark Venomblood|Witherbark Witch Doctor|Witherbark Zealot]=],
        [ [=[Wolf]=] ] = [=[Barnabus|Black Ravager|Black Ravager Mastiff|Bleak Worg|Coyote Packleader|Diseased Wolf|Enraged Stanley|Fenrus the Devourer|Feral Spirit|Ghost Howl|Ghostpaw Alpha|Ghostpaw Howler|Ghostpaw Runner|Gray Forest Wolf|Greater Feral Spirit|Lupine Delusion|Lupine Horror|Lupos|Mangy Silvermane|Mangy Wolf|Prairie Stalker|Prairie Wolf|Prairie Wolf Alpha|Prowler|Rabid Dire Wolf|Ragged Scavenger|Ragged Timber Wolf|Ragged Young Wolf|Razormane Wolf|Riding Wolf (Black)|Riding Wolf (Brown)|Riding Wolf (DarkBrown)|Riding Wolf (DarkGray)|Riding Wolf (Gray)|Riding Wolf (Red)|Riding Wolf (Winter)|Silvermane Howler|Silvermane Stalker|Silvermane Wolf|Snow Tracker Wolf|Spirit Wolf|Spot|Stanley|Starving Dire Wolf|Starving Winter Wolf|The Plains Vision|Timber|Timber Wolf|Vilebranch Raiding Wolf|Vilebranch Wolf Pup|Winter Wolf|Young Black Ravager|Young Scavenger|Young Wolf]=],
        [ [=[Worg]=] ] = [=[Bloodsnout Worg|Mottled Worg|Slavering Worg|Wolfguard Worg|Worg]=],
        [ [=[Worgen]=] ] = [=[Apothecary Berard|Fenros|Grimson the Pale|Moonrage Armorer|Moonrage Bloodhowler|Moonrage Darkrunner|Moonrage Darksoul|Moonrage Elder|Moonrage Glutton|Moonrage Leatherworker|Moonrage Sentry|Moonrage Tailor|Moonrage Watcher|Moonrage Whitescalp|Nefaru|Nightbane Dark Runner|Nightbane Shadow Weaver|Nightbane Tainted One|Nightbane Vile Fang|Nightbane Worgen|Odo the Blindwatcher|Razorclaw the Butcher|Shadowfang Darksoul|Shadowfang Glutton|Shadowfang Moonwalker|Shadowfang Ragetooth|Shadowfang Whitescalp|Shadowfang Wolfguard|Son of Arugal|Terrowulf Fleshripper|Terrowulf Packlord|Terrowulf Shadow Weaver|Wolf Master Nandos]=],
        [ [=[Wraith]=] ] = [=[Blood Wraith|Cold Wraith|Hungering Wraith]=],
        [ [=[Wyrmkin]=] ] = [=[Green Wyrmkin|Red Wyrmkin]=],
        [ [=[Wyvern]=] ] = [=[Highperch Wyvern|Pridewing Skyhunter|Pridewing Wyvern|Wind Rider|Young Pridewing]=],
        [ [=[Yeti]=] ] = [=[Cave Yeti|Ferocious Yeti|Giant Yeti|Mountain Yeti]=],
        [ [=[Zhevra]=] ] = [=[Zhevra Charger|Zhevra Courser|Zhevra Runner]=],
        [ [=[Zombie]=] ] = [=[Bleeding Horror|Blighted Zombie|Boyle|Daniel Ulfman|Hungering Dead|Mindless Zombie|Ravaged Corpse|Rotting Ancestor|Rotting Cadaver|Rotting Dead|Samuel Fipps|Shambling Horror|Thurman Agamand|Wretched Zombie]=],
    }
    -- A creature is grouped under its type when 2 or more of that type are learned; the kind is the name without the type word ("Ornery"
    -- Plainstrider), or the whole name when the type is not in it (Savannah Highmane, under Lion). A creature not in the list stays as it is.
    function GT.critGroups()
        local now = GetTime and GetTime() or 0
        if GT._cg and now - (GT._cgAt or 0) < 30 then return GT._cg end
        if not GT._noun then
            GT._noun = {}
            for w, list in pairs(GT.NOUNS) do for n in list:gmatch("[^|]+") do GT._noun[n] = w end end
        end
        local names = {}
        for _, list in pairs(db().npcs or {}) do
            if type(list) == "table" then for n, r in pairs(list) do if type(n) == "string" and type(r) == "table" and GT.foe(r) then names[n] = true end end end
        end
        local g, types = {}, {}
        for n in pairs(names) do
            local key = GT._noun[n]
            if key then
                local kind = n
                if n ~= key and n:sub(-#key - 1) == " " .. key then kind = n:sub(1, #n - #key - 1) end
                g[n] = { key = key, kind = kind }; types[key] = types[key] or {}; table.insert(types[key], n)
            end
        end
        for key, list in pairs(types) do
            if #list >= 2 then for _, n in ipairs(list) do g[n].many = true end else g[list[1]] = nil; types[key] = nil end
        end
        GT._cg, GT._ct, GT._cgAt = g, types, now
        return g
    end
    function GT.critTypes() GT.critGroups(); return GT._ct or {} end
    function GT.lvText(lo, hi, sk)
        if not lo then   -- a skull until a sighting with a number
            if not sk then return "" end
            return (type(sk) == "number" and sk > 0) and (QG.tr(", skull when seen at level {0}"):gsub("{0}", function() return tostring(sk) end)) or QG.tr(", level skull")
        end
        if lo == hi then return (QG.tr(", level {0}"):gsub("{0}", function() return tostring(lo) end)) end
        return (QG.tr(", level {0} to {1}"):gsub("{0}", function() return tostring(lo) end):gsub("{1}", function() return tostring(hi) end))
    end
    function GT.critRows(c)   -- v357 the creature lines of a zone, one per type (cut out of the place list, unchanged)
        local function lo(x) return tostring(x):lower() end
        local crs = {}
        for n, r in pairs(GT.kindTable("npcs", c.id)) do
            if GT.foe(r) and GT.critGroups()[n] and GT.critGroups()[n].many then   -- v240 (from VCF 313) one row per type, made below
                GT.typeHere = GT.typeHere or {}; GT.typeHere[GT.critGroups()[n].key] = true
            elseif GT.foe(r) then   -- v309 a creature: its levels here and how many spots; choosing it lists the spots, nearest first
                local sp = GT.critSpots(c.id, r)
                local lo, hi, sk; for _, q in ipairs(sp) do if q.lo then lo = math.min(lo or q.lo, q.lo); hi = math.max(hi or q.hi, q.hi) end; if q.sk then sk = math.max(type(sk) == "number" and sk or 0, type(q.sk) == "number" and q.sk or 0) end end
                crs[#crs + 1] = { name = n .. GT.lvText(lo, hi, sk) .. (#sp > 1 and (QG.tr(", {0} spots"):gsub("{0}", function() return tostring(#sp) end)) or (", " .. (sp[1] and sp[1].sub or c.name))), act = "crit", city = c, place = n,
                    hint = "Say {Select:select} for where " .. n .. " is seen" }
            end
        end
        for key in pairs(GT.typeHere or {}) do   -- v240 (from VCF 313) a type: its levels and spots in this zone, every kind of it
            local lo, hi, sk, nsp = nil, nil, nil, 0
            for _, m in ipairs(GT.critTypes()[key] or {}) do
                local r = GT.kindTable("npcs", c.id)[m]
                if type(r) == "table" and GT.foe(r) then
                    for _, q in ipairs(GT.critSpots(c.id, r)) do
                        nsp = nsp + 1
                        if q.lo then lo = math.min(lo or q.lo, q.lo); hi = math.max(hi or q.hi, q.hi) end
                        if q.sk then sk = math.max(type(sk) == "number" and sk or 0, type(q.sk) == "number" and q.sk or 0) end
                    end
                end
            end
            crs[#crs + 1] = { name = key .. GT.lvText(lo, hi, sk) .. (nsp > 1 and QG.tr(", {0} spots"):gsub("{0}", function() return tostring(nsp) end) or ""), act = "crit", type = key, city = c, place = key,
                hint = "Say {Select:select} for where " .. key .. " is seen" }
        end
        GT.typeHere = nil
        table.sort(crs, function(a, b) return lo(a.name) < lo(b.name) end)
        return crs
    end
    -- v357 (user: "a repair npc closest to the mailbox"; "the bank always has a mailbox nearby, use the mailbox closest to the bank, inn, or AH if present"): one for a city,
    -- in other zones one for each town. Straight distance. Returns the spots chosen: { [spot] = true }
    function GT.repairPick(c)
        local w, h = GT.size(c.id)
        local sp = db().spots[c.id] or {}
        local function rows(n) local o = {}; for _, q in ipairs(type(sp[n]) == "table" and sp[n] or {}) do if type(q) == "table" and type(q[1]) == "number" then o[#o + 1] = q end end return o end
        local function near(list, x, y, max)
            local best, bd
            for _, q in ipairs(list) do local d = math.sqrt(((q[1] - x) * w) ^ 2 + ((q[2] - y) * h) ^ 2); if d <= max and (not bd or d < bd) then best, bd = q, d end end
            return best
        end
        local out, city, boxes, reps = {}, cityOf(c.id), rows("Mailbox"), rows("Repair")
        local towns = {}
        for _, q in ipairs(boxes) do local t = city and "" or (q.sub or ""); towns[t] = towns[t] or {}; table.insert(towns[t], q) end
        for _, list in pairs(towns) do
            local box
            for _, n in ipairs({ "Bank", "Inn", "Auction House" }) do
                if not box then
                    for _, a in ipairs(rows(n)) do
                        local m = near(list, a[1], a[2], city and 1e9 or 250)
                        if m and not box then box = m end
                    end
                end
            end
            box = box or list[1]
            local rp = near(reps, box[1], box[2], 300)
            if rp then out[rp] = true end
        end
        return out
    end
    function GT.placesFor(c)
        local out = { { name = "Back", act = "first", hint = "Say {Select:select} to go back" } }
        out[2] = { name = "Search", act = "search", hint = "Say {Select:select} to open the letter pad, or then say {Dictation:dictation} and speak a name" }   -- v263 (user: "search needs to be the first thing under back")
        local used, svc = {}, {}
        local bld = GT.repairPick and GT.repairPick(c) or {}
        local function add(p)
            if used[p] then return end
            if type(p) ~= "string" or p:find("'s Pet$") or p:find("'s Minion$") or p:find("'s Companion$") or p:find("'s Guardian$") then return end   -- old rows learned from players' pets
            local several = (db().spots[c.id] or {})[p]
            if type(several) == "table" and type(several[1]) == "table" then
                used[p] = true
                for _, q in ipairs(several) do
                    local town = q.sub or c.name
                    local where = q.own and type(q[1]) == "number" and (", " .. GT.coordText(q[1], q[2])) or ""   -- v247 your own mark: its map coordinates
                    svc[#svc + 1] = { t = QG.tr(p), w = q.who or "", town = town, row = { name = QG.tr(p) .. (q.who and (", " .. q.who) or "") .. ", " .. town .. where, act = "place", city = c, place = p, own = q.own, bld = bld[q],
                        sx = q[1], sy = q[2], ssub = q.sub, hint = q.own and ("Say {Select:select} to light the path. Your mark: " .. (q.loc or GT.locText(c, q[1], q[2], q.sub))) or hintPlace(false, true) } }
                end
                return
            end
            local x, _, rough, src, sub = GT.spot(c.id, p)
            if x then
                used[p] = true
                svc[#svc + 1] = { t = QG.tr(p), w = "", town = sub or c.name, row = { name = QG.tr(p) .. ", " .. (sub or c.name), act = "place", city = c, place = p,
                    hint = hintPlace(rough, true) .. (src == "questie" and " (from Questie, until you have been there yourself)" or "") } }
            end
        end
        for _, l in ipairs({ TOPS, CLASSES, PROFS }) do for _, p in ipairs(l) do add(p) end end
        for n in pairs(db().spots[c.id] or {}) do add(n) end
        if cityOf(c.id) then   -- v263 (user: "i know this is outside but it is still part of the orgrimmar experience"): what you leave the city for, just outside its gate
            for _, nid in ipairs(GT.neighbours(c.id)) do
                local f, rec = GT.exitFrom(nid, c.id), nil
                rec = mapRec(nid)
                local w, h = GT.size(nid)
                for _, p in ipairs(rec and { "Zeppelin", "Zeppelin Tower", "Boat" } or {}) do
                    for _, q in ipairs(type((db().spots[nid] or {})[p]) == "table" and db().spots[nid][p] or {}) do
                        if type(q) == "table" and type(q[1]) == "number" and GT.twDist(q[1] * w, q[2] * h, f[1] * w, f[2] * h) <= 600 then
                            svc[#svc + 1] = { t = QG.tr(p), w = q.who or "", town = "just outside", row = { name = QG.tr(p) .. (q.who and (", " .. q.who) or "") .. QG.tr(", just outside {0}"):gsub("{0}", function() return c.name end), act = "place", city = rec, place = p,
                                sx = q[1], sy = q[2], ssub = q.sub, hint = hintPlace(false, true) } }
                        end
                    end
                end
            end
        end
        local fa = GT.findAsIGo()
        for n in pairs(not fa and ROUGH[c.id] or {}) do add(n) end
        for n in pairs(not fa and type(ZENVCI_GOTO_NPCS) == "table" and ZENVCI_GOTO_NPCS.places and ZENVCI_GOTO_NPCS.places[c.id] or {}) do add(n) end
        local lo = string.lower
        local hc, hx, hy = GT.here()
        local function far(r) if not (r.row.sx and hc and hc.id == c.id and hx) then return 0 end; return (r.row.sx - hx) ^ 2 + (r.row.sy - hy) ^ 2 end
        table.sort(svc, function(a, b)
            if a.t ~= b.t then return lo(a.t) < lo(b.t) end
            if a.w ~= b.w then return lo(a.w) < lo(b.w) end
            if a.town ~= b.town then return lo(a.town) < lo(b.town) end
            return far(a) < far(b)
        end)
        local shown = {}
        for _, r in ipairs(svc) do local sk = r.row.name .. (r.row.bld and "#" or ""); if not shown[sk] then shown[sk] = true; out[#out + 1] = r.row end end   -- the same words twice: only the nearest
        -- creatures, then named NPCs
        local crs, npcs = GT.critRows(c), {}
        for n, r in pairs(GT.kindTable("npcs", c.id)) do
            if not GT.foe(r) then
                npcs[#npcs + 1] = { name = n .. ", " .. (r.sub or c.name), act = "spot", kind = "npcs", city = c, place = n, hint = "Say {Select:select} to light the path" }
            end
        end
        table.sort(npcs, function(a, b) return lo(a.name) < lo(b.name) end)
        for _, r in ipairs(crs) do out[#out + 1] = r end
        for _, r in ipairs(npcs) do out[#out + 1] = r end
        -- the sections
        local function valids(kind) local n = 0; for nm, r in pairs(GT.kindTable(kind, c.id)) do if GT.valid(kind, nm, r) then n = n + 1 end end; return n end
        local nf, ng, np = valids("friends"), valids("guild"), valids("group")
        if np > 0 then out[#out + 1] = { name = "Party or raid (" .. np .. ")", act = "group", kind = "group", city = c, hint = "Say {Select:select} for your party or raid members on this map" } end
        if nf > 0 then out[#out + 1] = { name = "Friends (" .. nf .. ")", act = "group", kind = "friends", city = c, hint = "Say {Select:select} for your friends go to has seen here" } end
        if ng > 0 then out[#out + 1] = { name = "Guild mates (" .. ng .. ")", act = "group", kind = "guild", city = c, hint = "Say {Select:select} for your guild mates go to has seen here" } end
        local function count(kind) local n = 0; for _ in pairs((db()[kind] or {})[c.id] or {}) do n = n + 1 end; return n end
        local na = 0; for _, r in pairs((db().areas or {})[c.id] or {}) do if r[3] >= 5 then na = na + 1 end end
        if na > 0 then out[#out + 1] = { name = "Areas (" .. na .. ")", act = "group", kind = "areas", city = c, hint = "Say {Select:select} for the areas you have walked" } end
        if count("things") > 0 then out[#out + 1] = { name = "Things (" .. count("things") .. ")", act = "group", kind = "things", city = c, hint = "Say {Select:select} for forges, anvils and the like" } end
        for _, p in ipairs((c.dyn or GT.findAsIGo()) and {} or PLACES) do   -- v250 (user: "we shouldn't list the things that will never be found here, like a shaman trainer"): a small town lists only what is known there
            if not used[p] then out[#out + 1] = { name = p .. " (not known yet)", act = "place", city = c, place = p, hint = hintPlace(true, false) } end
        end
        out[#out + 1] = { name = "Mark where I stand as ...", act = "markmenu", city = c, hint = "Say {Select:select}, then choose which place you are standing at" }
        out[#out + 1] = { name = "Mark where I stand with my own name", act = "markname", city = c, hint = "Say {Select:select}, then spell the name on the letter pad or say {Dictation:dictation}" }   -- v242 (from VCF 315)
        return out
    end
    -- v357, THE MENU IN GROUPS (planned with the user on 2026-12-22, "i want consistency so it works the same ... it should feel the same"): I AM HERE and a zone chosen under World
    -- open in the same groups; FIND PERSON and ENEMIES open by zone, by name and so on; Back and Search on top everywhere. A row with act "open" shows what its fn gives.
    function GT.backRow(fn) return { name = "Back", act = "open", fn = fn, hint = "Say {Select:select} to go back" } end
    function GT.firstRows() return GT.first((GT.here())) end
    function GT.searchRow(only, fn)
        return { name = "Search", act = "search", only = only, back = fn, hint = "Say {Select:select} to open the letter pad, or then say {Dictation:dictation} and speak a name" }
    end
    GT.GROUPS = { "Buildings", "Class masters", "Trainers", "Profession trainers", "Others with a title", "Creatures", "Everyone else" }
    function GT.groupOf(r)   -- which group a line of the place list is in; nil = the lines after the groups
        if r.act == "crit" then return 6 end
        if r.act == "spot" then return 7 end
        if r.act ~= "place" or r.own then return nil end
        local p = r.place
        if r.bld or p == "Bank" or p == "Inn" or p == "Auction House" or p == "Mailbox" or p == "Flight Master" or p == "Main Gate" or p == "Zeppelin Tower" then return 1 end
        for _, n in ipairs(CLASSES) do if n == p then return 2 end end
        if p ~= "Riding Trainer" then for _, n in ipairs(PROFS) do if n == p then return 4 end end end
        local rank, what = p:match("^(%a+) (.+)$")
        if rank == "Junior" and p:find("Trainer$") then return 4 end
        if rank == "Journeyman" or rank == "Expert" or rank == "Artisan" or rank == "Master" then
            for _, n in ipairs({ "Alchemist", "Blacksmith", "Enchanter", "Engineer", "Leatherworker", "Tailor", "Herbalist", "Skinner", "Miner" }) do if what:find(n, 1, true) then return 4 end end
        end
        if p:find("Trainer$") or p == "Weapon Master" or p:find("Riding Instructor$") then return 3 end
        return 5
    end
    function GT.zoneParts(c)
        local parts, tail, own = {}, {}, {}
        for i = 1, #GT.GROUPS do parts[i] = {} end
        for i, r in ipairs(GT.placesFor(c)) do
            if i > 2 then   -- Back and Search are made again for each list
                local g = GT.groupOf(r)
                if g then table.insert(parts[g], r) elseif r.own then own[#own + 1] = r else tail[#tail + 1] = r end
            end
        end
        return parts, tail, own
    end
    function GT.zoneRows(c)
        local parts, tail, own = GT.zoneParts(c)
        local me = function() return GT.zoneRows(c) end
        local out = { { name = "Back", act = "first", hint = "Say {Select:select} to go back" }, GT.searchRow(nil, me) }
        for i, n in ipairs(GT.GROUPS) do
            if #parts[i] > 0 then
                out[#out + 1] = { name = n .. " (" .. #parts[i] .. ")", act = "open", grp = i, fn = function() return GT.zoneGroup(c, i) end, hint = "Say {Select:select} to open it" }
            end
        end
        if #own > 0 then out[#out + 1] = { name = "My saved places (" .. #own .. ")", act = "open", fn = function() return GT.zoneGroup(c, "own") end, hint = "Say {Select:select} to open it" } end
        for _, r in ipairs(tail) do out[#out + 1] = r end
        return out
    end
    function GT.zoneGroup(c, i)
        local parts, _, own = GT.zoneParts(c)
        local me, h = function() return GT.zoneGroup(c, i) end, GT.here()
        local out = { GT.backRow(function() return GT.zoneRows(c) end), GT.searchRow(nil, me) }
        for _, r in ipairs(i == "own" and own or parts[i]) do
            if r.act == "crit" then r.back = me; if not (h and h.id == c.id) then r.onlyZone = c.id end end   -- a zone you are not in: only that zone's (user)
            out[#out + 1] = r
        end
        return out
    end
    -- people: name, title, town, zone, and FRIENDLY last; foes get no mark (user: "just mark friendlies", "dont mark foes", "make friendly the last thing you note")
    function GT.people(foes)
        local titles, out = {}, {}
        for _, it in ipairs(GT.everything(foes and { npcs = true } or { npcs = true, friends = true, guild = true })) do
            if not foes or it.crit then
                local id = it.city.id
                if not titles[id] then
                    titles[id] = {}
                    for t, l in pairs((db().spots or {})[id] or {}) do if type(l) == "table" then for _, q in ipairs(l) do if type(q) == "table" and q.who and not titles[id][q.who] then titles[id][q.who] = t end end end end
                end
                it.title = it.kind == "npcs" and titles[id][it.name] or nil
                out[#out + 1] = it
            end
        end
        return out
    end
    function GT.personLine(it, titleFirst)
        local a = (it.title and titleFirst) and (it.title .. ", " .. it.name) or (it.name .. (it.title and (", " .. it.title) or ""))
        return a .. ((it.sub and it.sub ~= it.city.name) and (", " .. it.sub) or "") .. ", " .. it.city.name .. ((it.kind == "npcs" and not it.crit) and ", FRIENDLY" or "")
    end
    function GT.personRows(items, back, only, titleFirst)
        local out = { GT.backRow(back), GT.searchRow(only, back) }
        for _, it in ipairs(items) do out[#out + 1] = { name = GT.personLine(it, titleFirst), act = "to", item = it, hint = it.crit and "Say {Select:select} for how far and which way" or "Say {Select:select} to be led there" } end
        if #items == 0 then out[#out + 1] = { name = "nobody learned yet", act = "open", fn = back, hint = "Say {Select:select} to go back" } end
        return out
    end
    function GT.letterOf(n) local l = tostring(n):match("%a"); return l and l:upper() or "Other" end
    -- a list by the first letter; show(items, back) makes the list of one letter
    function GT.letterRows(items, back, only, show)
        local n, order = {}, {}
        for _, it in ipairs(items) do local l = GT.letterOf(it.name); if not n[l] then n[l] = {}; order[#order + 1] = l end; table.insert(n[l], it) end
        table.sort(order)
        local me = function() return GT.letterRows(items, back, only, show) end
        local out = { GT.backRow(back), GT.searchRow(only, me) }
        for _, l in ipairs(order) do out[#out + 1] = { name = l .. " (" .. #n[l] .. ")", act = "open", fn = function() return show(n[l], me) end, hint = "Say {Select:select} for the names that start with " .. l } end
        return out
    end
    function GT.byName(items) table.sort(items, function(a, b) local x, y = a.name:lower(), b.name:lower(); if x ~= y then return x < y end return a.city.name < b.city.name end) return items end
    function GT.findPerson()
        local me = GT.findPerson
        local function plain(items, back) return GT.personRows(GT.byName(items), back, "people") end
        return { GT.backRow(GT.firstRows), GT.searchRow("people", me),
            { name = "By name", act = "open", fn = function() return GT.letterRows(GT.people(), me, "people", plain) end, hint = "Say {Select:select}, then choose the first letter. Everyone, from every zone" },
            { name = "By title", act = "open", fn = GT.personTitles, hint = "Say {Select:select}, then choose what they do. Everyone, from every zone" },
            { name = "By zone", act = "open", fn = GT.personZones, hint = "Say {Select:select}, then choose the zone" } }
    end
    function GT.personTitles()
        local n, order, none = {}, {}, {}
        local here = GT.here()
        for _, it in ipairs(GT.people()) do
            if it.title then if not n[it.title] then n[it.title] = {}; order[#order + 1] = it.title end; table.insert(n[it.title], it) else none[#none + 1] = it end
        end
        table.sort(order, function(a, b) return a:lower() < b:lower() end)
        local me = GT.personTitles
        local out = { GT.backRow(GT.findPerson), GT.searchRow("people", me) }
        for _, t in ipairs(order) do
            out[#out + 1] = { name = t .. " (" .. #n[t] .. ")", act = "open", hint = "Say {Select:select} to see them", fn = function()
                table.sort(n[t], function(a, b)   -- the zone you are in first
                    local x, y = here and a.city.id == here.id or false, here and b.city.id == here.id or false
                    if x ~= y then return x end
                    if a.name ~= b.name then return a.name:lower() < b.name:lower() end
                    return a.city.name < b.city.name
                end)
                return GT.personRows(n[t], me, "people", true)
            end }
        end
        if #none > 0 then out[#out + 1] = { name = "No title (" .. #none .. ")", act = "open", hint = "Say {Select:select}, then choose the first letter",
            fn = function() return GT.letterRows(none, me, "people", function(items, back) return GT.personRows(GT.byName(items), back, "people") end) end } end
        return out
    end
    function GT.zoneList(items, me, back, only, show)   -- the zones that have any of them, the one you are in first
        local n, order, here = {}, {}, GT.here()
        for _, it in ipairs(items) do local id = it.city.id; if not n[id] then n[id] = {}; order[#order + 1] = it.city end; table.insert(n[id], it) end
        table.sort(order, function(a, b)
            local x, y = here and a.id == here.id or false, here and b.id == here.id or false
            if x ~= y then return x end
            if a.name ~= b.name then return a.name < b.name end
            return a.id < b.id
        end)
        local out = { GT.backRow(back), GT.searchRow(only, me) }
        for _, c in ipairs(order) do out[#out + 1] = { name = c.name .. " (" .. #n[c.id] .. ")", act = "open", fn = function() return show(c, n[c.id]) end, hint = "Say {Select:select} to open it" } end
        return out
    end
    function GT.personZones()
        return GT.zoneList(GT.people(), GT.personZones, GT.findPerson, "people", function(_, items)
            table.sort(items, function(a, b)   -- the ones with a title first, by title then name; then the others by name and town
                if (a.title and true or false) ~= (b.title and true or false) then return a.title and true or false end
                if a.title and a.title ~= b.title then return a.title:lower() < b.title:lower() end
                if a.name ~= b.name then return a.name:lower() < b.name:lower() end
                return (a.sub or "") < (b.sub or "")
            end)
            return GT.personRows(items, GT.personZones, "people", true)
        end)
    end
    -- ENEMIES: the creature list VCF already has (everyone you can attack, beasts and people), with its own heading (user: "ENEMIES IS the creature list as we have defined it")
    function GT.enemies()
        local me, c = GT.enemies, GT.here()
        local out = { GT.backRow(GT.firstRows), GT.searchRow("foes", me) }
        if c then out[#out + 1] = { name = "The zone I am in: " .. c.name, act = "open", fn = function() return GT.enemyZone(c, me) end, hint = "Say {Select:select} for the enemies seen in this zone, by type" } end
        out[#out + 1] = { name = "By zone", act = "open", fn = GT.enemyZones, hint = "Say {Select:select}, then choose the zone" }
        out[#out + 1] = { name = "By type", act = "open", fn = GT.enemyTypes, hint = "Say {Select:select}, then choose the type. From every zone" }
        out[#out + 1] = { name = "By name", act = "open", hint = "Say {Select:select}, then choose the first letter. From every zone",
            fn = function() return GT.letterRows(GT.enemyNames(), me, "foes", GT.enemyNameRows) end }
        return out
    end
    function GT.enemyZone(c, back, only)
        local me = function() return GT.enemyZone(c, back, only) end
        local out = { GT.backRow(back), GT.searchRow("foes", me) }
        for _, r in ipairs(GT.critRows(c)) do r.back = me; r.onlyZone = only and c.id or nil; out[#out + 1] = r end
        if #out == 2 then out[3] = { name = "no enemies seen in " .. c.name .. " yet", act = "open", fn = back, hint = "Say {Select:select} to go back" } end
        return out
    end
    function GT.enemyZones()
        return GT.zoneList(GT.people(true), GT.enemyZones, GT.enemies, "foes", function(c) return GT.enemyZone(c, GT.enemyZones, true) end)
    end
    function GT.enemyNames()   -- one per name: the zones it was seen in
        local n, out = {}, {}
        for _, it in ipairs(GT.people(true)) do
            local e = n[it.name]
            if not e then e = { name = it.name, city = it.city, zones = {} }; n[it.name] = e; out[#out + 1] = e end
            e.zones[#e.zones + 1] = it.city.name
        end
        return out
    end
    function GT.zonesText(z) table.sort(z); return (z[1] or "") .. (z[2] and (", " .. z[2]) or "") .. (#z > 2 and (" and " .. (#z - 2) .. " more") or "") end
    function GT.enemyNameRows(items, back)
        local me = function() return GT.enemyNameRows(items, back) end
        local out = { GT.backRow(back), GT.searchRow("foes", me) }
        for _, e in ipairs(GT.byName(items)) do out[#out + 1] = { name = e.name .. ", " .. GT.zonesText(e.zones), act = "crit", city = e.city, place = e.name, back = me, hint = "Say {Select:select} for where " .. e.name .. " is seen" } end
        return out
    end
    function GT.enemyTypes()
        local g, t, rows = GT.critGroups(), {}, {}
        for _, e in ipairs(GT.enemyNames()) do
            local x = g[e.name]; local key = x and x.many and x.key or e.name
            if not t[key] then t[key] = { name = key, city = e.city, type = x and x.many and key or nil, zones = {}, seen = {} }; rows[#rows + 1] = t[key] end
            for _, z in ipairs(e.zones) do if not t[key].seen[z] then t[key].seen[z] = true; table.insert(t[key].zones, z) end end
        end
        local out = { GT.backRow(GT.enemies), GT.searchRow("foes", GT.enemyTypes) }
        for _, e in ipairs(GT.byName(rows)) do out[#out + 1] = { name = e.name .. ", " .. GT.zonesText(e.zones), act = "crit", type = e.type, city = e.city, place = e.name, back = GT.enemyTypes, hint = "Say {Select:select} for where " .. e.name .. " is seen" } end
        return out
    end
    function GT.levels(level, val)
        local out = { { name = "Back", act = "first", hint = "Say {Select:select} to go back" } }
        local seen = {}
        for _, c in ipairs(GT.allMaps()) do
            local k = (level == "world" and c.cont) or (level == "cont" and c.cont == val and c.zone) or (level == "zone" and c.zone == val and c.name)
            if k and not seen[k] then
                seen[k] = true
                out[#out + 1] = { name = k, act = (level == "world" and "cont") or (level == "cont" and "zone") or "city", val = k, city = c, hint = "Say {Select:select} to open it" }
            end
        end
        return out
    end
    function GT.hereName(c)
        local sub; pcall(function() sub = GetSubZoneText() end)
        if c and type(sub) == "string" and sub ~= "" and sub ~= c.name then return sub .. " (" .. c.name .. ")" end
        return c and c.name or nil
    end
    local function compass(dx, dy)   -- dx yards east, dy yards south (the map's y grows downward)
        local ang = math.deg(math.atan2(dx, -dy)); if ang < 0 then ang = ang + 360 end
        local names = { "north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west" }
        return names[math.floor((ang + 22.5) / 45) % 8 + 1]
    end
    -- v265 (user: "it should tell me where it is taking me"): how far and which way, and the area it is in
    function GT.describe(t, hx, hy)
        local w, h = GT.size(t.id)
        local dx, dy = (t.x - hx) * w, (t.y - hy) * h
        local dist = math.sqrt(dx * dx + dy * dy)
        local yards = dist < 100 and (math.floor(dist / 10 + 0.5) * 10) or (math.floor(dist / 50 + 0.5) * 50)
        local out = "about " .. yards .. " yards to the " .. compass(dx, dy)
        local near = t.sub
        if not near then
            local best, bd
            for name, r in pairs((db().areas or {})[t.id] or {}) do
                if type(r) == "table" and (r[3] or 0) >= 5 then
                    local ax, ay = r[1] / r[3], r[2] / r[3]
                    local d = math.sqrt(((ax - t.x) * w) ^ 2 + ((ay - t.y) * h) ^ 2)
                    if d < 250 and (not bd or d < bd) then best, bd = name, d end
                end
            end
            near = best
        end
        if near then out = out .. ", near " .. near end
        return out, dist
    end
    function GT.first(c)
        local out = {
            { name = "Cancel", act = "cancel", hint = "Say {Select:select} to close this list" },
            { name = "Search", act = "search", hint = "Say {Select:select} to open the letter pad, or then say {Dictation:dictation} and speak a name" },
            { name = "World", act = "worldtop", col = { 1, 0.6, 0.24 }, hint = "Say {Select:select} for World, Continent, Zone, City, Place" },
            { name = c and ("I AM HERE: in " .. GT.hereName(c)) or "I AM HERE (go to does not know this spot)", act = "here", col = { 0.18, 0.902, 0.839 }, city = c, hint = "Say {Select:select} for the places of the city you are in" },
            { name = "SAVE THIS LOCATION", act = "markname", city = c, hint = "Say {Select:select}, then spell a name for where you stand on the letter pad or say {Dictation:dictation}. The zone and the map coordinates are saved with it" },   -- v247 (from VCF 327; user, 2026-12-14: "I did not see a MARK MY SPOT in GO TO menu")
            { name = "FIND PERSON", act = "open", fn = GT.findPerson, hint = "Say {Select:select} for everyone go to has learned, in any zone: by name, by title or by zone" },
            { name = "ENEMIES", act = "open", fn = GT.enemies, hint = "Say {Select:select} for everyone you can attack: the zone you are in, by zone, by type or by name" },
            { name = "Dungeon Entrances", act = "dungeons", hint = "Say {Select:select} for the dungeons and where their entrances are" },
        }
        if type(_G.ZenMapsAPI) == "table" then out[#out + 1] = { name = "Dungeon Maps", act = "zmaps", hint = "Say {Select:select} for a map of each dungeon with the route through it" } end   -- v268
        if GT.target or GT.goal then out[#out + 1] = { name = "Turn off the path to " .. (GT.goal and GT.goal.name or GT.target.name), act = "stop", hint = "Say {Select:select} to turn the path off. Say {Marker Small:marker small}, {Marker Average:marker average} or {Marker Large:marker large} to change the size of the VCFI MARKER" }
        elseif GT.hc then out[#out + 1] = { name = "Turn off hot and cold for " .. GT.hc.name, act = "stop", hint = "Say {Select:select} to stop the cowbell" } end
        -- v316 (user, 2026-12-10: "an option to PLOT it from the menu too? that we have, not mapwise, but ours"): the game's own map pin on the place chosen
        local pt = GT.goal or GT.target or (GT.hc and not GT.hc.pin and GT.hc)
        if pt and pt.id and pt.x and C_Map and C_Map.SetUserWaypoint and UiMapPoint then
            out[#out + 1] = { name = "Plot " .. pt.name .. " on the map", act = "pin", t = pt, hint = "Say {Select:select} to put the game's own map pin there: the game shows it on the big map and the minimap" }
        end
        return out
    end
    -- everything learned, in every city: { name, city, x, y, kind }
    function GT.everything(kinds)
        local out = {}
        for _, c in ipairs(GT.allMaps()) do
            if kinds.places then
                for n in pairs((db().spots or {})[c.id] or {}) do local x, y, _, _, sb = GT.spot(c.id, n); if x then out[#out + 1] = { name = n, city = c, x = x, y = y, sub = sb } end end
                for n, r in pairs(ROUGH[c.id] or {}) do if not ((db().spots or {})[c.id] or {})[n] and not (type(ZENVCI_GOTO_NPCS) == "table" and ZENVCI_GOTO_NPCS.places and ZENVCI_GOTO_NPCS.places[c.id] and ZENVCI_GOTO_NPCS.places[c.id][n]) then out[#out + 1] = { name = n, city = c, x = r[1], y = r[2], rough = true } end end
                for n in pairs(type(ZENVCI_GOTO_NPCS) == "table" and ZENVCI_GOTO_NPCS.places and ZENVCI_GOTO_NPCS.places[c.id] or {}) do
                    if not ((db().spots or {})[c.id] or {})[n] then local x, y = GT.spot(c.id, n); if x then out[#out + 1] = { name = n, city = c, x = x, y = y } end end
                end
            end
            for _, kind in ipairs({ "npcs", "friends", "guild", "things" }) do
                if kinds[kind] then for n, s in pairs(GT.kindTable(kind, c.id)) do
                    if GT.valid(kind, n, s) then out[#out + 1] = { name = n .. (kind == "friends" and " (friend)" or kind == "guild" and " (guild)" or ""), city = c, x = s[1], y = s[2], sub = s.sub, crit = GT.foe(s) or nil, kind = kind } end
                end end
            end
            if kinds.areas then for n, r in pairs((db().areas or {})[c.id] or {}) do if r[3] >= 5 then out[#out + 1] = { name = n, city = c, x = r[1] / r[3], y = r[2] / r[3], sub = n } end end end
        end
        table.sort(out, function(a, b) if a.name == b.name then return a.city.name < b.city.name end return a.name < b.name end)
        return out
    end
    function GT.listOf(items, empty)
        local here = GT.here()
        local out = { { name = "Back", act = "first", hint = "Say {Select:select} to go back" } }
        for _, it in ipairs(items) do
            out[#out + 1] = { name = QG.tr(it.name) .. ((here and here.id == it.city.id) and "" or (" (" .. it.city.name .. ")")), act = "to", item = it,
                hint = "Say {Select:select} to light the path" .. ((here and here.id == it.city.id) and "" or (": it shows when you are in " .. it.city.name)) }
        end
        if #items == 0 then out[#out + 1] = { name = empty, act = "first", hint = "Say {Select:select} to go back" } end
        return out
    end
    function GT.searchBox()
        if not GT.sbox then
            GT.sbox = CreateFrame("EditBox", "ZenVCIGotoSearchBox", UIParent, "InputBoxTemplate")
            GT.sbox:SetSize(300, 32); GT.sbox:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 620); GT.sbox:SetAutoFocus(false)
            GT.sbox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
            GT.sbox:SetScript("OnEditFocusLost", function(self)   -- after dictation
                -- v342 (user, 2026-12-21: "place [to] dictate remained on screen"): ended with nothing in it, the box closes too
                if (self:GetText() or ""):find("%S") then pcall(GT.searchRun, self:GetText()) elseif self:IsShown() then local nm = GT.naming; GT.sboxClose(); say1(nm and "nothing was marked" or "search closed") end
            end)
        end
        return GT.sbox
    end
    function GT.sboxClose() if GT.sbox then GT.sbox:Hide(); GT.sbox:SetText("") end; GT.naming = nil end
    -- v342 "flightmaster" (how dictation writes it) finds the Flight Master: spaces, hyphens, apostrophes, commas and full stops do not count
    function GT.squash(s) return ((s or ""):lower():gsub("[%s%-'%.,]", "")) end
    -- v345 (user, 2026-12-21: "Yes, nearest first"): what Search found, the ones on the map you are on first, nearest first, then the rest of this continent, nearest
    -- first (the game's own world yards), then what is across the sea or cannot be measured, by name and zone as before.
    function GT.nearFirst(items)
        local c, x, y = GT.here()
        if not (c and x) then return items end
        local function world(id, px, py)
            local cont, wx, wy
            pcall(function()
                local v; cont, v = C_Map.GetWorldPosFromMapPos(id, CreateVector2D(px, py))
                if v and v.GetXY then wx, wy = v:GetXY() elseif v then wx, wy = v.x, v.y end
            end)
            if cont and wx and wy then return cont, wx, wy end
        end
        local w, h = GT.size(c.id)
        local mc, mx, my = world(c.id, x, y)
        local keys = {}
        for i, it in ipairs(items) do
            local rank, d = 3, 0
            if it.city.id == c.id then rank, d = 1, math.sqrt(((it.x - x) * w) ^ 2 + ((it.y - y) * h) ^ 2)
            elseif mc then
                local ic, ix, iy = world(it.city.id, it.x, it.y)
                if ic == mc then rank, d = 2, math.sqrt((ix - mx) ^ 2 + (iy - my) ^ 2) end
            end
            keys[it] = { rank, d, i }
        end
        table.sort(items, function(a, b)
            local p, q = keys[a], keys[b]
            for k = 1, 3 do if p[k] ~= q[k] then return p[k] < q[k] end end
            return false
        end)
        return items
    end
    -- the pad's Done (or the end of dictation): the matches in every city
    function GT.searchRun(q)
        if GT.sbox then GT.sbox:Hide(); GT.sbox:SetText("") end
        if GT.naming then   -- v242 (from VCF 315) the name for a mark (user: "the Cat I like in Orgrimmar or maybe some special fishing spot I can mark and name")
            local nm = (q or ""):gsub("^%s+", ""):gsub("%s+$", ""); GT.naming = nil
            if nm == "" then return end
            local c, x = GT.here()
            if not (c and x) then say1("go to does not know where you are, so nothing was marked") return end
            GT.learnPlace(nm, true, nil, true)
            say1("saved: " .. nm .. " is where you stand, in " .. GT.locText(c, x, select(3, GT.here()), GT.subNow() ~= c.name and GT.subNow() or nil)) return
        end
        q = (q or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if q == "" then return end
        local hits, qs = {}, GT.squash(q)
        if GT.only then   -- v357
            local only, back = GT.only, GT.onlyBack or GT.firstRows
            for _, it in ipairs(GT.people(only == "foes")) do if it.name:lower():find(q, 1, true) or (qs ~= "" and GT.squash(it.name):find(qs, 1, true)) then hits[#hits + 1] = it end end
            pcall(GT.nearFirst, hits)
            local rows = GT.personRows(hits, back, only)
            if #hits == 0 then rows[3].name = "nothing found for " .. q end
            GT.page = 1; GT.backs = {}; GT.restore = nil; build(rows); mark.kind, mark.i = "goto", 3; lightUp(GT.lines)
            say1(#hits .. " found for " .. q .. ". {Move Down:move down} and say {Select:select}") return
        end
        for _, it in ipairs(GT.everything({ places = true, npcs = true, friends = true, guild = true, things = true, areas = true })) do
            local tn = QG.tr(it.name)
            if it.name:lower():find(q, 1, true) or tn:lower():find(q, 1, true) or (qs ~= "" and (GT.squash(it.name):find(qs, 1, true) or GT.squash(tn):find(qs, 1, true))) then hits[#hits + 1] = it end
        end
        pcall(GT.nearFirst, hits)
        GT.page = 1; build(GT.listOf(hits, "nothing found for " .. q)); mark.kind, mark.i = "goto", (#hits > 0 and 2 or 1); lightUp(GT.lines)
        say1(#hits .. " found for " .. q .. ". {Move Down:move down} and say {Select:select}")
    end
    function GT.openList()
        if GT.off() then say1("go to is switched off. Tick Go to and the lighted path in the Control Panel to use it") return end
        if InCombatLockdown() then say1("not in combat, please.") return end
        -- v242 (user: "in the GOTO command, it goes to list of WORLD, PLACE, PERSON, SEARCH BAR ... if world then it follows the PATH I SAID EARLIER, otherwise
        -- it is location you are in, and if search it can be anywhere, and if person it can be anywhere"; "like mailbox")
        local c = GT.here()
        GT.page = 1; GT.backs = {}; GT.restore = nil
        build(GT.first(c))
        mark.kind, mark.i = "goto", 2   -- v249 starts on World; Cancel is one move up
        lightUp(GT.lines)
        say1("go to: World, I AM HERE, FIND PERSON, ENEMIES, " .. (type(_G.ZenMapsAPI) == "table" and "Dungeons, DUNGEON MAPS or Search" or "Dungeons or Search") .. ((GT.target or GT.goal) and ", and Turn off the path at the end" or "") .. ". Cancel is at the top. {Move Down:move down} and say {Select:select}")
    end
    function GT.otherWindow()
        for _, n in ipairs({ "QuestFrame", "GossipFrame", "QuestFrameGreetingPanel", "MerchantFrame", "MailFrame", "ClassTrainerFrame", "TrainerFrame", "TaxiFrame", "AuctionFrame", "AuctionHouseFrame", "BankFrame", "StaticPopup1", "LootFrame" }) do
            if isUp(n) then return true end
        end
        return false
    end
    function GT.close() if GT.frame then GT.frame:Hide() end; if mark.kind == "goto" then mark.kind, mark.i = nil, 0; markerOff() end end
    function GT.move(dir)
        local step = (dir == "up" or dir == "left") and -1 or 1
        local want = mark.i + step
        if want > #GT.lines then
            if (GT.page * 14) < #GT.all then GT.page = GT.page + 1; build(GT.all); mark.i = 1; lightUp(GT.lines) return end
            say1("end of the list") want = #GT.lines
        elseif want < 1 then
            if GT.page > 1 then GT.page = GT.page - 1; build(GT.all); mark.i = #GT.lines; lightUp(GT.lines) return end
            say1("top of the list") want = 1
        end
        mark.i = want
        lightUp(GT.lines)
    end
    -- v242 (from VCF 315) GO TO leads only inside a town (user: "let mapwise do the overland travel lines"). A place in a town you are not in: go to says where it is
    -- and lights the path once you are in that town. A place that is not in a town, a creature (the Bestiary) or a dungeon entrance: where it is, no path.
    -- (Before, a place in another map asked On foot or Public transport and led from map to map; that is gone.)
    -- ============================================================================================================================================
    -- v263 THE RULE FOR LEADING (user, 2026-12-22: "How many times do I have to walk this path"; "I want mapwise to handle just the stuff that is not VCF handling";
    -- "this issue may crop up again with grunts or guards in starter town ... so remember how you fix it"). READ THIS BEFORE CHANGING setGoal, leg, tick OR guardMark:
    --   1. A KNOWN WALKED WAY DECIDES, never the game's area name. The name changes or goes missing indoors (inside Orgrimmar's zeppelin tower it is no longer
    --      "Jaggedswine Farm"), and a place outside a named town has none. Before, GO TO said "you left ..." halfway up the tower and gave the trip to MapWise.
    --   2. A PLACE ON THE NEXT MAP is led in one go when both halves are known: from here to the way out (DB.exits[here][there]), and from the way in to the place.
    --      The target is then the way out (t.via = the real place); crossing over makes the real place the target. The way out never says "Destination reached".
    --   3. A GUARD'S MARK can lie on the other side of a gate: a guard outside a city marks its inn on the zone's map, one inside marks something outside. GT.markMap
    --      puts it on the map whose walkways are nearest to it. Starter towns' guards go the same way: it is about walkways, not about Orgrimmar.
    --   4. MapWise only gets what is left: no walked way known.
    -- A test must go from choosing the place to "Destination reached", with the area names changing as in the game (levels/353/flow.py). GT.route alone proves nothing.
    -- ============================================================================================================================================
    function GT.exitFrom(a, b2)   -- where you leave map a for map b2, or nil
        for _, d in ipairs({ sharedDb(), type(ZENVCI_GOTO_BASE) == "table" and GT.mixOn() and ZENVCI_GOTO_BASE or {} }) do
            local e = type(d.exits) == "table" and type(d.exits[a]) == "table" and d.exits[a][b2]
            if type(e) == "table" and type(e[1]) == "number" and type(e[2]) == "number" then return e end
        end
    end
    function GT.neighbours(a)   -- the maps you can walk into from map a
        local out, had = {}, {}
        for _, d in ipairs({ sharedDb(), type(ZENVCI_GOTO_BASE) == "table" and GT.mixOn() and ZENVCI_GOTO_BASE or {} }) do
            for k in pairs(type(d.exits) == "table" and type(d.exits[a]) == "table" and d.exits[a] or {}) do if not had[k] and GT.exitFrom(k, a) then had[k] = true; out[#out + 1] = k end end
        end
        table.sort(out)
        return out
    end
    function GT.walked(id, ax, ay, bx, by, avoid)   -- a walked way all along? its yards, or nil
        local pts, rough, has = GT.route(id, ax, ay, bx, by, avoid)
        if rough or type(pts) ~= "table" or #pts < 2 then return nil end
        local w, h = GT.size(id)
        local len = 0
        for i = 1, #pts - 1 do
            if pts[i].gap then return nil end
            local d = math.sqrt(((pts[i + 1][1] - pts[i][1]) * w) ^ 2 + ((pts[i + 1][2] - pts[i][2]) * h) ^ 2)
            if i == 1 and d > 40 and #pts > 2 and not GT.stepNear(id, ax * w, ay * h, 40) then return nil end   -- you are far from any walkway
            len = len + d
        end
        return len, has
    end
    function GT.stepNear(id, X, Y, r)   -- yards to the nearest walked step on that map, within r, or nil
        local w, h = GT.size(id)
        local best
        for _, d in ipairs({ sharedDb(), type(ZENVCI_GOTO_BASE) == "table" and GT.mixOn() and ZENVCI_GOTO_BASE or {} }) do
            local m = type(d.lines) == "table" and d.lines[id]
            if type(m) == "table" and type(m.p) == "table" then
                for _, i in ipairs(GT.around(m, w, h, X, Y, r)) do local q = m.p[i]; local e = GT.twDist(q[1] * w, q[2] * h, X, Y); if not best or e < best then best = e end end
            end
        end
        return best
    end
    function GT.wayTo(g)   -- g itself when a walked way leads there from here; the way out toward it when it is on the next map and both halves are known; else nil
        if type(g) ~= "table" or g.noPath or not (g.id and g.x and g.y) then return nil end
        local c, px, py = GT.here(); if not (c and px) then return nil end
        if c.id == g.id then return GT.walked(g.id, px, py, g.x, g.y, g.avoid) and g or nil end
        local e, f = GT.exitFrom(c.id, g.id), GT.exitFrom(g.id, c.id)
        if not (e and f) then return nil end
        local a = GT.walked(c.id, px, py, e[1], e[2]); if not a then return nil end
        local b2 = GT.walked(g.id, f[1], f[2], g.x, g.y); if not b2 then return nil end
        return { id = c.id, x = e[1], y = e[2], name = g.name, city = g.city, said = 0, via = g, viaLen = b2, len = a + b2 }
    end
    function GT.asTarget(g) return { id = g.id, name = g.name, city = g.city, x = g.x, y = g.y, rough = g.rough, said = 0, reach = g.reach, sub = g.sub, town = g.town, src = g.src, seen = g.seen, guard = g.guard } end
    function GT.leadVia(way, said)   -- out through the gate, toward a place on the next map
        GT.goal = nil; GT.target = way; GT.close()
        say1(said .. ", about " .. (math.floor(way.len / 10 + 0.5) * 10) .. " yards: first out to " .. GT.nameOf(way.via.id) .. ", then on to it. It turns off when you get there"); GT.markTip()
    end
    function GT.setGoal(t, said)
        if not GT.itInner then GT.it = nil end   -- v330 a new place ends the itinerary of the last one
        if GT.hc and not GT.hc.pin then GT.hcStop() end   -- v316 a new choice replaces hot and cold for a mark
        local here, hx, hy = GT.here()
        local origin = t.src == "questie" and " (from Questie)" or ""
        local where = (here and hx and here.id == t.id) and GT.describe(t, hx, hy) or nil
        if not t.noPath then t.town = t.town or GT.townAt(t.id, t.sub) or GT.townNear(t.id, t.x, t.y) end
        local away = "in " .. ((t.sub and t.sub ~= t.city) and (t.sub .. ", ") or "") .. (t.city or GT.nameOf(t.id))
        local way = not t.noPath and not (t.src == "trip") and GT.wayTo(t) or nil   -- v263 rule 1 and 2
        if way then
            GT.goal = nil
            local how = tostring(said or ("path to " .. t.name)):gsub("%. It turns off when you get there$", "") .. origin
            if way == t then return GT.offerWay(t, how .. (where and (", " .. where) or "")) end
            return GT.leadVia(way, how)
        end
        if t.guard and not t.town and GT.mwFallOn() and GT.mwApi() then   -- v263 rule 4: a guard's mark no walked way leads to yet
            GT.goal = t; GT.target = nil; GT.close()
            say1(t.name .. ": " .. (where or away)) return
        end
        if t.noPath or not t.town then
            GT.goal = nil; GT.close()
            if not t.noPath and GT.isOwn(t) and GT.hcStart(t) then   -- v316 HOT AND COLD for your own mark
                say1(t.name .. origin .. ": " .. (where or away) .. ". Hot and cold leads you there: the cowbell starts when you are within 400 yards") return
            end
            say1(t.name .. origin .. ": " .. (where or away) .. (t.noPath and "" or ". It is not in a town, so go to draws no path to it"))
            return
        end
        local mine = here and hx and GT.townAt(here.id, GT.subNow())
        if not (here and hx and here.id == t.id and mine == t.town) then
            if not GT.itInner and GT.itPlan(t) then return end   -- v330 a flight, boat or zeppelin makes it quicker: the itinerary leads
            GT.goal = t; GT.target = nil; GT.close()
            say1(t.name .. origin .. " is in " .. t.town .. ((t.city and t.town ~= t.city) and (", " .. t.city) or "") .. (where and (", " .. where) or "") .. ". The path lights up when you are in " .. t.town)
            return
        end
        GT.goal = nil
        said = tostring(said or "path"):gsub("%. It turns off when you get there$", "")
        GT.offerWay(t, said .. origin .. (where and (", " .. where) or ""))
    end
    -- v302 (user, 2026-12-08: "if the route is a DROP, then give the option of which path- the drop or all on land? a parachute cloak and possible trinkets
    -- ... can reduce fall speed making drops available to some but not always and not all"; swims the same): when the best known way has a drop or a swim
    -- and an all-on-land way is known too, the list asks which. Otherwise it just leads, and says when the only known way has a drop or a swim.
    function GT.offerWay(t, said)
        local c, px, py = GT.here()
        local function lead(extra) GT.target = t; GT.close(); say1(said .. (extra or "") .. ". It turns off when you get there"); GT.markTip() end
        if not (c and px and c.id == t.id) then return lead() end
        local _, rough, has = GT.route(t.id, px, py, t.x, t.y)
        if rough or not has or not (has.drop or has.swim) then return lead() end
        local what = (has.drop and has.swim) and "a drop and a swim" or (has.drop and "a drop" or "a swim")
        local _, rough2, has2 = GT.route(t.id, px, py, t.x, t.y, true)
        if rough2 or not has2 or not has2.len then return lead(". The only known way has " .. what) end
        local out = {
            { name = "Cancel", act = "cancel", hint = "Say {Select:select} to close this list" },
            { name = "The way with " .. what .. ", " .. math.floor((has.len or 0) + 0.5) .. " yards", act = "way", t = t, avoid = false, said = said,
              hint = "Say {Select:select} to be led the way with " .. what },
            { name = "All on land, " .. math.floor(has2.len + 0.5) .. " yards", act = "way", t = t, avoid = true, said = said,
              hint = "Say {Select:select} to be led the way with no drop and no swim" },
        }
        GT.target = nil
        GT.page = 1; build(out); mark.kind, mark.i = "goto", 2; lightUp(GT.lines)
        say1("the way to " .. t.name .. " has " .. what .. ". The way with " .. what .. " or all on land? {Move Down:move down} and say {Select:select}")
    end
    function GT.leg()   -- v242 (from VCF 315) a place in a town you were not in: led once you are in that town
        local g = GT.goal; if not g then return end
        local c, px = GT.here(); if not (c and px) then return end
        local now = GetTime()
        if g ~= GT.legG or now - (GT.legAt or 0) >= 2 then   -- v263 rule 1 and 2: every 2 seconds, does a walked way lead there from here?
            GT.legG, GT.legAt = g, now
            local way = GT.wayTo(g)
            if way == g then GT.goal = nil; GT.offerWay(GT.asTarget(g), "path to " .. g.name) return end
            if way then GT.leadVia(way, "path to " .. g.name) return end
        end
        if c.id == g.id and g.town and GT.townAt(c.id, GT.subNow()) == g.town then
            GT.goal = nil
            local t = { id = g.id, name = g.name, city = g.city, x = g.x, y = g.y, rough = g.rough, said = 0, reach = g.reach, sub = g.sub, town = g.town, src = g.src }
            GT.offerWay(t, "you are in " .. g.town .. ": path to " .. g.name)
        end
    end
    -- the Dungeons list: the entrances you have walked into, and (unless you find things yourself) every dungeon MapWise knows, when MapWise is on.
    -- MapWise (by MaeX78) is read only, in your own game; nothing of it is copied into VCF.
    function GT.dungeonList()
        local out = { { name = "Back", act = "first", hint = "Say {Select:select} to go back" } }
        local rows, seen = {}, {}
        for nm, r in pairs(db().dungeons or {}) do
            if type(nm) == "string" and type(r) == "table" and r.m then rows[#rows + 1] = { name = nm, id = r.m, x = r.x, y = r.y, sub = r.sub }; seen[nm:lower()] = true end
        end
        if not GT.findAsIGo() then pcall(function()
            local A = _G.MapWiseAPI; local recs = type(A) == "table" and type(A.Data) == "table" and A.Data.records
            if type(recs) ~= "table" then return end
            for _, r in ipairs(recs) do
                if type(r) == "table" and (r.kind == "dungeon" or r.kind == "raid") then
                    local nm = type(r.en) == "string" and r.en or r.name
                    local p = type(r.positions) == "table" and r.positions[1]
                    local z, x, y
                    if type(p) == "table" then z, x, y = tonumber(p.zone), tonumber(p.x), tonumber(p.y)
                    elseif type(r.positionText) == "string" then local a, b, c2 = r.positionText:match("^(%d+),([%d%.]+),([%d%.]+)"); z, x, y = tonumber(a), tonumber(b), tonumber(c2) end
                    if type(nm) == "string" and z and x and y and not seen[nm:lower()] then seen[nm:lower()] = true; rows[#rows + 1] = { name = nm, id = z, x = x, y = y, raid = r.kind == "raid", mw = true } end
                end
            end
        end) end
        table.sort(rows, function(a, b) return a.name:lower() < b.name:lower() end)
        for _, d in ipairs(rows) do
            out[#out + 1] = { name = d.name .. (d.raid and " (raid)" or "") .. ", " .. GT.nameOf(d.id), act = "dungeon", d = d,
                hint = "Say {Select:select} for where its entrance is" .. (d.mw and " (from MapWise, until you have been in it yourself)" or "") }
        end
        if #rows == 0 then out[#out + 1] = { name = "No dungeon known yet: an entrance is learned when you walk into it", act = "first", hint = "Say {Select:select} to go back" } end
        return out
    end
    -- v241 (from VCF 314, user 2026-12-09: "when i use the back button it threw me all the way back to the beginning of the list ... should go to the last page
    -- displayed because this list is extremely long"): every choice remembers the page and line it was made on; Back returns to them.
    function GT.backMark(def)
        local b = GT.restore; GT.restore = nil
        if b then return math.max(1, math.min(b.i, #GT.lines)) end
        return def
    end
    function GT.pick()
        local l = GT.lines[mark.i]; local e = l and l.go
        if not e then return end
        GT.backs = GT.backs or {}
        if e.name == "Back" then GT.restore = table.remove(GT.backs)
        else GT.backs[#GT.backs + 1] = { page = GT.page or 1, i = mark.i }; if #GT.backs > 20 then table.remove(GT.backs, 1) end end
        if e.act == "stop" then local only = GT.hc and not (GT.target or GT.goal); GT.it = nil; GT.target = nil; GT.goal = nil; GT.hcStop(); GT.close(); say1(only and "hot and cold is off" or "the path is off") return end
        if e.act == "pin" then   -- v316 the game's own map pin
            local t = e.t
            if GT.glowS then GT.glowS.prev = nil; GT.glowS.key = nil; GT.glowEnd(false) end
            GT.glowRefused = GT.target   -- v319 the glow leaves your plotted pin alone for this path
            local ok = pcall(function() C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(t.id, t.x, t.y)) end)
            if ok then pcall(function() C_SuperTrack.SetSuperTrackedUserWaypoint(true) end) end
            GT.close(); say1(ok and (t.name .. " is plotted on the map with the game's pin") or "the game did not take the map pin") return
        end
        if e.act == "cancel" then GT.close(); say1("go to closed") return end
        if e.act == "way" then
            e.t.avoid = e.avoid or nil; GT.target = e.t; GT.close()
            say1(e.said .. (e.avoid and ", all on land" or "") .. ". It turns off when you get there"); GT.markTip() return
        end
        if e.act == "dungeons" then GT.page = 1; build(GT.dungeonList()); mark.i = GT.backMark(1); lightUp(GT.lines) return end
        if e.act == "zmaps" then   -- v268 ZENMAPS: every dungeon map
            local rows = { { name = "Back", act = "first", hint = "Say {Select:select} to go back" } }
            for _, n in ipairs(QG.zm("List") or {}) do rows[#rows + 1] = { name = n, act = "zmap", hint = "Say {Select:select} to open this map" } end
            GT.page = 1; build(rows); mark.i = GT.backMark(math.min(2, #rows)); lightUp(GT.lines) return
        end
        if e.act == "zmap" then GT.close(); if QG.zm("Open", e.name) then QG.zmTold() else say1("ZenMaps has no map called " .. e.name) end return end   -- v268
        if e.act == "dungeon" then
            local d = e.d
            GT.setGoal({ id = d.id, name = "the entrance of " .. d.name, city = GT.nameOf(d.id), x = d.x, y = d.y, sub = d.sub, noPath = true, said = 0 }) return
        end
        if e.act == "markname" then
            local c, x = GT.here()
            if not (c and x) then say1("go to does not know where you are, so nothing can be marked here") return end
            GT.naming = c
            local box = GT.searchBox(); box:SetText(""); box:Show(); box:ClearFocus()
            GT.close()
            padOpen(box, nil, "goto")
            lightUp(padSlots())
            say1("the name for this spot: spell it on the letter pad and say Done, or say {Dictation:dictation} and speak it, then say {Dictation Send:send} or {Keypad Enter:enter}")
            return
        end
        if e.act == "first" then GT.page = 1; build(GT.first(GT.here())); mark.i = GT.backMark(2); lightUp(GT.lines) return end
        if e.act == "worldtop" then GT.page = 1; build(GT.levels("world")); mark.i = 1; lightUp(GT.lines) return end
        if e.act == "here" then
            if not e.city then say1("go to does not know where you are: choose World, FIND PERSON or Search") return end
            GT.page = 1; build(GT.zoneRows(e.city)); mark.i = 1; lightUp(GT.lines) return
        end
        if e.act == "open" then GT.page = 1; build(e.fn()); mark.i = GT.backMark(1); lightUp(GT.lines) return end   -- v357
        if e.act == "persons" then GT.page = 1; build(GT.listOf(GT.everything({ npcs = true, friends = true, guild = true }), "nobody learned yet")); mark.i = 1; lightUp(GT.lines) return end
        if e.act == "search" then
            GT.naming = nil; GT.only, GT.onlyBack = e.only, e.back   -- v357 Search in FIND PERSON looks through people, in ENEMIES through enemies
            local box = GT.searchBox(); box:SetText(""); box:Show(); box:ClearFocus()
            GT.close()
            padOpen(box, nil, "goto")
            lightUp(padSlots())
            say1("search: spell it on the letter pad and say Done, or say {Dictation:dictation} and speak it, then say {Dictation Send:send} or {Keypad Enter:enter}")
            return
        end
        if e.act == "to" then
            local it = e.item
            GT.setGoal({ id = it.city.id, name = it.name, city = it.city.name, x = it.x, y = it.y, rough = it.rough, said = 0, sub = it.sub, noPath = it.crit }, "path to " .. it.name)
            return
        end
        if e.act == "cont" then GT.page = 1; build(GT.levels("cont", e.val)); mark.i = 1; lightUp(GT.lines) return end
        if e.act == "zone" then GT.page = 1; build(GT.levels("zone", e.val)); mark.i = 1; lightUp(GT.lines) return end
        if e.act == "city" then GT.page = 1; build(GT.zoneRows(e.city)); mark.i = GT.backMark(1); lightUp(GT.lines) return end
        if e.act == "markmenu" then
            local out = { { name = "Back", act = "city", city = e.city, hint = "Say {Select:select} to go back" } }
            for _, p in ipairs(PLACES) do out[#out + 1] = { name = p, act = "mark", city = e.city, place = p, hint = "Say {Select:select} to save where you stand as the " .. p } end
            GT.page = 1; build(out); mark.i = 1; lightUp(GT.lines) return
        end
        if e.act == "mark" then
            local c, x, y = GT.here()
            if not (c and x and c.id == e.city.id) then say1("stand in " .. e.city.name .. " to mark a spot there") return end
            GT.learnPlace(e.place)
            GT.close(); say1("saved: the " .. e.place .. " of " .. c.name .. " is where you stand") return
        end
        if e.act == "group" then
            local out = { { name = "Back", act = "city", city = e.city, hint = "Say {Select:select} to go back" } }
            local names = {}
            local src = (e.kind == "friends" or e.kind == "guild" or e.kind == "group") and GT.kindTable(e.kind, e.city.id) or ((db()[e.kind] or {})[e.city.id] or {})
            for n, r in pairs(src) do
                if (e.kind ~= "areas" or r[3] >= 5) and ((e.kind ~= "friends" and e.kind ~= "guild" and e.kind ~= "group") or GT.valid(e.kind, n, r)) then names[#names + 1] = n end
            end
            table.sort(names, function(a, b) return a:lower() < b:lower() end)
            for _, n in ipairs(names) do
                local town = (e.kind == "friends" or e.kind == "guild" or e.kind == "group") and type(src[n]) == "table" and src[n].sub
                out[#out + 1] = (e.kind == "areas") and { name = n, act = "area", city = e.city, area = n, hint = "Say {Select:select} to light the path to the middle of " .. n }
                    or { name = n .. (town and (", " .. town) or ""), act = "spot", kind = e.kind, city = e.city, place = n, hint = "Say {Select:select} to light the path" }
            end
            GT.page = 1; build(out); mark.i = 1; lightUp(GT.lines) return
        end
        if e.act == "crit" then
            local out = { e.back and GT.backRow(e.back) or { name = "Back", act = "city", city = e.city, hint = "Say {Select:select} to go back" }, GT.searchRow(e.back and "foes" or nil, e.back) }
            local hc, hx, hy = GT.here()
            local rows = {}
            local members = e.type and GT.critTypes()[e.type] or { e.place }
            for mid, list in pairs(db().npcs or {}) do
              for _, who in ipairs((not e.onlyZone or e.onlyZone == mid) and members or {}) do
                local r = type(list) == "table" and list[who]
                if type(r) == "table" and GT.foe(r) then
                    local mname = GT.nameOf(mid)
                    local w, h = GT.size(mid)
                    local kind = e.type and GT.critGroups()[who] and GT.critGroups()[who].kind or who
                    for _, q in ipairs(GT.critSpots(mid, r)) do
                        local here = (hc and hx and hc.id == mid) and true or false   -- always true or false, so the sort below is steady
                        local yd = here and math.floor(math.sqrt(((q[1] - hx) * w) ^ 2 + ((q[2] - hy) * h) ^ 2) + 0.5) or nil
                        rows[#rows + 1] = { here = here, yd = yd, zone = mname, row = { name = kind .. GT.lvText(q.lo, q.hi, q.sk) .. ", " .. (q.sub and (q.sub .. ", ") or "") .. mname .. (yd and (QG.tr(", {0} yards"):gsub("{0}", function() return tostring(yd) end)) or ""),
                            act = "critspot", id = mid, zone = mname, place = who, x = q[1], y = q[2], hint = "Say {Select:select} to be led to where " .. who .. " is seen" } }
                    end
                end
              end
            end
            table.sort(rows, function(a, b)
                if a.here ~= b.here then return a.here and true or false end
                if a.yd and b.yd then return a.yd < b.yd end
                return a.zone:lower() < b.zone:lower()
            end)
            for _, r in ipairs(rows) do out[#out + 1] = r.row end
            GT.page = 1; build(out); mark.i = 1; lightUp(GT.lines) return
        end
        if e.act == "critspot" then   -- v309 the path stops 40 yards short, in range without running into them
            GT.setGoal({ id = e.id, name = e.place, city = e.zone, x = e.x, y = e.y, rough = false, said = 0, seen = true, noPath = true }) return   -- v242 (from VCF 315) the Bestiary says where, no path
        end
        if e.act == "spot" then
            local s = GT.kindTable(e.kind, e.city.id)[e.place]
            if not s then return end
            GT.setGoal({ id = e.city.id, name = e.place, city = e.city.name, x = s[1], y = s[2], rough = false, said = 0, sub = s.sub, noPath = (e.kind == "npcs" and GT.foe(s)) and true or nil }, "path to " .. e.place .. ". It turns off when you get there") return
        end
        if e.act == "area" then
            local r = ((db().areas or {})[e.city.id] or {})[e.area]
            if not (r and r[3] > 0) then return end
            GT.setGoal({ id = e.city.id, name = e.area, city = e.city.name, x = r[1] / r[3], y = r[2] / r[3], rough = false, said = 0, sub = e.area }, "path to " .. e.area .. ". It turns off when you get there") return
        end
        if e.act == "place" then
            local _, hx, hy = GT.here()
            local x, y, rough, src, sub = GT.spot(e.city.id, e.place, hx, hy)
            if e.sx then x, y, rough, src, sub = e.sx, e.sy, false, nil, e.ssub end   -- v231 the exact spot of the row chosen
            if not x then say1("the " .. e.place .. "'s spot is not known yet: stand at it, say {Go To:go to} and choose Mark where I stand") return end
            GT.setGoal({ id = e.city.id, name = e.place, city = e.city.name, x = x, y = y, rough = rough, said = 0, src = src, sub = sub }, "path to the " .. e.place .. (rough and " (rough spot)" or ""))
        end
    end
    -- the lighted path on the minimap and the world map
    local DIAM = { outdoor = { 466 + 2 / 3, 400, 333 + 1 / 3, 266 + 2 / 3, 200, 133 + 1 / 3 }, indoor = { 300, 240, 180, 120, 80, 50 } }
    local function holder(parent) local f = CreateFrame("Frame", nil, parent); f:SetSize(1, 1); f:EnableMouse(false); f.l = {}; return f end
    local function hex(v, d) v = type(v) == "string" and v:match("^%x%x%x%x%x%x$") or d; return { tonumber(v:sub(1, 2), 16) / 255, tonumber(v:sub(3, 4), 16) / 255, tonumber(v:sub(5, 6), 16) / 255 } end
    -- v260 CIRCLING PATH (user, 2026-12-21: "rather than a color change for the path you could do a design change. different shape", "arrowheads"): where the way
    -- goes round and round, a tower's ramp, the dashes become arrowheads that point and move the way to go, in the path's own colour.
    local function drawPath(f, pts, now, u, r, g, b, al, thin)   -- thin: line thickness times this (v320 the minimap: 0.5)
        local cfg = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}
        local HUE = { up = hex(cfg.up, "ff993d"), down = hex(cfg.down, "b48cff"), drop = hex(cfg.drop, "ff4d4d") }
        -- v229 (= VCF v297; user, 2026-12-04: "if it is an uncertain path, or unknown, can we choose a differing path color for those? so I know which are certain and
        -- which are exploratory"): a piece GO TO is guessing (a straight line where you have not walked) has its own colour, picked in the Control Panel
        local GUESS = hex(cfg.guess, "da8436")
        local HOPC = hex(cfg.hop, "ff2a2a")   -- v321 the hop way's own colour (Control Panel)
        local segs, total = {}, 0
        for i = 1, #pts - 1 do
            local a, c = pts[i], pts[i + 1]
            local len = math.sqrt((c[1] - a[1]) ^ 2 + (c[2] - a[2]) ^ 2)
            if len > 0 then segs[#segs + 1] = { a = a, c = c, s = total, len = len, hue = a.hue and HUE[a.hue], circ = a.hue == "circ", guess = a.guess, hop = a.hop }; total = total + len end
        end
        local dash, period = 7 * u, 13 * u
        local n = 0
        -- v320 (user, 2026-12-10: "one way sequential toward the target instead of just blinking"): the dashes are counted from the PLACE's end, so they
        -- march steadily toward the place and never jump when the front of the way changes as you walk
        local c0 = (-(now * 24 * u)) % period
        local d = ((total - c0) % period) - period
        while d < total and n < 120 do
            local d0, d1 = math.max(d, 0), math.min(d + dash, total)
            for _, sg in ipairs(segs) do
                local s0, s1 = math.max(d0, sg.s), math.min(d1, sg.s + sg.len)
                if s1 > s0 and not sg.circ then
                    n = n + 1
                    local ln = f.l[n]; if not ln then ln = f:CreateLine(nil, "OVERLAY"); ln:SetColorTexture(1, 1, 1, 1); f.l[n] = ln end
                    local t0, t1 = (s0 - sg.s) / sg.len, (s1 - sg.s) / sg.len
                    ln:SetStartPoint("CENTER", f, sg.a[1] + (sg.c[1] - sg.a[1]) * t0, sg.a[2] + (sg.c[2] - sg.a[2]) * t0)
                    ln:SetEndPoint("CENTER", f, sg.a[1] + (sg.c[1] - sg.a[1]) * t1, sg.a[2] + (sg.c[2] - sg.a[2]) * t1)
                    local hc = sg.hue or (sg.hop and HOPC) or (sg.guess and GUESS)
                    ln:SetThickness((sg.hue and 5 or 4) * u * (thin or 1)); ln:SetVertexColor(hc and hc[1] or r, hc and hc[2] or g, hc and hc[3] or b, al); ln:Show()
                end
            end
            d = d + period
        end
        local any = false
        for _, sg in ipairs(segs) do if sg.circ then any = true break end end
        if any then
            local function at(dd)   -- the point dd along the way, and its piece
                dd = math.max(0, math.min(total, dd))
                for i, sg in ipairs(segs) do
                    if dd <= sg.s + sg.len or i == #segs then local t = math.min(1, (dd - sg.s) / sg.len); return sg.a[1] + (sg.c[1] - sg.a[1]) * t, sg.a[2] + (sg.c[2] - sg.a[2]) * t, sg end
                end
            end
            local arm, gap = 6.5 * u, 12 * u
            local dd = (total - ((-(now * 24 * u)) % gap)) % gap   -- they move with the dashes, toward the place
            while dd <= total and n < 118 do
                local x, y, sg = at(dd)
                if sg.circ then
                    local bx, by = at(dd - 3 * u); local ax, ay = at(dd + 3 * u)
                    local dx, dy = ax - bx, ay - by
                    local dl = math.sqrt(dx * dx + dy * dy)
                    if dl > 0 then
                        dx, dy = dx / dl, dy / dl
                        for side = -1, 1, 2 do   -- two arms going back from the tip, 38 degrees either side
                            local ca, sa = math.cos(math.rad(38)), side * math.sin(math.rad(38))
                            n = n + 1
                            local ln = f.l[n]; if not ln then ln = f:CreateLine(nil, "OVERLAY"); ln:SetColorTexture(1, 1, 1, 1); f.l[n] = ln end
                            ln:SetStartPoint("CENTER", f, x, y)
                            ln:SetEndPoint("CENTER", f, x - (dx * ca - dy * sa) * arm, y - (dx * sa + dy * ca) * arm)
                            ln:SetThickness(3 * u); ln:SetVertexColor(r, g, b, al); ln:Show()
                        end
                    end
                end
                dd = dd + gap
            end
        end
        for k = n + 1, #f.l do f.l[k]:Hide() end
        f:Show()
    end
    -- v260 the minimap is flat, so whole rings would lie on top of each other: of a tower, only the next half turn is drawn, and it moves along with you
    function GT.twAhead(pts, w, h)
        local run, out = 0, {}
        for i = 1, #pts do
            local a, c = pts[i], pts[i + 1]
            out[i] = a
            if a.tw and c and c.tw and not a.drop then
                local len, lim = GT.twDist(a[1] * w, a[2] * h, c[1] * w, c[2] * h), math.pi * (a.r or 8)
                if run + len >= lim then
                    local left = 0
                    for k = i, #pts - 1 do if pts[k].tw and pts[k + 1].tw then left = left + GT.twDist(pts[k][1] * w, pts[k][2] * h, pts[k + 1][1] * w, pts[k + 1][2] * h) end end
                    if run + left <= lim * 1.25 then return pts end   -- nearly out: the rest, with the way on from it
                    local f = len > 0 and (lim - run) / len or 0
                    out[i + 1] = { a[1] + (c[1] - a[1]) * f, a[2] + (c[2] - a[2]) * f }
                    return out
                end
                run = run + len
            end
        end
        return pts
    end
    local function color()
        local c = type(ZENVCI_GOTO) == "table" and type(ZENVCI_GOTO.color) == "string" and ZENVCI_GOTO.color:match("^%x%x%x%x%x%x$") or "2ee6d6"
        return tonumber(c:sub(1, 2), 16) / 255, tonumber(c:sub(3, 4), 16) / 255, tonumber(c:sub(5, 6), 16) / 255
    end
    local function where(face, ex, ny)   -- a direction in words from yards east / north
        local fwdE, fwdN = -math.sin(face), math.cos(face)
        local rightE, rightN = math.cos(face), math.sin(face)
        local f, rt = ex * fwdE + ny * fwdN, ex * rightE + ny * rightN
        local ang = math.deg(math.atan2(rt, f))
        if math.abs(ang) <= 25 then return "ahead" elseif math.abs(ang) >= 150 then return "behind you"
        elseif ang > 0 then return ang < 70 and "ahead and to the right" or "to your right" else return ang > -70 and "ahead and to the left" or "to your left" end
    end
    function GT.off() return type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO.off end
    -- v244 (user: "LEARN PATHS FROM MY OWN EXPLORATION and use pathing even for unknown areas ... folks can choose which way their map learns")
    function GT.noLearn()   -- v246 each character's own choice (by its ID), else the default
        local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or nil
        if not g then return false end
        local c = type(g.nolearnc) == "table" and UnitGUID and g.nolearnc[UnitGUID("player") or ""]
        if c ~= nil then return c end
        return g.nolearn and true or false
    end
    function GT.noRough() return type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO.norough end
    -- v263 (user: "OPTIONS! People play in different ways"): each character chooses (by its ID, else the default)
    --  * findasigo: show only the places I have found myself (nothing from Questie or rough spots) or fill the unknown in from Questie when it is installed
    --  * ownc: this character keeps its OWN map (starts empty) or shares the one map every character adds to
    local function perChar(key, default)
        local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or nil
        if not g then return false end
        local c = type(g[key]) == "table" and UnitGUID and g[key][UnitGUID("player") or ""]
        if c ~= nil then return c end
        return default and g[default] and true or false
    end
    function GT.findAsIGo() return perChar("findc", "findasigo") end
    function GT.ownMap() return perChar("ownc", nil) end
    -- v232 GO TO TINGS (user, 2026-12-08, their design): while GO TO leads you, sounds placed in your headphones. TURN COMING UP: three rising tings
    -- (D F A, getting louder) from the side of the turn, about one second before it at your own speed. TURN NOW: one ting (C) from that side. ON THE RIGHT
    -- WAY: a D major chord from the middle once the turn is done (or you came back from the wrong way). WRONG WAY: a deep tone while you head away from
    -- the path. ARRIVED: "da da DAHHHH" (G, A, D major). Left and right only. Its own tick box (on to start), an octave (lower, middle, higher), a
    -- speed (normal, faster, fastest) and a volume (10% to 150%) chosen in the Control Panel; every choice is its own ready-made file in the tings folder, on the Sound Effects channel.
    function GT.tingCfg()
        local g = type(ZENVCI_GOTO) == "table" and type(ZENVCI_GOTO.ting) == "table" and ZENVCI_GOTO.ting or {}
        local oct = (g.oct == "lo" or g.oct == "hi") and g.oct or "mid"
        local vol = math.floor((tonumber(g.vol) or 100) / 10 + 0.5) * 10
        local spd = (g.spd == "s2" or g.spd == "s3") and g.spd or "s1"   -- the speed: normal, faster (1.5), fastest (2); the notes keep their pitch
        return g.on ~= false, oct, math.max(10, math.min(150, vol)), spd
    end
    function GT.playTing(kind)
        local on, oct, vol, spd = GT.tingCfg()
        if not on then return end
        pcall(PlaySoundFile, string.format("Interface\\AddOns\\ZenVCIExport\\tings\\ting_%s_%s_%s_%03d.mp3", kind, oct, spd, vol), "SFX")
        if type(ZenVCIExportDB) == "table" then ZenVCIExportDB._tingLast = date("%H:%M:%S") .. " " .. kind end   -- for checking it works
    end
    function GT.along(P, d)   -- the point d yards along the path P (east, north yards from you)
        if d <= 0 then return P[1][1], P[1][2] end
        local acc = 0
        for i = 1, #P - 1 do
            local a, b = P[i], P[i + 1]
            local L = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
            if L > 0 and acc + L >= d then local f = (d - acc) / L; return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f end
            acc = acc + L
        end
        return P[#P][1], P[#P][2]
    end
    function GT.bendAt(P, d)   -- how far the path turns at d yards (degrees, + = left), from the 8 yards before it to the 8 after (the walkways are 4-yard squares: a zigzag is no turn)
        local x0, y0 = GT.along(P, math.max(0, d - 8)); local x1, y1 = GT.along(P, d); local x2, y2 = GT.along(P, d + 8)
        local ie, inn, oe, on = x1 - x0, y1 - y0, x2 - x1, y2 - y1
        if ie * ie + inn * inn < 0.09 or oe * oe + on * on < 0.09 then return 0, x1, y1 end
        return math.deg(math.atan2(ie * on - inn * oe, ie * oe + inn * on)), x1, y1
    end
    function GT.ting(pts, px, py, w, h, face, total, t, spd)
        if not GT.tingCfg() then return end
        -- v239 (from VCF 312, user 2026-12-09: "the tings should be off when it doesnt know the path"): when the whole way is a guess (a straight
        -- line, nothing walked), no TURN NOW, ON THE RIGHT WAY or WRONG WAY. ARRIVED and "Destination reached" still come at the end.
        local known = false
        for i = 1, #pts - 1 do if not pts[i].guess then known = true break end end
        if not known then GT.ts = nil return end
        local now = GetTime()
        local TS = GT.ts
        if not TS or TS.target ~= t then TS = { target = t }; GT.ts = TS end
        -- the last 10 yards you walked go in front of the path, so "before the turn" is the way you really came (the path itself starts where you stand)
        local X, Y = px * w, py * h
        TS.trail = TS.trail or {}
        local tr = TS.trail
        if #tr == 0 or math.sqrt((X - tr[#tr][1]) ^ 2 + (Y - tr[#tr][2]) ^ 2) > 0.5 then tr[#tr + 1] = { X, Y } end
        local P, base = {}, 0
        for i = #tr - 1, 1, -1 do
            base = base + math.sqrt((tr[i + 1][1] - tr[i][1]) ^ 2 + (tr[i + 1][2] - tr[i][2]) ^ 2)
            if base > 10 then for k = 1, i - 1 do table.remove(tr, 1) end break end
        end
        base = 0
        for i = 1, #tr - 1 do P[#P + 1] = { tr[i][1] - X, -(tr[i][2] - Y) }; base = base + math.sqrt((tr[i + 1][1] - tr[i][1]) ^ 2 + (tr[i + 1][2] - tr[i][2]) ^ 2) end
        for _, p in ipairs(pts) do P[#P + 1] = { (p[1] - px) * w, -(p[2] - py) * h } end
        if #P < 2 or total < 1 then return end
        -- how far you face from the path a few yards ahead
        local fe, fn = -math.sin(face), math.cos(face)
        local ax, ay = GT.along(P, base + math.min(6, total))
        local al = math.sqrt(ax * ax + ay * ay)
        local off = 0
        if al > 0.5 then off = math.deg(math.acos(math.max(-1, math.min(1, (ax * fe + ay * fn) / al)))) end
        -- v334 THE START CUE (user, 2026-12-15: "the initial cue to get me facing the right way should be immediate, once it is seen that I am not facing
        -- the right way ... it really only needs to be done at the start of the trip"): at the start of a trip only, the moment you face more than 45 degrees
        -- from the line, the turn ting for the side the line is on, at once (one ting for a lean, two for 60 degrees or more, as at a corner). Facing along the
        -- line (within 25 degrees) then gives ON THE RIGHT WAY. Already facing it, or 6 yards walked: the start is over and the tings are as before.
        if not TS.start then TS.start = { X = X, Y = Y } end
        local ST = TS.start
        if not ST.done then
            if math.sqrt((X - ST.X) ^ 2 + (Y - ST.Y) ^ 2) > 6 then ST.done = true
            elseif al > 0.5 then
                if not ST.cued and off > 45 then
                    ST.cued = true
                    local side = (fe * ay - fn * ax) > 0 and "L" or "R"
                    GT.playTing("now" .. side)
                    if off >= 60 then C_Timer.After(0.18, function() GT.playTing("now" .. side) end) end
                    return
                elseif ST.cued and off < 25 then ST.done = true; GT.playTing("right") return
                elseif not ST.cued then ST.done = true end
            end
        end
        -- WRONG WAY: moving, and more than 120 degrees off the path, for over a second and a half; again every 4 seconds while it lasts
        if spd > 0.5 and off > 120 then
            TS.wrongSince = TS.wrongSince or now
            if now - TS.wrongSince > 1.5 and now - (TS.wrongAt or -999) > 4 then TS.wrongAt = now; TS.wasWrong = true; TS.bend = nil; GT.playTing("wrong") end
            return
        end
        TS.wrongSince = nil
        if TS.wasWrong and off < 45 then TS.wasWrong = nil; TS.pending = nil; GT.playTing("right") return end
        -- the next turn: the first place within 45 yards where the path bends more than 35 degrees (the sharpest point of that bend). Only once you have
        -- walked 6 yards (so "before the turn" is the way you came), and not in the last 8 yards (the place itself takes over there)
        -- v239 (from VCF 312, user 2026-12-09: "the tings should be the same data as the minimap path right? they contradicted one another"): a turn and its side are
        -- measured on the DRAWN path only, from the first walked square on, so the ting always agrees with the minimap. Before, the 10 yards you walked and the
        -- short piece from where you stand to the first walked square were part of it, and coming in at an angle (the Crossroads ramp) gave the other side.
        -- The drawn squares you have passed (the last 12 yards of them, not your own walk) stay in front of it, so a turn stays measured right up to the corner.
        local first = 1
        if #pts > 1 and math.abs(pts[1][1] - px) < 1e-9 and math.abs(pts[1][2] - py) < 1e-9 then first = 2 end   -- where you stand is not a square: skipped
        local F1 = pts[first]
        local FX, FY = F1[1] * w, F1[2] * h
        TS.path = TS.path or {}
        local pp = TS.path
        if #pp == 0 or math.sqrt((FX - pp[#pp][1]) ^ 2 + (FY - pp[#pp][2]) ^ 2) > 0.5 then pp[#pp + 1] = { FX, FY } end
        local back = 0
        for i = #pp - 1, 1, -1 do
            back = back + math.sqrt((pp[i + 1][1] - pp[i][1]) ^ 2 + (pp[i + 1][2] - pp[i][2]) ^ 2)
            if back > 12 then for k = 1, i - 1 do table.remove(pp, 1) end break end
        end
        local Q, qb = {}, 0
        for i = 1, #pp - 1 do Q[#Q + 1] = { pp[i][1] - X, -(pp[i][2] - Y) }; qb = qb + math.sqrt((pp[i + 1][1] - pp[i][1]) ^ 2 + (pp[i + 1][2] - pp[i][2]) ^ 2) end
        for i = first, #pts do Q[#Q + 1] = { (pts[i][1] - px) * w, -(pts[i][2] - py) * h } end
        local bend
        local lim = (#Q >= 2) and math.min(total - 8, 45) or 0
        -- v320 the search starts up to 4 yards BEHIND the first drawn point (on the drawn points you have just passed), so a corner stays seen right up to you:
        -- the way now starts at the known point up to 1.5 yards ahead of you, and a corner closer than that was never found, so TURN NOW never played
        local d = 1 - math.min(qb, 4)
        local function ringAt(dd)   -- v260 on the ramp of a tower the way bends all the time: only the turn into it and the turn out of it ting
            local acc = 0
            for i = first, #pts - 1 do
                acc = acc + GT.twDist(pts[i][1] * w, pts[i][2] * h, pts[i + 1][1] * w, pts[i + 1][2] * h)
                if acc >= dd then return pts[i].tw and pts[i + 1].tw end
            end
            return false
        end
        while d <= lim do
            local a = (ringAt(math.max(0.1, d - 5)) and ringAt(d + 5)) and 0 or GT.bendAt(Q, qb + d)
            if math.abs(a) > 35 then
                local best, bd = a, d
                for k = d + 1, math.min(d + 8, lim) do local a2 = GT.bendAt(Q, qb + k); if math.abs(a2) > math.abs(best) and (a2 > 0) == (best > 0) then best, bd = a2, k end end
                local _, bx, by = GT.bendAt(Q, qb + bd)
                bend = { along = bd, d = math.sqrt(bx * bx + by * by), left = best > 0, X = X + bx, Y = Y - by, sharp = math.abs(best) >= 60 }   -- d: how far the corner is from you
                -- v324 (user, 2026-12-12: "single left beep be small turn and double beep be 90 degree turn"): 35 to 60 degrees is a lean (one ting), 60 or more a corner (two)
                break
            end
            d = d + 1
        end
        if bend and TS.bend and math.sqrt((bend.X - TS.bend.X) ^ 2 + (bend.Y - TS.bend.Y) ^ 2) < 8 then bend.soon, bend.now, bend.nowAt = TS.bend.soon, TS.bend.now, TS.bend.nowAt end
        if TS.bend and TS.bend.now and not (bend and bend.now) then TS.pending = TS.pending or TS.bend.nowAt end   -- the turn is behind you
        TS.bend = bend
        -- ON THE RIGHT WAY: the turn is done and you face along the path (within 25 degrees), up to 5 seconds after TURN NOW
        if TS.pending then
            if off < 25 and now - TS.pending > 0.4 then TS.pending = nil; GT.playTing("right")
            elseif now - TS.pending > 5 then TS.pending = nil end
        end
        -- v264 THE LINE LEAVES YOU (the same note): a turn made of small bends, about 30 degrees in all, is no corner of 35, so nothing sounded and the user walked on. You were on the
        -- line (2.5 yards), you keep going, it is 3.8 yards away now and lies more than 30 degrees off to one side ahead: the turn ting for that side, once, until you are on it again
        local away = math.sqrt((FX - X) ^ 2 + (FY - Y) ^ 2)
        if away <= 2.5 then TS.onLine = true
        elseif TS.onLine and away > 3.8 then
            local onRamp = ringAt(0.1)
            if off > 30 and spd > 0.5 and not onRamp and now - (TS.lastNow or -999) > 2 then
                TS.onLine = false; TS.lastNow = now; TS.pending = now
                local side = (fe * ay - fn * ax) > 0 and "L" or "R"
                GT.playTing("now" .. side)
                if off >= 60 then C_Timer.After(0.18, function() GT.playTing("now" .. side) end) end
                return
            end
        end
        if bend then
            local side = bend.left and "L" or "R"
            -- v304 (user, 2026-12-09: "keep the turn signals right when we do need to turn, not too soon or we turn into ramp rails or trees, boulders"):
            -- only TURN NOW, at the bend itself (a quarter second of reaction time ahead of it). The TURN COMING UP tings are gone: in twisty places the
            -- turn ahead kept changing and the tings conflicted.
            -- v312 (user: "the ting feels a bit late"): half a second ahead of the bend (was a quarter), about 3.5 yards at a run
            -- v317 (user, 2026-12-10: "Let's try putting the ting AT the turn and not try to anticipate"): the half second ahead cut corners into the
            -- tents in Thunder Bluff. Now at the bend itself: within 1.5 yards, or the distance you cover between two checks when mounted, so it is never skipped.
            -- v264 (user, 2026-12-22: "i didn't get an audio cue there and i should have"; "we do need a cue or I'd have walked way past it"): the tone waited until you were
            -- within 1.5 yards of the corner ITSELF. Walk 2 yards beside the line and it never came (their own steps, replayed: 2.3 yards at Durotar 47.5, 13.5). Now it also
            -- plays when you come LEVEL with the corner along the line, up to 8 yards to the side. Test: levels/354/beside.py and replay.py
            local reach = math.max(1.5, spd * 0.12)
            if not bend.now and (bend.d <= reach or (bend.along <= reach and bend.d <= 8)) then
                bend.now, bend.nowAt = true, now; GT.playTing("now" .. side); TS.lastNow = now
                if bend.sharp then C_Timer.After(0.18, function() GT.playTing("now" .. side) end) end   -- a corner: ding-ding (the first still rings, about a second)
            end
        end
    end
    function GT.dunMarks()   -- v242 (from VCF 315) in a dungeon: the Way out, the bosses (a skull) and your own marks on the minimap, in the path's colour
        local c, px, py = GT.here()
        local f = GT.dmk
        if not (c and px and GT.isDungeon(c.id) and Minimap and Minimap:IsVisible()) then if f then f:Hide() end return end
        if not f then f = CreateFrame("Frame", nil, Minimap); f:SetAllPoints(Minimap); f:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 6); f.t = {}; GT.dmk = f end
        f:Show()
        local w, h = GT.size(c.id)
        local zoom = (Minimap:GetZoom() or 0) + 1
        local diam = (IsIndoors and IsIndoors() and DIAM.indoor or DIAM.outdoor)[zoom] or 300
        local rad = Minimap:GetWidth() / 2
        local s = rad / (diam / 2)
        local face = GetPlayerFacing and GetPlayerFacing() or 0
        local rot = GetCVar and GetCVar("rotateMinimap") == "1"
        local boss = (db().bossN or {})[c.id] or {}
        local r, g, b = color()
        local n = 0
        for name, l in pairs(db().spots[c.id] or {}) do
            if type(l) == "table" then for _, q in ipairs(l) do if type(q) == "table" and type(q[1]) == "number" and not q.own then   -- v316 own marks: only hot and cold's one dot
                local ex, ny = (q[1] - px) * w, -(q[2] - py) * h
                local sx, sy = ex, ny
                if rot then sx, sy = ex * math.cos(face) + ny * math.sin(face), -ex * math.sin(face) + ny * math.cos(face) end
                sx, sy = sx * s, sy * s
                local dd, lim = math.sqrt(sx * sx + sy * sy), rad - 8
                if dd > lim then sx, sy = sx * lim / dd, sy * lim / dd end   -- beyond the edge: kept on the edge, in its direction
                n = n + 1
                local tx = f.t[n]; if not tx then tx = f:CreateTexture(nil, "OVERLAY"); f.t[n] = tx end
                if boss[name] then tx:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull"); tx:SetVertexColor(1, 1, 1, 1); tx:SetSize(16, 16)
                else tx:SetColorTexture(r, g, b, 1); tx:SetVertexColor(1, 1, 1, 1); local z = (name == "Way out") and 12 or 9; tx:SetSize(z, z) end
                tx:ClearAllPoints(); tx:SetPoint("CENTER", f, "CENTER", sx, sy); tx:Show()
            end end end
        end
        for i = n + 1, #f.t do f.t[i]:Hide() end
    end
    -- v319 THE GLOW (user, 2026-12-10: "mapwise puts those markers over the game screen to show what you have to cross ... can we add a glow spot like that
    -- too? just a bit smaller so we dont have to keep looking between minimap and game field"). Done the way MapWise does it (its RouteWorldNavigation.lua):
    -- an add-on cannot draw on the 3D ground, so the game's own map pin is put on the NEXT CORNER of the path, the game is told to track it, and the game
    -- says where that spot is on the screen; a pulsing ring is drawn there, a bit smaller than MapWise's, in the path's colour. It moves to the next corner
    -- as you pass each one. The game setting "show in-game navigation" is switched on only while the ring shows if it was off, and back off after, the way
    -- MapWise does; switched off by you during a path, VCFI leaves it off and stops the ring for that path. Your own pin and the quest you track are put back
    -- when the path ends. MAPWISE FIRST (user: "if mapwise is using it first, let it have it"): while MapWise's world marker holds the pin, VCFI does not
    -- take it, and if MapWise starts while VCFI has it, VCFI steps back.
    function GT.glowOn() local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}; return g.noglow ~= true end
    function GT.mwHolds()
        local ok, r = pcall(function()
            local A = _G.MapWiseAPI
            local W = type(A) == "table" and A.RouteWorldNavigation
            local s = type(W) == "table" and W.session
            return type(s) == "table" and s.owned ~= nil and not s.releasing
        end)
        return ok and r
    end
    -- v337 (user's game 2026-12-15, the marker line: "the game did not keep the pin on map 1454"): read the pin back the way MapWise does
    -- (RouteWorldNavigation.lua, readWaypoint): straight from C_Map.GetUserWaypoint (MapWise never asks HasUserWaypoint), and its position either as a
    -- vector (GetXY) or as plain x and y ("native API structures can be plain x/y tables"). VCF asked HasUserWaypoint and GetXY only, so in WoW Forever it
    -- read nothing back, took its own pin away again, and the marker never showed.
    function GT.readPin()
        local wp, key
        pcall(function()
            local p = C_Map.GetUserWaypoint()
            if type(p) ~= "table" and type(p) ~= "userdata" then return end
            local id, pos, x, y = tonumber(p.uiMapID), p.position, nil, nil
            if pos ~= nil then
                local ok, a, b = pcall(function() return pos:GetXY() end)
                if ok and type(a) == "number" and type(b) == "number" then x, y = a, b
                elseif type(pos) == "table" and type(pos.x) == "number" and type(pos.y) == "number" then x, y = pos.x, pos.y end
            end
            if id and id > 0 and x and y then wp = p; key = id .. string.format(":%.4f:%.4f", x, y) end
        end)
        return wp, key
    end
    function GT.navCV() local v; pcall(function() v = (C_CVar and C_CVar.GetCVar or GetCVar)("showInGameNavigation") end); return v end
    function GT.setNavCV(v) pcall(function() (C_CVar and C_CVar.SetCVar or SetCVar)("showInGameNavigation", v) end) end
    function GT.glowRestore(S)   -- your own pin and tracking back, only while the pin is still VCFI's
        pcall(function()
            local _, k = GT.readPin()
            if S.key and k ~= S.key then return end
            if S.prev then C_Map.SetUserWaypoint(S.prev) else C_Map.ClearUserWaypoint() end
            C_SuperTrack.SetSuperTrackedUserWaypoint(S.prev and S.user and true or false)
            if S.quest and S.quest ~= 0 and C_SuperTrack.SetSuperTrackedQuestID then C_SuperTrack.SetSuperTrackedQuestID(S.quest) end
        end)
    end
    function GT.glowEnd(restore)
        local S = GT.glowS; GT.glowS = nil
        if GT.glowRing then GT.glowRing:Hide() end
        if not S then return end
        if restore then GT.glowRestore(S) end
        if S.cv and GT.navCV() == "1" then GT.setNavCV("0") end
    end
    -- v329 THE MARKER (user, 2026-12-14: "I want a triangle ... that points in the direction we are meant to be going as VCF marker"; "TWO 90S AND 1 45,
    -- THE 45 IS THE TIP OR HOWEVER THAT SLICE OF CAKE OR PIE LOOK IS"): a filled pie slice whose 45-degree tip points the way the path goes on from that
    -- corner, turned as you turn (straight ahead points up the screen, a way to your right points right). It replaces the ring, at the same spot.
    -- Its colour and size are its own (user, 2026-12-14: "a color picker for it yes, independent of the minimap's color line. and I want a small average
    -- large size choice, average being the same size as MapWise's"): MapWise's ring is 84 pixels across (radius 42), so Average is a wedge 84 long.
    GT.WEDGE_SIZES = { 56, 84, 118 }
    function GT.markR()
        local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}
        return GT.WEDGE_SIZES[(GT.msizeLive or tonumber(g.msize) or 1) + 1] or 84   -- v252 a size said or ticked on the MIC IS box counts at once
    end
    -- v252 (user, 2026-12-14: "should also be on the MIC IS... so user can judge if that size is a good size without having to open and close control panel";
    -- "the tooltip size yes has voiced commands that are instant"): MARKER SMALL, MARKER AVERAGE and MARKER LARGE change the marker at once. VCF saves
    -- the choice too, so the next reload keeps it.
    -- (user, 2026-12-14: "update the FAQ and Helper On Screen tips too"): once a session, when a path lights up with the marker on, how to change its size
    function GT.markTip()
        if GT.markTold or not GT.glowOn() then return end
        GT.markTold = true
        say1("Say {Marker Small:marker small}, {Marker Average:marker average} or {Marker Large:marker large} to change the size of the VCFI MARKER")
    end
    function GT.setMarkSize(k, word)
        GT.msizeLive = k
        say1("VCFI MARKER size: " .. word)
    end
    function GT.markColor()
        local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}
        local c = type(g.mark) == "string" and g.mark:match("^%x%x%x%x%x%x$") or "2ee6d6"
        return tonumber(c:sub(1, 2), 16) / 255, tonumber(c:sub(3, 4), 16) / 255, tonumber(c:sub(5, 6), 16) / 255
    end
    function GT.wedgeRays(R) return math.max(12, math.ceil(2 * R * math.sin(math.rad(22.5)) / 1.6) + 1) end   -- close enough to look filled at any size
    function GT.wedgeDir(W)   -- the way on from the corner, on the screen: x right, y up; straight up when the game does not tell which way you face
        local face; pcall(function() face = GetPlayerFacing() end)
        if type(face) ~= "number" or not (W.ue and W.un) then return 0, 1 end
        local fwdE, fwdN = -math.sin(face), math.cos(face)
        local rightE, rightN = math.cos(face), math.sin(face)
        local f, rt = W.ue * fwdE + W.un * fwdN, W.ue * rightE + W.un * rightN
        local l = math.sqrt(f * f + rt * rt); if l < 1e-6 then return 0, 1 end
        return rt / l, f / l
    end
    function GT.wedgePoints(sx, sy, R)   -- tip, the two back corners and the rays that fill it, around the centre of the frame
        R = R or 84
        local N = GT.wedgeRays(R)
        local tx, ty = sx * R * 0.6, sy * R * 0.6   -- the tip a little ahead of the corner, the body behind it
        local out = {}
        local half = math.rad(22.5)
        for i = 0, N - 1 do
            local a = -half + 2 * half * i / (N - 1)
            local bx, by = -sx, -sy   -- back from the tip, turned by a
            local rx, ry = bx * math.cos(a) - by * math.sin(a), bx * math.sin(a) + by * math.cos(a)
            out[#out + 1] = { tx, ty, tx + rx * R, ty + ry * R }
        end
        return out
    end
    -- v335 (user, 2026-12-15: "Yes, change it"): WoW Forever often says the pin's place on the screen is not valid even when it is (MapWise:
    -- "This client can report Invalid even with a live, correctly projected target"). Then the marker shows only when the game's own distance to the pin
    -- agrees with the real distance. VCF used to work that out from its own map sizes; MapWise uses the game's world positions, and so does VCF now:
    -- you and the corner both turned into world yards by the game itself. nil when the game does not give them (then VCF's own distance is used).
    function GT.worldDist(W)
        local d
        pcall(function()
            local function xy(v) if v and v.GetXY then return v:GetXY() end; if v then return v.x, v.y end end
            local c1, tw = C_Map.GetWorldPosFromMapPos(W.id, CreateVector2D(W.x, W.y))
            local pos = C_Map.GetPlayerMapPosition(W.id, "player")
            local px, py = xy(pos)
            if not (px and py) then return end
            local c2, pw = C_Map.GetWorldPosFromMapPos(W.id, CreateVector2D(px, py))
            local ax, ay = xy(tw); local bx, by = xy(pw)
            if c1 and c1 == c2 and ax and bx then d = math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end
        end)
        return d
    end
    function GT.glowDraw(W, r, g, b)
        local f = GT.glowRing
        if not f then
            f = CreateFrame("Frame", nil, UIParent); f:SetSize(96, 96); f:EnableMouse(false); f:SetFrameStrata("HIGH"); f.lines = {}
            f.t0 = GetTime(); GT.glowRing = f
        end
        local nav
        local ok = pcall(function()
            if C_Navigation.HasValidScreenPosition() ~= true or C_Navigation.WasClampedToScreen() ~= false then return end
            local st = C_Navigation.GetTargetState()
            local dd = C_Navigation.GetDistance and C_Navigation.GetDistance()
            local ex = GT.worldDist(W) or W.dist   -- v335 the distance in the game's own world yards, as MapWise works it out
            if st == 1 or st == 2 or (st == 0 and type(dd) == "number" and math.abs(dd - ex) <= math.max(2, ex * 0.03)) then nav = C_Navigation.GetFrame() end   -- v321 MapWise's check: the game's own distance within 2 yards (3% when far)
        end)
        if not (ok and nav) then
            f:Hide()
            GT.mdiagNoNav = GT.mdiagNoNav or GetTime()
            if GetTime() - GT.mdiagNoNav > 2 then
                local v, cl, st, dd
                pcall(function() v = C_Navigation.HasValidScreenPosition(); cl = C_Navigation.WasClampedToScreen(); st = C_Navigation.GetTargetState(); dd = C_Navigation.GetDistance() end)
                GT.mdiag("nav", "pin placed but the game gives no place on the screen for it (valid " .. tostring(v) .. ", at the screen edge " .. tostring(cl) .. ", state " .. tostring(st)
                    .. ", game distance " .. tostring(dd and math.floor(dd + 0.5)) .. ", VCF distance " .. tostring(math.floor((GT.worldDist(W) or W.dist) + 0.5)) .. ")")
            end
            return
        end
        GT.mdiagNoNav = nil
        if not f:IsShown() then GT.mdiag("shown", "shown on the screen") end
        local R = GT.markR()
        if f.R ~= R then   -- the size chosen in the Control Panel: enough lines to fill it
            f.R = R; f.sx = nil; f.col = nil; f:SetSize(R * 2, R * 2)
            local N = GT.wedgeRays(R)
            for i = #f.lines + 1, N do local ln = f:CreateLine(nil, "OVERLAY"); ln:SetThickness(3.5); f.lines[i] = ln end
            for i, ln in ipairs(f.lines) do if i <= N then ln:Show() else ln:Hide() end end
        end
        if f.col ~= (r .. ":" .. g .. ":" .. b) then
            f.col = r .. ":" .. g .. ":" .. b
            for _, ln in ipairs(f.lines) do ln:SetColorTexture(r, g, b, 1) end
        end
        local sx, sy = GT.wedgeDir(W)
        if f.sx ~= sx or f.sy ~= sy then
            f.sx, f.sy = sx, sy
            local P = GT.wedgePoints(sx, sy, R)
            for i, q in ipairs(P) do f.lines[i]:SetStartPoint("CENTER", f, q[1], q[2]); f.lines[i]:SetEndPoint("CENTER", f, q[3], q[4]) end
        end
        pcall(function() f:ClearAllPoints(); f:SetPoint("CENTER", nav, "CENTER"); f:SetFrameLevel((nav:GetFrameLevel() or 0) + 1) end)
        f:SetAlpha(0.25 + 0.65 * (1 + math.cos((GetTime() - f.t0) * 2 * math.pi / 2.4)) * 0.5)
        f:Show()
    end
    -- v332 where the game's pin can go for a spot on a GO TO map, found the way MapWise finds it (RouteWorldNavigation.lua, W:Project): the spot in world
    -- yards, then the GO TO map itself, the map you stand on and the map the pin went on last, each only if the game lets a pin go on it and the point comes
    -- back within 2 yards of the spot; else the map the game picks for that spot. Before, VCF tried only the GO TO map and gave up when that one refused.
    function GT.pinPoint(W, S)
        local function xy(v)
            if type(v) ~= "table" and type(v) ~= "userdata" then return end
            local ok, x, y = pcall(function() return v:GetXY() end)
            if ok and type(x) == "number" and type(y) == "number" then return x, y end
            if type(v.x) == "number" and type(v.y) == "number" then return v.x, v.y end
        end
        local function can(id) local ok, r = pcall(C_Map.CanSetUserWaypointOnMap, id); return ok and r == true end
        local cont, wpos
        pcall(function() cont, wpos = C_Map.GetWorldPosFromMapPos(W.id, CreateVector2D(W.x, W.y)) end)
        local wx, wy = xy(wpos)
        if not (type(cont) == "number" and wx and C_Map.GetMapPosFromWorldPos) then
            if can(W.id) then return { map = W.id, x = W.x, y = W.y } end
            return nil
        end
        local function cand(over)
            local id, pos
            local ok = pcall(function() if over then id, pos = C_Map.GetMapPosFromWorldPos(cont, wpos, over) else id, pos = C_Map.GetMapPosFromWorldPos(cont, wpos) end end)
            if not ok or type(id) ~= "number" or id <= 0 then return nil end
            local x, y = xy(pos)
            if not (x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1) or not can(id) then return nil end
            local c2, back
            pcall(function() c2, back = C_Map.GetWorldPosFromMapPos(id, CreateVector2D(x, y)) end)
            local bx, by = xy(back)
            if c2 ~= cont or not bx or math.sqrt((bx - wx) ^ 2 + (by - wy) ^ 2) > 2 then return nil end
            return { map = id, x = x, y = y }
        end
        local ids, seen = {}, {}
        local function add(id) if type(id) == "number" and id > 0 and not seen[id] then seen[id] = true; ids[#ids + 1] = id end end
        add(W.id)
        local best; pcall(function() best = C_Map.GetBestMapForUnit("player") end); add(best)
        if S and S.pmap then add(S.pmap) end
        local up = W.id   -- then the maps above it (a city refuses the pin: its zone, then the continent)
        for _ = 1, 3 do local info; pcall(function() info = C_Map.GetMapInfo(up) end); up = info and info.parentMapID; if not up or up <= 0 then break end; add(up) end
        for _, id in ipairs(ids) do local p = cand(id); if p then return p end end
        return cand()
    end
    -- v333 MapWise's arrival guard (RouteWorldNavigation.lua, EnsureArrivalGuard): the game's own pin frame clears the pin when you come within its own
    -- reach, which is wider than a corner of the path. While the pin is VCF's, unchanged, and GO TO is leading, the game is told not to clear it; any
    -- other pin is left to the game as before.
    function GT.glowGuardOn()
        pcall(function()
            local f = SuperTrackedFrame
            if not f or type(f.ShouldClearSuperTrackWhenDestinationReached) ~= "function" or f.ShouldClearSuperTrackWhenDestinationReached == GT.glowGuard then return end
            local orig = f.ShouldClearSuperTrackWhenDestinationReached
            GT.glowGuard = function(frame, ...)
                local S = GT.glowS
                if frame == f and S and S.key then local _, k = GT.readPin(); if k == S.key then return false end end
                return orig(frame, ...)
            end
            f.ShouldClearSuperTrackWhenDestinationReached = GT.glowGuard
        end)
    end
    -- v336 TEMPORARY (user, 2026-12-15: "OK ADD IT"): the marker never placed the game's pin in the user's game, and the step that stops it cannot be seen
    -- from outside the game. Once per trip, the first step that stops the marker is said in the VCF messages box ("VCF MARKER: ..."). Nothing is saved.
    -- Remove once the marker works.
    function GT.mdiag(key, text)
        local t = GT.target
        if GT.mdiagT ~= t then GT.mdiagT = t; GT.mdiagSaid = {} end
        if GT.mdiagSaid[key] then return end
        GT.mdiagSaid[key] = true
        pcall(say1, "VCFI MARKER: " .. text)
    end
    function GT.glowTick()
        local now = GetTime()
        local W = GT.glowWant
        if GT.target and not (W and now - W.at < 0.3) then
            GT.mdiagNoW = GT.mdiagNoW or now
            if now - GT.mdiagNoW > 3 then GT.mdiag("nowant", "GO TO is leading but asked for no marker") end
        else GT.mdiagNoW = nil end
        if W and GT.target and not GT.glowOn() then GT.mdiag("off", "the marker is switched off in the Control Panel") end
        local want = W and now - W.at < 0.3 and GT.glowOn() and not GT.off()
        local mw = GT.mwHolds()
        local S = GT.glowS
        -- MapWise took the pin while VCFI had it, and puts VCFI's corner back when its route ends: then your own pin (and the setting) come back
        local LF = GT.glowLeft
        if LF and not mw then
            GT.glowRestore(LF)
            if LF.cv then if want then GT.glowCvOwed = true elseif GT.navCV() == "1" then GT.setNavCV("0") end end   -- still wanted: VCFI keeps owing it back
            GT.glowLeft = nil
        end
        -- v332 (user, 2026-12-14: "USE VCF FIRST, THEN FALL BACK TO MAPWISE IF IT IS INSTALLED AND ENABLED"): while GO TO leads a walked way the marker keeps
        -- the pin, MapWise or not. MapWise leads (and shows its own markers) only when GO TO has no way: then GO TO asks for no marker at all.
        if not want then if S then GT.glowEnd(true) end return end
        if GT.glowLeft then GT.mdiag("left", "MapWise still holds the pin from before") return end
        if not S then
            if GT.glowRefused == W.tid then return end
            if GT.glowRetryAt and now < GT.glowRetryAt then return end   -- v333 a failed try is tried again 2 seconds later (MapWise does), not given up for the trip
            if not (C_Map and C_Map.SetUserWaypoint and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint and C_Navigation and C_Navigation.GetFrame and UiMapPoint) then
                GT.mdiag("api", "the game has no pin functions for add-ons here") return end
            -- v332 (user, 2026-12-14: "FIX THE MARKER"; it had never once shown): Forever does not show this setting to add-ons at all, and VCF gave up
            -- whenever it could not read it, so the pin was never placed. MapWise (RouteWorldNavigation.lua: "Forever can report a valid waypoint projection
            -- without exposing this CVar") carries on when it is missing, and so does VCF now. A setting the game does not show is still never written.
            local cv = GT.navCV()
            local owned
            if cv == "0" then GT.setNavCV("1"); if GT.navCV() ~= "1" then GT.mdiag("cv", "the game setting In-game Navigation is off and could not be switched on") return end; owned = true end
            local prev = GT.readPin()
            local user, quest
            pcall(function() user = C_SuperTrack.IsSuperTrackingUserWaypoint() end)
            pcall(function() quest = C_SuperTrack.GetSuperTrackedQuestID() end)
            owned = owned or GT.glowCvOwed; GT.glowCvOwed = nil
            S = { prev = prev, user = user, quest = quest, cv = owned, tid = W.tid }; GT.glowS = S
        end
        if GT.navCV() == "0" then GT.mdiag("cvoff", "the game setting In-game Navigation is off"); GT.glowRefused = W.tid; S.cv = nil; GT.glowEnd(true) return end   -- you switched it off: VCFI leaves it off
        local _, k = GT.readPin()
        -- v333 (user, 2026-12-14: "if i have not arrived then the map pin needs to be reapplied"): the game takes its pin away by itself when you come near it.
        -- Gone with no other pin there = the game did it: VCF puts it back. Another pin there = yours: it stays.
        if S.key and not k then S.key = nil; S.cid = nil; S.setAt = nil end
        if S.key and k ~= S.key then GT.mdiag("own", "another pin took the place of VCF's pin (" .. tostring(k) .. ")"); GT.glowRefused = W.tid; S.prev = nil; S.key = nil; GT.glowEnd(false) return end   -- you put your own pin down: it stays
        if S.cid ~= W.cid and (not S.setAt or now - S.setAt > 0.25) then
            S.setAt = now
            local P = GT.pinPoint(W, S)   -- v332 a map the game lets the pin go on (a city map may refuse it; its zone takes it)
            if not P then
                local c1, best = nil, nil; pcall(function() c1 = C_Map.CanSetUserWaypointOnMap(W.id) end); pcall(function() best = C_Map.GetBestMapForUnit("player") end)
                GT.mdiag("map", "no map takes the pin (GO TO map " .. tostring(W.id) .. " allows a pin: " .. tostring(c1) .. ", you are on map " .. tostring(best) .. ")")
                GT.glowRetryAt = now + 2; GT.glowEnd(true) return end
            S.pmap = P.map
            local ok, err = pcall(function() C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(P.map, P.x, P.y)); C_SuperTrack.SetSuperTrackedUserWaypoint(true) end)
            local _, k2 = GT.readPin()
            if not (ok and k2) then GT.mdiag("set", "the game did not keep the pin on map " .. tostring(P.map) .. (ok and "" or (": " .. tostring(err)))); GT.glowRetryAt = now + 2; GT.glowEnd(true) return end
            GT.mdiag("placed", "pin placed on map " .. tostring(P.map))
            S.key = k2; S.cid = W.cid; GT.glowRetryAt = nil
            GT.glowGuardOn()
        end
        GT.glowDraw(W, GT.markColor())   -- v329 its own colour, not the path's
    end
    GT.glowFrame = CreateFrame("Frame"); GT.glowFrame:SetScript("OnUpdate", function() local ok, err = pcall(GT.glowTick); if not ok then GT.mdiag("err", "error: " .. tostring(err)) end end)
    -- v316 HOT AND COLD (user, 2026-12-10: "If I Mark My Spot, can a marker be put on the minimap showing where it is? maybe the audio cue there is the
    -- closer you get to the Spot ... like getting hot, getting cold game kids used to play"). For one of your OWN marks that GO TO draws no path to (it is
    -- not in a town), and for the game's own map pin (user: a pin put on the big map counts; the game draws its own pin and arrow): a cowbell in your
    -- headphones. HOW NEAR is the rate, not the loudness (user: "how about instead of loudness, we do rate?"): silent beyond 400 yards (user: "it won't even
    -- beep until you are within range"), one clank every 2 s at 400 yards, 1.3 s at 200, 0.9 s at 100, 0.6 s at 40, and within 15 yards the groove of 0.43 s.
    -- Never round the groove off. WHERE: three directions only, LEFT, AHEAD (within 20 degrees) and RIGHT; WRONG WAY (more than 120 degrees off) is the
    -- deeper cowbell from the middle, "You need more cowbell" in VCFI's tooltip box and a moo: once per wrong turn, never more than once every 10 seconds, the
    -- two moos taking turns (user: "remember to not overplay the Moos"). Arrived (6 yards): the ARRIVED tings and "Destination reached". ONE VCFI dot on the
    -- minimap, only for a mark (user: "There should only be one user placed dot on the minimap at a time from vcf"), in its own colour. Its own tick box, on
    -- to start; the tings' volume; always the middle pitch (user: "that's the one, at the middle pitch"). The cowbell is a CC0 recording (VCSL, Sam Gossner),
    -- the moos are CC0 (BigSoundBank, Joseph Sardin). Every volume is its own ready-made file in the tings folder, like the tings.
    function GT.hcOn() local g = type(ZENVCI_GOTO) == "table" and type(ZENVCI_GOTO.ting) == "table" and ZENVCI_GOTO.ting or {}; return g.hc ~= false end
    function GT.isOwn(t)
        local l = t and t.id and db().spots[t.id] and db().spots[t.id][t.name]
        if type(l) ~= "table" or type(t.x) ~= "number" then return false end
        for _, q in ipairs(l) do
            if type(q) == "table" and q.own and type(q[1]) == "number" and math.abs(q[1] - t.x) < 1e-6 and math.abs(q[2] - t.y) < 1e-6 then return true end
        end
        return false
    end
    function GT.hcStart(t)
        if not GT.hcOn() then return false end
        GT.hc = { id = t.id, x = t.x, y = t.y, name = t.name }
        return true
    end
    function GT.hcStop()
        if GT.hc and GT.hc.pin then GT.hcDone = GT.hc.key end   -- that pin stays quiet until it is moved or a new one is put down
        GT.hc = nil
        if GT.hcDot then GT.hcDot:Hide() end
    end
    function GT.hcGap(yd)   -- seconds between clanks
        local P = { { 400, 2.0 }, { 200, 1.3 }, { 100, 0.9 }, { 40, 0.6 }, { 15, 0.43 } }
        if yd >= 400 then return 2.0 end
        if yd <= 15 then return 0.43 end
        for i = 1, #P - 1 do
            local d1, g1, d2, g2 = P[i][1], P[i][2], P[i + 1][1], P[i + 1][2]
            if yd <= d1 and yd >= d2 then local f = math.log(d1 / yd) / math.log(d1 / d2); return g1 * (g2 / g1) ^ f end
        end
        return 0.43
    end
    function GT.hcFile(name)
        local _, _, vol = GT.tingCfg()
        pcall(PlaySoundFile, string.format("Interface\\AddOns\\ZenVCIExport\\tings\\%s_%03d.mp3", name, vol), "SFX")
    end
    function GT.hcPin()   -- the game's own map pin, read about once a second; a new or moved pin takes over
        if GT.glowS or GT.glowLeft then return end   -- v319 the pin is borrowed for the glow: not yours
        local wp; pcall(function() if C_Map.HasUserWaypoint and C_Map.HasUserWaypoint() then wp = C_Map.GetUserWaypoint() end end)
        local x, y; if wp and wp.position then pcall(function() x, y = wp.position:GetXY() end) end
        if not (wp and wp.uiMapID and x) then
            if GT.hc and GT.hc.pin then GT.hc = nil end
            GT.hcLastKey, GT.hcDone = nil, nil
            return
        end
        local key = wp.uiMapID .. ":" .. string.format("%.4f:%.4f", x, y)
        if key == GT.hcLastKey then return end
        GT.hcLastKey = key
        if key == GT.hcDone or not GT.hcOn() then return end
        GT.hc = { pinMap = wp.uiMapID, px = x, py = y, name = "your map pin", pin = true, key = key }
        if GT.hcDot then GT.hcDot:Hide() end
    end
    function GT.hcWhere(h, c)   -- the place on the map you are on, or nil
        if not h.pin then if h.id == c.id then return h.x, h.y end return nil end
        if h.pinMap == c.id then return h.px, h.py end
        if h.conv and h.conv.id == c.id then return h.conv.x, h.conv.y end
        local tx, ty
        pcall(function()
            local cont, world = C_Map.GetWorldPosFromMapPos(h.pinMap, CreateVector2D(h.px, h.py))
            local _, pos = C_Map.GetMapPosFromWorldPos(cont, world, c.id)
            if pos then tx, ty = pos:GetXY() end
        end)
        if tx and (tx < -0.5 or tx > 1.5 or ty < -0.5 or ty > 1.5) then tx = nil end
        h.conv = { id = c.id, x = tx, y = ty }
        return tx, ty
    end
    function GT.hcTip(text)   -- "You need more cowbell" in VCFI's own tooltip box, for 3 seconds, only when the box is not showing something else
        pcall(function()
            local t = tip()
            if t:IsShown() then return end
            t:SetOwner(UIParent, "ANCHOR_NONE"); t:ClearAllPoints(); t:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 140); t:SetClampedToScreen(true)
            t:ClearLines(); t:SetText(text, 1, 0.82, 0); t:Show(); t.zvHC = text
            local shown = _G["ZenVCITooltipTextLeft1"] and _G["ZenVCITooltipTextLeft1"]:GetText()
            C_Timer.After(3, function() pcall(function()
                if t.zvHC == text and t:IsShown() and _G["ZenVCITooltipTextLeft1"] and _G["ZenVCITooltipTextLeft1"]:GetText() == shown and t:NumLines() == 1 then t:Hide() end
                t.zvHC = nil
            end) end)
        end)
    end
    function GT.hcDraw(c, ex, ny)   -- the one dot on the minimap (east, north yards from you), on the rim when beyond the edge
        if not (Minimap and Minimap:IsVisible()) then if GT.hcDot then GT.hcDot:Hide() end return end
        local f = GT.hcDot
        if not f then
            f = CreateFrame("Frame", nil, Minimap); f:SetAllPoints(Minimap); f:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 7)
            f.t = f:CreateTexture(nil, "OVERLAY"); f.t:SetSize(10, 10); GT.hcDot = f
        end
        local zoom = (Minimap:GetZoom() or 0) + 1
        local diam = (IsIndoors and IsIndoors() and DIAM.indoor or DIAM.outdoor)[zoom] or 300
        local rad = Minimap:GetWidth() / 2
        local s = rad / (diam / 2)
        local sx, sy = ex, ny
        if GetCVar and GetCVar("rotateMinimap") == "1" then local face = GetPlayerFacing and GetPlayerFacing() or 0; sx, sy = ex * math.cos(face) + ny * math.sin(face), -ex * math.sin(face) + ny * math.cos(face) end
        sx, sy = sx * s, sy * s
        local dd, lim = math.sqrt(sx * sx + sy * sy), rad - 8
        if dd > lim then sx, sy = sx * lim / dd, sy * lim / dd end
        local cfg = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}
        local col = hex(cfg.hccolor, "27b9ad")
        f.t:SetColorTexture(col[1], col[2], col[3], 1)
        f.t:ClearAllPoints(); f.t:SetPoint("CENTER", f, "CENTER", sx, sy); f:Show()
    end
    function GT.hcTick()
        local now = GetTime()
        if not GT.hcPinAt or now - GT.hcPinAt > 1 then GT.hcPinAt = now; pcall(GT.hcPin) end
        local h = GT.hc
        local function quiet() if GT.hcDot then GT.hcDot:Hide() end; if h then h.next, h.wrong = nil, nil end end
        if not h or not GT.hcOn() or GT.target or GT.off() then return quiet() end
        local c, px, py = GT.here()
        if not (c and px) then return quiet() end
        local tx, ty = GT.hcWhere(h, c)
        if not tx then return quiet() end
        local w, hh = GT.size(c.id)
        local ex, ny = (tx - px) * w, -(ty - py) * hh
        local d = math.sqrt(ex * ex + ny * ny)
        if h.pin then if GT.hcDot then GT.hcDot:Hide() end else GT.hcDraw(c, ex, ny) end
        if d < 6 then
            if h.heard then
                local _, oct, vol, spd = GT.tingCfg()
                pcall(PlaySoundFile, string.format("Interface\\AddOns\\ZenVCIExport\\tings\\ting_arrive_%s_%s_%03d.mp3", oct, spd, vol), "SFX")
                local line = "Destination reached: " .. h.name
                say1(line); if ZenVCIMsg and ZenVCIMsg.queue then pcall(ZenVCIMsg.queue, line) end
            end
            GT.hcStop(); return
        end
        if d > 400 then return quiet() end
        local face = GetPlayerFacing and GetPlayerFacing() or 0
        local rel = math.atan2(-ex, ny) - face
        while rel > math.pi do rel = rel - 2 * math.pi end
        while rel < -math.pi do rel = rel + 2 * math.pi end
        local deg = math.abs(rel) * 180 / math.pi
        local side = deg <= 20 and "C" or (deg > 120 and "D" or (rel > 0 and "L" or "R"))   -- in the game a positive turn is to the left
        if side == "D" then
            if not h.wrong then
                h.wrong = true
                GT.hcTip("You need more cowbell")
                if now - (GT.hcMooAt or -100) >= 10 then GT.hcMooAt = now; GT.hcMooN = (GT.hcMooN == 4) and 5 or 4; GT.hcFile("hc_moo" .. GT.hcMooN) end
            end
        else h.wrong = nil end
        if not h.next or now >= h.next then
            GT.hcFile("hc_bell" .. side); h.heard = true
            local base = (h.next and now - h.next < 0.1) and h.next or now   -- on the beat: the next clank counts from this one's time, not from the frame
            h.next = base + GT.hcGap(d)
        end
    end
    GT.hcFrame = CreateFrame("Frame"); GT.hcFrame:SetScript("OnUpdate", function() pcall(GT.hcTick) end)   -- every frame, so the beat stays even
    -- v315, user 2026-12-09: "can we incorporate the tings when using mapwise? they are really helpful"): while MapWise leads you (and GO TO is not),
    -- the same tings follow MapWise's route: turn now, on the right way, wrong way, arrived. Only the parts you walk or ride (no flight, zeppelin or boat).
    -- MapWise (by MaeX78) shares its route with other add-ons (MapWiseAPI); VCF only reads it. Its own tick box, on to start. Without MapWise nothing changes.
    function GT.mwOn() local g = type(ZENVCI_GOTO) == "table" and type(ZENVCI_GOTO.ting) == "table" and ZENVCI_GOTO.ting or {}; return g.mw ~= false end
    -- v329 (user, 2026-12-14: "when VCF cannot fill a line it was supposed to fall to mapwise"; "VCF IS STILL LEARNING EVEN IF FOLLOWING A MAPWISE LINE.
    -- EVENTUALLY ALL IN CITY OR SETTLEMENT, VILLAGE TOWN ETC LINES WILL BE VCF"): when GO TO knows no walked way to the place (it would only draw a straight
    -- guess, or the place is in another town or map), it hands the place to MapWise through the way MapWise offers other add-ons (MapWiseAPI.RouteUI:RouteTo:
    -- it opens MapWise's route window and starts MapWise's navigation by itself). MapWise draws the line and its marker, the GO TO tings follow it, and GO TO
    -- draws nothing of its own then (never two lines). VCF keeps learning all the while; the moment GO TO has a walked way there it takes over and stops
    -- MapWise's navigation (only a route VCF started). If you stop MapWise or choose another route in it, that is yours and VCF leaves it. Without MapWise,
    -- or with MAPWISE WHEN GO TO HAS NO PATH unticked, nothing changes.
    -- v330 THE ITINERARY (user, 2026-12-14: "VCF needs to indicate which town you need to fly to and or the zeppelin to catch or boat ... a small
    -- itinerary"; "relying on mapwise data is truly the BACKUP plan"; "show as I go wouldnt fall back on anything. That character only knows what it
    -- has discovered. the ACCOUNT might know it, but show as I go is individual"). When a place is in another town, GO TO works out from VCF's own
    -- data whether a flight, boat or zeppelin gets you there quicker, says the steps once, shows them in the tooltip box, and says each step again as
    -- you reach it. The rides come from the map GO TO uses: SHOW AS I GO only what this character took itself; SHOW IT ALL every character's, with the
    -- map that comes with VCF. A flight only between flight points this character knows (its flight masters' maps, and flights it took). The route
    -- choice says what may be used: ON FOOT none, FREE ONLY boats, zeppelins and the tram, FASTEST flights too. Times are rough guesses, used only to
    -- compare: about 9 yards a second on the ground, 30 in the air, and 2 minutes waiting for a boat or zeppelin.
    function GT.wpos(id, x, y)   -- the continent and world yards of a spot on a map, or nil
        if not (id and x and y) then return nil end
        GT.wcache = GT.wcache or {}
        local key = id .. ":" .. math.floor(x * 4000) .. ":" .. math.floor(y * 4000)
        local w = GT.wcache[key]
        if w ~= nil then return w or nil end
        w = false
        pcall(function()
            local cont, v = C_Map.GetWorldPosFromMapPos(id, CreateVector2D(x, y))
            if cont and v then local wx, wy = v:GetXY(); if wx and wy then w = { c = cont, x = wx, y = wy } end end
        end)
        GT.wcache[key] = w
        return w or nil
    end
    function GT.fpShort(n) n = tostring(n or ""); return (n:match("^([^,]+),") or n) end   -- "Crossroads, The Barrens" -> "Crossroads"
    function GT.noteFlightPoints()   -- a flight master's map is open: the flight points this character knows, kept for this character only
        local o = GT.ownDb(); if not o then return end
        local c, px, py = GT.here()
        local here = c and px and GT.wpos(c.id, px, py)
        local list = {}
        pcall(function()
            local tm = GetTaxiMapID and GetTaxiMapID()
            local nodes = tm and C_TaxiMap and C_TaxiMap.GetAllTaxiNodes and C_TaxiMap.GetAllTaxiNodes(tm)
            for _, n in ipairs(nodes or {}) do
                if type(n) == "table" and type(n.name) == "string" and (n.state == 0 or n.state == 1) then
                    local e = { name = n.name, cur = n.state == 0 }
                    if n.position then
                        local x, y = n.position:GetXY()
                        e.w = GT.wpos(tm, x, y)
                        if e.w then pcall(function()
                            local info = C_Map.GetMapInfoAtPosition(tm, x, y)
                            local _, pos = C_Map.GetMapPosFromWorldPos(e.w.c, CreateVector2D(e.w.x, e.w.y), info.mapID)
                            if pos then e.m = info.mapID; e.mx, e.my = pos:GetXY() end
                        end) end
                    end
                    list[#list + 1] = e
                end
            end
        end)
        if #list == 0 then pcall(function()   -- no node positions in this game: names only, and the one you stand at gets your own spot
            for i = 1, (NumTaxiNodes and NumTaxiNodes() or 0) do
                local k = TaxiNodeGetType(i)
                if k == "CURRENT" or k == "REACHABLE" then list[#list + 1] = { name = TaxiNodeName(i), cur = k == "CURRENT" } end
            end
        end) end
        o.fp = o.fp or {}
        local cur
        for _, e in ipairs(list) do
            if type(e.name) == "string" then
                local r = o.fp[e.name] or {}; o.fp[e.name] = r
                local w, m, mx, my = e.w, e.m, e.mx, e.my
                if e.cur and here then w, m, mx, my = here, c.id, px, py; cur = e.name elseif e.cur then cur = e.name end
                if w then r.c, r.x, r.y = w.c, math.floor(w.x + 0.5), math.floor(w.y + 0.5) end
                if m and mx then r.m, r.mx, r.my = m, math.floor(mx * 100000 + 0.5) / 100000, math.floor(my * 100000 + 0.5) / 100000 end
            end
        end
        if cur then   -- where you can fly from here
            local r = o.fp[cur]; r.to = r.to or {}
            for _, e in ipairs(list) do if not e.cur and type(e.name) == "string" then r.to[e.name] = true end end
        end
    end
    function GT.itKind() local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}; return math.max(0, math.min(2, tonumber(g.mwkind) or 0)) end
    function GT.itPlan(t)   -- true when an itinerary with a ride leads to t
        local c, px, py = GT.here(); if not (c and px) then return false end
        local A, B = GT.wpos(c.id, px, py), GT.wpos(t.id, t.x, t.y)
        if not (A and B) then return false end
        local kind, own = GT.itKind(), GT.ownMap()
        local far = A.c ~= B.c
        if kind == 0 then
            if far then say1(t.name .. " is across the sea: ON FOOT has no way there. FREE ONLY adds boats and zeppelins, FASTEST adds flights too") end
            return false
        end
        local o = GT.ownDb() or {}
        local fp = type(o.fp) == "table" and o.fp or {}
        local known = {}   -- the flight points this character knows: its flight masters, and both ends of each flight it took
        for _, r in pairs(fp) do if type(r) == "table" and r.c then known[#known + 1] = r end end
        for _, l in ipairs(type(o.links) == "table" and o.links or {}) do
            if type(l) == "table" and l.k == "Flight" then
                local a, b = GT.wpos(l.fm, l.fx, l.fy), GT.wpos(l.tm, l.tx, l.ty)
                if a then known[#known + 1] = a end; if b then known[#known + 1] = b end
            end
        end
        local function knows(w) for _, k in ipairs(known) do if k.c == w.c and (k.x - w.x) ^ 2 + (k.y - w.y) ^ 2 < 22500 then return true end end return false end
        local P = { A, B }   -- 1 you, 2 the place, then the stops
        local function stop(w, name, m, mx, my)   -- a stop within 60 yards of another is the same stop
            for i = 3, #P do local q = P[i]; if q.c == w.c and (q.x - w.x) ^ 2 + (q.y - w.y) ^ 2 < 3600 then if not q.m and m then q.m, q.mx, q.my = m, mx, my end; if not q.name then q.name = name end return i end end
            P[#P + 1] = { c = w.c, x = w.x, y = w.y, name = name, m = m, mx = mx, my = my }
            return #P
        end
        local out = {}
        local function ride(k, a, an, am, ax, ay, b, bn, bm, bx, by)
            local i, j = stop(a, an, am, ax, ay), stop(b, bn, bm, bx, by)
            if i == j then return end
            local s = 240
            if P[i].c == P[j].c then local d = math.sqrt((P[i].x - P[j].x) ^ 2 + (P[i].y - P[j].y) ^ 2); s = (k == "Flight") and (d * 1.3 / 30 + 20) or (d / 25 + 120) end
            out[i] = out[i] or {}
            table.insert(out[i], { i = i, j = j, k = k, s = s })
        end
        for _, l in ipairs(type(db().links) == "table" and db().links or {}) do
            if type(l) == "table" and type(l.k) == "string" and (kind == 2 or l.k ~= "Flight") then
                local a, b = GT.wpos(l.fm, l.fx, l.fy), GT.wpos(l.tm, l.tx, l.ty)
                if a and b and (l.k ~= "Flight" or own or (knows(a) and knows(b))) then
                    ride(l.k, a, l.fn, l.fm, l.fx, l.fy, b, l.tn, l.tm, l.tx, l.ty)
                    ride(l.k, b, l.tn, l.tm, l.tx, l.ty, a, l.fn, l.fm, l.fx, l.fy)   -- the way back too
                end
            end
        end
        if kind == 2 then   -- the flights this character's flight masters showed it
            for name, r in pairs(fp) do
                if type(r) == "table" and r.c and type(r.to) == "table" then
                    for n2 in pairs(r.to) do
                        local r2 = fp[n2]
                        if type(r2) == "table" and r2.c then ride("Flight", r, GT.fpShort(name), r.m, r.mx, r.my, r2, GT.fpShort(n2), r2.m, r2.mx, r2.my) end
                    end
                end
            end
        end
        local function walk(i, j) local p, q = P[i], P[j]; if p.c ~= q.c then return nil end return math.sqrt((p.x - q.x) ^ 2 + (p.y - q.y) ^ 2) * 1.25 / 9 end
        local N, dist, prev, via, done = #P, {}, {}, {}, {}
        for i = 1, N do dist[i] = math.huge end
        dist[1] = 0
        for _ = 1, N do
            local u, best = nil, math.huge
            for i = 1, N do if not done[i] and dist[i] < best then u, best = i, dist[i] end end
            if not u or u == 2 then break end
            done[u] = true
            for v = 1, N do if not done[v] then local s = walk(u, v); if s and best + s < dist[v] then dist[v] = best + s; prev[v] = u; via[v] = nil end end end
            for _, r in ipairs(out[u] or {}) do if not done[r.j] and best + r.s < dist[r.j] then dist[r.j] = best + r.s; prev[r.j] = u; via[r.j] = r end end
        end
        if dist[2] == math.huge then
            if far then say1(t.name .. " is across the sea, and " .. (own and "this character knows" or "VCFI knows") .. " no " .. (kind == 1 and "boat or zeppelin" or "boat, zeppelin or flight") .. " that gets there yet") end
            return false
        end
        local rides, v = {}, 2
        while v and v ~= 1 do if via[v] then table.insert(rides, 1, via[v]) end; v = prev[v] end
        if #rides == 0 then return false end
        local w = walk(1, 2)
        if w and (dist[2] > w - 60 or dist[2] > w * 0.8) then return false end   -- a ride has to save at least a minute, and a fifth of the time
        local I = { goal = t, P = P, rides = rides, n = 1, stage = "to", steps = {}, at = {}, go = {}, rd = {}, ln = {} }
        local function nm(i) return P[i].name or "there" end
        for k, r in ipairs(rides) do
            I.at[k] = GT.itF(r.k == "Flight" and "the flight master in <0>" or ("the " .. r.k:lower() .. " in <0>"), nm(r.i))
            I.kd = I.kd or {}; I.kd[k] = r.k == "Flight" and "flight master" or r.k:lower()   -- whole sentences per kind, so "go to the" reads right in every language
            local first = (k == 1) and walk(1, r.i) and walk(1, r.i) * 9 / 1.25 < 60
            if not (first or (k > 1 and rides[k - 1].j == r.i)) then I.steps[#I.steps + 1] = GT.itF("go to the " .. I.kd[k] .. " in <0>", nm(r.i)); I.go[k] = #I.steps end
            I.steps[#I.steps + 1] = GT.itF(r.k == "Flight" and "fly to <0>" or ("take the " .. r.k:lower() .. " to <0>"), nm(r.j))
            I.rd[k] = #I.steps; I.go[k] = I.go[k] or #I.steps
        end
        I.steps[#I.steps + 1] = GT.itF("in <0>, go to <1>", nm(rides[#rides].j), t.name)
        I.cur = 1
        I.title = t.town and GT.itF("Trip to <0> in <1>", t.name, t.town) or GT.itF("Trip to <0>", t.name)
        GT.it = I; GT.close()
        local line = I.title .. ": "
        for k, s in ipairs(I.steps) do line = line .. k .. ", " .. s .. ". " end
        GT.itSay(line)
        GT.itShow()
        if I.go[1] == I.rd[1] then I.stage = "at"; GT.target = nil; GT.goal = nil else GT.itLead(rides[1].i, I.at[1]) end
        return true
    end
    function GT.itSay(line) say1(line); if ZenVCMsg and ZenVCMsg.queue then pcall(ZenVCMsg.queue, QG.tr(line)) end end
    -- VCFI helper 251: a step's words in the game's language. The template is looked up whole (its <0> <1> are filled in after), so it never
    -- matches other lines the way a {0} line can.
    function GT.itF(key, a, b)
        local s = QG.tr(key)
        return (s:gsub("<(%d)>", function(n) n = tonumber(n); if n == 0 then return tostring(a or "") end return tostring(b or "") end))
    end
    function GT.itLead(i, name)   -- GO TO leads to a stop of the itinerary: its own path in a town, MapWise (SHOW IT ALL only) over land
        local I = GT.it; if not I then return end
        local p = I.P[i]
        GT.target = nil; GT.goal = nil
        if not (p.m and p.mx) then return end
        local d = { id = p.m, x = p.mx, y = p.my, name = name, sub = p.name, src = "trip", said = 0 }
        d.town = GT.townAt(p.m, p.name) or GT.townNear(p.m, p.mx, p.my)
        local c, px = GT.here()
        if d.town and c and px and c.id == p.m and GT.townAt(c.id, GT.subNow()) == d.town then GT.target = d else GT.goal = d end
    end
    function GT.itShow()   -- the steps in the tooltip box for 15 seconds, the one you are on marked, when the box is not showing something else
        local I = GT.it; if not I then return end
        pcall(function()
            local t = tip()
            if t:IsShown() and not t.zvIt then return end
            t:SetOwner(UIParent, "ANCHOR_NONE"); t:ClearAllPoints(); t:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 140); t:SetClampedToScreen(true)
            t:ClearLines(); t:SetText(I.title, 1, 0.82, 0)
            for k, s in ipairs(I.steps) do t:AddLine((k == I.cur and "> " or "   ") .. k .. ". " .. s, 1, 1, 1, true) end
            t:Show()
            local mark = {}; t.zvIt = mark
            C_Timer.After(15, function() pcall(function()
                if t.zvIt == mark and t:IsShown() and _G["ZenVCTooltipTextLeft1"] and _G["ZenVCTooltipTextLeft1"]:GetText() == I.title then t:Hide() end
                if t.zvIt == mark then t.zvIt = nil end
            end) end)
        end)
    end
    function GT.itTick()   -- the step you are on: at a stop, or landed after a ride
        local I = GT.it; if not I then return end
        local c, px, py = GT.here(); if not (c and px) then return end
        local w = GT.wpos(c.id, px, py); if not w then return end
        local function near(q, yd) return q.c == w.c and (q.x - w.x) ^ 2 + (q.y - w.y) ^ 2 < yd * yd end
        for k = #I.rides, I.n, -1 do
            local q = I.P[I.rides[k].j]
            if near(q, 300) then   -- landed (or there by any way): the next step
                local name = q.name or "there"
                I.n = k + 1
                local nx = I.rides[I.n]
                if nx then
                    if nx.i == I.rides[k].j then
                        I.stage = "at"; I.cur = I.rd[I.n]; GT.target = nil; GT.goal = nil
                        GT.itSay(GT.itF("you are in <0>: <1>", name, I.steps[I.cur]))
                    else
                        I.stage = "to"; I.cur = I.go[I.n]
                        GT.itSay(GT.itF("you are in <0>: <1>", name, I.steps[I.cur]))
                        GT.itLead(nx.i, I.at[I.n])
                    end
                    GT.itShow()
                else
                    I.cur = #I.steps; GT.itShow()
                    GT.it = nil; GT.target = nil; GT.goal = nil
                    GT.itInner = true; pcall(GT.setGoal, I.goal, "you are in " .. name .. ": path to " .. (I.goal.name or "there")); GT.itInner = false
                end
                return
            end
        end
        local r = I.rides[I.n]
        if r and I.stage == "to" and near(I.P[r.i], 40) then
            I.stage = "at"; I.cur = I.rd[I.n]
            GT.itSay(GT.itF("you are at the " .. I.kd[I.n] .. " in <0>: <1>", I.P[r.i].name or "there", I.steps[I.cur]))
            GT.itShow()
        end
    end
    function GT.mwFallOn() return not (type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO.nomwfall) end
    function GT.mwApi()
        local A = _G.MapWiseAPI
        local V, R = type(A) == "table" and A.RouteUI, type(A) == "table" and A.RoutePlanner
        if type(V) == "table" and type(V.RouteTo) == "function" and type(R) == "table" and type(R.World) == "function" then return A, V, R end
    end
    -- v329 which of MapWise's routes (user, 2026-12-14: "the player may not be able to fly if they don't know the path. and no need to spend cash on a
    -- flight from crossroads to ratchet ... unless the player just wants to and has silvers to burn"): ON FOOT (MapWise's walking route, the default),
    -- FREE ONLY (its Eco route: walking plus free boats, zeppelins and the tram, no paid flight) or FASTEST (MapWise's own pick). MapWise's route cards
    -- are 1 Eco, 2 Flight, 3 Mixed, 4 walking; choosing one as the user would keeps MapWise from switching to its fastest.
    function GT.mwKind() local g = type(ZENVCI_GOTO) == "table" and ZENVCI_GOTO or {}; local k = tonumber(g.mwkind) or 0; return k == 1 and 1 or (k == 0 and 4 or nil) end
    function GT.mwPick(M, A, V)   -- true once the kind wanted is shown (or cannot be had)
        if not M.want or M.picked then return true end
        local R = A.RoutePlanner
        if not (type(R) == "table" and type(R.routes) == "table") then M.picked = true return true end   -- a MapWise without route cards: its own pick, nothing said
        local r = R.routes[M.want]
        if type(r) ~= "table" or r.pending then return GetTime() - M.at > 15 and GT.mwNoKind(M) end
        if r.error then return GT.mwNoKind(M) end
        M.picked = true
        pcall(function() V:ShowRoute(M.want, true) end)
        return true
    end
    function GT.mwNoKind(M)
        M.picked = true
        say1("MapWise has no " .. (M.want == 4 and "on-foot" or "free") .. " route to " .. (M.d.name or "there") .. ": it uses its own pick. You can choose another in its window")
        return true
    end
    function GT.mwLeads()   -- false, true, or "arrived": is MapWise still leading the route VCF handed it?
        local M = GT.mwMine; if not M then return false end
        local A, V = GT.mwApi(); if not A then GT.mwMine = nil return false end
        local NV = A.RouteNavigation
        if M.route == nil and not GT.mwPick(M, A, V) then return true end   -- v329 waiting for the kind of route chosen in the Control Panel
        local route = V.activeRoute
        if M.route == nil then   -- MapWise is still working the way out
            if type(route) == "table" and route ~= M.before and not route.pending and not route.error then M.route = route
            elseif GetTime() - M.at < 15 then return true
            else GT.mwMine = nil return false end
        end
        if route ~= M.route then GT.mwMine = nil return false end   -- another route was chosen in MapWise: it is yours now
        if route.completed or (type(NV) == "table" and NV.arrived) then return "arrived" end
        if type(NV) == "table" and NV.stopped then GT.mwMine = nil return false end   -- you stopped it in MapWise
        return true
    end
    -- v358 (user, 2026-12-23, Missus at the Ironforge gate in controller mode: MapWise's empty "Route planner" page covered the screen; "yes, have vcf close the page
    -- if it happens to come up"): in controller mode MapWise never makes its map window (A.UI.frame), so the first time its route page is made it stops with an
    -- error before the line that hides it. The page stays up, empty, and no route is started. VCF closes it and asks once more (the page is made by then, so it
    -- works). A page you filled in yourself stays open, and with MapWise's map window there (keyboard and mouse) nothing is touched.
    function GT.mwRoute(A, V, goal)
        local noMap = not (type(A.UI) == "table" and A.UI.frame)
        local function up() return type(V.panel) == "table" and V.panel.IsShown and V.panel:IsShown() and true or false end
        local yours = up() and (V.start or V.goal) and true or false
        local ok, r = pcall(V.RouteTo, V, goal, true)
        if noMap and not ok then ok, r = pcall(V.RouteTo, V, goal, true) end
        if noMap and not yours then pcall(function() if up() then V.panel:Hide() end end) end
        return ok and r
    end
    function GT.mwHand(d)   -- d: the place (id, x, y, name); true while MapWise leads to it
        if not (GT.mwFallOn() and not GT.ownMap() and type(d) == "table" and d.id and d.x and d.y) then return false end   -- v330 never with SHOW AS I GO
        local M = GT.mwMine
        if M and M.d.id == d.id and math.abs(M.d.x - d.x) < 1e-4 and math.abs(M.d.y - d.y) < 1e-4 then M.d = d return true end   -- the same place (a town reached on the way)
        if d.mwDone then return false end
        local A, V, R = GT.mwApi(); if not A then return false end
        if M then GT.mwLetGo() end
        local ok, started = pcall(function()
            local goal = R:World(d.id, d.x, d.y, d.name)
            if not goal then return false end
            local before = V.activeRoute
            local r = GT.mwRoute(A, V, goal)
            if r then GT.mwMine = { d = d, before = before, at = GetTime(), want = GT.mwKind(), goal = goal } end
            return r
        end)
        if not (ok and started) then d.mwDone = true return false end
        say1("no walked path to " .. (d.name or "there") .. " yet: MapWise leads you there. GO TO keeps learning, and takes over once it knows the way")
        return true
    end
    function GT.mwLetGo()   -- stops MapWise's navigation, only on the route VCF started
        local M = GT.mwMine; GT.mwMine = nil
        if not M then return end
        -- v255 (VCF 338; user, 2026-12-20, Keggar in Orgrimmar: "the marker was not my arrow"): GO TO knew the way 2 seconds after handing the trip to
        -- MapWise, while MapWise was still working out its route. Nothing was stopped, MapWise then put its own pin over the VCFI MARKER, and VCFI took that
        -- pin for the player's own. A route still being worked out is now ended the way MapWise's own "end route" button ends one (ClassicRoute.lua:
        -- N:Stop(); V:Reset()), only while MapWise still holds the place VCFI gave it.
        if not M.route then
            pcall(function()
                local A, V = GT.mwApi()
                if A and V and M.goal and V.goal == M.goal then   -- RouteUI.lua SetEndpoint keeps the very place given; another place = the player's own route
                    if type(A.RouteNavigation) == "table" and A.RouteNavigation.Stop then A.RouteNavigation:Stop() end
                    if V.Reset then V:Reset() end
                end
            end)
            return
        end
        pcall(function()
            local A, V = GT.mwApi()
            if A and V.activeRoute == M.route and type(A.RouteNavigation) == "table" and A.RouteNavigation.Stop then A.RouteNavigation:Stop() end
        end)
    end
    function GT.mwFollow(d)   -- one tick while MapWise leads to d: its tings, and "Destination reached" when MapWise says you are there. true while it leads
        local st = GT.mwLeads()
        if st == "arrived" then
            GT.mwMine = nil
            local line = "Destination reached: " .. (d.name or "there")
            say1(line); if ZenVCMsg and ZenVCMsg.queue then pcall(ZenVCMsg.queue, QG.tr(line)) end   -- VCFI 251: read aloud in the game's language too
            pcall(GT.mwTing)
            if GT.target == d then GT.target = nil end
            if GT.goal == d then GT.goal = nil end
            return true
        end
        if not st then d.mwDone = true return false end   -- MapWise let it go: GO TO's own way again
        GT.mwAcc = (GT.mwAcc or 0) + 1
        if GT.mwAcc >= 2 then GT.mwAcc = 0; pcall(GT.mwTing) end
        return true
    end
    function GT.mwTing()
        if not (GT.tingCfg() and GT.mwOn()) then GT.mw = nil return end
        local A = _G.MapWiseAPI
        local V = type(A) == "table" and A.RouteUI
        local route = type(V) == "table" and V.activeRoute
        local M = GT.mw
        if type(route) ~= "table" or route.error or route.pending then GT.mw = nil return end
        if route.completed then
            if M and M.route == route and not M.done then M.done = true; GT.playTing("arrive") end
            return
        end
        -- v246 (user, 2026-12-10: "I still had tings even though no line"): MapWise keeps its route after its own navigation is stopped or paused, and then draws
        -- no line. The tings follow only while MapWise's navigation is running (its line is shown); ARRIVED above still comes when MapWise says you got there.
        local NV = type(A) == "table" and A.RouteNavigation
        if type(NV) == "table" and (not NV.active or NV.paused or NV.stopped or (NV.route ~= nil and NV.route ~= route)) then GT.ts = nil return end
        local onTaxi = false; pcall(function() onTaxi = UnitOnTaxi("player") end)
        if onTaxi then return end
        local pn, pw, _, inst = UnitPosition("player")
        if not (type(pn) == "number" and type(pw) == "number") then return end
        if not (M and M.route == route) then   -- the walked parts, in world yards (MapWise keeps x north and y west, as UnitPosition does)
            M = { route = route, pts = {} }; GT.mw = M
            for _, leg in ipairs(type(route.legs) == "table" and route.legs or {}) do
                if type(leg) == "table" and (leg.k == nil or leg.k == "walk") then
                    local parts = type(leg.segments) == "table" and leg.segments or { { path = leg.path } }
                    for _, part in ipairs(parts) do
                        local path = type(part) == "table" and type(part.path) == "table" and part.path or {}
                        for _, p in ipairs(path) do
                            if type(p) == "table" and type(p.x) == "number" and type(p.y) == "number" then M.pts[#M.pts + 1] = { p.y, p.x, c = p.c } end
                        end
                    end
                end
                M.pts[#M.pts + 1] = { brk = true }   -- a flight, zeppelin or boat between: no line across it
                if type(leg) == "table" and (leg.k == nil or leg.k == "walk") then M.walks = (M.walks or 0) + 1 end
            end
            local nw = 0; for _, q in ipairs(M.pts) do if not q.brk then nw = nw + 1 end end
            if (type(route.legs) ~= "table" or ((M.walks or 0) > 0 and nw < 2)) and not GT.mwTold then   -- the route is not in the form VCF knows
                GT.mwTold = true; say1("the GO TO tings cannot read MapWise's route, maybe after a MapWise update. GO TO itself is not affected")
            end
        end
        local P = M.pts
        if #P < 2 then return end
        -- the nearest piece of the route to you (looked for near the last one; the whole route the first time)
        local lo, hi = 1, #P - 1
        if M.i then lo, hi = math.max(1, M.i - 150), math.min(#P - 1, M.i + 150) end
        local bi, bd
        for i = lo, hi do
            local a, b = P[i], P[i + 1]
            if not a.brk and not b.brk and (a.c == nil or a.c == inst) then
                local dx, dy = b[1] - a[1], b[2] - a[2]
                local L2 = dx * dx + dy * dy
                local f = L2 > 0 and math.max(0, math.min(1, ((pw - a[1]) * dx + (pn - a[2]) * dy) / L2)) or 0
                local d = math.sqrt((a[1] + dx * f - pw) ^ 2 + (a[2] + dy * f - pn) ^ 2)
                if not bd or d < bd then bi, bd = i, d end
            end
        end
        if not bi then M.i = nil return end
        M.i = bi
        if bd > 40 then return end   -- not on its route
        local pts, total = { { pw, pn } }, 0
        local lx, ly = pw, pn
        for i = bi + 1, #P do
            local p = P[i]
            if p.brk then break end
            total = total + math.sqrt((p[1] - lx) ^ 2 + (p[2] - ly) ^ 2); lx, ly = p[1], p[2]
            if #pts < 80 then pts[#pts + 1] = { p[1], p[2] } end
        end
        if total < 1 then return end
        local face = GetPlayerFacing and GetPlayerFacing() or 0
        pcall(GT.ting, pts, pw, pn, -1, -1, face, total, route, (GetUnitSpeed and GetUnitSpeed("player")) or 0)
    end
    -- v321 once per game session: a character record still holding its own copy of walked lines (helpers 318-320) has it turned into marks on the shared
    -- map (each copied point = the shared point within a yard of it, the pool always has it), then the copy goes. A map whose points cannot all be matched
    -- keeps its copy, so nothing walked is lost.
    function GT.migrateOwn()
        local pool = sharedDb().lines
        if type(pool) ~= "table" then return end
        for _, o in pairs(ZenVCIExportDB._gotoOwn or {}) do
            if type(o) == "table" and type(o.lines) == "table" then
                for mid, om in pairs(o.lines) do
                    local pm = pool[mid]
                    if pm and type(om) == "table" and type(om.p) == "table" then
                        local w, h = GT.size(mid)
                        local ix = GT.lineIndex(pm, w, h)
                        local marks, all = {}, true
                        for _, q in pairs(om.p) do
                            local X, Y = q[1] * w, q[2] * h
                            local bx, by = math.floor(X / 2), math.floor(Y / 2)
                            local best, bd
                            for ax = bx - 1, bx + 1 do
                                for ay = by - 1, by + 1 do
                                    for i in pairs(ix[ax .. ":" .. ay] or {}) do
                                        local r = pm.p[i]
                                        local d = (r[1] * w - X) ^ 2 + (r[2] * h - Y) ^ 2
                                        if d <= 1 and (not bd or d < bd) then best, bd = i, d end
                                    end
                                end
                            end
                            if best then marks[best] = true else all = false end
                        end
                        if all then
                            o.seen = o.seen or {}; o.seen[mid] = o.seen[mid] or {}
                            for i in pairs(marks) do o.seen[mid][i] = true end
                            o.lines[mid] = nil
                        end
                    end
                end
                if next(o.lines) == nil then o.lines = nil end
            end
        end
    end
    function GT.tick()
        if not GT.migrated then GT.migrated = true; pcall(GT.migrateOwn) end
        if GT.isOpen() and GT.stamp and GetTime() - GT.stamp > 25 then GT.close(); say1("go to closed: no answer for 25 seconds") end
        if GT.off() then GT.target = nil; if GT.mwMine then pcall(GT.mwLetGo) end; if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end; return end   -- v241 switched off in the Control Panel
        if not GT.noLearn() then
            pcall(GT.learn)
            pcall(GT.noteDungeon)
            GT.areaAcc = (GT.areaAcc or 0) + 1
            if GT.areaAcc >= 20 then GT.areaAcc = 0; pcall(GT.learnArea); pcall(GT.learnNear); pcall(GT.learnGroup) end   -- about once a second
        else pcall(GT.twWatch) end
        GT.qAcc = (GT.qAcc or 0) + 1   -- v261 Questie is asked about the map you are in about once a second, whether or not VCF is learning
        if GT.qAcc >= 20 then GT.qAcc = 0; pcall(GT.qEnsure) end
        if GT.goal then pcall(GT.leg) end
        GT.itAcc = (GT.itAcc or 0) + 1
        if GT.it and GT.itAcc >= 10 then GT.itAcc = 0; pcall(GT.itTick) end   -- v330 the itinerary: about twice a second
        GT.dmAcc = (GT.dmAcc or 0) + 1
        if GT.dmAcc >= 2 then GT.dmAcc = 0; pcall(GT.dunMarks) end
        local t = GT.target
        if not t then
            if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end
            local g = GT.goal   -- v329 a place in another town: MapWise leads there
            if g and GT.mwHand(g) and GT.mwFollow(g) then return end
            if not g and GT.mwMine then pcall(GT.mwLetGo) end   -- GO TO closed or the place reached: VCF's MapWise route stops too
            GT.mwAcc = (GT.mwAcc or 0) + 1
            if GT.mwAcc >= 2 then GT.mwAcc = 0; pcall(GT.mwTing) end
            return
        end
        local c, px, py = GT.here()
        if not (c and px and c.id == t.id) then
            if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end
            if c and px then   -- v263 rule 2: through the gate the real place is the target; on any other map it is worked out again from there
                local g = t.via or t
                if c.id == g.id then GT.target = GT.asTarget(g); say1("path to " .. g.name) return end
                local way = GT.wayTo(g)
                if way then GT.target = way return end
                if t.via then GT.goal = g; GT.target = nil return end
            end
            if c and px and GT.mwHand(t) then GT.mwFollow(t) end   -- v329 the place is in another map: MapWise leads there
            return
        end
        local w, h = GT.size(t.id)
        local now = GetTime()
        local known = GT.rough == false and GT.routeFrom and GT.routeFrom.t == t   -- v263 rule 1: led along a walked way, whatever the area is called
        if known then t.outSince = nil
        elseif t.town and GT.townAt(c.id, GT.subNow()) ~= t.town then   -- v315) left the town: the path waits until you are back in it
            t.outSince = t.outSince or now
            if now - t.outSince > 3 then
                t.outSince = nil; GT.goal = t; GT.target = nil
                if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end
                say1("you left " .. t.town .. ": the path to " .. t.name .. " comes back when you are in " .. t.town .. " again")
                return
            end
        else t.outSince = nil end
        -- v320 (user, 2026-12-10: "that is way too slow. we travel a lot of ground in 1.5 seconds"; "make it efficient and cheap"): the way is chosen again
        -- every yard you move (up to 20 times a second), and every 1.5 seconds while you stand still, so it never falls behind at any speed
        local rf = GT.routeFrom
        if not GT.routeAt or not rf or rf.t ~= t or now - GT.routeAt > 1.5 or ((px - rf.x) * w) ^ 2 + ((py - rf.y) * h) ^ 2 >= 1 then
            local rp, rr, _, ra = GT.route(t.id, px, py, t.x, t.y, t.avoid); GT.pts, GT.rough, GT.alt, GT.altFor = rp, rr, ra, rp; GT.routeAt = now; GT.routeFrom = { x = px, y = py, t = t }
        end
        -- v263 in a tower with the floor not known (you jumped, or came in where VCF has never been): no line, no arrowheads, no sounds, until you pass a door or see
        -- someone (user: "VCF just needs to be agile enough to say, hey I just saw this npc so you are here")
        if GT.floorZ(t.id, px, py) == false then
            if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end
            GT.glowWant = nil
            return
        end
        if GT.rough and GT.mwHand(t) and GT.mwFollow(t) then   -- v329 no walked way known: MapWise leads, GO TO draws nothing of its own
            if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end
            return
        end
        if not GT.rough and GT.mwMine then pcall(GT.mwLetGo); say1("GO TO knows the way to " .. t.name .. " from here, and leads you now") end   -- v329 learned: VCF takes over
        if GT.rough and GT.noRough() then   -- v244 only known walkways: nothing drawn where none is known
            if GT.mini then GT.mini:Hide() end; if GT.map then GT.map:Hide() end
            if not t.toldRough then t.toldRough = true; say1("no known path to " .. t.name .. " yet. Tick Use pathing even for unknown areas in the Control Panel for a straight line") end
            return
        end
        local pts = GT.pts or { { px, py }, { t.x, t.y } }
        pts[1] = { px, py }
        -- v320: corners are no longer taken off the front here (that took a corner away before its TURN NOW ting could play). The way is chosen again every
        -- yard you move, so the corner you are at stays until you reach it.
        for i = 1, #pts - 1 do
            local a, c2 = pts[i], pts[i + 1]
            a.hue = nil
            if a.drop then a.hue = "drop"
            elseif a.tw and c2.tw and not a.gap then a.hue = "circ"
            elseif a.z then
                local far = pts[math.min(#pts, i + 3)]
                if far and far.z and far ~= a then
                    local run = math.sqrt(((far[1] - a[1]) * w) ^ 2 + ((far[2] - a[2]) * h) ^ 2)
                    if run > 3 and math.abs(far.z - a.z) / run > 0.15 then a.hue = (far.z > a.z) and "up" or "down" end
                end
            end
        end
        -- v229 walked or guessed: a piece is walked when both its ends are learned cells (the route only joins cells you stepped between). Where you
        -- stand and the place itself are not cells: the short piece joining them to the walked route counts as walked when it is under 6 yards.
        for i = 1, #pts - 1 do
            local a, c2 = pts[i], pts[i + 1]
            local function near(p, q) return p and q and p.k and math.sqrt(((p[1] - q[1]) * w) ^ 2 + ((p[2] - q[2]) * h) ^ 2) < 6 end
            local aw = a.k or (i == 1 and near(c2, a))
            local cw = c2.k or (i + 1 == #pts and near(a, c2))
            a.guess = (not (aw and cw) or a.gap) or nil
        end
        local left = 0
        for i = 1, #pts - 1 do left = left + math.sqrt(((pts[i + 1][1] - pts[i][1]) * w) ^ 2 + ((pts[i + 1][2] - pts[i][2]) * h) ^ 2) end
        local face = GetPlayerFacing and GetPlayerFacing() or 0
        GT.tingAcc = (GT.tingAcc or 0) + 1   -- v232 the tings, ten times a second
        if GT.tingAcc >= 2 then GT.tingAcc = 0; pcall(GT.ting, pts, px, py, w, h, face, left, t, (GetUnitSpeed and GetUnitSpeed("player")) or 0) end
        local fz, tz = GT.floorZ(t.id, px, py), GT.placeZ(t.id, t.x, t.y)
        local otherFloor = GT.twOther(fz, tz) or GT.under(t.id, px, py, tz)   -- v263 or right under its platform | v260 right above or below the place is not there yet
        if not otherFloor and not t.via and math.sqrt(((t.x - px) * w) ^ 2 + ((t.y - py) * h) ^ 2) < (t.reach or 6) then   -- v309 a creature's spot: 40 yards short
            local line = t.seen and QG.tr("{0} seen here"):gsub("{0}", function() return t.name end) or QG.tr("Destination reached: {0}"):gsub("{0}", function() return t.name end)
            GT.playTing("arrive")   -- v300 da da DAHHHH
            say1(line); if ZenVCIMsg and ZenVCIMsg.queue then pcall(ZenVCIMsg.queue, line) end; GT.target = nil; return   -- v247 (user: "a DESTINATION REACHED needs to be said when one reaches their location"), read aloud too
        end
        if now - (t.said or 0) > 12 then
            t.said = now
            local msg = t.name .. ": " .. math.floor(left + (t.viaLen or 0) + 0.5) .. " yards"   -- v304 no "Next: ..." (user: in twisty places the way ahead kept changing)
            for i = 1, math.min(#pts - 1, 6) do   -- a slope or a drop in the next stretch
                local hu = pts[i].hue
                if hu and hu ~= "circ" then msg = msg .. ((hu == "drop" and ". A drop ahead") or (hu == "up" and ". The way goes up ahead") or ". The way goes down ahead"); break end
            end
            say1(msg)
        end
        local r, g, b = color()
        -- v319 the glow on the game screen. v321 (user, 2026-12-10: "you can find the info you need by looking at theirs for distance?"): MapWise's spacing
        -- (MapWise\RouteNavigation.lua): the glow sits on the next corner of the way (a bend of 45 degrees or more, measured 3 yards either side) at least 12 yards
        -- along it, or 45 yards along a straight, or on the place when that is nearer. It stays put while you walk to it, and moves on once you are within 7 yards of
        -- it (a quarter of its distance on a short stretch, never under 2), or when the way no longer passes it (3 yards). Before it sat 5 yards ahead of you and
        -- crept along with you instead of marking the turn.
        do
            local X, Y, cum = {}, {}, { 0 }
            for i = 1, #pts do X[i], Y[i] = pts[i][1] * w, pts[i][2] * h end
            for i = 2, #pts do cum[i] = cum[i - 1] + math.sqrt((X[i] - X[i - 1]) ^ 2 + (Y[i] - Y[i - 1]) ^ 2) end
            local PX0, PY0 = px * w, py * h
            local cp = GT.glowCp
            if cp and cp.t == t and cp.id == c.id and now - cp.seen < 2 then
                local cx, cy = cp.x * w, cp.y * h
                local on = false
                for i = 1, #pts - 1 do
                    local dx, dy = X[i + 1] - X[i], Y[i + 1] - Y[i]
                    local L2 = dx * dx + dy * dy
                    local u = L2 > 0 and math.max(0, math.min(1, ((cx - X[i]) * dx + (cy - Y[i]) * dy) / L2)) or 0
                    if (X[i] + dx * u - cx) ^ 2 + (Y[i] + dy * u - cy) ^ 2 <= 9 then on = true break end
                end
                if not on or (cx - PX0) ^ 2 + (cy - PY0) ^ 2 <= cp.tol * cp.tol then cp = nil end
            else
                cp = nil
            end
            if not cp and #pts >= 2 then
                local function at(d)
                    for i = 2, #pts do
                        if cum[i] >= d then local sl = cum[i] - cum[i - 1]; local u = sl > 0 and (d - cum[i - 1]) / sl or 0; return X[i - 1] + (X[i] - X[i - 1]) * u, Y[i - 1] + (Y[i] - Y[i - 1]) * u end
                    end
                    return X[#pts], Y[#pts]
                end
                local gx, gy, ga
                for i = 2, #pts - 1 do
                    if cum[i] > 45 then break end
                    if cum[i] >= 12 then
                        local bx, by = at(cum[i] - 3)
                        local fx, fy = at(cum[i] + 3)
                        local ax, ay, cx, cy = X[i] - bx, Y[i] - by, fx - X[i], fy - Y[i]
                        local la, lc = math.sqrt(ax * ax + ay * ay), math.sqrt(cx * cx + cy * cy)
                        -- a hairpin brings a corner 12 yards along the way back beside you: one you would already have reached is skipped (tested on the
                        -- Orgrimmar bank route, where one sat 3 yards away)
                        local far2 = (X[i] - PX0) ^ 2 + (Y[i] - PY0) ^ 2 > (math.max(2, math.min(7, cum[i] * 0.25)) + 2) ^ 2
                        if far2 and la > 0.5 and lc > 0.5 and (ax * cx + ay * cy) / (la * lc) < 0.7 then gx, gy, ga = X[i], Y[i], cum[i] break end
                    end
                end
                for i = 1, #pts - 1 do   -- v260 on a tower's ramp the marker stays a quarter turn or so ahead (45 yards on would be right over your head)
                    if cum[i] > 12 then break end
                    if pts[i].tw and pts[i + 1].tw then
                        local q = cum[i] + math.max(4, math.min(12, (pts[i].r or 8) * 1.2))
                        if not gx or q < ga then ga = math.min(q, cum[#pts]); gx, gy = at(ga) end
                        break
                    end
                end
                if not gx then ga = math.min(45, cum[#pts]); gx, gy = at(ga) end
                local nx, ny = at(ga + 6)   -- v329 the way on from the corner, for the marker's tip (back along the way at the very end)
                if (nx - gx) ^ 2 + (ny - gy) ^ 2 < 1 then local bx, by = at(math.max(0, ga - 6)); nx, ny = gx + (gx - bx), gy + (gy - by) end
                cp = { t = t, id = c.id, x = gx / w, y = gy / h, tol = math.max(2, math.min(7, ga * 0.25)), ue = nx - gx, un = -(ny - gy) }
                GT.glowCp = cp
            end
            if cp then
                cp.seen = now
                GT.glowWant = { id = c.id, x = cp.x, y = cp.y, cid = string.format("%.5f:%.5f", cp.x, cp.y),
                    dist = math.sqrt((cp.x * w - PX0) ^ 2 + (cp.y * h - PY0) ^ 2), tid = t, at = now, r = r, g = g, b = b, ue = cp.ue, un = cp.un }
            end
        end
        if Minimap and Minimap:IsVisible() then
            if not GT.mini then GT.mini = holder(Minimap); GT.mini:SetPoint("CENTER", Minimap, "CENTER", 0, 0); GT.mini:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 5) end
            local zoom = (Minimap:GetZoom() or 0) + 1
            local diam = (IsIndoors and IsIndoors() and DIAM.indoor or DIAM.outdoor)[zoom] or 300
            local rad = Minimap:GetWidth() / 2
            local s = rad / (diam / 2)   -- pixels per yard
            local rot = GetCVar and GetCVar("rotateMinimap") == "1"
            local function proj(list)
            local mp = {}
            for i, p in ipairs(list) do
                local ex, ny = (p[1] - px) * w, -(p[2] - py) * h
                local sx, sy = ex, ny
                if rot then sx, sy = ex * math.cos(face) + ny * math.sin(face), -ex * math.sin(face) + ny * math.cos(face) end
                sx, sy = sx * s, sy * s
                local dd = math.sqrt(sx * sx + sy * sy)
                local lim = rad - 6
                if dd > lim and i > 1 then
                    local prev = mp[#mp]
                    local ax, ay = prev[1], prev[2]
                    local t0 = 1
                    for k = 1, 20 do local tt = k / 20; local qx, qy = ax + (sx - ax) * tt, ay + (sy - ay) * tt; if qx * qx + qy * qy > lim * lim then t0 = (k - 1) / 20 break end end
                    mp[#mp + 1] = { ax + (sx - ax) * t0, ay + (sy - ay) * t0 }
                    break
                end
                mp[#mp + 1] = { sx, sy, hue = p.hue, guess = p.guess, hop = p.hop }
            end
            return mp
            end
            local mp = proj(GT.twAhead(pts, w, h))
            drawPath(GT.mini, mp, now, 1, r, g, b, 1, 0.5)   -- v320 (user, 2026-12-10: "make the lines on the minimap thinner ... reduce by half or even 2/3s"): half
            -- v321 the hop way, in the hop colour, over the safe way (a child of the path's own frame, so it hides whenever the path does)
            local alt = GT.alt
            if alt and #alt > 1 and GT.altFor == GT.pts then
                alt[1] = { px, py, hop = true }
                if not GT.miniHop then GT.miniHop = holder(GT.mini); GT.miniHop:SetPoint("CENTER", GT.mini, "CENTER", 0, 0) end
                GT.miniHop:SetFrameLevel((GT.mini:GetFrameLevel() or 1) + 1)
                drawPath(GT.miniHop, proj(alt), now, 1, r, g, b, 1, 0.5)
            elseif GT.miniHop then GT.miniHop:Hide() end
        elseif GT.mini then GT.mini:Hide() end
        local shown = false
        pcall(function()
            local wm = WorldMapFrame
            if not (wm and wm:IsVisible() and wm.GetMapID and wm:GetMapID() == t.id) then return end
            local child = wm.ScrollContainer and wm.ScrollContainer.Child
            if not child then return end
            if not GT.map then GT.map = holder(child) end
            if GT.map:GetParent() ~= child then GT.map:SetParent(child) end
            GT.map:ClearAllPoints(); GT.map:SetPoint("CENTER", child, "TOPLEFT", px * child:GetWidth(), -py * child:GetHeight())
            GT.map:SetFrameLevel((child:GetFrameLevel() or 1) + 60)
            local u = 1 / ((child.GetScale and child:GetScale()) or 1)
            local mp = {}
            for _, p in ipairs(pts) do mp[#mp + 1] = { (p[1] - px) * child:GetWidth(), -(p[2] - py) * child:GetHeight(), hue = p.hue, guess = p.guess } end
            drawPath(GT.map, mp, now, u, r, g, b, 1); shown = true
            local alt = GT.alt
            if alt and #alt > 1 and GT.altFor == GT.pts then
                if not GT.mapHop then GT.mapHop = holder(GT.map); GT.mapHop:SetPoint("CENTER", GT.map, "CENTER", 0, 0) end
                GT.mapHop:SetFrameLevel((GT.map:GetFrameLevel() or 1) + 1)
                local hp = { { 0, 0, hop = true } }
                for k2 = 2, #alt do local p = alt[k2]; hp[#hp + 1] = { (p[1] - px) * child:GetWidth(), -(p[2] - py) * child:GetHeight(), hop = true } end
                drawPath(GT.mapHop, hp, now, u, r, g, b, 1)
            elseif GT.mapHop then GT.mapHop:Hide() end
        end)
        if not shown and GT.map then GT.map:Hide() end
    end
    -- v225 (2026-12-02): the counter lives in GT, not in two new locals. With them the main chunk had MORE than WoW's Lua limit of 200 locals and the whole
    -- helper failed to load ("main function has more than 200 local variables"; found with a Lua 5.1 check, true since the 12-01 port). Same behaviour.
    GT.acc = 0
    CreateFrame("Frame"):SetScript("OnUpdate", function(_, el) GT.acc = GT.acc + (el or 0); if GT.acc < 0.05 then return end; GT.acc = 0; pcall(GT.tick) end)
end
local function moveStep(dir)
    if EM.on then EM.nudge(dir) return end   -- v120 edit layout
    ZenVCIExportDB._lastAct = date("%H:%M:%S") .. " move " .. tostring(dir) .. " (" .. tostring(mark.kind) .. ")"
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), dir = dir, acted = "nothing" }
    pcall(function()
        if mark.kind == "goto" and ZenVCIGoto.isOpen() and ZenVCIGoto.otherWindow() then ZenVCIGoto.close() end   -- v250 a game window opened: the go to list steps aside
        if mark.kind == "goto" and ZenVCIGoto.isOpen() then ZenVCIGoto.move(dir); rec.acted = "goto " .. mark.i return end   -- v238
        if mark.kind == "pad" and pad.frame and pad.frame:IsShown() then   -- v91
            local list = padSlots()
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(mark.i, #list), dir)
            lightUp(list)
            rec.acted = "pad key " .. tostring(list[mark.i] and list[mark.i].padKey)
            return
        end
        if (mark.kind == "prof" or mark.kind == "proftab" or mark.kind == "profbook") and QG.profAny() then   -- v130 recipes, or the tabs (v132 or the overview)
            local list = (mark.kind == "prof" and QG.profLines()) or (mark.kind == "profbook" and QG.profBookLines()) or QG.profTabs()
            if #list == 0 then say1("nothing here to move to") return end
            local step = (dir == "up" or dir == "left") and -1 or 1
            local want = (mark.i == 0) and 1 or mark.i + step
            if want > #list then say1("end of the list") elseif want < 1 then say1("top of the list") end
            mark.i = math.max(1, math.min(#list, want))
            lightUp(list)
            rec.acted = mark.kind .. " " .. mark.i
            return
        end
        if mark.kind == "trainer" and QG.trainerOpen() then   -- v129 a trainer's list
            local list = QG.trainerLines()
            if #list == 0 then say1("nothing here to move to") return end
            local step = (dir == "up" or dir == "left") and -1 or 1
            local want = (mark.i == 0) and 1 or mark.i + step
            if want > #list then say1("end of the list") elseif want < 1 then say1("top of the list") end
            mark.i = math.max(1, math.min(#list, want))
            QG.trArm = nil
            lightUp(list)
            rec.acted = "trainer " .. mark.i
            return
        end
        if (mark.kind == "qmenu" and QG.qmenuOpen()) or (mark.kind == "popup" and QG.popupOpen()) or (mark.kind == "roll" and QG.rollOpen()) or (mark.kind == "qdetail" and QG.qdetailOpen()) then   -- v142 the game's quest menu (v144 or its yes/no box, v151 or a loot roll, v295 or a quest's page)
            local list = (mark.kind == "popup" and QG.popupLines()) or (mark.kind == "roll" and QG.rollLines()) or (mark.kind == "qdetail" and QG.qdetailLines()) or QG.qmenuLines()
            local step = (dir == "up" or dir == "left") and -1 or 1
            local want = mark.i + step
            if want > #list then say1("end of the list") elseif want < 1 then say1("top of the list") end
            mark.i = math.max(1, math.min(#list, want))
            lightUp(list)
            rec.acted = mark.kind .. " " .. mark.i
            return
        end
        if (mark.kind == "qlog" and QG.qlogOpen()) or (mark.kind == "qmap" and QG.mapOpen()) then   -- v124
            local list = mark.kind == "qlog" and QG.qlogLines() or QG.mapPins()
            if #list == 0 then say1("nothing here to move to") return end
            -- both sides are lists, like the flight master's (user: "the map should work like the flight master... it will expand as time goes on")
            local step = (dir == "up" or dir == "left") and -1 or 1
            local want = (mark.i == 0) and 1 or mark.i + step
            if want > #list then say1("end of the list") elseif want < 1 then say1("top of the list") end
            mark.i = math.max(1, math.min(#list, want))
            lightUp(list)
            rec.acted = mark.kind .. " " .. mark.i
            return
        end
        if QG.rewardStart() then rec.acted = "reward 1 (started by the move)" return end   -- v139
        if mark.kind == "qreward" and TM.qrewardOpen() then   -- v106
            local list = TM.qrewardSlots()
            if #list == 0 then say1("no rewards to choose here") return end
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(math.max(mark.i, 1), #list), dir)
            lightUp(list)
            rec.acted = "reward " .. mark.i
            return
        end
        if mark.kind == "gbank" and TM.gbankOpen() then   -- v104
            local list = TM.gbankSlots()
            if #list == 0 then say1("nothing in the guild bank window to move to") return end
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(math.max(mark.i, 1), #list), dir)
            lightUp(list)
            rec.acted = "guild bank line " .. mark.i
            return
        end
        if mark.kind == "bank" and TM.bankOpen() then   -- v100
            local list = TM.bankSlots()
            if #list == 0 then say1("nothing in the bank window to move to") return end
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(math.max(mark.i, 1), #list), dir)
            lightUp(list)
            rec.acted = "bank line " .. mark.i
            return
        end
        if mark.kind == "mail" and TM.mailOpen() then   -- v95
            local list = TM.mailSlots()
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(math.max(mark.i, 1), #list), dir)
            lightUp(list)
            rec.acted = "mail line " .. mark.i
            return
        end
        if mark.kind == "trade" and TM.tradeOpen() then   -- v95
            local list = TM.tradeSlots()
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(math.max(mark.i, 1), #list), dir)
            lightUp(list)
            rec.acted = "trade line " .. mark.i
            return
        end
        if mark.kind == "taxi" and taxiOpen() then   -- v88
            local list = taxiSlots()
            if #list == 0 then say1("no flight points to fly to from here") return end
            local step = (dir == "up" or dir == "left") and -1 or 1
            local want = (mark.i == 0) and 1 or mark.i + step
            if want > #list then say1("end of the list") elseif want < 1 then say1("top of the list") end
            mark.i = math.max(1, math.min(#list, want))
            lightUp(list)
            rec.acted = "flight point " .. mark.i
            return
        end
        if mark.kind == "ah" and ahOpen() then   -- v77
            local list = ahSlots()
            if #list == 0 then say1("nothing in the auction house lists yet") return end
            mark.i = (mark.i == 0) and 1 or ahNeighbour(list, math.min(mark.i, #list), dir)
            lightUp(list)
            rec.acted = "auction row " .. mark.i
            return
        end
        if (mark.kind == "tal" or mark.kind == "taltab") and QG.talOpen() then   -- v179 the talents (or their tabs), by position
            local list = QG.talSlots(mark.kind == "taltab")
            if #list == 0 then say1("nothing here to move to") return end
            mark.i = (mark.i == 0) and 1 or QG.charNeighbour(list, math.min(mark.i, #list), dir)
            lightUp(list)
            rec.acted = "talents " .. mark.i
            return
        end
        if (mark.kind == "sbook" or mark.kind == "sbooktab") and QG.sbookOpen() then   -- v178 the spellbook (or its tabs), by position
            local list = QG.sbookSlots(mark.kind == "sbooktab")
            if #list == 0 then say1("nothing here to move to") return end
            mark.i = (mark.i == 0) and 1 or QG.charNeighbour(list, math.min(mark.i, #list), dir)
            lightUp(list)
            rec.acted = "spellbook " .. mark.i
            return
        end
        if mark.kind == "char" and QG.charOpen() then   -- v177 the character pane, by position like the bags
            local list = QG.charSlots()
            mark.i = (mark.i == 0) and 1 or QG.charNeighbour(list, math.min(mark.i, #list), dir)
            lightUp(list)
            rec.acted = "character slot " .. mark.i
            return
        end
        if mark.kind == "bags" and bagsOpen() then
            local list = bagSlots()
            mark.i = (mark.i == 0) and 1 or bagNeighbour(list, math.min(mark.i, #list), dir)
            lightUp(list)
            rec.acted = "bag slot " .. mark.i
            return
        end
        if merchantOpen() then
            local list = merchantSlots()
            if #list == 0 then return end
            if mark.kind ~= "merchant" then mark.kind, mark.i = "merchant", 0 end
            local step = (dir == "up" and -2) or (dir == "down" and 2) or (dir == "left" and -1) or 1   -- the vendor shows two items side by side
            local want = mark.i == 0 and 1 or mark.i + step
            -- v68 (2026-11-07): the add-on never presses the vendor's page arrow itself (that brought the blocked box at 14:48). The page is turned by the
            -- "move page right" / "move page left" commands, which run the game's own /click macro on the arrow (a game-approved press).
            if want > #list then say1("end of this page: say {Move Page Right:move page right}")
            elseif want < 1 and mark.i ~= 0 then say1("start of this page: say {Move Page Left:move page left}") end
            mark.i = math.max(1, math.min(#list, want))
            lightUp(list)
            rec.acted = "vendor item " .. mark.i
        elseif isUp("QuestFrameGreetingPanel") then   -- v122
            local list = qgreetLines()
            if #list == 0 then return end
            if mark.kind ~= "qgreet" then mark.kind, mark.i = "qgreet", 0 end
            local step = (dir == "up" or dir == "left") and -1 or 1
            mark.i = math.max(1, math.min(#list, mark.i == 0 and 1 or mark.i + step))
            lightUp(list)
            rec.acted = "quest line " .. mark.i
        elseif isUp("GossipFrame") then
            local list = gossipLines()
            if #list == 0 then return end
            if mark.kind ~= "gossip" then mark.kind, mark.i = "gossip", 0 end
            local step = (dir == "up" or dir == "left") and -1 or 1
            mark.i = math.max(1, math.min(#list, mark.i == 0 and 1 or mark.i + step))
            lightUp(list)
            rec.acted = "talk line " .. mark.i
        end
    end)
    if rec.acted == "nothing" and QG.zm("IsOpen") then QG.zm("Move", dir); rec.acted = "dungeon map " .. dir end   -- v268 nothing outlined to move: the open dungeon map moves
    ZenVCIExportDB._move = rec
end

-- v136 NEW SPELLS (user 2026-11-16: "the /zenvc bars needs to have a voiced command ... NEW SPELLS"): what /zenvc bars yes does, from a key. Only spells on NO bar,
-- only into a completely empty bar, nothing on the player's bars is replaced; /zenvc undo takes them away. VCF asks first in its own box, then asks to reload twice.
buttonOwner.zvNewSpells = function()
    if InCombatLockdown() then say1("not in combat, please.") return end
    local plan, skipped, nbars = makePlan()
    if #plan + #skipped == 0 then say1("NEW SPELLS: every spell you know is already on a bar. Nothing to place.") return end
    if nbars == 0 or #plan == 0 then
        say1("NEW SPELLS: " .. (#plan + #skipped) .. " spell(s) are on no bar, but there is no spare action bar to put them on (one with nothing on it, or free slots on the bar NEW SPELLS filled before), so nothing changed. Turn on another action bar in the game's settings, then say {New Spells:new spells} again.")
        return
    end
    planned = plan
    local n = doPlace(true) or 0
    say1("NEW SPELLS: placed " .. n .. " spell(s) with keys. VCFI now asks you to reload the game.")
    if #skipped > 0 then say1("NEW SPELLS: no room or no free key for: " .. table.concat(skipped, ", ")) end
end

local function buyStep()
    -- v136 (user: "I tried to buy my first spell ... wouldnt let me BUY THAT"): at a trainer with the outline not on its list, the outline goes to the first skill you can train
    if QG.trainerOpen() and mark.kind ~= "trainer" and not (mark.kind == "merchant" and merchantOpen()) then
        local list = QG.trainerLines()
        local first
        local money = GetMoney and GetMoney() or 0   -- one you can afford first, otherwise the first one you could train
        for k, e in ipairs(list) do if not e.header and e.cat == "available" and not QG.trainWhy(e) and (GetTrainerServiceCost and GetTrainerServiceCost(e.trainer) or 0) <= money then first = k break end end
        if not first then for k, e in ipairs(list) do if not e.header and e.cat == "available" and not QG.trainWhy(e) then first = k break end end end
        if not first then say1("nothing at this trainer can be trained yet") return end
        mark.kind, mark.i = "trainer", first
        QG.trArm = nil
        lightUp(list)
    end
    if mark.kind == "trainer" and QG.trainerOpen() then   -- v129 train the outlined skill: the first "buy" asks, the second trains
        local e = QG.trainerLines()[mark.i]
        if not e or e.header then say1("move to a skill first") return end
        if e.cat == "used" then say1("you already know this") return end
        local why = QG.trainWhy(e)   -- v136 the game's own reason
        if why or e.cat ~= "available" then QG.trArm = nil; say1(why or ("cannot train " .. tostring(e.name) .. ": the game says it cannot be trained yet")) return end
        local cost = GetTrainerServiceCost and GetTrainerServiceCost(e.trainer) or 0
        local money = GetMoney and GetMoney() or 0
        local function cash(c) return (GetMoneyString and c and c > 0) and GetMoneyString(c, true) or "nothing" end
        if cost > money then QG.trArm = nil; say1("not enough money for " .. tostring(e.name) .. ": it costs " .. cash(cost) .. ", you have " .. cash(money)) return end
        if QG.trArm ~= e.trainer then
            QG.trArm = e.trainer
            say1("train " .. tostring(e.name) .. " for " .. cash(cost) .. "? say {Buy:buy} again to train it")
            return
        end
        QG.trArm = nil
        local ok, err = pcall(BuyTrainerService, e.trainer)
        say1(ok and ("trained " .. tostring(e.name)) or ("could not train: " .. tostring(err)))
        return
    end
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    pcall(function()
        if not merchantOpen() then rec.acted = "no vendor open"; say1("open a vendor or a trainer first") return end   -- v136 it was silent
        local list = merchantSlots()
        local e = mark.kind == "merchant" and list[mark.i]
        if not e then say1("say {Move Down:move down} or {Move Right:move right} first, to choose what to buy") rec.acted = "nothing chosen" return end
        BuyMerchantItem(e.index, 1)
        say1("bought " .. tostring(e.name))
        rec.acted = "bought " .. tostring(e.name)
    end)
    ZenVCIExportDB._buy = rec
end

-- v94 (2026-11-09, user: option 2, "that is how the bags works, so ... do that"): at a vendor "buy that" works like "use that" in the bags:
-- the first press changes the outline's colour and says what would be bought; saying it again within 30 seconds buys it. Moving the
-- outline or waiting cancels. (In the Auction House the same key is pointed at the game's own Buy button instead, see aimKey.)
local function buyThatStep()
    if not merchantOpen() then buyStep() return end
    local e = mark.kind == "merchant" and merchantSlots()[mark.i]
    if not e then buyStep() return end   -- buyStep says what to do first
    local now = GetTime and GetTime() or 0
    if armed.kind == "buy" and now - armed.at < 30 then armed.kind = nil; markColor(MARK_ORANGE); buyStep() return end
    armed.kind, armed.at = "buy", now
    markColor(MARK_TEAL)
    local cost   -- v191 the price in the question
    pcall(function()
        local price = QG.merchantPrice(e)
        if price > 0 then cost = QG.coinWords(price) end
    end)
    if cost then say1(QG.tr("buy {0} for {1}? say {Buy:buy} again to buy it"):gsub("{0}", function() return tostring(e.name) end):gsub("{1}", function() return cost end))
    else say1("buy " .. tostring(e.name) .. "? say {Buy:buy} again to buy it") end
    if C_Timer and C_Timer.After then C_Timer.After(30, function() if armed.kind == "buy" and (GetTime() - armed.at) >= 29 then disarm() end end) end
end

local function sellJunkStep()
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), sold = 0 }
    pcall(function()
        if not isUp("MerchantFrame") then say1("open a vendor first") return end
        local slots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
        local use = (C_Container and C_Container.UseContainerItem) or UseContainerItem
        for bag = 0, 4 do
            for slot = 1, (slots(bag) or 0) do
                local quality, noValue
                if C_Container and C_Container.GetContainerItemInfo then
                    local info = C_Container.GetContainerItemInfo(bag, slot)
                    if info then quality, noValue = info.quality, info.hasNoValue end
                else
                    local _, _, _, q, _, _, _, _, nv = GetContainerItemInfo(bag, slot)
                    quality, noValue = q, nv
                end
                if quality == 0 and not noValue then use(bag, slot); rec.sold = rec.sold + 1 end
            end
        end
        say1(rec.sold == 0 and "no grey items to sell" or ("sold " .. rec.sold .. " grey item(s)"))
    end)
    ZenVCIExportDB._sell = rec
end

local function repairStep()
    pcall(function()
        if not isUp("MerchantFrame") then say1("open a vendor first") return end
        if CanMerchantRepair and CanMerchantRepair() then
            local cost = GetRepairAllCost and GetRepairAllCost() or 0
            if cost and cost > 0 then RepairAllItems(); say1("repaired everything") else say1("nothing needs repairing") end
        else say1("this vendor cannot repair") end
    end)
end

local navEvents = CreateFrame("Frame")
pcall(function() navEvents:RegisterEvent("MERCHANT_CLOSED"); navEvents:RegisterEvent("GOSSIP_CLOSED") end)
navEvents:SetScript("OnEvent", function(_, ev)
    if ev == "BAG_CLOSED" and mark.kind ~= "bags" then return end
    mark.kind, mark.i = nil, 0; markerOff()
end)


-- v48 "switch side": vendor items <-> your bags (bags are opened when they are closed)
local function switchSideStep()
    if EM.on then EM.pick(1) return end   -- v120 edit layout: next piece
    if QG.zm("IsOpen") and not mark.kind then QG.zmStep(1) return end   -- v268 "next piece" is one sound from "next part": with a dungeon map open and nothing outlined it is the next part
    if (mark.kind == "qlog" or mark.kind == "qmap") and QG.mapOpen() then QG.flip() return end   -- v124 the map: quest log side <-> map side
    if (mark.kind == "tal" or mark.kind == "taltab") and QG.talOpen() then   -- v179 the talents <-> their tabs
        local toTabs = mark.kind ~= "taltab"
        local list = QG.talSlots(toTabs)
        if #list == 0 then say1(toTabs and "no tabs here" or "no talents here") return end
        mark.kind, mark.i = toTabs and "taltab" or "tal", 1
        lightUp(list)
        return
    end
    if (mark.kind == "sbook" or mark.kind == "sbooktab") and QG.sbookOpen() then   -- v178 the spells <-> the spellbook's tabs
        local toTabs = mark.kind ~= "sbooktab"
        local list = QG.sbookSlots(toTabs)
        if #list == 0 then say1(toTabs and "no tabs here" or "no spells here") return end
        mark.kind, mark.i = toTabs and "sbooktab" or "sbook", toTabs and 1 or QG.sbookFirst(list)
        lightUp(list)
        return
    end
    if (mark.kind == "prof" or mark.kind == "proftab" or mark.kind == "profbook") and QG.profAny() then   -- v130 recipes <-> the profession tabs (v132 the overview too)
        local toTabs = mark.kind ~= "proftab"
        local list = toTabs and QG.profTabs() or (QG.profOpen() and QG.profLines() or QG.profBookLines())
        if #list == 0 then say1(toTabs and "no profession tabs here" or "no recipes here") return end
        mark.kind, mark.i = toTabs and "proftab" or (QG.profOpen() and "prof" or "profbook"), 1
        lightUp(list)
        return
    end
    -- v224 (user: "if the bags are open it goes to bags, if the bags are not it should go to the six tabs"): the character window
    if mark.kind == "char" and QG.charOpen() then
        local l = QG.charSlots()
        local cur = l[mark.i]
        if cur and cur.charSide then   -- from the six tabs back to the gear slots (when this panel has them)
            for k, e in ipairs(l) do if e.invSlot then mark.i = k; lightUp(l) return end end
            say1("these tabs are all there is on this panel: move up or down, say {Select:select} to open one") return
        elseif not bagsOpen() then   -- bags closed: the six tabs
            for k, e in ipairs(l) do if e.charSide then mark.i = k; lightUp(l) return end end
            say1("the tabs at the right of the character window were not found; open your bags to go to them instead") return
        end
    end
    pcall(function()
        if mark.kind ~= "bags" then
            -- never opened from here: the game forbids an add-on opening bags in controller mode (v51)
            local list = bagSlots()
            if #list == 0 then say1("open your bags first, then say {Move My Box:move my box}") return end
            mark.kind, mark.i = "bags", 1
            lightUp(list)
        else
            if TM.tradeOpen() then   -- v95 back from the bags to the trade window
                mark.kind, mark.i = "trade", 1
                lightUp(TM.tradeSlots())
            elseif TM.gbankOpen() and #TM.gbankSlots() > 0 then   -- v104 from the bags to the guild bank
                mark.kind, mark.i = "gbank", 1
                lightUp(TM.gbankSlots())
            elseif TM.bankOpen() and #TM.bankSlots() > 0 then   -- v100 from the bags to the bank
                mark.kind, mark.i = "bank", 1
                lightUp(TM.bankSlots())
            elseif TM.mailSendOpen() then   -- v95 back from the bags to the mail
                mark.kind, mark.i = "mail", 1
                lightUp(TM.mailSlots())
            elseif merchantOpen() then
                local list = merchantSlots()
                mark.kind, mark.i = "merchant", 1
                lightUp(list)
            elseif #QG.charSlots() > 0 then   -- v177 from the bags to the character pane
                mark.kind, mark.i = "char", 1
                lightUp(QG.charSlots())
            else
                mark.kind, mark.i = nil, 0
                markerOff()
                say1("outline off")
            end
        end
    end)
end

-- v48 "sell that": the outlined bag item, only at a vendor
-- v219 C (user: option C): with the Auction House open, SELECT on a bag item puts it on the Sell screen, what the game's right-click does
-- (AuctionHouseFrame:SetPostItem). Nothing is posted: Post is its own button on the Sell screen.
function ZenVCIAHS.post()
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    pcall(function()
        local e = mark.kind == "bags" and bagSlots()[mark.i]
        if not e then say1("move to the item in your bags first") rec.acted = "nothing outlined" return end
        if e.name == "empty" then say1("that slot is empty") rec.acted = "empty slot" return end
        local loc = ItemLocation and ItemLocation.CreateFromBagAndSlot and ItemLocation:CreateFromBagAndSlot(e.bag, e.slot)
        rec.item = tostring(e.name); rec.hasLoc = loc and true or false
        rec.setPostItem = type(AuctionHouseFrame and AuctionHouseFrame.SetPostItem)
        if loc and C_AuctionHouse and C_AuctionHouse.IsSellItemValid then
            local ok = C_AuctionHouse.IsSellItemValid(loc, false)
            rec.valid = ok and true or false
            if not ok then say1(tostring(e.name) .. " cannot be sold at the auction house") rec.acted = "not sellable" return end
        end
        if loc and AuctionHouseFrame and AuctionHouseFrame.SetPostItem then
            AuctionHouseFrame:SetPostItem(loc)
            say1(tostring(e.name) .. " is on the Sell screen. Set the price, then move to Post and say {Select:select}")
            rec.acted = "put on the Sell screen"
        else
            say1("this game does not let VCFI put an item on the Sell screen: right-click the item with the mouse")
            rec.acted = "SetPostItem missing"
        end
    end)
    ZenVCIExportDB._ahSell = rec
end
local function sellThatStep()
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    pcall(function()
        if not isUp("MerchantFrame") then say1("open a vendor first: outside a vendor this would use or equip the item") rec.acted = "no vendor" return end
        local e = mark.kind == "bags" and bagSlots()[mark.i]
        if not e then say1("say {Move My Box:move my box}, then move to the item to sell") rec.acted = "nothing outlined" return end
        if e.name == "empty" then say1("that slot is empty") rec.acted = "empty slot" return end
        local use = (C_Container and C_Container.UseContainerItem) or UseContainerItem
        use(e.bag, e.slot)
        say1("sold " .. tostring(e.name))
        rec.acted = "sold " .. tostring(e.name)
    end)
    ZenVCIExportDB._sellThat = rec
end

-- v61 (2026-11-07, user: "I want to be able to use or destroy the item with voice after a confirmation box"): the bag item outlined by move up/down/left/right.
-- VCFI asks first (X yes, B no), so these run only after the player said yes. Items named in RENAME AN ITEM are not affected.
local function outlinedBagItem(rec)
    local e = mark.kind == "bags" and bagSlots()[mark.i]
    if not e then say1("open your bags, say {Move My Box:move my box}, then move to the item") rec.acted = "nothing outlined" return nil end
    if e.name == "empty" then say1("that slot is empty") rec.acted = "empty slot" return nil end
    return e
end

local function useThatStep()
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    pcall(function()
        if isUp("MerchantFrame") then say1("a vendor is open, so using it would sell it: say {Sell That:sell that}, or close the vendor first") rec.acted = "vendor open: not used" return end
        local e = outlinedBagItem(rec)
        if not e then return end
        -- v74: never UseContainerItem here (protected). Using happens only through the secure button (useArmSecure).
        if InCombatLockdown() then say1("not while in combat: say {Use That:use that} again after the fight") rec.acted = "in combat: not used" return end
        say1("say {Use That:use that} again")
        rec.acted = "not used: the secure button was not ready"
    end)
    ZenVCIExportDB._useThat = rec
end

local function destroyThatStep()
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    pcall(function()
        local e = outlinedBagItem(rec)
        if not e then return end
        if CursorHasItem and CursorHasItem() then ClearCursor() end
        local pick = (C_Container and C_Container.PickupContainerItem) or PickupContainerItem
        pick(e.bag, e.slot)
        local kind = GetCursorInfo and GetCursorInfo()
        if kind ~= "item" then say1("could not pick it up, nothing was destroyed") rec.acted = "pick up failed: nothing destroyed" return end
        DeleteCursorItem()
        say1("destroyed " .. tostring(e.name))
        rec.acted = "destroyed " .. tostring(e.name)
    end)
    ZenVCIExportDB._destroyThat = rec
end

-- v134 a snapshot for the blocked-action record (read only)
buttonOwner.zvDiag = function()
    local t = {}
    pcall(function()
        t[#t + 1] = "move=" .. tostring(mark.kind) .. " line " .. tostring(mark.i)
        local on = markFrame and markFrame.IsShown and markFrame:IsShown()
        local rel = on and markFrame.GetPoint and select(2, markFrame:GetPoint(1))
        local rn = rel and ((rel.GetName and rel:GetName()) or (rel.GetDebugName and select(2, pcall(rel.GetDebugName, rel)))) or nil
        t[#t + 1] = "outline=" .. (on and tostring(rn or "shown") or "off")
        t[#t + 1] = "waiting=" .. tostring(armed.kind)
        local open = {}
        for _, n in ipairs({ "WorldMapFrame", "QuestFrame", "GossipFrame", "MerchantFrame", "ClassTrainerFrame", "ProfessionsFrame", "BankFrame", "MailFrame",
                              "TradeFrame", "AuctionHouseFrame", "TaxiFrame", "ContainerFrameCombinedBags", "ContainerFrame1", "CharacterFrame", "SpellBookFrame",
                              "PlayerSpellsFrame", "GameMenuFrame", "StaticPopup1" }) do if isUp(n) then open[#open + 1] = n end end
        t[#t + 1] = "open=" .. (#open > 0 and table.concat(open, "+") or "none")
        t[#t + 1] = "combat=" .. tostring(InCombatLockdown and InCombatLockdown())
        t[#t + 1] = "target=" .. tostring(UnitExists and UnitExists("target")) .. (UnitName and UnitExists and UnitExists("target") and ("(" .. tostring(UnitName("target")) .. ")") or "")
        t[#t + 1] = "softInteract=" .. tostring(GetCVar and GetCVar("SoftTargetInteract")) .. " gamepad=" .. tostring(GetCVar and GetCVar("GamePadEnable"))
        local c = ZenVCIExportDB._casts or {}
        local last = {}
        for k = math.max(1, #c - 3), #c do last[#last + 1] = tostring(c[k]) end
        t[#t + 1] = "last presses=" .. table.concat(last, " / ")
    end)
    return table.concat(t, "; ")
end
local function armOrFire(kind, step, b)
    local now = GetTime and GetTime() or 0
    if kind == "destroy" and mark.kind == "profbook" and QG.profBookOpen() then   -- v133 unlearn a profession, VCF asks first
        local u = QG.profBookLines()[mark.i]
        if not (u and u.unlearn) then say1("Say {Destroy That#unlearn:unlearn profession} to unlearn it. VCFI asks first.") return end
        if InCombatLockdown() then say1("not in combat, please.") return end
        local sec = secureClicker("ZenVCIUnlearnGo")
        if not sec.zvHooked then
            sec.zvHooked = true
            sec:HookScript("PostClick", function()
                if armed.kind ~= "unlearn" then return end
                ZenVCExportDB._unlearn = { at = date("%Y-%m-%d %H:%M:%S"), acted = "pressed the game's Unlearn button for " .. tostring(sec.zvName) }
                armed.kind = nil; markColor(MARK_ORANGE)
                local f = armed.unaim; armed.unaim = nil
                if f and C_Timer and C_Timer.After then C_Timer.After(0.3, function() pcall(f) end) end
                say1("the game now asks too: say {Accept invite#unlearn:accept unlearn} to unlearn, or {Decline invite#unlearn:decline unlearn} to keep it")
            end)
        end
        sec.zvName = u.pname
        aimKey("/click zenvcidestroythat", "ZenVCIUnlearnGo", u.fr)
        armed.kind, armed.at = "unlearn", now
        armed.unaim = function() aimKey("/click zenvcidestroythat") end
        markColor(MARK_RED)
        say1("unlearn " .. tostring(u.pname) .. "? Answer in VCFI: say {App confirm_yes:yes do that} or {App confirm_no:no do not} (X or B on a controller)")
        if C_Timer and C_Timer.After then C_Timer.After(30, function() if armed.kind == "unlearn" and (GetTime() - armed.at) >= 29 then disarm() end end) end
        return
    end
    if armed.kind == kind and now - armed.at < 30 then
        armed.kind = nil; markColor(MARK_ORANGE)
        if kind == "use" then useBindBack(); step(); return end   -- v74: a use press that reached this ordinary button did not go through the secure one
        step(); return
    end
    local e = mark.kind == "bags" and bagSlots()[mark.i]
    if not e or e.name == "empty" or (kind == "use" and (isUp("MerchantFrame") or InCombatLockdown())) then step(); return end   -- nothing to wait for: the step says why
    if kind == "use" and not useArmSecure(e, b and b.key, b and b.id) then step(); return end
    armed.kind, armed.at = kind, now
    markColor(kind == "destroy" and MARK_RED or MARK_TEAL)
    say1((kind == "destroy" and "destroy " or (isUp("TradeFrame") and "put in the trade: " or isUp("SendMailFrame") and "attach to the mail: " or "use ")) .. tostring(e.name) .. "? Answer in VCFI: say {App confirm_yes:yes do that} or {App confirm_no:no do not} (X or B on a controller)")   -- v95
    if C_Timer and C_Timer.After then C_Timer.After(30, function() if armed.kind == kind and (GetTime() - armed.at) >= 29 then disarm() end end) end
end

-- v95 "finish trade" (user: "SAY IT 2X SO WE CAN SEE THE TERMS OF THE TRADE"). The first time: the box shows the whole trade, the outline goes onto the
-- trade window's own Trade button (teal) and the key is pointed at that button (the game's own click, see aimKey). The second time, within 30 seconds,
-- is that click. If either side changes the trade in between, the first one is cancelled and the new terms are shown.
local function finishTradeStep()
    ZenVCIExportDB._lastAct = date("%H:%M:%S") .. " finish trade"
    pcall(function()
        if not TM.tradeOpen() then say1("no trade window is open: target a player and say {Trade:trade}") return end
        if InCombatLockdown() then say1("not while in combat") return end
        local btn = _G.TradeFrameTradeButton
        if not btn then say1("could not find the trade window's Trade button") return end
        if armed.kind == "trade" and GetTime() - armed.at < 30 then
            disarm(); say1("the Trade button could not be pressed by voice: nothing was accepted. Say {Finish Trade:finish trade} to try again") return
        end
        local give, get = TM.tradeTerms()
        mark.kind, mark.i = "trade", 1
        lightUp(TM.tradeSlots())   -- the box shows the whole trade (and cancels anything else waiting)
        markerOn(btn)
        armed.kind, armed.at, armed.terms = "trade", GetTime(), give .. "|" .. get
        markColor(MARK_TEAL)
        aimKey("/click zenvcifinishtrade", "ZenVCITradeGo", btn)
        armed.unaim = function() aimKey("/click zenvcifinishtrade") end
        local g = _G["ZenVCITradeGo"]
        if g and not g.zvHooked then
            g.zvHooked = true
            g:HookScript("PostClick", function()
                ZenVCIExportDB._trade = { at = date("%Y-%m-%d %H:%M:%S"), acted = "pressed Trade", terms = armed.terms }
                if C_Timer and C_Timer.After then C_Timer.After(0.3, function() if armed.kind == "trade" then disarm() end end) end
            end)
        end
        say1("you give: " .. give .. ". you get: " .. get .. ". Say {Finish Trade:finish trade} again within 30 seconds to accept")
        local at = armed.at
        if C_Timer and C_Timer.After then C_Timer.After(30, function()
            if armed.kind == "trade" and armed.at == at then disarm(); say1("finish trade timed out: nothing was accepted") end
        end) end
    end)
end
do
    local tf = CreateFrame("Frame")
    for _, ev in ipairs({ "TRADE_SHOW", "TRADE_CLOSED", "TRADE_ACCEPT_UPDATE", "TRADE_PLAYER_ITEM_CHANGED", "TRADE_TARGET_ITEM_CHANGED", "TRADE_MONEY_CHANGED" }) do
        pcall(function() tf:RegisterEvent(ev) end)
    end
    local accP, accT = 0, 0
    local function refresh()
        if mark.kind == "trade" and TM.tradeOpen() and armed.kind ~= "trade" then
            local list = TM.tradeSlots()
            mark.i = math.max(1, math.min(mark.i, #list))
            lightUp(list)
        end
    end
    tf:SetScript("OnEvent", function(_, ev, a1, a2)
        pcall(function()
            if ev == "TRADE_SHOW" then   -- v98: no outline by itself; "start move" begins it
                accP, accT = 0, 0
            elseif ev == "TRADE_CLOSED" then
                if armed.kind == "trade" then disarm() end
                if mark.kind == "trade" then mark.kind, mark.i = nil, 0; markerOff() end
            elseif ev == "TRADE_ACCEPT_UPDATE" then
                local p, t = tonumber(a1) or 0, tonumber(a2) or 0
                if p == 1 and accP ~= 1 then
                    if armed.kind == "trade" then disarm() end
                    say1("you accepted. Waiting for " .. TM.tradeName())
                end
                if t == 1 and accT ~= 1 then say1(TM.tradeName() .. " accepted") end
                if p == 0 and accP == 1 then
                    local g, r = TM.tradeTerms()
                    say1("the trade changed, so you are no longer accepted. you give: " .. g .. ". you get: " .. r)
                end
                accP, accT = p, t
            else   -- an item or money changed on either side
                if armed.kind == "trade" then
                    local g, r = TM.tradeTerms()
                    if g .. "|" .. r ~= armed.terms then
                        disarm()
                        say1("the trade changed, so finish trade was cancelled. you give: " .. g .. ". you get: " .. r .. ". Say {Finish Trade:finish trade} to see it again")
                    end
                end
                if C_Timer and C_Timer.After then C_Timer.After(0.2, function() pcall(refresh) end) end
            end
        end)
    end)
end

-- v95 "send mail", said twice like "finish trade": the first time the box shows the whole mail and the outline goes onto the Send button; the second
-- time, within 30 seconds, is the game's own click on it. A change to the mail in between cancels the first one.
local function sendMailStep()
    ZenVCIExportDB._lastAct = date("%H:%M:%S") .. " send mail"
    pcall(function()
        if not TM.mailSendOpen() then
            say1(TM.mailOpen() and "open the Send Mail tab first: say {Start Move:start move}, then {Select:select}" or "open a mailbox first") return
        end
        if InCombatLockdown() then say1("not while in combat") return end
        local btn = _G.SendMailMailButton
        if not btn then say1("could not find the mailbox's Send button") return end
        if armed.kind == "mail" and GetTime() - armed.at < 30 then
            disarm(); say1("the Send button could not be pressed by voice: nothing was sent. Say {Send Mail:send mail} to try again") return
        end
        local to = _G.SendMailNameEditBox and SendMailNameEditBox:GetText() or ""
        mark.kind, mark.i = "mail", 1
        lightUp(TM.mailSlots())   -- the box shows the whole mail (and cancels anything else waiting)
        if to == "" then say1("who is it for? select on the to box and type the name first") return end
        if btn.IsEnabled and not btn:IsEnabled() then say1("the Send button is greyed out: add a subject or an item first") return end
        markerOn(btn)
        local tm = TM.mailTerms()
        armed.kind, armed.at, armed.terms = "mail", GetTime(), tm
        markColor(MARK_TEAL)
        aimKey("/click zenvcisendmail", "ZenVCIMailGo", btn)
        armed.unaim = function() aimKey("/click zenvcisendmail") end
        local g = _G["ZenVCIMailGo"]
        if g and not g.zvHooked then
            g.zvHooked = true
            g:HookScript("PostClick", function()
                if C_Timer and C_Timer.After then C_Timer.After(0.3, function() if armed.kind == "mail" then disarm() end end) end
            end)
        end
        say1(tm .. ". Say {Send Mail:send mail} again within 30 seconds to send it")
        local at = armed.at
        if C_Timer and C_Timer.After then C_Timer.After(30, function()
            if armed.kind == "mail" and armed.at == at then disarm(); say1("send mail timed out: nothing was sent") end
        end) end
    end)
end
do
    local mf = CreateFrame("Frame")
    for _, ev in ipairs({ "MAIL_SHOW", "MAIL_CLOSED", "MAIL_SEND_SUCCESS", "MAIL_FAILED", "MAIL_SEND_INFO_UPDATE", "MAIL_INBOX_UPDATE" }) do
        pcall(function() mf:RegisterEvent(ev) end)
    end
    local function refresh()
        if mark.kind == "mail" and TM.mailOpen() and armed.kind ~= "mail" then
            local list = TM.mailSlots()
            mark.i = math.max(1, math.min(mark.i, #list))
            lightUp(list)
        end
    end
    mf:SetScript("OnEvent", function(_, ev)
        pcall(function()
            if ev == "MAIL_SHOW" then   -- v98: no outline by itself; "start move" begins it
            elseif ev == "MAIL_CLOSED" then
                if armed.kind == "mail" then disarm() end
                if mark.kind == "mail" then mark.kind, mark.i = nil, 0; markerOff() end
            elseif ev == "MAIL_SEND_SUCCESS" then
                if armed.kind == "mail" then disarm() end
                say1("mail sent")
                if C_Timer and C_Timer.After then C_Timer.After(0.3, function() pcall(refresh) end) end
            elseif ev == "MAIL_FAILED" then
                if armed.kind == "mail" then disarm() end
                say1("the mail was not sent")
            else
                if C_Timer and C_Timer.After then C_Timer.After(0.2, function() pcall(refresh) end) end
            end
        end)
    end)
end

-- v62 (2026-11-07, user: "I need a NEXT PAGE that works for panels that have another page, and previous page needs to be there too"): presses the page button of
-- whichever open window has one (vendor, spellbook, mailbox, auction house browse, and others the game names the same way). The vendor outline follows the new page.
local NEXT_PAGE = { "MerchantNextPageButton", "SpellBookNextPageButton", "InboxNextPageButton", "BrowseNextPageButton", "QuestLogFrameNextPageButton",
    "ItemTextNextPageButton", "PetStableNextPageButton", "TradeSkillNextPageButton" }
local PREV_PAGE = { "MerchantPrevPageButton", "SpellBookPrevPageButton", "InboxPrevPageButton", "BrowsePrevPageButton", "QuestLogFramePrevPageButton",
    "ItemTextPrevPageButton", "PetStablePrevPageButton", "TradeSkillPrevPageButton" }
local function pageStep(names, word)
    ZenVCIExportDB._lastAct = date("%H:%M:%S") .. " page " .. tostring(word)
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
    pcall(function()
        for _, n in ipairs(names) do
            local b = _G[n]
            if b and b.IsVisible and b:IsVisible() then
                if b.IsEnabled and not b:IsEnabled() then say1("no " .. word .. " page") rec.acted = n .. " is greyed out" return end
                b:Click()
                rec.acted = "clicked " .. n
                if mark.kind == "merchant" then mark.i = 1; lightUp(merchantSlots())
                elseif mark.kind == "panel" then mark.i = 1; lightUp(panelSlots()) end
                return
            end
        end
        say1("nothing open has a " .. word .. " page")
    end)
    ZenVCIExportDB._page = rec
end

-- v61 (2026-11-07, user: "there needs to be a STOP MOVE that takes the highlight off in the bag... it was stuck there until I reloaded")
local function stopMoveStep()
    if EM.on then EM.done() return end   -- v120 edit layout: done editing
    if ZenVCIExportDB._holding and CursorHasItem and CursorHasItem() then ClearCursor(); say1("put back") end   -- v100 a "move that" item goes back
    ZenVCIExportDB._holding = nil
    mark.kind, mark.i = nil, 0
    markerOff()
    say1("outline off")
end

-- v246 (user, 2026-12-12: a size change showed only after ESCAPE): the list for whatever is outlined now, for any kind, so the box can be drawn again at once
function QG.markListNow()   -- in QG: the add-on stays under the 200 top-level names
    local k = mark.kind
    if not k then return {} end
    local get = ({
        qreward = function() return TM.qrewardOpen() and TM.qrewardSlots() end, qgreet = qgreetLines,
        prof = function() return QG.profAny() and QG.profLines() end, profbook = function() return QG.profAny() and QG.profBookLines() end,
        proftab = function() return QG.profAny() and QG.profTabs() end, trainer = function() return QG.trainerOpen() and QG.trainerLines() end,
        trade = function() return TM.tradeOpen() and TM.tradeSlots() end, mail = function() return TM.mailOpen() and TM.mailSlots() end,
        bank = function() return TM.bankOpen() and TM.bankSlots() end, gbank = function() return TM.gbankOpen() and TM.gbankSlots() end,
        taxi = function() return taxiOpen() and taxiSlots() end, ah = function() return ahOpen() and ahSlots() end,
        merchant = function() return merchantOpen() and merchantSlots() end, bags = bagSlots,
        char = function() return QG.charOpen() and QG.charSlots() end, sbook = function() return QG.sbookOpen() and QG.sbookSlots() end,
        sbooktab = function() return QG.sbookOpen() and QG.sbookSlots(true) end, tal = function() return QG.talOpen() and QG.talSlots() end,
        taltab = function() return QG.talOpen() and QG.talSlots(true) end, gossip = function() return isUp("GossipFrame") and gossipLines() end,
        pad = function() return pad.frame and pad.frame:IsShown() and padSlots() end, qmenu = QG.qmenuLines, popup = QG.popupLines, roll = QG.rollLines,
        qdetail = QG.qdetailLines, qlog = function() return QG.qlogOpen() and QG.qlogLines() end, qmap = function() return QG.mapOpen() and QG.mapPins() end,
    })[k]
    if not get then return {} end
    local okL, list = pcall(get)
    return (okL and type(list) == "table") and list or {}
end

-- v71 (2026-11-07, user: three tooltip sizes, chosen by voice): remembered in the saved data
local function tipSizeStep(scale, word)
    if EM.on then EM.size(word == "large" and 1 or word == "small" and -1 or 0) return end   -- v120 edit layout: bigger / smaller / normal size
    do   -- v255 while dictating the size change is for the dictation box only
        local okT, tt = pcall(tip)
        if okT and tt and tt.zvDict and tt:IsShown() then ZenVCIExportDB._dictScale = scale; TM.dictRefresh(); say1("dictation box size: " .. word) return end
    end
    ZenVCIExportDB._tipScale = scale
    say1("tooltip size: " .. word)
    -- v246 (user, 2026-12-12): any open VCFI box is drawn again at the new size at once, so no ESCAPE is needed: the outlined line of any list (flight list,
    -- quests, spellbook ...), or else the copy of the game's own tooltip
    local list = QG.markListNow()
    if #list > 0 and mark.i and mark.i >= 1 and mark.i <= #list then lightUp(list) return end   -- shows the outlined line's tooltip again at the new size
    local okT, t = pcall(tip)
    if okT and t and t:IsShown() and t.zvMirror and QG.tipCopy then pcall(QG.tipCopy) end
end

local function selectStep()
    -- v250 (user, 2026-11-30: "I couldn't select on quests either ... something turned it all off"): a go to list left open by a wrong "go to" ate every select. It now steps aside when a
    -- game window (quest, gossip, shop, mail ...) is open, and closes itself after 25 seconds without an answer
    if mark.kind == "goto" and ZenVCIGoto.isOpen() and ZenVCIGoto.otherWindow() then ZenVCIGoto.close() end
    if mark.kind == "goto" and ZenVCIGoto.isOpen() then ZenVCIGoto.pick() return end   -- v238 the go to list
    if mark.kind == "proftab" and QG.profAny() then   -- v158 (2026-11-17, user: "Yes, try that"): the professions window itself shows the outlined tab
        local e = QG.profTabs()[mark.i]
        if not e then return end
        if InCombatLockdown() then say1("not in combat, please.") return end
        local pf = _G.ProfessionsFrame
        local id = e.fr and e.fr.GetID and e.fr:GetID()
        -- v159: SetTab (v158) did nothing in the game. A profession's tab opens that profession with the game's own call: its skill line from the professions list
        local rec = ZenVCIExportDB._profTabLook or {}
        ZenVCIExportDB._profTabLook = rec
        rec.presses = rec.presses or {}
        local function state()
            local s = ""
            pcall(function() s = s .. "crafting=" .. tostring(QG.profOpen()) end)
            pcall(function() s = s .. " book=" .. tostring(QG.profBookOpen()) end)
            pcall(function() local i = C_TradeSkillUI.GetBaseProfessionInfo(); s = s .. " open=" .. tostring(i and i.professionName) end)
            return s
        end
        local line = date("%H:%M:%S") .. " select on tab '" .. tostring(e.name) .. "' id " .. tostring(id) .. " | before: " .. state()
        local skill
        pcall(function()
            local want = tostring(e.name):lower()
            for _, ix in ipairs({ GetProfessions() }) do
                if ix then
                    local nm, _, _, _, _, _, sl = GetProfessionInfo(ix)
                    if nm and nm:lower() == want then skill = sl end
                end
            end
        end)
        local ok, err
        if skill and C_TradeSkillUI and C_TradeSkillUI.OpenTradeSkill then
            ok, err = pcall(C_TradeSkillUI.OpenTradeSkill, skill)
            line = line .. " | OpenTradeSkill(" .. tostring(skill) .. ") " .. (ok and "ran" or ("failed: " .. tostring(err)))
        elseif pf and pf.SetTab and id then
            ok, err = pcall(pf.SetTab, pf, id)
            line = line .. " | no skill line, SetTab(" .. tostring(id) .. ") " .. (ok and "ran" or ("failed: " .. tostring(err)))
        else
            line = line .. " | nothing to call"
        end
        local function keep(l) rec.presses[#rec.presses + 1] = l; while #rec.presses > 20 do table.remove(rec.presses, 1) end end
        if C_Timer and C_Timer.After then C_Timer.After(0.5, function() keep(line .. " || 0.5 s later: " .. state()) end) else keep(line) end
        if not ok then say1("this tab cannot be opened by voice") end
        return
    end
    if mark.kind == "profbook" and QG.profBookOpen() then local u = QG.profBookLines()[mark.i]; if u and u.unlearn then say1("Say {Destroy That#unlearn:unlearn profession} to unlearn it. VCFI asks first.") return end end   -- v133
    if (mark.kind == "prof" or mark.kind == "proftab" or mark.kind == "profbook") and QG.profAny() then say1("select works here out of combat") return end   -- v130 (out of combat it is aimed at the line itself)
    if mark.kind == "trainer" and QG.trainerOpen() then   -- v129
        local e = QG.trainerLines()[mark.i]
        if not e then return end
        if e.header then
            if e.closed then if ExpandTrainerSkillLine then ExpandTrainerSkillLine(e.trainer) end
            else if CollapseTrainerSkillLine then CollapseTrainerSkillLine(e.trainer) end end
        elseif SelectTrainerService then SelectTrainerService(e.trainer) end
        local list = QG.trainerLines(); mark.i = math.min(mark.i, math.max(1, #list)); lightUp(list)
        return
    end
    if (mark.kind == "qlog" or mark.kind == "qmap") and QG.mapOpen() then say1("select works on the map out of combat") return end   -- v124 (out of combat it is aimed at the quest itself)
    if mark.kind == "taxi" and taxiOpen() then say1("say {Take Off:take off} to fly to the outlined flight point") return end   -- v90
    if mark.kind == "pad" then padPress() return end   -- v91
    if mark.kind == "gbank" and TM.gbankOpen() then   -- v104
        local e = TM.gbankSlots()[mark.i]
        say1((e and e.bankBtn) and "that could not be pressed by voice" or "say {Move That:move that} to pick it up, then move to where it goes and say {Move That:move that} again")
        return
    end
    if mark.kind == "bank" and TM.bankOpen() then   -- v100 (a tab is pressed by the aimed key, so this is an item or the aim failed)
        local e = TM.bankSlots()[mark.i]
        say1((e and (e.bankTab or e.bankBtn)) and "that could not be pressed by voice" or "say {Move That:move that} to pick it up, then move to where it goes and say {Move That:move that} again")
        return
    end
    if mark.kind == "mail" and TM.mailOpen() then   -- v95
        local e = TM.mailSlots()[mark.i]
        if e and e.mailBox then padOpen(e.mailBox, mark.i, "mail", (e.mailBox == _G.SendMailNameEditBox) and TM.mailNames() or nil); lightUp(padSlots())
        elseif e and (e.mailTab or e.inRow or e.mailClose or e.mailOpenAll or e.mailPage) then say1("that could not be pressed by voice")
        elseif e and e.mailTake then TM.takeOutlined()   -- v233 select takes it, the same as get that
        else say1("say {Select:select} on the to, subject, letter or money boxes for the keypad. To put an item in the letter: say {Move My Box:move my box}, move to the item in your bags, then say {Move That:move that} twice. {Send Mail:send mail} twice sends it") end
        return
    end
    if mark.kind == "trade" and TM.tradeOpen() then   -- v95
        local e = TM.tradeSlots()[mark.i]
        if e and e.tradeBox then padOpen(e.tradeBox, mark.i, "trade"); lightUp(padSlots())
        else say1("say {Select:select} on your gold, silver or copper to open the number pad. To put in an item, say {Move My Box:move my box} and {Use That:use that}. {Finish Trade:finish trade} twice accepts") end
        return
    end
    if mark.kind == "char" and QG.charOpen() then   -- v220 select on a side tab of the character pane opens it
        local e = QG.charSlots()[mark.i]
        if e and e.invSlot then QG.gearOff(e) return end   -- v221 a worn slot: take it off into the bags
        if e and e.charSide then   -- v225 a tab beside the window (v228: the window's own OnModeTabClicked, as a mouse click; v230 no guesses)
            if InCombatLockdown() then say1("not in combat") return end
            local r2 = { at = date("%Y-%m-%d %H:%M:%S"), tab = tostring(e.name), how = {} }
            local f = e.fr
            local cf = _G.CharacterFrame
            -- which panel shows now (the window's big visible parts)
            local function shownPanel()
                local out = {}
                pcall(function()
                    for _, c in ipairs({ cf:GetChildren() }) do
                        if c.IsVisible and c:IsVisible() and (c.GetWidth and c:GetWidth() or 0) > 150 then
                            local okN, nm = pcall(function() return (c.GetName and c:GetName()) or (c.GetDebugName and c:GetDebugName()) end)
                            out[#out + 1] = tostring(okN and nm)
                        end
                    end
                end)
                table.sort(out); return table.concat(out, ",")
            end
            local before = shownPanel()
            r2.before = before
            local id = f.zvId or (f.GetID and f:GetID())
            local plain = tostring(e.name):gsub(" tab$", "")
            local PANEL = {}   -- v230 only the tab's own panel name (no guesses)
            local own = rawget(f, "frameName")   -- v228 each tab names its own panel (log 21:10: frameName=PaperDollFrame)
            if type(own) == "string" and own ~= "" then PANEL[plain] = own end
            local already = PANEL[plain] and _G[PANEL[plain]] and _G[PANEL[plain]].IsVisible and _G[PANEL[plain]]:IsVisible()
            if already then say1(tostring(e.name) .. " is already open") r2.how = "already open"; ZenVCIExportDB._charSidePress = r2 return end
            local tries = {}
            -- v228 first what the mouse click does (the window's OnModeTabClicked, log 21:10), then the tab's own panel by name
            if cf and cf.OnModeTabClicked then tries[#tries + 1] = { "OnModeTabClicked(tab)", function() cf:OnModeTabClicked(f) end } end
            if cf and cf.ShowSubFrame and PANEL[plain] then tries[#tries + 1] = { "ShowSubFrame(" .. PANEL[plain] .. ")", function() cf:ShowSubFrame(PANEL[plain]) end } end
            if ToggleCharacter and PANEL[plain] and _G[PANEL[plain]] then tries[#tries + 1] = { "ToggleCharacter(" .. PANEL[plain] .. ")", function() ToggleCharacter(PANEL[plain]) end } end
            local opened = false
            for _, t in ipairs(tries) do
                local okT, errT = pcall(t[2])
                local after = shownPanel()
                r2.how[#r2.how + 1] = t[1] .. "=" .. (okT and "ran" or ("failed: " .. tostring(errT))) .. (after ~= before and " (panel changed)" or "")
                if okT and after ~= before then opened = true; r2.after = after break end
            end
            r2.how = table.concat(r2.how, " | "); r2.opened = opened
            ZenVCIExportDB._charSidePress = r2
            local hist = type(ZenVCIExportDB._charSidePresses) == "table" and ZenVCIExportDB._charSidePresses or {}   -- v228 the last 8 presses, every tab
            table.insert(hist, r2.at .. " " .. tostring(r2.tab) .. ": " .. (opened and "OPENED" or "not opened") .. " | " .. r2.how)
            while #hist > 8 do table.remove(hist, 1) end
            ZenVCIExportDB._charSidePresses = hist
            say1(opened and (tostring(e.name) .. " open") or (tostring(e.name) .. ": it did not open; this is noted for the voice commander"))
            if C_Timer and C_Timer.After then C_Timer.After(0.2, function() pcall(function()
                if mark.kind ~= "char" or not QG.charOpen() then return end
                local l2 = QG.charSlots()
                for k, e2 in ipairs(l2) do if e2.fr == f then mark.i = k; lightUp(l2) return end end
            end) end) end
            return
        end
        if e and e.charTab then
            local r2 = { at = date("%Y-%m-%d %H:%M:%S"), tab = tostring(e.name), id = e.tabID, how = "none" }
            pcall(function()
                if PaperDollFrame_SetSidebar then PaperDollFrame_SetSidebar(e.fr, e.tabID); r2.how = "PaperDollFrame_SetSidebar"
                elseif e.fr.Click then e.fr:Click(); r2.how = "Click" end
            end)
            say1(tostring(e.name) .. " open")
            ZenVCIExportDB._charTab = r2
            return
        end
    end
    if mark.kind == "ah" and ahOpen() then   -- v91: select on a search or quantity box opens the keypad
        local e = ahSlots()[mark.i]
        if e and e.edit then padOpen(e.edit, mark.i); lightUp(padSlots()) return end
        if e and e.noClick then say1(e.hint or "to buy, say {Buy:buy}") return end   -- v94 (v219 own hint)
    end
    local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing", lines = {} }
    local function up(n) local fr = _G[n]; return fr and fr.IsVisible and fr:IsVisible() end
    pcall(function()
        if mark.kind == "bags" and isUp("MerchantFrame") then
            sellThatStep(); rec.acted = "vendor: sold the outlined bag item"
            return
        end
        if mark.kind == "bags" and ahOpen() then   -- v219 C
            ZenVCIAHS.post(); rec.acted = "auction house: put the outlined bag item on the Sell screen"
            return
        end
        if merchantOpen() and mark.kind == "merchant" then
            -- v267 (user, 2026-11-30: "buying from vendors MUST retain its confirmation"): select used to buy at once; now it asks first, like buy that
            buyThatStep(); rec.acted = "vendor: asked to confirm buying the item VCFI points at (say select or buy that again to buy)"
            return
        end
        if up("QuestFrameGreetingPanel") then   -- v122 the quest greeting list
            local e = qgreetChosen()
            rec.acted = "quest list: " .. (e and qgreetPick(e) or (qgreetFirstByNumber() or "no quest lines found"))
            return
        end
        if up("GossipFrame") and mark.kind == "gossip" then
            local e = gossipLines()[mark.i]
            if e then local ok, err = pcall(e.fr.Click, e.fr); rec.acted = "clicked the line VCFI points at: " .. tostring(e.name) .. (ok and "" or (" failed: " .. tostring(err))); return end
        end
        if up("GossipFrame") then
            -- the lines on screen; the one the controller has highlighted wins
            local box = GossipFrame.GreetingPanel and GossipFrame.GreetingPanel.ScrollBox
            local picked
            if box and box.ForEachFrame then
                box:ForEachFrame(function(fr)
                    local d = fr.GetElementData and fr:GetElementData() or nil
                    local info = d and d.info
                    local txt = (fr.GetText and fr:GetText()) or (info and (info.name or info.title)) or "?"
                    local focus = (fr.IsMouseMotionFocus and fr:IsMouseMotionFocus()) or (fr.IsMouseOver and fr:IsMouseOver()) or false
                    local locked = (fr.IsHighlightLocked and fr:IsHighlightLocked()) or false
                    local state = fr.GetButtonState and fr:GetButtonState() or "?"
                    local clickable = info and (info.gossipOptionID or info.questID or info.orderIndex) and fr.Click
                    rec.lines[#rec.lines + 1] = string.format("%s | type %s | focus %s | locked %s | state %s", tostring(txt), tostring(d and d.buttonType), tostring(focus), tostring(locked), tostring(state))
                    if clickable and (focus or locked or state == "PUSHED") and not picked then picked = fr end
                end)
            end
            if picked then
                local ok, err = pcall(picked.Click, picked)
                rec.acted = "clicked the highlighted line" .. (ok and "" or (" failed: " .. tostring(err)))
                return
            end
            -- nothing highlighted that we can see: the first line, in the order the window shows them (quests to pick up, quests in progress, then the talk options)
            local av = C_GossipInfo and C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests() or {}
            local ac = C_GossipInfo and C_GossipInfo.GetActiveQuests and C_GossipInfo.GetActiveQuests() or {}
            local op = C_GossipInfo and C_GossipInfo.GetOptions and C_GossipInfo.GetOptions() or {}
            if av[1] and av[1].questID then C_GossipInfo.SelectAvailableQuest(av[1].questID); rec.acted = "first line: picked up quest " .. tostring(av[1].title)
            elseif ac[1] and ac[1].questID then C_GossipInfo.SelectActiveQuest(ac[1].questID); rec.acted = "first line: quest in progress " .. tostring(ac[1].title)
            elseif op[1] and op[1].gossipOptionID then C_GossipInfo.SelectOption(op[1].gossipOptionID); rec.acted = "first line: option " .. tostring(op[1].name) end
        elseif up("QuestFrame") then
            questStep(); rec.acted = "quest window: did what the quest button does"
        elseif up("StaticPopup1") and _G.StaticPopup1Button1 and StaticPopup1Button1:IsVisible() then
            StaticPopup1Button1:Click(); rec.acted = "yes/no box: yes"
        end
    end)
    ZenVCIExportDB._select = rec
end

local function ensureButton(b)
    local name = BTN_PREFIX .. b.id
    local f = _G[name]
    if f then
        if not f.zvEmote and not f.zvReload and not f.zvQuest and not f.zvBack and not InCombatLockdown() then step("set macrotext on " .. b.id); setButtonAction(f, b) end
        return f
    end
    -- reload: a secure macro button does not run /reload, so a plain button calls the game's own ReloadUI
    if b.text:lower() == "/reload" and ReloadUI then
        step("create reload button " .. b.id)
        f = CreateFrame("Button", name, UIParent)
        f.zvReload = true
        f:RegisterForClicks("AnyUp")
        f:SetScript("OnClick", function() noteClick(b.id); ReloadUI() end)
        return f
    end
    -- the quest window's Accept button (see questStep): a plain button, because the answer depends on which quest window is on screen
    if b.text:lower() == "/click questframeacceptbutton" then
        step("create quest button " .. b.id)
        f = CreateFrame("Button", name, UIParent)
        f.zvQuest = true
        f:RegisterForClicks("AnyUp")
        f:SetScript("OnClick", function() noteClick(b.id); questStep() end)
        return f
    end
    -- the plain Lua buttons for NPC windows and vendors (v45 select, v46 move / buy / sell junk / repair): never given a macro
    local plain = {
        ["/click zenvciselect"] = selectStep, ["/click zenvcibuy"] = buyThatStep, ["/click zenvciselljunk"] = sellJunkStep, ["/click zenvcirepair"] = repairStep,
        ["/click zenvciswitchside"] = switchSideStep, ["/click zenvcisellthat"] = sellThatStep,
        ["/click zenvcistopmove"] = stopMoveStep,
        ["/click zenvcieditlayout"] = function() EM.toggle() end,
        ["/click zenvcireadquest"] = function() RQ.toggle() end,   -- v121 read quest (again: stop)   -- v120 the one new key: edit layout on / off
        ["/click zenvcipadenter"] = function() padPress() end,   -- v91
        ["/click zenvcifinishtrade"] = function() finishTradeStep() end,   -- v95
        ["/click zenvcisendmail"] = function() sendMailStep() end,   -- v95
        -- v111 (2026-11-09, user: "SNAP CAM might be to put the camera behind us again in an instant"): the game's own saved camera view (the one in use,
        -- cameraView, 5 here), which sits behind the character. A saved view also has its own zoom.
        -- v118 (2026-11-11) "chat whisper": the target's exact name when there is a player target; otherwise the keypad spells the name
        ["/click zenvciwhispertarget"] = function()
            pcall(function()
                if UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player") then
                    ChatFrame_OpenChat("/w " .. GetUnitName("target", true) .. " ")
                else
                    local eb = _G["ZenVCIWhisperName"]
                    if not eb then
                        eb = CreateFrame("EditBox", "ZenVCIWhisperName", UIParent, "InputBoxTemplate")
                        eb:SetSize(240, 32); eb:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 620); eb:SetAutoFocus(false)
                    end
                    eb:SetText(""); eb:Show(); eb:ClearFocus()
                    padOpen(eb, nil, "whisper")
                    say1("whisper: no player targeted. Spell the name on the letter pad, then Done")
                end
            end)
        end,
        -- 2026-11-11 (user: "CAN THIS DICTATION ALSO BE AN OPTION FOR MAIL AND AUCTION HOUSE?"): with a box selected (the letter pad open on a mail or
        -- Auction House box), the box takes the keyboard and the voice commander types what is said into it; otherwise the chat line opens on the game's channel
        ["/click zenvcidictation"] = function()
            pcall(function()
                if mark.kind == "pad" and pad.box and pad.from ~= "whisper" and pad.box.SetFocus then
                    local box, from0 = pad.box, pad.from
                    pad.dictWait = true; pcall(padClose, true); pad.dictWait = nil
                    pad.dictLast = box.GetText and box:GetText() or ""   -- v342 what it holds before a word is spoken
                    pad.dictNl = select(2, pad.dictLast:gsub("\n", ""))
                    TM.dictHook(box)
                    pad.dictBox = box   -- v231 the mail check leaves this box its keyboard
                    box:SetFocus()
                    pcall(function() local tt = tip(); if tt:IsShown() then tt:ClearLines(); TM.dictFill(tt); tt:Show() end end)   -- v231 the tooltip shows the box's text
                    say1("dictating into the box: speak, then say {Dictation Send:send} or {Keypad Enter:enter} when done, or {Dictation Cancel:cancel}")
                    -- v231 record for the Auction House check: which box has the keyboard a second later
                    C_Timer.After(1, function() pcall(function()
                        local f = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
                        ZenVCIExportDB._dict = { at = date("%Y-%m-%d %H:%M:%S"), from = from0, kind = mark.kind or "none",
                            box = (box.GetName and box:GetName()) or "unnamed", focus = f and ((f.GetName and f:GetName()) or "unnamed") or "none", same = (f == box) }
                    end) end)
                else
                    ChatFrame_OpenChat("")
                end
            end)
        end,
        ["/click zenvcisnapcam"] = function() pcall(function() SetView(tonumber(GetCVar("cameraView")) or 5) end) end,   -- v109 pressed by VCFI before Shop, Talk and En Pee See (no words of its own)
        -- v107 (2026-11-09, user: "nudge the camera to look up or look down ... 3 movements ... very very small adjustments, like 10 pixels at a time"):
        -- the game's own camera tilt (MoveViewUpStart / MoveViewDownStart) at a tenth of its speed, stopped after a moment. No key is held in the game.
        -- v108 (user, after the first test): the commands are CAMERA UP 1-3 and LOWER CAMERA 1-3; "CAMERA UP 1 like 3 times what the look up 3 was" (0.4 s -> 1.2 s),
        -- "add that to itself" for 2 (2.4 s), "double that" for 3 (4.8 s); the same times the other way for LOWER CAMERA.
        ["/click zenvcilookup1"] = function() ZenVCICam.step("up") end,   -- v187 one step; camera up 2 and 3 press it 2 and 4 times
        ["/click zenvcilookup2"] = function() pcall(function() MoveViewUpStart(0.1); C_Timer.After(2.4, function() pcall(MoveViewUpStop) end) end) end,
        ["/click zenvcilookup3"] = function() pcall(function() MoveViewUpStart(0.1); C_Timer.After(4.8, function() pcall(MoveViewUpStop) end) end) end,
        ["/click zenvcilookdown1"] = function() ZenVCICam.step("down") end,   -- v187 one step; lower camera 2 and 3 press it 2 and 4 times
        ["/click zenvcilookdown2"] = function() pcall(function() MoveViewDownStart(0.1); C_Timer.After(2.4, function() pcall(MoveViewDownStop) end) end) end,
        ["/click zenvcilookdown3"] = function() pcall(function() MoveViewDownStart(0.1); C_Timer.After(4.8, function() pcall(MoveViewDownStop) end) end) end,
        -- v100 "move that" (user: "MOVE item once picks it up then MOVE DIRECTION or MOVE BAG from bank to bag or bag to bank then MOVE THAT again drops it";
        -- "this could work in bags too for sorting"): the first time picks up the outlined item, the second puts it down on the outlined slot
        -- (on an item the two swap, and you then hold the other one). Stop move puts a held item back where it was.
        ["/click zenvcimovethat"] = function()
            local rec = { at = date("%Y-%m-%d %H:%M:%S"), acted = "nothing" }
            pcall(function()
                -- v150 Send Mail or a trade open, an item held: the second "move that" puts it in the first empty slot of the letter or of your side of the trade
                if CursorHasItem and CursorHasItem() and ZenVCIExportDB._holding and (TM.mailSendOpen() or TM.tradeOpen()) then
                    if TM.mailSendOpen() then
                        for i = 1, (ATTACHMENTS_MAX_SEND or 12) do
                            if not (GetSendMailItem and GetSendMailItem(i)) then
                                ClickSendMailItemButton(i)
                                if not (CursorHasItem and CursorHasItem()) then ZenVCIExportDB._holding = nil; say1("put in the letter"); rec.acted = "letter slot " .. i else say1("the game did not take it into the letter") rec.acted = "letter refused" end
                                return
                            end
                        end
                        say1("the letter is full. {Stop Move:stop move} puts it back") rec.acted = "letter full" return
                    else
                        for i = 1, (MAX_TRADABLE_ITEMS or 6) do
                            if not (GetTradePlayerItemLink and GetTradePlayerItemLink(i)) then
                                ClickTradeButton(i)
                                if not (CursorHasItem and CursorHasItem()) then ZenVCIExportDB._holding = nil; say1("put in the trade"); rec.acted = "trade slot " .. i else say1("the game did not take it into the trade") rec.acted = "trade refused" end
                                return
                            end
                        end
                        say1("your side of the trade is full. {Stop Move:stop move} puts it back") rec.acted = "trade full" return
                    end
                end
                local list = (mark.kind == "bank" and TM.bankOpen() and TM.bankSlots()) or (mark.kind == "gbank" and TM.gbankOpen() and TM.gbankSlots())
                    or (mark.kind == "bags" and bagSlots()) or nil
                local e = list and list[mark.i]
                if not (e and ((e.bag ~= nil and e.slot) or e.gslot)) then
                    say1("say {Start Move:start move} at your bags, the bank or the guild bank, move to an item, then say {Move That:move that}") rec.acted = "nothing outlined" return
                end
                if (TM.mailSendOpen() or TM.tradeOpen()) and e.bag ~= nil and not (CursorHasItem and CursorHasItem()) then say1(TM.mailSendOpen() and "say {Move That:move that} again to put it in the letter. {Stop Move:stop move} puts it back" or "say {Move That:move that} again to put it in the trade. {Stop Move:stop move} puts it back") end   -- v149 (v150 move that twice)
                local where = e.gslot and ("guild tab " .. tostring(e.gtab) .. " slot " .. e.gslot) or (e.bag .. " " .. e.slot)   -- v104
                local pick = (C_Container and C_Container.PickupContainerItem) or PickupContainerItem
                local holding = CursorHasItem and CursorHasItem()
                if not holding and e.name == "empty" then say1("that slot is empty") rec.acted = "empty slot" return end
                if e.gslot then PickupGuildBankItem(e.gtab, e.gslot) else pick(e.bag, e.slot) end   -- v104
                local now = CursorHasItem and CursorHasItem()
                if holding then
                    ZenVCIExportDB._holding = now and true or nil
                    say1(now and "swapped: you now hold the other item. Move to where it goes and say {Move That:move that}" or "put down")
                    rec.acted = (now and "swapped at " or "put down at ") .. where
                elseif now then
                    ZenVCIExportDB._holding = true
                    say1("holding " .. tostring(e.name) .. ". Move to where it goes ({Move My Box:move my box} goes between the bank or guild bank and your bags), then say {Move That:move that}. {Stop Move:stop move} puts it back")
                    rec.acted = "picked up " .. tostring(e.name) .. " from " .. where
                else
                    say1("could not pick it up") rec.acted = "pick up failed"
                end
                local kind = mark.kind
                if C_Timer and C_Timer.After then C_Timer.After(0.3, function() pcall(function()
                    if mark.kind == kind then lightUp((kind == "bank" and TM.bankSlots()) or (kind == "gbank" and TM.gbankSlots()) or bagSlots()) end
                end) end) end
            end)
        end,
        -- v97 (2026-11-09, user: "I could not get GET THAT to take it"): v96 pointed the key at the attachment button (the game's own click) and nothing was
        -- taken. Now the add-on takes the outlined item or money itself (TakeInboxItem / TakeInboxMoney). Cash on delivery is NOT taken by voice.
        ["/click zenvcigetthat"] = function() TM.takeOutlined() end,
        ["/click zenvcitakeoff"] = function() say1("talk to a flight master, say {Start Move:start move}, choose a flight point, then say {Take Off:take off}") end,   -- v90
        ["/click zenvcisearchnow"] = function() say1("open the auction house first, then say {Search Now:search now}") end,   -- v85
        ["/click zenvcinewspells"] = function() buttonOwner.zvNewSpells() end,   -- v136 NEW SPELLS
        -- v141 quest log options: these plain keys run only when the key is NOT aimed at the game's own button, so they say why
        -- v142 these run only when no quest line is outlined (otherwise the key right-clicks it and the game's menu opens)
        ["/click zenvciabandonquest"] = function() say1("outline the quest in your quest log first: at the map say {Start Move:start move} and move to the quest (its line in the list, not its open page), then say {Abandon Quest:abandon quest}") end,
        ["/click zenvcisharequest"] = function() say1("outline the quest in your quest log first: at the map say {Start Move:start move} and move to the quest (its line in the list, not its open page), then say {Share Quest:share quest}") end,
        ["/click zenvcicointoggle"] = function() local on = QG.coinToggle(); say1(on and "coin purse on: drag it with the mouse, or say {Edit Layout:edit layout} to move or size it" or "coin purse off") end,   -- v164
        ["/click zenvcimsgsmall"] = function() ZenVCIMsg.small(true) end,   -- v172
        ["/click zenvcimsgbig"] = function() ZenVCIMsg.small(false) end,   -- v172
        ["/click zenvcimsgsize"] = function() local d = type(ZenVCIExportDB) == "table" and ZenVCIExportDB._msgBox; ZenVCIMsg.small(not (d and d.small)) end,   -- v187 "messages size": shrinks or opens, like - / +
        ["/click zenvcimsgup"] = function() ZenVCIMsg.scroll(1) end,   -- v172
        ["/click zenvcimsgdown"] = function() ZenVCIMsg.scroll(-1) end,   -- v172
        ["/click zenvcimsgread"] = function() ZenVCIMsg.read() end,   -- v185
        ["/click zenvcimsgtextbig"] = function() ZenVCIMsg.text(1) end,   -- v185
        ["/click zenvcimsgtextsmall"] = function() ZenVCIMsg.text(-1) end,   -- v185
        -- v210 (2026-11-25, user: "and minimap zoom?"): one zoom step on the minimap, the same as its own + and - buttons
        ["/click zenvcidungeonmap"] = function() QG.zmToggle() end,   -- v268 ZENMAPS
        ["/click zenvcimapnext"] = function() if EM.on then EM.pick(1) else QG.zmStep(1) end end,   -- v268 in Edit Layout "next part" is "next piece"
        ["/click zenvcimaplast"] = function() QG.zmStep(-1) end,   -- v268
        ["/click zenvcigoto"] = function() pcall(ZenVCIGoto.openList) end,   -- v238 GO TO
        ["/click zenvciminimapzoom"] = function() pcall(function() local z, n = Minimap:GetZoom(), Minimap:GetZoomLevels(); Minimap:SetZoom(z > 0 and 0 or n - 1); if Minimap_UpdateZoomButtons then pcall(Minimap_UpdateZoomButtons) end end) end,   -- v217 one key: zoomed in at all = all the way out, else all the way in
        ["/click zenvciprogress"] = function() ZenVCIExportDB._progressRead = (not ZenVCIExportDB._progressRead) or nil; ZenVCIMsg.progressSync(); say1(ZenVCIExportDB._progressRead and "quest progress will be read aloud. Say {Progress Read:progress read} again to stop." or "quest progress will not be read aloud.") end,   -- v186 one word switches it

        ["/click zenvcicoinfind"] = function() QG.coinFind(); say1("coin purse is in the middle of the screen: drag it where you want it") end,   -- v172
        ["/click zenvcicreate"] = function() say1(QG.profOpen() and "the game cannot make this now: check the reagents, the tools and the forge or anvil" or "open a profession and choose a recipe first") end,   -- v161
        ["/click zenvcirollneed"] = function() say1(QG.rollOpen() and "Need is not possible on this item" or "no loot roll is showing") end,   -- v151
        ["/click zenvcirollgreed"] = function() say1(QG.rollOpen() and "Greed is not possible on this item" or "no loot roll is showing") end,
        ["/click zenvcirollpass"] = function() say1(QG.rollOpen() and "Pass is not possible on this item" or "no loot roll is showing") end,
        ["/click zenvciquestoptions"] = function() end,   -- v144 not aimed: nothing to go back from (the menu key that follows says what to do)
        ["/click zenvciquestmenu"] = function() say1("open a quest in your quest log first: at the map say {Start Move:start move}, move to the quest, say {Select:select}, then say {Quest Options:options}") end,
        ["/click zenvcilinkquest"] = function() say1("outline the quest in your quest log first: at the map say {Start Move:start move} and move to the quest (its line in the list, not its open page), then say {Link Quest:link quest}") end,
        ["/click zenvcitipsmall"] = function() tipSizeStep(0.5, "small") end, ["/click zenvciemsmall"] = function() if EM.on then EM.size(-1) end end, --[[ v245 "smaller" only in Edit Layout ]] ["/click zenvcitipnormal"] = function() tipSizeStep(1, "normal") end,
        ["/click zenvcitiplarge"] = function() tipSizeStep(2, "large") end, ["/click zenvcistartmove"] = startMoveStep,
        ["/click zenvcimarksmall"] = function() ZenVCIGoto.setMarkSize(0, "small") end, ["/click zenvcimarkaverage"] = function() ZenVCIGoto.setMarkSize(1, "average") end,   -- v252
        ["/click zenvcimarklarge"] = function() ZenVCIGoto.setMarkSize(2, "large") end,
        ["/click zenvciusethat"] = function() armOrFire("use", useThatStep, b) end, ["/click zenvcidestroythat"] = function() armOrFire("destroy", destroyThatStep) end,
        ["/click zenvcimoveup"] = function() moveStep("up") end, ["/click zenvcimovedown"] = function() moveStep("down") end,
        ["/click zenvcimoveleft"] = function() moveStep("left") end, ["/click zenvcimoveright"] = function() moveStep("right") end,
    }
    local run = plain[b.text:lower()]
    if run then
        step("create button " .. b.id)
        f = CreateFrame("Button", name, UIParent)
        f.zvBack = true
        f:RegisterForClicks("AnyUp")
        f:SetScript("OnClick", function() noteClick(b.id); run() end)
        return f
    end
    -- the back button for the NPC windows (see backStep)
    if b.text:lower() == "/click zenvciback" then
        step("create back button " .. b.id)
        f = CreateFrame("Button", name, UIParent)
        f.zvBack = true
        f:RegisterForClicks("AnyUp")
        f:SetScript("OnClick", function() noteClick(b.id); backStep() end)
        return f
    end
    -- an emote on its own (no target, no words): the game's own emote function runs it. A plain button, nothing secure.
    local word = b.text:match("^/(%S+)$")
    local token = word and emoteToken("/" .. word)
    if token and DoEmote then
        step("create emote button " .. b.id)
        f = CreateFrame("Button", name, UIParent)
        f.zvEmote = token
        f:RegisterForClicks("AnyUp")
        f:SetScript("OnClick", function() noteClick(b.id); DoEmote(token) end)
        return f
    end
    -- everything else (/cast, /use, /reload ...) runs as a secure macro, which also works in combat
    if InCombatLockdown() then return nil end
    step("create button " .. b.id)
    f = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    f:RegisterForClicks("AnyUp", "AnyDown")
    setButtonAction(f, b)
    -- both halves of a press arrive now; note the press once, on the half the game acts on
    if f.HookScript then pcall(function() f:HookScript("PostClick", function(self, _, down)
        local onDown = GetCVar and GetCVar("ActionButtonUseKeyDown") ~= "0"
        if down == nil or down == onDown then noteClick(b.id, self) end
    end) end) end
    return f
end

-- every button that is wanted (the voice commander's list) or was made earlier
local function makeAllButtons()
    if InCombatLockdown() or buttonsOff() then return end
    local n = 0
    for _, b in ipairs(effectiveButtons()) do if b.id and b.text and not bindAction(b) and ensureButton(b) then n = n + 1 end end
    step("buttons made")
    return n
end

-- the keys that are FREE right now (nothing of yours is bound to them), with the key they are offered
local function freeKeys()
    local list = {}
    for _, b in ipairs(effectiveButtons()) do
        if b.id and b.text and b.key and b.key ~= "" then
            local cur = GetBindingAction(b.key)   -- your saved bindings only
            if cur == nil or cur == "" then list[#list + 1] = b end
        end
    end
    return list
end

-- put the keys on the buttons. Override bindings: nothing in your saved bindings changes.
local function applyKeys()
    if buttonsOff() or not keysWanted() or InCombatLockdown() then return 0 end
    lastApplied = GetTime and GetTime() or 0
    step("clear my override keys")
    ClearOverrideBindings(buttonOwner)
    local n = 0
    for _, b in ipairs(freeKeys()) do
        local action = bindAction(b)
        if action then
            step("bind key " .. b.key .. " to " .. action)
            SetOverrideBinding(buttonOwner, true, b.key, action)
            n = n + 1
        elseif ensureButton(b) then
            step("bind key " .. b.key)
            SetOverrideBindingClick(buttonOwner, true, b.key, BTN_PREFIX .. b.id, "LeftButton")
            n = n + 1
        end
    end
    step("keys applied")
    return n
end

local function showButtons()
    if buttonsOff() then say("the hidden-key feature is switched off (the game blocked a step). Nothing to do.") return end
    local list = freeKeys()
    if #list == 0 then say("none are waiting. Nothing to do.") return end
    say("PLAN (nothing changed yet). These would run from a key, with no chat box (your saved key bindings are not touched):")
    for _, b in ipairs(list) do say("  " .. prettyKey(b.key) .. "  =  " .. b.text) end
    say("To do it, type:  /zenvci emotes yes        To undo later:  /zenvci undo")
end

local function doButtons()
    if buttonsOff() then say("the hidden-key feature is switched off (the game blocked a step), so I did nothing.") return end
    if InCombatLockdown() then say("not in combat, please.") return end
    say("making the hidden buttons...")
    local made = makeAllButtons() or 0
    ZenVCIExportDB._emotesOn = true
    say("made " .. made .. " button(s). Giving them their keys...")
    local n = applyKeys()
    if buttonsOff() then return end
    say("gave " .. n .. " command(s) their own key, with no chat box. Now type /reload, and /reload again, so the voice commander can read them. /zenvci undo takes them away.")
end

local function undoButtons()
    local was = ZenVCIExportDB._emotesOn
    ZenVCIExportDB._emotesOn = nil
    if not InCombatLockdown() then ClearOverrideBindings(buttonOwner) end
    return was and 1 or 0
end

-- (No question box here any more: the game blocked an add-on box in controller mode. The voice commander asks you, and
-- switches the keys on by writing ZENVCI_EMOTES_ON = true into ZenVCICommands.lua. /zenvci emotes yes still works by hand.)

-- after a login / reload the keys are applied again (override bindings do not survive them), only if you said yes before
local frame_announced = false
local function reapplyIfWanted()
    if buttonsOff() or InCombatLockdown() then return end
    if keysWanted() then
        makeAllButtons()
        local n = applyKeys()
        if n > 0 and not frame_announced then frame_announced = true; ZenVCIChat("VCFI Helper: " .. n .. " voice command(s) now run from their own key, with no chat box.") end
    elseif ZENVCI_EMOTES_ON == false and not ZenVCIExportDB._emotesOn then
        ClearOverrideBindings(buttonOwner)   -- the voice commander switched this off
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("UPDATE_BINDINGS")
frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("UNIT_PET")
local function zvMainEvent(_, ev)
    if ev == "PLAYER_LOGIN" and ZenVCIExportDB._blocked then
        while #ZenVCIExportDB._blocked > 20 do table.remove(ZenVCIExportDB._blocked, 1) end   -- an old long record is trimmed once
    end
    if ev == "PLAYER_LOGIN" then   -- v89: notes that answered their questions are no longer kept
        ZenVCIExportDB._turns, ZenVCIExportDB._auction, ZenVCIExportDB._timing, ZenVCIExportDB._compare, ZenVCIExportDB._startMove = nil, nil, nil, nil, nil
        ZenVCIExportDB._loot = nil
        -- v110 (2026-11-09, user: "take out unneeded listeners and loggers"): the notes of things now proven in the game
        for _, k in ipairs({ "_mailNames", "_bankFound", "_bankSurvey", "_ahMove", "_focusCleared", "_taxi", "_taxiKnown", "_mail", "_look", "_moveThat", "_getThat", "_softInteract" }) do ZenVCIExportDB[k] = nil end
    end
    if ev == "PLAYER_LOGIN" and ZenVCIExportDB._judgeVersion ~= 38 then
        -- the way hidden presses are judged changed in v38 (by spell name, pet spells included): older tallies are not comparable, so they start again
        ZenVCIExportDB._hiddenResult = nil
        ZenVCIExportDB._judgeVersion = 38
    end
    if ev == "PLAYER_LOGIN" then ZenVCIExportDB._buttonsOff = nil end   -- v74: nothing switches the voice keys off any more; an old switch is cleared at every login
    if ev == "PLAYER_LOGIN" and ZenVCIExportDB._offVersion ~= VERSION then
        -- a new version of this add-on gets a fresh chance: an off-switch set by an older version is cleared once.
        -- (what was blocked stays written down in _blocked)
        ZenVCIExportDB._buttonsOff = nil
        ZenVCIExportDB._boxesOff = nil
        ZenVCIExportDB._offVersion = VERSION
    end
    save()
    if ev == "PLAYER_LOGIN" and not InCombatLockdown() then
        -- v49 an Alt + F4 key on an action bar button (an older key set) would close the game: take it off
        pcall(function()
            local gone = 0
            for _, k in ipairs({ "ALT-CTRL-SHIFT-F4", "ALT-CTRL-F4", "ALT-SHIFT-F4" }) do
                local a = GetBindingAction(k)
                if a and a ~= "" and (a:find("^MULTIACTIONBAR") or a:find("^ACTIONBUTTON")) then SetBinding(k); gone = gone + 1 end
            end
            if gone > 0 then SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1) end
        end)
    end
    if ev == "PLAYER_LOGIN" then ZenVCIChat("VCFI Helper: addon updated, version " .. VERSION .. " (spells, action bars read two ways, controller facts and buttons, all key bindings, a box offers to give your spells keys)") end
    if ev == "PLAYER_ENTERING_WORLD" and C_Timer and C_Timer.After then
        -- the bars load a little after you enter the world, so look again a few times
        C_Timer.After(4, save); C_Timer.After(12, save); C_Timer.After(30, save)
        C_Timer.After(10, refreshRanks)
        C_Timer.After(14, function() readyToOffer = true; offerPlacement() end)
        C_Timer.After(16, function() pcall(ZenVCIBars.placeItems) end)   -- v194 renamed items onto bar slots
        C_Timer.After(5, reapplyIfWanted)
        C_Timer.After(20, reapplyIfWanted)
        C_Timer.After(6, bindPetBar); C_Timer.After(22, bindPetBar)
    end
    if ev == "SPELLS_CHANGED" and C_Timer and C_Timer.After and not frame.rankPending then
        frame.rankPending = true   -- a new rank was learned (or the list changed): check once, a moment later
        C_Timer.After(3, function()
            frame.rankPending = nil
            refreshRanks()
            if readyToOffer then offeredThisSession = false; C_Timer.After(2, offerPlacement) end   -- a new spell may need a key
        end)
    end
    if ev == "UNIT_PET" and C_Timer and C_Timer.After and not frame.petPending then
        frame.petPending = true   -- a pet came out (or changed): its abilities only show in the book now, so save once, a moment later
        C_Timer.After(3, function() frame.petPending = nil; bindPetBar(); save() end)
    end
    if ev == "PLAYER_REGEN_ENABLED" and refreshPending then refreshRanks() end
    if ev == "PLAYER_REGEN_ENABLED" then reapplyIfWanted(); bindPetBar() end
    if ev == "UPDATE_BINDINGS" and keysWanted() and not buttonsOff() and C_Timer and C_Timer.After and not frame.rebindPending then
        frame.rebindPending = true   -- the game reloaded your bindings: put my override keys back, once, a moment later
        C_Timer.After(2, function() frame.rebindPending = nil; reapplyIfWanted() end)
    end
    if ev == "ACTIONBAR_SLOT_CHANGED" and C_Timer and C_Timer.After and not frame.pending then
        frame.pending = true   -- you moved something on a bar: save once, a moment later, and let a hidden key that presses a bar slot (v24, Fishing) follow its ability
        C_Timer.After(3, function() frame.pending = nil; save(); reapplyIfWanted() end)
    end
end

-- v89 (2026-11-09): the v86 login timer is gone (it answered its question: about 40 ms); the handler is set directly
frame:SetScript("OnEvent", zvMainEvent)

-- v43 "/zvibind ACTION" only ever arrives typed when its key is not set up yet (before the two reloads): say so instead of "unknown command"
SLASH_ZENVCIBIND1 = "/zvibind"
SlashCmdList["ZENVCIBIND"] = function(msg)
    ZenVCIChat("|cff2ee6d6VCF:|r that voice command gets its key after /reload (twice). Then it works.")
end

SLASH_ZENVCIEXPORT1 = "/zenvci"
SlashCmdList["ZENVCIEXPORT"] = function(msg)
    msg = (msg or ""):lower()
    if msg:find("^bars%s+yes") then doPlace() return end
    if msg:find("^bars") then showPlan() return end
    if msg:find("^click%s+") then
        local id = msg:match("^click%s+(%S+)")
        local f = _G[BTN_PREFIX .. tostring(id)]
        if not f then say("no hidden button called '" .. tostring(id) .. "'. Try /zenvci keys to see them.") return end
        local ok, err = pcall(function() f:Click("LeftButton") end)
        say("clicked " .. BTN_PREFIX .. id .. (f.zvEmote and (" (emote " .. f.zvEmote .. ")") or " (secure macro)") .. (ok and ": done." or (": failed: " .. tostring(err))))
        return
    end
    if msg:find("^keys") then
        local n = 0
        for _, b in ipairs(effectiveButtons()) do
            n = n + 1
            if n <= 12 then
                local f = _G[BTN_PREFIX .. b.id]
                say(string.format("%-22s key %-18s on key: %s | button: %s", b.text, tostring(b.key), tostring(GetBindingAction(b.key, true)), f and (f.zvEmote and "emote" or f.zvReload and "reload" or "secure") or "missing"))
            end
        end
        say("(showing the first 12 of " .. #effectiveButtons() .. "). keys wanted: " .. tostring(keysWanted()) .. ", switched off by the game: " .. tostring(buttonsOff()))
        return
    end
    if msg:find("^emotes%s+yes") then doButtons() return end
    if msg:find("^emotes") then showButtons() return end
    if msg:find("^undo") then local nb = undoButtons(); if nb > 0 then say("removed the hidden command keys I had added.") end doUndo() return end
    if msg:find("^fixkeys") then doFixKeys() return end
    if msg:find("^interact") then doInteract() return end
    if msg:find("^ranks") then showRanks() return end
    if msg:find("^rank%s+") then setRank(msg:match("^rank%s+(.+)$")) return end
    save()
    local d = ZenVCIExportDB[charKey()]   -- v182 by ID
    if d then
        ZenVCIChat("VCFI Helper: saved " .. #d.spells .. " spells and " .. #d.bindings .. " key bindings for " .. d.name .. " (" .. tostring(d.class) .. "). Type /reload to write the file now.")
    else
        ZenVCIChat("VCFI Helper: nothing saved yet.")
    end
end

-- v29 FISHING: while the line is cast, widen the game's soft-target interact range so the bobber keeps the interact prompt (the X) more easily; put the player's own value back afterward.
-- The original value is written to the save first (_softOrig) so a crash or log-out in the middle can never leave the wider range behind: it is restored at the next login.
-- v57 (2026-11-06): the game here casts Fishing as spell 7620, so the old check (7731 only) never widened the range and the bobber was lost at range 10.
-- Every Fishing rank counts now: 7620, 7731, 7732, 18248.
local FISH_SPELLS = { [7620] = true, [7731] = true, [7732] = true, [18248] = true }
local FISH_RANGE = "30"
local FISH_HOLD = 6   -- seconds after the line stops: time to reel in and loot before the range goes back

local function softRestore()
    local o = ZenVCIExportDB._softOrig
    if type(o) ~= "table" or o.range == nil then return end
    local ok = pcall(function() SetCVar("SoftTargetInteractRange", o.range) end)
    if ok then ZenVCIExportDB._softOrig = nil; ZenVCIExportDB._softNote = date("%H:%M:%S") .. " range put back to " .. tostring(o.range) end
end

local function softWiden()
    local ok = pcall(function()
        local cur = GetCVar("SoftTargetInteractRange")
        if ZenVCIExportDB._softOrig == nil then ZenVCIExportDB._softOrig = { range = cur } end
        SetCVar("SoftTargetInteractRange", FISH_RANGE)
        ZenVCIExportDB._softNote = date("%H:%M:%S") .. " range widened from " .. tostring(cur) .. " to " .. FISH_RANGE
    end)
    if not ok then ZenVCIExportDB._softNote = date("%H:%M:%S") .. " could not change the interact range" end
end

-- v89 (2026-11-09, user: "loot notes... any use for this? I think we have that under control"): the v58 loot notes are removed.

do   -- v100: a block of its own, so the add-on stays under the game's 200 top-level names
local softFrame = CreateFrame("Frame")
local softToken = 0
for _, e in ipairs({ "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED" }) do
    pcall(function() if e:find("UNIT_") and softFrame.RegisterUnitEvent then softFrame:RegisterUnitEvent(e, "player") else softFrame:RegisterEvent(e) end end)
end
softFrame:SetScript("OnEvent", function(_, ev, unit, a, spellID)
    if ev == "PLAYER_LOGIN" or ev == "PLAYER_REGEN_ENABLED" then
        if softToken == 0 or ev == "PLAYER_LOGIN" then softRestore() end
        return
    end
    if not FISH_SPELLS[spellID] then return end
    softToken = softToken + 1
    if ev == "UNIT_SPELLCAST_CHANNEL_START" then
        softWiden()
    else
        local mine = softToken
        C_Timer.After(FISH_HOLD, function() if mine == softToken then softToken = 0; softRestore() end end)
    end
end)
end

-- v112 (2026-11-10, user: "take the switch off the npc - didnt realize that used a key"): the v109 SoftTargetInteract switch is gone and its hidden
-- key is freed (saying friend first is what works). Only a switch left at 3 by an older version is put back to 1, once, at the next login.
do
    local sf = CreateFrame("Frame")
    pcall(function() sf:RegisterEvent("PLAYER_ENTERING_WORLD") end)
    sf:SetScript("OnEvent", function()
        pcall(function()
            if ZenVCIExportDB._softPending and GetCVar("SoftTargetInteract") == "3" then SetCVar("SoftTargetInteract", "1") end
            ZenVCIExportDB._softPending = nil
        end)
    end)
end

-- v114 (2026-11-10, user: "worth building now, accessibility users could have immediate need"): KEY TEST. Only when the voice commander wrote a test list
-- (ZENVCI_KEYTEST, with no voice keys at all). Each test key is bound to a counter and does nothing else; the voice commander presses them all once
-- ("start key test"), then the chat says how many arrived. Saved at the next reload; the voice commander then never uses a key that did not arrive.
do
    local owner = CreateFrame("Frame", "ZenVCIKeyTestOwner")
    -- v115 (2026-11-10): what arrived is kept in the saved data under the test's own name (ZENVCI_KEYTEST_ID), so a stopped test carries on after a reload.
    -- The test is over when the FIRST key arrives a second time (the voice commander presses it again after all the others), or after 10 quiet minutes. Before, any 4 quiet seconds ended it,
    -- and a run of keys that did not arrive made the chat say to reload in the middle of the test.
    local hits, token, done = {}, 0, false
    local function finish()
        if done then return end
        done = true
        local got, missing = 0, {}
        for _, b in ipairs(ZENVCI_KEYTEST or {}) do if (hits[b] or 0) >= 1 then got = got + 1 else missing[#missing + 1] = b end end
        -- v116 (2026-11-10, user: "determine if the GAMEPAD checkbox is ticked on or off"): the test remembers the game's Enable Gamepad box (GamePadEnable)
        local pad = "?"
        pcall(function() pad = tostring((C_CVar and C_CVar.GetCVar and C_CVar.GetCVar("GamePadEnable")) or (GetCVar and GetCVar("GamePadEnable")) or "?") end)
        ZenVCIExportDB._keyTest = { at = date("%Y-%m-%d %H:%M:%S"), arrived = got, total = #ZENVCI_KEYTEST, missing = missing, pad = pad }
        ZenVCIExportDB._keyTestHits = nil
        ClearOverrideBindings(owner)
        -- v117 (2026-11-10, user: "take it out next update"): no gamepad box in the message (GamePadEnable is not the tickbox)
        if #missing == 0 then say1("KEY TEST DONE: every key works. Nothing to do. Now /reload the game twice.")
        else say1("KEY TEST DONE: " .. got .. " of " .. #ZENVCI_KEYTEST .. " keys work. VCFI skips the other " .. #missing .. ". Nothing to do. Now /reload the game twice.") end
    end
    local function listen()
        if not ZENVCI_KEYTEST or #ZENVCI_KEYTEST == 0 then return end
        if InCombatLockdown() then say1("KEY TEST: not in combat. /reload when out of combat.") return end
        local id = ZENVCI_KEYTEST_ID or ""
        local kept = ZenVCIExportDB._keyTestHits
        if type(kept) == "table" and kept.id == id and type(kept.hits) == "table" then hits = kept.hits else hits = {} end
        ZenVCIExportDB._keyTestHits = { id = id, hits = hits }
        local first = ZENVCI_KEYTEST[1]
        ClearOverrideBindings(owner)
        for i, b in ipairs(ZENVCI_KEYTEST) do
            local btn = _G["ZenVCIKeyTestBtn" .. i] or CreateFrame("Button", "ZenVCIKeyTestBtn" .. i, UIParent)
            btn:SetScript("OnClick", function()
                hits[b] = (hits[b] or 0) + 1
                token = token + 1
                local mine = token
                if b == first and hits[b] >= 2 then   -- v132: only once most keys have arrived
                    local got = 0
                    for _, k in ipairs(ZENVCI_KEYTEST) do if (hits[k] or 0) >= 1 then got = got + 1 end end
                    if got * 2 >= #ZENVCI_KEYTEST then C_Timer.After(1, finish) return end
                end
                C_Timer.After(600, function() if mine == token then finish() end end)
            end)
            SetOverrideBindingClick(owner, true, b, btn:GetName())
        end
        say1("KEY TEST: listening for " .. #ZENVCI_KEYTEST .. " keys. Stand still, out of combat, no chat box open, then click KEY TEST on the MIC IS box and click the game.")
    end
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_LOGIN")
    f:SetScript("OnEvent", function() if C_Timer and C_Timer.After then C_Timer.After(6, listen) end end)
end

-- v286 (2026-12-02, user: "HAVE IT do the first reload and saying it is doing the first one, 1 of 2 and then instruct the player to do the second. like, watch
-- me do it now YOU do it. and the three ways to do so"). Replaces the v278 "DO THIS NOW: RELOAD YOUR CHARACTER" notice. For a character the game has never
-- saved with VCFI: the big box (own frame, large, higher than the bottom-centre box, big letters) says VCFI is doing reload 1 of 2, then the add-on reloads
-- the game itself. After that reload the same box says: now YOU do reload 2 of 2, with the three ways, and stays until that reload. Never for a character
-- already set up. If the game will not let the add-on reload by itself, the box says so and asks the player to do 1 of 2 the same three ways.
do
    local R = {}   -- one local only: the file is at the game's limit of 200
    R.WAYS = "THREE WAYS, PICK ONE:\n1. Type /RELOAD in the chat box and press Enter\n2. Say \"VOICE UPDATE RELOAD\", then \"YES DO THAT\"\n3. Click the /RELOAD button on the MIC IS box"
    -- v291 (user, 2026-12-02: spoken words in CAPS; MOVE moves the on-screen MOVE cursor, NOT the character; the player needs to know to set up quest voices)
    -- VCFI: {Name:word} is this character's own word for that command (the first one, in capitals), as in every other VCFI hint
    R.STEPS = "FIRST STEPS AFTER THAT, SAY:\n{En Pee See:HI} to greet a quest giver\n{Read Quest:READ QUEST} to hear it read\n{Start Move:START MOVE}, then {Move Up:MOVE UP}, {Move Down:MOVE DOWN}, {Move Left:MOVE LEFT}, {Move Right:MOVE RIGHT}: these move VCFI's on-screen MOVE cursor, NOT your character\n{Select:SELECT} to click what the MOVE cursor is on\n\nQUESTS READ ALOUD: the SPOKEN add-on reads them by itself. Without SPOKEN, {Read Quest:READ QUEST} uses the game's own voice: pick one first in the game's Options, Accessibility, Text to Speech."
    function R.make()
        if R.box then return end
        local box = CreateFrame("Frame", "ZenVCIFirstRunBox", UIParent, "BackdropTemplate")
        box:SetFrameStrata("TOOLTIP"); box:SetFrameLevel(300)
        box:SetSize(620, 400); box:SetPoint("CENTER", UIParent, "CENTER", 0, 100)   -- v292 (user: "make the text a bit smaller, we do not want to cover the whole screen")
        box:EnableMouse(true)
        if box.SetBackdrop then
            box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 4 })
            box:SetBackdropColor(0.04, 0.05, 0.08, 1); box:SetBackdropBorderColor(0.855, 0.518, 0.212, 1)   -- solid dark, orange #DA8436 edge
        end
        local head = box:CreateFontString(nil, "OVERLAY")
        head:SetFont("Fonts\\FRIZQT__.TTF", 28, "OUTLINE")
        head:SetPoint("TOP", box, "TOP", 0, -14); head:SetWidth(590); head:SetJustifyH("CENTER")
        head:SetTextColor(0.153, 0.725, 0.678, 1)   -- teal #27B9AD
        local body = box:CreateFontString(nil, "OVERLAY")
        body:SetFont("Fonts\\FRIZQT__.TTF", 16, "OUTLINE")
        body:SetPoint("TOP", head, "BOTTOM", 0, -14); body:SetWidth(590); body:SetJustifyH("LEFT")
        body:SetTextColor(1, 0.769, 0.549, 1)   -- pale orange #FFC48C
        R.box, R.head, R.body = box, head, body
    end
    function R.show(h)
        pcall(function()
            R.make()
            -- VCFI: each part in the player's language, then their own command words in capitals
            local function words(x) return (x:gsub("{([^:{}]+):([^{}]+)}", function(n, d) return ((tostring(QG.word(n, d)):match("^%s*([^,]+)") or d):upper():gsub("\195([\160-\190])", function(c) return c == "\183" and ("\195" .. c) or ("\195" .. string.char(c:byte() - 32)) end)) end)) end   -- VCFI: accented letters in capitals too
            R.head:SetText(QG.tr(h)); R.body:SetText(words(QG.tr(R.WAYS)) .. "\n\n" .. words(QG.tr(R.STEPS)))
            R.box:Show()
        end)
    end
    -- v289 (user, 2026-12-02: "on a new character that is getting that new player exposition cinematic and voice lore after... how will vcfi know when to
    -- reload?"). True while the game is playing a cinematic, a movie, a camera scene or a talking head (the voiced lore). Nothing first-run happens then.
    function R.busy()
        local b = false
        pcall(function()
            if InCinematic and InCinematic() then b = true end
            if IsInCinematicScene and IsInCinematicScene() then b = true end
            if MovieFrame and MovieFrame:IsShown() then b = true end
            if CinematicFrame and CinematicFrame:IsShown() then b = true end
            if TalkingHeadFrame and TalkingHeadFrame:IsShown() then b = true end
        end)
        return b
    end
    -- runs fn once the game has been free of all of those for n seconds in a row (a skip counts as the end)
    function R.whenQuiet(n, fn)
        local quiet = 0
        local function tick()
            if R.busy() then quiet = 0 else quiet = quiet + 1 end
            if quiet >= n then fn() else C_Timer.After(1, tick) end
        end
        C_Timer.After(1, tick)
    end
    R.f = CreateFrame("Frame")
    R.f:RegisterEvent("PLAYER_LOGIN")
    R.f:SetScript("OnEvent", function(_, ev)
        if ev ~= "PLAYER_LOGIN" then return end
        local key, stage = "", nil
        pcall(function()
            key = charKey()
            if type(ZenVCIExportDB) ~= "table" then ZenVCIExportDB = {} end
            if type(ZenVCIExportDB._firstRun) ~= "table" then ZenVCIExportDB._firstRun = {} end
            stage = ZenVCIExportDB._firstRun[key]
        end)
        if key == "" then return end
        if stage == 1 then
            -- reload 1 of 2 is done (by the add-on, or by the player): now the player does 2 of 2. Marked done now, so the next reload ends it.
            ZenVCIExportDB._firstRun[key] = 2
            if C_Timer and C_Timer.After then R.whenQuiet(4, function()
                R.show("RELOAD 1 OF 2 IS DONE\nNOW DO RELOAD 2 OF 2")
            end) end
            return
        end
        if stage ~= nil then return end   -- reload 2 of 2 was done once: never again
        if not (C_Timer and C_Timer.After) then return end
        R.whenQuiet(6, function()
            -- v288 (user, 2026-12-02: "if character under level 2 AND no tracked quests, then show notice"). The v286/v287 check (no saved record) never
            -- fired: the add-on saves a new character's record at login, before that check ran. Level and tracked quests are read here, once the game has them.
            local lvl, watched = 99, 1
            pcall(function()
                lvl = UnitLevel("player") or 99
                if GetNumQuestWatches then watched = GetNumQuestWatches() or 0
                elseif C_QuestLog and C_QuestLog.GetNumQuestWatches then watched = C_QuestLog.GetNumQuestWatches() or 0 end
            end)
            if lvl >= 2 or watched > 0 then return end
            -- v290 (2026-12-02 test on Baelina: the chat said "the game blocked 'Reload()'"): the game never lets an add-on reload by itself, so the player does
            -- reload 1 of 2 from the start. Marked now; the reload saves it, so the next login shows 2 of 2. Waits out cinematics and voiced lore as before.
            ZenVCIExportDB._firstRun[key] = 1
            R.show("NEW CHARACTER: DO RELOAD 1 OF 2\nDO NOT PRESS ESCAPE")
        end)
    end)
end

-- v285 (2026-12-02): the v283/v284 big "LET VCFI DO ITS THING" box was removed from the add-on: the game only learned of it after a reload, too late.
-- VCFI now shows that box itself, over the game, from the start of its reloads to the end (and only for a new character).
