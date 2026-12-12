local _, K = ...

-- Route anchors use the same normalized map space as the game's objective pins.
-- Named route landmarks are labeled. Unnamed bends keep arrows on the lane or crossing.
local maps = {
    [1460] = {
        nodes = {a="allianceflag", m="midfield", h="hordeflag"},
        starts = {Alliance="a", Horde="h"},
        landmarks = {
            at=K.warsongLandmarks.at, ar=K.warsongLandmarks.ar, ag=K.warsongLandmarks.ag,
            ht=K.warsongLandmarks.ht, hr=K.warsongLandmarks.hr, hg=K.warsongLandmarks.hg,
            west={0.398,0.510}, east={0.640,0.520},
        },
        opposite = {a="h", h="a", at="ht", ht="at", ar="hr", hr="ar", ag="hg", hg="ag", west="east", east="west"},
        plans = {
            {"Split offense", "Leave two at home. Carrier, healer and two escorts push their flag. Midfield group clears the return lane.",
                {"a","at","m","ht","h"}, {"h","hr","west","at","a"},
                "Group split: two defend at home, four go for the flag (carrier, healer, two escorts), and four contest midfield.",
                "Teal crosses through the tunnels. Gold shows a return via the enemy ramp. Call the exit before leaving so midfield can meet the carrier. If the ramp is covered, use the tunnel or the graveyard side.",
                "If the carrier is cut off, regroup at midfield before crossing. If our flag is taken, keep a healer with our carrier and send the midfield group to intercept."},
            {"Group push", "Keep two at home. Push their flag room together, then send an advance escort to clear the return lane.",
                {"a","at","west","hr","h"}, {"a","at","m"},
                "Use this opening when the team can move together. Leave two at home and regroup outside the enemy base before entering.",
                "Follow the side of the field to the enemy ramp. The support group holds midfield. Have one player grab the flag while the others control defenders, then call a clear exit.",
                "If the first push stalls, retreat to midfield with the healers and re-enter together. When our flag leaves base, call the route so defenders can intercept."},
            {"Escort home", "Meet our carrier at midfield and escort them home. If our flag is out, split a return team off the escort.",
                {"h","hg","east","ar","a"}, {"m","ht","h"},
                "Teal shows a return by the graveyard side. If that lane is covered, call tunnel or ramp instead. The escort meets the carrier before the crossing.",
                "Keep one healer next to the carrier. Send a scout ahead and use the rest of the escort to slow pursuers before the carrier enters the flag room.",
                "If both flags are taken, keep the escort with our carrier. Gold shows a separate interception route through the enemy tunnel. Follow the actual enemy carrier call. Wait for our own flag to return before scoring."},
        },
    },
    [1461] = {
        nodes = {s="stables", f="farm", b="blacksmith", l="lumbermill", m="mine"},
        starts = {Alliance="ah", Horde="hh"},
        landmarks = {
            ah={0.293,0.156,"Trollbane Hall"}, hh={0.695,0.740,"Defiler's Den"},
            north={0.450,0.331}, south={0.485,0.557},
            westbank={0.378,0.451}, millroad={0.460,0.610}, eastroad={0.586,0.452}, farmroad={0.582,0.570},
        },
        opposite = {s="f", f="s", ah="hh", hh="ah", north="south", south="north", westbank="millroad", millroad="westbank"},
        plans = {
            {"Hold three", "Take our home base, Blacksmith and Lumber Mill. Leave defenders and rotate from Blacksmith on incoming calls.",
                {"ah","s","north","b"}, {"s","westbank","l"},
                "Leave one at the home base. Send the main group with most healers to Blacksmith and a smaller group with support to Lumber Mill.",
                "Once you hold three, leave a defender at each outer base and keep a mobile group close to Blacksmith. Defenders call the enemy count early so the right number rotates.",
                "If Lumber Mill is lost, protect the other two bases and regroup. Push Mine together if it is lightly defended, or retake Lumber Mill when their main group leaves."},
            {"Blacksmith first", "Group up for Blacksmith. Leave a home defender, then move a small group to Lumber Mill once Blacksmith is safe.",
                {"ah","s","north","b","south","millroad","l"}, nil,
                "Take the home base with one defender. Move the main group to Blacksmith together. Assign one player to channel while others stop enemy interrupts.",
                "Send a smaller group to Lumber Mill once Blacksmith is secure. Keep enough players at Blacksmith to hold it through the next enemy respawn.",
                "If the bridge is locked down, stop feeding into it. Hold your home base and put pressure on Mine or Lumber Mill to split the defense."},
            {"Rotate to Mine", "Hold our home base and Lumber Mill. If Blacksmith is stacked, regroup and rotate to Mine.",
                {"l","south","farmroad","eastroad","m"}, {"ah","s","westbank","l"},
                "Use this when the enemy commits most of its players to Blacksmith. Keep defenders at Home and Lumber Mill, then assemble a group for Mine.",
                "Follow the south road and east bank to Mine. Pass the Farm approach as a group. Have one player capture while the rest watch enemy reinforcements. Keep a defender at Mine after the base changes hands.",
                "If you lose another base during the rotation, stop the push and defend the two bases you can hold. Rebuild a mobile group before attempting a third."},
        },
    },
    [1459] = {
        nodes = {a="stonehearth", h="iceblood", b="stonebunker", t="icebloodtower", p="towerpoint", i="icewing", j="balinda", g="galvangar", d="drekthar", v="vanndar", fg="frostwolf", sg="stormpike", rh="reliefhut", as="aidstation", fw="westfrostwolf", fe="eastfrostwolf", db="southbunker", dn="northbunker"},
        starts = {Alliance="north", Horde="south"},
        landmarks = {
            north={0.470,0.160,"Dun Baldar"}, south={0.510,0.867,"Frostwolf Keep"},
            northroad={0.503,0.228}, southroad={0.519,0.803},
            field={0.506,0.502}, pass={0.509,0.616},
        },
        opposite = {a="h", h="a", b="t", t="b", p="i", i="p", j="g", g="j", d="v", v="d",
            fg="sg", sg="fg", rh="as", as="rh", fw="db", fe="dn", db="fw", dn="fe",
            north="south", south="north", northroad="southroad", southroad="northroad"},
        plans = {
            {"Tower pressure", "Secure the forward graveyard, assault both nearby enemy towers and hold them until they burn. Keep a defense group.",
                {"north","northroad","a","field","t","pass","p"}, {"t","h","fg"},
                "Send the main group through the Field of Strife to the first two enemy towers. Once the attack is established, send support to the forward graveyard to shorten reinforcement runs.",
                "Assign players to hold each assault until the tower actually burns. Use the countdown to decide where reinforcements are needed first. Report the enemy count at that tower.",
                "If a tower is recaptured, regroup at your forward graveyard and attack one tower together. Move toward the general after objectives are secured and tanks and healers are ready."},
            {"Advance to the general", "After the first towers, secure the forward graveyards, burn the two rear towers and regroup before engaging the general.",
                {"t","g","h","fg","fw","fe","rh","d"}, nil,
                "Leave defenders at contested towers. If the enemy captain is still alive and you can spare a group, take the captain with a tank and healer before moving the main force deeper.",
                "Secure the next graveyard, burn both rear towers and take the graveyard by the final base. Group up with tanks and healers before pulling the general inside the room.",
                "Never count an assault as a destroyed tower. Secure the objectives before committing to the general, and regroup if your tanks or healers fall behind."},
            {"Save our towers", "Fall back from the forward line. Recapture the most urgent home tower, then rotate to the next before it burns.",
                {"field","a","b","i"}, {"a","northroad","db","dn"},
                "Use this when home towers have been assaulted. Read the destruction timers and send the first wave to the tower with the shortest reachable timer.",
                "Clear the room and have a designated player reclaim the banner. Keep a defender in each saved tower and send the rest to the next contest.",
                "If you cannot reach a tower in time, hold the next one and protect the reinforcement graveyard. Keep a group near the general if the enemy pushes deeper."},
        },
    },
    [2524] = {
        nodes = {c="cove", t="tower", f="centerflag", r="ruins", a="camp"},
        starts = {Alliance="north", Horde="south"},
        landmarks = {
            north={0.508,0.294,"Alliance start"}, south={0.510,0.757,"Horde start"},
            northfork={0.509,0.442}, southfork={0.509,0.635},
            westnorth={0.395,0.463}, westsouth={0.397,0.587},
            eastnorth={0.598,0.469}, eastsouth={0.608,0.588},
        },
        opposite = {c="a", a="c", t="r", r="t", north="south", south="north",
            northfork="southfork", southfork="northfork", westnorth="westsouth", westsouth="westnorth",
            eastnorth="eastsouth", eastsouth="eastnorth"},
        plans = {
            {"Two bases and flag", "Take our two nearby bases. Leave a defender at each, then contest mid and escort the flag to a safe base.",
                {"north","northfork","t","northfork","f"}, {"north","c","northfork"},
                "Use the two nearest bases as your opening. Leave a defender at each while the main group goes to the center flag. Hold your own bridge approach so reinforcements can reach midfield.",
                "Protect the player picking up the flag and escort them to a confirmed friendly base. Return to either of our two bases through our side of the central crossing. Ask defenders which base is clear before committing.",
                "If one base is contested, choose the other delivery point. If both are under pressure, send reinforcements and keep the carrier with a healer until a delivery opens."},
            {"Push a third base", "With two bases held, pressure a third while a small screen watches mid. Return to the flag once the new base is secure.",
                {"t","eastnorth","eastsouth","r"}, {"c","northfork","f"},
                "Choose this when your two bases are stable. Keep a defender at each, send a small screen to midfield and move the main group across the eastern bridge.",
                "Capture the opposite base together. Call defenders as soon as the banner flips, then send spare players back to support the flag.",
                "If the bridge push stalls or a home base comes under attack, return to your two bases. Leave your midfield screen to report the enemy carrier's route."},
            {"West-side delivery", "Hold the western bridge bases. Keep the route open for our flag carrier and deliver to whichever western base is safe.",
                {"c","westnorth","westsouth","a"}, {"f","northfork","c"},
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
    local function place(id, landmark)
        local key = faction == "Horde" and map.opposite[id] or id
        local x, y, name, icon, landmarkSide
        if landmark then
            local location = map.landmarks[key]
            x, y, name, landmarkSide = unpack(location)
        else
            local point = K.Point(mapID, map.nodes[key])
            x, y = K.MarkerPosition(mapID, point)
            name = point.short or point.name
            icon = point.icon or (point.tower and "Tower.tga")
                or (point.graveyard and "Graveyard.tga")
        end
        layout[id] = {name, icon or "CenterFlag.tga", x * board.width, y * board.height, key, landmarkSide}
    end
    for id in pairs(map.nodes) do place(id, false) end
    for id in pairs(map.landmarks) do place(id, true) end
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
        local stageNumber = 0
        for i, id in ipairs(path) do
            if layout[id][1] and not stages[id] then
                stageNumber = stageNumber + 1
                stages[id] = prefix .. stageNumber
            end
            if i > 1 then
                local from, to = layout[path[i - 1]], layout[id]
                local dx, dy = to[3] - from[3], to[4] - from[4]
                local length = math.sqrt(dx * dx + dy * dy)
                if length > 2 then
                    dx, dy = dx / length, dy / length
                    local startInset = from[1] and math.min(10, length * 0.22) or 0
                    local inset = to[1] and math.min(12, length * 0.22) or 0
                    local wing = math.min(8, length * 0.18)
                    local shift = prefix == "B" and 6 or 0
                    local shiftX, shiftY = -dy * shift, dx * shift
                    local x, y = to[3] - dx * inset + shiftX, to[4] - dy * inset + shiftY
                    segment(from[3] + dx * startInset + shiftX, from[4] + dy * startInset + shiftY, x, y, color)
                    if to[1] then
                        segment(x, y, x - dx * wing + dy * wing / 2, y - dy * wing - dx * wing / 2, color)
                        segment(x, y, x - dx * wing - dy * wing / 2, y - dy * wing + dx * wing / 2, color)
                    end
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
            node.dot = node:CreateTexture(nil, "OVERLAY")
            node.dot:SetPoint("CENTER")
            node.dot:SetSize(5, 5)
            node.name = node:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            board.nodes[i] = node
        end
        node:ClearAllPoints()
        node:SetPoint("CENTER", board, "TOPLEFT", place[3], -place[4])
        local landmarkSide = place[6]
        node.icon:SetShown(not landmarkSide)
        node.dot:SetShown(landmarkSide ~= nil)
        if landmarkSide then
            local color = landmarkSide == "Alliance" and {0.55, 0.77, 1} or {1, 0.46, 0.42}
            node.dot:SetColorTexture(unpack(color))
        end
        node.icon:SetTexture(media .. place[2])
        local side = place[5] == map.starts.Alliance and "Alliance" or place[5] == map.starts.Horde and "Horde"
        local stage = stages[id]
        node.name:ClearAllPoints()
        if (mapID == 1459 and not side) or (landmarkSide and place[1] ~= "Tunnel") then
            local left = place[3] < board.width * 0.50
            node.name:SetPoint(left and "RIGHT" or "LEFT", node, left and "LEFT" or "RIGHT", left and -2 or 2, 0)
        else
            node.name:SetPoint("TOP", node, "BOTTOM", 0, -1)
        end
        local landmarkLabel = stage and (stage .. ". " .. place[1]) or place[1]
        node.name:SetText(side and (side .. " · " .. place[1]) or landmarkLabel or "")
        local tint = side or landmarkSide
        if tint == "Alliance" then
            node.name:SetTextColor(0.55, 0.77, 1)
        elseif tint == "Horde" then
            node.name:SetTextColor(1, 0.46, 0.42)
        else
            node.name:SetTextColor(1, 1, 1)
        end
        node:SetShown(tint ~= nil and tint ~= false or stage ~= nil)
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
    if not K.strategyEnabled then
        K.Print("Strategy is temporarily disabled.")
        return
    end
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
