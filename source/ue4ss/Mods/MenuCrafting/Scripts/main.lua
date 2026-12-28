-- Menu Crafting: a Craft button on every recipe in the game's Crafting menu.
-- It follows the game's own rules (PlayerCharacter:CraftItem), but takes the ingredients from your bag instead of from the ground.
local lotl = require("lotl")
local VERSION = "1.0.1"

---------------------------------------------------------------- settings
local HOLD = 0.5                -- hold the button this many seconds to go on crafting
local AGAIN = 0.15              -- then one more every so many seconds
local TEXT = "Craft"
local X, Y, W, H = 400, 0, 100, 36                                          -- where the button sits in a recipe, which is 500 wide and 100 high. W and H can't be more than 100, see add_button

---------------------------------------------------------------- small things
local ok, find = lotl.valid, lotl.find
local BUTTON = "/Game/Blueprints/Widgets/Misc/W_SmallButton.W_SmallButton_C"      -- the game's own small button, with its look and sounds
local function class(o) return o:GetClass():GetFName():ToString() end
local function text(s) return find("/Script/Engine.Default__KismetTextLibrary"):Conv_StringToText(s) end
local function is_voxel(im, id) local list = im.ItemDataAssets; local o = id >= 1 and id < #list and list[id + 1]; return ok(o) and o:IsA(find("/Script/LayOfTheLand.VoxelItem")) == true end

---------------------------------------------------------------- the recipe and the bag
local function read_recipe(r)
    local im = lotl.items(); local t = { id = r.ProducedItem, n = math.max(1, r.ProducedItemAmount), ing = {} }; t.voxel = is_voxel(im, t.id)
    local list = r.Ingredients
    for k = 1, #list do
        local g, e = list[k], { ids = {} }; e.n = math.max(0, g.Amount); e.keep = g.ConsumeItem == false
        g.ItemIDs:ForEach(function(x) local id = x:get(); e.ids[id] = true; if t.voxel and is_voxel(im, id) then e.voxel = true end end)
        t.ing[k] = e
    end
    local item = lotl.item(t.id); t.max = item and math.max(1, item.MaxItemStack) or 1
    return t
