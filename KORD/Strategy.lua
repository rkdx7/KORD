local _, K = ...

-- Route anchors use the same normalized map space as the game's objective pins.
local maps = {
    [1460] = {
        nodes = {a="allianceflag", m="midfield", h="hordeflag"},
        opposite = {a="h", h="a"},
        plans = {
            {"Split offense", "Leave two at home. Carrier, healer and two escorts push their flag. Midfield group clears the return lane.",
                {"a","m","h"}, {"h","m","a"},
                "Group split: two defend at home, four go for the flag (carrier, healer, two escorts), and four contest midfield.",
                "Once our carrier calls their exit, the midfield group meets them on that side. One escort goes ahead to scout the tunnel or ramp. The other peels enemies off the healer.",
                "If the carrier is cut off, regroup at midfield before crossing. If our flag is taken, keep a healer with our carrier and send the midfield group to intercept."},
            {"Group push", "Keep two at home. Push their flag room together, then send an advance escort to clear the return lane.",
                {"a","m","h"}, nil,
                "Use this opening when the team can move together. Leave two at home and regroup outside the enemy base before entering.",
                "Have one player grab the flag while the others control the defenders. Send an escort ahead to check exits and tell the carrier which lane is clear.",
                "If the first push stalls, retreat to midfield with the healers and re-enter together. When our flag leaves base, call the route so defenders can intercept."},
            {"Escort home", "Meet our carrier at midfield and escort them home. If our flag is out, split a return team off the escort.",
                {"h","m","a"}, {"a","m","h"},
                "Use this after our pickup. The carrier calls tunnel, ramp or another clear route. The escort meets them on the home side of midfield.",
                "Keep one healer next to the carrier. Send a scout ahead and use the rest of the escort to slow pursuers before the carrier enters the flag room.",
                "If both flags are taken, keep the escort with our carrier and send a separate return group. Regroup at home and wait for our flag to return before trying to score."},
        },
    },
    [1461] = {
        nodes = {s="stables", f="farm", b="blacksmith", l="lumbermill", m="mine"},
        opposite = {s="f", f="s"},
        plans = {
            {"Hold three", "Take our home base, Blacksmith and Lumber Mill. Leave defenders and rotate from Blacksmith on incoming calls.",
                {"s","b"}, {"s","l"},
                "Leave one at the home base. Send the main group with most healers to Blacksmith and a smaller group with support to Lumber Mill.",
                "Once you hold three, leave a defender at each outer base and keep a mobile group close to Blacksmith. Defenders call the enemy count early so the right number rotates.",
                "If Lumber Mill is lost, protect the other two bases and regroup. Push Mine together if it is lightly defended, or retake Lumber Mill when their main group leaves."},
            {"Blacksmith first", "Group up for Blacksmith. Leave a home defender, then move a small group to Lumber Mill once Blacksmith is safe.",
                {"s","b","l"}, nil,
                "Take the home base with one defender. Move the main group to Blacksmith together. Assign one player to channel while others stop enemy interrupts.",
                "Send a smaller group to Lumber Mill once Blacksmith is secure. Keep enough players at Blacksmith to hold it through the next enemy respawn.",
                "If the bridge is locked down, stop feeding into it. Hold your home base and put pressure on Mine or Lumber Mill to split the defense."},
            {"Rotate to Mine", "Hold our home base and Lumber Mill. If Blacksmith is stacked, regroup and rotate to Mine.",
                {"l","m"}, {"s","l"},
                "Use this when the enemy commits most of its players to Blacksmith. Keep defenders at Home and Lumber Mill, then assemble a group for Mine.",
                "Approach Mine together. Have one player capture while the rest watch enemy reinforcements. Keep a defender at Mine after the base changes hands.",
                "If you lose another base during the rotation, stop the push and defend the two bases you can hold. Rebuild a mobile group before attempting a third."},
        },
    },
    [1459] = {
        nodes = {a="stonehearth", h="iceblood", b="stonebunker", t="icebloodtower", p="towerpoint", i="icewing", j="balinda", g="galvangar", d="drekthar", v="vanndar"},
        opposite = {a="h", h="a", b="t", t="b", p="i", i="p", j="g", g="j", d="v", v="d"},
        plans = {
            {"Tower pressure", "Secure the forward graveyard, assault both nearby enemy towers and hold them until they burn. Keep a defense group.",
                {"a","h","t"}, {"h","p"},
                "Push the first enemy graveyard to shorten reinforcement runs. Split only when you can support both neighboring towers. Leave a small defense group near your own threatened objectives.",
                "Assign players to hold each assault until the tower actually burns. Use the countdown to decide where reinforcements are needed first. Report the enemy count at that tower.",
                "If a tower is recaptured, regroup at your forward graveyard and attack one tower together. Move toward the general after objectives are secured and tanks and healers are ready."},
            {"Captain and towers", "Bring tanks and healers to the enemy captain, then push the nearby towers and hold them through destruction.",
                {"a","g","t","p"}, nil,
                "Group outside the captain's room with a tank and healers. Let the tank pull, and give someone the job of calling reinforcements before the group commits.",
                "After the captain falls, push the nearby towers. If one tower is heavily defended, concentrate on the other and keep your forward graveyard guarded.",
                "Never count an assault as a destroyed tower. Secure the objectives before committing to the general, and regroup if your tanks or healers fall behind."},
            {"Save our towers", "Fall back from the forward line. Recapture the most urgent home tower, then rotate to the next before it burns.",
                {"h","a","b","i"}, nil,
                "Use this when home towers have been assaulted. Read the destruction timers and send the first wave to the tower with the shortest reachable timer.",
                "Clear the room and have a designated player reclaim the banner. Keep a defender in each saved tower and send the rest to the next contest.",
                "If you cannot reach a tower in time, hold the next one and protect the reinforcement graveyard. Keep a group near the general if the enemy pushes deeper."},
        },
    },
    [2524] = {
        nodes = {c="cove", t="tower", f="centerflag", r="ruins", a="camp"},
        opposite = {c="r", r="c", t="a", a="t"},
        plans = {
            {"Two bases and flag", "Take our two nearby bases. Leave a defender at each, then contest mid and escort the flag to a safe base.",
                {"r","f"}, {"a","f","r"},
                "Use the two nearest bases as your opening. Leave a defender at each while the main group goes to the center flag. Hold your own bridge approach so reinforcements can reach midfield.",
                "Protect the player picking up the flag and escort them to a confirmed friendly base. Ask defenders which base is clear before committing to a route.",
                "If one base is contested, choose the other delivery point. If both are under pressure, send reinforcements and keep the carrier with a healer until a delivery opens."},
            {"Push a third base", "With two bases held, pressure a third while a small screen watches mid. Return to the flag once the new base is secure.",
                {"a","t","f"}, {"r","f"},
                "Choose this when your two bases are stable. Keep a defender at each, send a small screen to midfield and move the main group across the eastern bridge.",
                "Capture the opposite base together. Call defenders as soon as the banner flips, then send spare players back to support the flag.",
                "If the bridge push stalls or a home base comes under attack, return to your two bases. Leave your midfield screen to report the enemy carrier's route."},
            {"West-side delivery", "Hold the western bridge bases. Keep the route open for our flag carrier and deliver to whichever western base is safe.",
                {"r","c"}, {"f","r"},
                "Move along the west side with healer support. Keep the home-side base manned while the forward group takes the opposite western base.",
                "Set a scout on the bridge approach and use the nearest safe western base for flag delivery. The escort stays with the carrier until scoring.",
                "If control of the bridge is lost, return via midfield with the escort and deliver at the other friendly base. Defend two bases before trying another flag run."},
        },
    },
}
local mapOrder = {1461, 1460, 1459, 2524}
local media = "Interface\\AddOns\\KORD\\Media\\"
local gold = {0.94, 0.75, 0.40}
local teal = {0.36, 0.87, 0.78}