end
-- 0-9 are the hotbar, 10-29 the rest of the bag, 30 the off hand. What you wear (31 and up) is never used.
local function read_bag(me)
    local inv = me.Inventory; local list = inv.Inventory.InventorySlots; local top = math.min(inv.MaxSlotIndex, #list - 1); local bag, sig = { top = top, order = {} }, {}
    for i = 0, top do local s = list[i + 1]; local e = { id = s.ItemID, n = s.ItemStack, dur = s.Durability, up = #s.Modifiers > 0 }; if e.id == 0 then e.n = 0 end; bag[i] = e; sig[#sig + 1] = e.id .. ":" .. e.n .. (e.up and "u" or "") end
    for i = 10, top - 1 do bag.order[#bag.order + 1] = i end
    for i = 0, math.min(9, top - 1) do bag.order[#bag.order + 1] = i end
    bag.order[#bag.order + 1] = top; bag.sig = table.concat(sig, ",")
    return bag
end
-- what one craft takes and gives. Items with an upgrade on them are never used up.
local function plan(bag, r)
    local left, use, short, whole, made = {}, {}, {}, nil, r.n
    for i = 0, bag.top do left[i] = bag[i].n end
    local function takes(i, g) return left[i] > 0 and g.ids[bag[i].id] and not bag[i].up end
    for k, g in ipairs(r.ing) do
        if r.voxel and g.voxel and not whole then                           -- building materials: a whole stack at once, as in the game
            for _, i in ipairs(bag.order) do if takes(i, g) then whole = i; break end end
            if not whole then short[k] = true end
        else
            local need = g.n
            for _, i in ipairs(bag.order) do
                if need <= 0 then break end
                if i ~= whole and takes(i, g) then local n = math.min(need, left[i]); need = need - n; if not g.keep then left[i] = left[i] - n; use[i] = (use[i] or 0) + n end end
            end
            if need > 0 then short[k] = true end
        end
    end
    if next(short) then return { short = short } end
    local room = 0
    for i = 0, bag.top do
        if left[i] <= 0 then if i < bag.top then room = room + r.max end
        elseif bag[i].id == r.id and i ~= whole then room = room + math.max(0, r.max - left[i]) end
    end
    if whole then
        local n = left[whole]
        if n * r.n > room + (whole < bag.top and r.max or 0) then n = math.min(n - 1, room // r.n) end      -- not enough room for all of it: as much as fits
        if n < 1 then return { short = short, full = true } end
        use[whole] = n; made = n * r.n
    elseif made > room then return { short = short, full = true } end
    return { short = short, ok = true, use = use, made = made }
end

---------------------------------------------------------------- crafting
local function sound(me, r)
    local s = r.CraftedSound; if not ok(s) then s = me.CraftItemSound end
    if ok(s) then find("/Script/Engine.Default__GameplayStatics"):PlaySound2D(me, s, 1.0, 1.0, 0.0, nil, nil, true) end
end
local function craft(me, recipe)
    local r, bag = read_recipe(recipe), read_bag(me); local p = plan(bag, r)
    if p.full then lotl.message("Your bag is full", me); return false end
    if not p.ok then return false end
    local inv = me.Inventory
    for i, n in pairs(p.use) do inv:RemoveItemFromInventorySlot(i, n, n == bag[i].n) end
    local got = lotl.give(r.id, p.made, me, true)
    if got ~= p.made then                                                   -- should not happen: then everything goes back the way it was
        if got > 0 then lotl.take(r.id, got, me) end
        for i in pairs(p.use) do inv:AddItemToInventory(lotl.spell({ ItemID = bag[i].id, ItemStack = bag[i].n, Durability = bag[i].dur }), true, i) end
        lotl.log(string.format("ERROR: %d of %d x %s arrived, so the ingredients were put back", got, p.made, tostring(lotl.itemName(r.id)))); lotl.message("That didn't work, so nothing was used up", me)
        return false
    end
    me:AddItemPickupNotification(r.id, p.made)
    lotl.try("the crafting sound", sound, me, recipe)
    local t = {}; for i, n in pairs(p.use) do t[#t + 1] = n .. " x " .. tostring(lotl.itemName(bag[i].id)) end; table.sort(t)
    lotl.log("crafted " .. p.made .. " x " .. tostring(lotl.itemName(r.id)) .. " from " .. table.concat(t, ", "))
    return true
end

---------------------------------------------------------------- the buttons
local screens, buttons, clicks, hooked = {}, {}, {}, false
local function hook()                                                       -- the game calls these when one of its small buttons is clicked, ours included. Once is enough: UE4SS goes by the name
    hooked = true
    local function on(self) local e = buttons[self:get():GetAddress()]; if e then e.clicked = os.clock(); clicks[#clicks + 1] = e end end
    lotl.try("listening to the buttons", function()
        RegisterHook(BUTTON .. ":BndEvt__W_Button_Button_K2Node_ComponentBoundEvent_2_OnButtonReleasedEvent__DelegateSignature", on)
        RegisterHook(BUTTON .. ":GamepadClicked", on)
    end)
end
local function xy(x, y) return { X = x + 0.0, Y = y + 0.0 } end
local function width(s)                                                     -- how wide a name is in the menu's font, at the size that the game uses for it
    local n = 0; for _, c in utf8.codes(s, true) do c = c < 128 and string.char(c) or "?"; n = n + (c:find("[ !.:il|]") and 0.222 or c:find("[MWmw]") and 0.767 or c:find("[at&#]") and 0.677 or 0.6) end; return n * 26.67
end
local function add_button(main, row)
    local panel = row.ProducedItemStackText:GetParent(); local b            -- the box with the picture, the one place in a recipe where things can lie over each other
    for i = 3, panel:GetChildrenCount() - 1 do local c = panel:GetChildAt(i); if ok(c) and class(c) == "W_SmallButton_C" then b = c end end      -- still there from before this mod was reloaded
    if not b then
        b = find("/Script/UMG.Default__WidgetBlueprintLibrary"):Create(row, find(BUTTON), main:GetOwningPlayer()); if not ok(b) then error("the game made no button") end
        panel:AddChildToCanvas(b)
    end
    -- The box grows with what is in it and the picture with the box. So the button stays inside the box, 100 by 100, and is only drawn further to the right. Clicks follow the drawing.
    local slot = b.Slot; slot:SetPosition(xy(0, 0)); slot:SetSize(xy(math.min(W, 100), math.min(H, 100))); slot:SetZOrder(5); b:SetRenderTranslation(xy(X, Y))
    b.ScaleBox:SetStretch(0)                                                -- the text in its own size. Made to fit, it becomes a dot, because the frame leaves it very little height
    local name = row.ProducedItemName; name:SetVisibility(3)                -- the name reaches over the button and would catch the clicks
    local w = width(name:GetText():ToString()); if w > X - 118 then name:SetRenderTransformPivot(xy(0, 0.5)); name:SetRenderScale(xy((X - 118) / w, (X - 118) / w)) end      -- a long name gets a bit smaller instead of running into the button
    return b
end
local function scan(box)                                                    -- all recipes on this page. Those that need a campfire, kiln or other station get no button
    local list = {}
    local function add(row, group, switch) local r = row.CraftingRecipe; if ok(r) and class(r) == "CraftingRecipe" then list[#list + 1] = { row = row, recipe = r, group = group, switch = switch, texts = {} } end end
    for i = 0, box:GetChildrenCount() - 1 do
        local c = box:GetChildAt(i); local what = class(c)
        if what == "W_CraftingRecipe_C" then add(c)
        elseif what == "W_CraftingRecipeGroup_C" then local s = c.RecipeGroupWidgetSwitcher; for j = 0, s:GetChildrenCount() - 1 do add(s:GetChildAt(j), c, s) end end
    end
    return list
end
local function fit_out(main, e)
    local row, b = e.row, add_button(main, e.row); e.b = b
    if e.group then row:SetVisibility(0) end                                -- so that the whole recipe notices the mouse, see "group" below
    b.ButtonText:SetText(text(TEXT)); e.r = read_recipe(e.recipe); local grid, last, k = row.GridPanel, nil, 0
    for i = 0, grid:GetChildrenCount() - 1 do
        local c = grid:GetChildAt(i); local what = class(c)
        if what == "TextBlock" then last = c elseif what == "W_CraftingRecipeIngredient_C" then k = k + 1; e.texts[k] = last; last = nil end
    end
    buttons[b:GetAddress()] = e
end
local WHITE, RED = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 }, { R = 1.0, G = 0.25, B = 0.2, A = 1.0 }
local function show(e, bag)                                                 -- grey button and red amounts for what is missing
    if not ok(e.b) or not e.r then return end
    local r = e.r; local p = plan(bag, r); local on = p.ok == true or p.full == true
    if e.on ~= on then e.on = on; e.b:SetIsEnabled(on) end
    for k in ipairs(r.ing) do
        local t, bad = e.texts[k], p.short[k] == true
        if t and (e[k] or false) ~= bad then e[k] = bad; t:SetColorAndOpacity({ SpecifiedColor = bad and RED or WHITE, ColorUseRule = 0 }) end
    end
end

---------------------------------------------------------------- the menu
local function page(me)                                                     -- the open page of the Crafting menu, or nil
    local main = me.MainWidget; if not ok(main) then return nil end
    if main.InventoryPanel:IsVisible() ~= true then return nil end
    local w = main.W_Player; if not ok(w) or w.CraftingBtn:GetIsEnabled() ~= false then return nil end      -- the tab that is open can't be clicked
    local box = w.W_CraftingGuide.RecipeCategoryWidgetSwitcher:GetActiveWidget(); return ok(box) and box or nil, main
end
local function forget(a) for k, e in pairs(buttons) do if e.a == a then buttons[k] = nil end end end
local function update(me, s)
    local box, main = page(me); local a = me:GetAddress()
    if not box then if s.list then forget(a) end; s.list, s.at, s.sig = nil, nil, nil; return end
    if not hooked then hook() end
    local n = box:GetChildrenCount(); local at = box:GetAddress() .. ":" .. n; if n > 0 then at = at .. ":" .. box:GetChildAt(0):GetAddress() .. ":" .. box:GetChildAt(n - 1):GetAddress() end
    if at ~= s.at then
        forget(a); s.at, s.sig, s.done = at, nil, 0; s.list = scan(box); for _, e in ipairs(s.list) do e.a = a end
    end
    local bag = read_bag(me); local new = bag.sig ~= s.sig; s.sig = bag.sig
    if new then for i = 1, s.done do show(s.list[i], bag) end end
    for i = s.done + 1, math.min(s.done + 15, #s.list) do s.done = i; lotl.try("adding a button", fit_out, main, s.list[i]); show(s.list[i], bag) end      -- a search can show hundreds of recipes, so a few at a time
end
local function press(me, e) if not ok(e.b) or not craft(me, e.recipe) then return false end; update(me, screens[e.a] or {}); return true end
local count, players, looked = 0, {}, -9
lotl.every(30, function()
    count = count + 1; local now, here = os.clock(), {}
    if now - looked > 0.5 then players, looked = lotl.players(), now end
    for _, me in ipairs(players) do if ok(me) then
        local a = me:GetAddress(); local s = screens[a] or {}; screens[a], here[a] = s, s
        if count % (s.list and 4 or 7) == 0 then lotl.try("the Crafting menu", update, me, s) end
        local list = s.list or {}
        for i = 1, math.min(#list, s.done or 0) do                          -- the one under the mouse
            local e = list[i]
            if not ok(e.b) then e.down = nil                                -- the page has just changed and the game has cleaned up its recipes
            elseif e.b.Hovered == true or e.b.GamepadHovered == true then
                if e.b.Button:IsPressed() == true then
                    if not e.down then e.down, e.next = now, now + HOLD end
                    if now >= e.next then e.held = now; e.next = press(me, e) and now + AGAIN or math.huge elseif e.held then e.held = now end
                elseif e.down then if (e.clicked or 0) < e.down then clicks[#clicks + 1] = e end; e.down = nil end      -- only if the game didn't tell
            else e.down = nil end
            if ok(e.b) and e.group and e.group ~= here.group and count % 8 == 0 then    -- the game shows the next recipe of a group every second. Not while you point at it
                here.group = e.group; if e.group:IsHovered() == true then e.group.Recipe = e.switch:GetActiveWidgetIndex() - 1 end
            end
        end
        for _, e in ipairs(clicks) do if e.a == a then                      -- letting go after holding the button is not one more
            if not e.held or now - e.held > 0.4 then lotl.try("crafting", press, me, e) end; e.held = nil
        end end
        here.group = nil
    end end
    screens, clicks = here, {}
end)
lotl.onLeave(function() screens, buttons, clicks, players = {}, {}, {}, {} end)
lotl.log("Menu Crafting " .. VERSION .. " ready")