local mapWidth, mapHeight = 500, 377

local function loadMapArt(board, mapID)
    if board.artMap == mapID then return end
    for _, tile in ipairs(board.tiles) do tile:Hide() end
    local layers = C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayers(mapID)
    local layer = layers and layers[1]
    local files = layer and C_Map.GetMapArtLayerTextures and C_Map.GetMapArtLayerTextures(mapID, 1)
    local available = files and #files > 0 and layer.layerWidth > 0 and layer.layerHeight > 0
        and layer.tileWidth > 0 and layer.tileHeight > 0
    local width, height = mapWidth, mapHeight
    if available then
        local scale = math.min(mapWidth / layer.layerWidth, mapHeight / layer.layerHeight)
        width, height = layer.layerWidth * scale, layer.layerHeight * scale
        local columns = math.ceil(layer.layerWidth / layer.tileWidth)
        local rows = math.ceil(layer.layerHeight / layer.tileHeight)
        for index = 1, math.min(#files, columns * rows) do
            local tile = board.tiles[index]
            if not tile then
                tile = board:CreateTexture(nil, "BACKGROUND")
                board.tiles[index] = tile
            end
            local x = ((index - 1) % columns) * layer.tileWidth
            local y = math.floor((index - 1) / columns) * layer.tileHeight
            local w = math.min(layer.tileWidth, layer.layerWidth - x)
            local h = math.min(layer.tileHeight, layer.layerHeight - y)
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", board, "TOPLEFT", x * scale, -y * scale)
            tile:SetSize(w * scale, h * scale)
            tile:SetTexture(files[index])
            tile:SetTexCoord(0, w / layer.tileWidth, 0, h / layer.tileHeight)
            tile:SetVertexColor(0.66, 0.66, 0.66)
            tile:Show()
        end
        board.artMap = mapID
    else
        board.artMap = nil
    end
    board:SetSize(width, height)
    board.width, board.height = width, height
    board.artNotice:SetShown(not available)
end

local function drawRoute(board, map, plan, mapID, faction)
    for _, node in ipairs(board.nodes) do node:Hide() end
    for _, line in ipairs(board.lines) do line:Hide() end
    local layout = {}
    for id, pointID in pairs(map.nodes) do
        local key = faction == "Horde" and map.opposite[id] or id
        local point = K.Point(mapID, map.nodes[key] or pointID)
        local x, y = K.MarkerPosition(mapID, point)
        layout[id] = {point.short or point.name, point.icon or (point.tower and "Tower.tga")
            or (point.graveyard and "Graveyard.tga") or "CenterFlag.tga", x * board.width, y * board.height}
    end
    local used = 0
    local function segment(x, y, tx, ty, color)
        used = used + 1
        local line = board.lines[used]
        if not line then
            line = board:CreateLine(nil, "ARTWORK")
            line:SetThickness(2)
            board.lines[used] = line
        end
        line:SetColorTexture(unpack(color))
        line:SetStartPoint("TOPLEFT", board, x, -y)
        line:SetEndPoint("TOPLEFT", board, tx, -ty)
        line:Show()
    end
    local stages = {}
    local function trace(path, color, prefix)
        if not path then return end
        for i, id in ipairs(path) do
            if not stages[id] then stages[id] = prefix .. i end
            if i > 1 then
                local from, to = layout[path[i - 1]], layout[id]
                local dx, dy = to[3] - from[3], to[4] - from[4]
                local length = math.sqrt(dx * dx + dy * dy)
                if length > 2 then
                    dx, dy = dx / length, dy / length
                    local inset = math.min(13, length * 0.22)
                    local wing = math.min(8, length * 0.18)
                    local shift = prefix == "B" and 6 or 0
                    local shiftX, shiftY = -dy * shift, dx * shift
                    local x, y = to[3] - dx * inset + shiftX, to[4] - dy * inset + shiftY
                    segment(from[3] + dx * inset + shiftX, from[4] + dy * inset + shiftY, x, y, color)
                    segment(x, y, x - dx * wing + dy * wing / 2, y - dy * wing - dx * wing / 2, color)
                    segment(x, y, x - dx * wing - dy * wing / 2, y - dy * wing + dx * wing / 2, color)
                end
            end
        end
    end
    trace(plan[3], teal, "")
    trace(plan[4], gold, "B")
    local i = 0
    for id, place in pairs(layout) do
        i = i + 1
        local node = board.nodes[i]
        if not node then
            node = CreateFrame("Frame", nil, board)
            node:SetSize(20, 20)
            node.icon = node:CreateTexture(nil, "ARTWORK")
            node.icon:SetAllPoints()
            node.name = node:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            node.name:SetPoint("TOP", node, "BOTTOM", 0, -1)
            board.nodes[i] = node
        end
        node:ClearAllPoints()
        node:SetPoint("CENTER", board, "TOPLEFT", place[3], -place[4])
        node.icon:SetTexture(media .. place[2])
        local stage = stages[id]
        node.name:SetText(stage and (stage .. ". " .. place[1]) or place[1])
        node:SetAlpha(stage and 1 or 0.48)
        node:SetShown(stage ~= nil)
    end
end

local function canShare(mapID)
    if not K.BGEnabled(mapID, "enabled") then return false, "KORD disabled" end
    if K.demo then return true, "Preview locally" end
    if K.CurrentMap() ~= mapID then return false, "Preview only" end
    if InCombatLockdown() then return false, "Chat locked" end
    return true, "Share in BG chat"
end

local function refresh(f)
    local map = maps[f.mapID]
    local plan = map.plans[f.index]
    for i, id in ipairs(mapOrder) do
        f.maps[i].caption:SetTextColor(unpack(id == f.mapID and gold or teal))
    end
    for i, choice in ipairs(map.plans) do
        f.plans[i].caption:SetText(choice[1])
        f.plans[i].caption:SetTextColor(unpack(i == f.index and gold or teal))
    end
    loadMapArt(f.board, f.mapID)
    drawRoute(f.board, map, plan, f.mapID, f.faction)
    f.factionButton.caption:SetText(f.faction .. " view")
    f.routeKey:SetText(plan[4] and "|cff5cdec7Primary route|r    |cfff0bf66B  Support route|r" or "|cff5cdec7Primary route|r")
    f.details:SetText("|cfff0bf66Assign roles|r\n" .. plan[5]
        .. "\n\n|cfff0bf66Execute|r\n" .. plan[6]
        .. "\n\n|cfff0bf66If the plan stalls|r\n" .. plan[7])
    f.detailsScroll:SetVerticalScroll(0)
    f.detailsContent:SetHeight(math.max(332, f.details:GetStringHeight() + 10))
    f.preview:SetText(K.FormatMessage(plan[2]))
    f.feedback:SetText("")
    local allowed, caption = canShare(f.mapID)
    f.share.caption:SetText(caption)
    if allowed then f.share:Enable() else f.share:Disable() end
end

function K.OpenStrategy()
    local f = K.strategy
    if not f then
        f = K.MakeWindow("KORDStrategy", "KORD / Strategy", 876, 579)
        K.strategy = f
        f.maps, f.plans = {}, {}
        for i, id in ipairs(mapOrder) do
            f.maps[i] = K.MakeButton(f, K.maps[id].name, 12 + (i - 1) * 175, -52, 169, function()
                f.mapID, f.index = id, 1
                refresh(f)
            end)
            f.maps[i].caption:SetFontObject(GameFontHighlightSmall)
        end
        for i = 1, 3 do
            f.plans[i] = K.MakeButton(f, "", 12 + (i - 1) * 175, -89, 169, function()
                f.index = i
                refresh(f)
            end)
        end
        f.factionButton = K.MakeButton(f, "", 714, -52, 150, function()
            f.faction = f.faction == "Alliance" and "Horde" or "Alliance"
            refresh(f)
        end)
        local viewport = CreateFrame("Frame", nil, f, "BackdropTemplate")
        viewport:SetPoint("TOPLEFT", 12, -126)
        viewport:SetSize(mapWidth, mapHeight)
        viewport:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Buttons\\WHITE8X8", edgeSize=1})
        viewport:SetBackdropColor(0.055, 0.086, 0.098, 1)
        viewport:SetBackdropBorderColor(0.18, 0.32, 0.35, 1)
        local board = CreateFrame("Frame", nil, viewport)
        board:SetPoint("CENTER")
        board.artNotice = board:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        board.artNotice:SetPoint("TOP", 0, -6)
        board.artNotice:SetText("Map artwork unavailable")
        board.nodes, board.lines, board.tiles = {}, {}, {}
        f.board = board
        f.routeKey = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.routeKey:SetPoint("TOPLEFT", 18, -514)
        local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", 532, -130)
        scroll:SetSize(309, 320)
        local content = CreateFrame("Frame", nil, scroll)
        content:SetSize(309, 332)
        scroll:SetScrollChild(content)
        f.detailsScroll, f.detailsContent = scroll, content
        f.details = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.details:SetPoint("TOPLEFT")
        f.details:SetWidth(303)
        f.details:SetJustifyH("LEFT")
        local chatLabel = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        chatLabel:SetPoint("TOPLEFT", 532, -466)
        chatLabel:SetText("Team chat preview")
        f.preview = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.preview:SetPoint("TOPLEFT", 532, -483)
        f.preview:SetWidth(326)
        f.preview:SetJustifyH("LEFT")
        f.feedback = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.feedback:SetPoint("BOTTOMLEFT", 18, 22)
        f.feedback:SetTextColor(unpack(teal))
        f.share = K.MakeChatButton(f, "", 664, -538, 200, "INSTANCE_CHAT", function()
            if not canShare(f.mapID) then return end
            local message = K.FormatMessage(maps[f.mapID].plans[f.index][2])
            if K.demo then K.Print("[SIMULATION] " .. message); return true end
            return true, K.PrepareInstanceChat(message)
        end, function()
            f.feedback:SetText(K.demo and "Previewed locally" or "Plan submitted to BG chat")
        end)
        -- The window uses its own update script for its opening animation.
        board:RegisterEvent("PLAYER_REGEN_DISABLED")
        board:RegisterEvent("PLAYER_REGEN_ENABLED")
        board:SetScript("OnEvent", function()
            if f:IsShown() then refresh(f) end
        end)
    end
    f.mapID, f.index = K.DisplayMap() or 1461, 1
    f.faction = K.FlagPlayerFaction() or "Alliance"
    f:SetScale(math.min(1, (UIParent:GetWidth() - 24) / 876, (UIParent:GetHeight() - 24) / 579))
    refresh(f)
    f:Show()
end
