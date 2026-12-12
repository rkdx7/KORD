local _,K = ...
local verbs = {move={"Please move to", "Move to"}, attack={"Please attack", "Push"}, defend={"Please defend", "Defend"}}
function K.GetOrderRecipients()
    local recipients, seen = {}, {}
    local function add(unit)
        local ok, recipient = pcall(function()
            local name,realm=UnitFullName(unit)
            if not name then return end
            realm=realm or ((GetNormalizedRealmName and GetNormalizedRealmName()) or GetRealmName())
            local full=name .. "-" .. realm:gsub("%s", "")
            local identity=K.Identity(full)
            if not identity or identity==K.Self() then return end
            return {identity=identity,name=full,unit=unit}
        end)
        if ok and recipient and not seen[recipient.identity] then
            seen[recipient.identity]=true; recipients[#recipients+1]=recipient
        end
    end
    for i=1,GetNumGroupMembers() do add((IsInRaid() and "raid" or "party") .. i) end
    if K.demo and #recipients==0 then
        recipients[1]={identity="trainingplayer-simulation",name="TrainingPlayer (simulation)",demo=true}
    end
    table.sort(recipients,function(a,b) return a.name<b.name end)
    return recipients
end
K.buffClasses = {"PRIEST", "MAGE", "DRUID", "PALADIN"}

-- Rank variants share the localized spell name. Include the group version where available.
local fortitude = { label = "Fortitude", name = "Power Word: Fortitude", spells = {1243, 21562} }
local spirit = { label = "Spirit", name = "Divine Spirit", spells = {14752, 27681} }
local intellect = { label = "Intellect", name = "Arcane Intellect", spells = {1459, 23028} }
local mark = { label = "Mark of the Wild", name = "Mark of the Wild", spells = {1126, 21849} }
local kings = { label = "Kings", name = "Blessing of Kings", spells = {20217, 25898} }
local might = { label = "Might", name = "Blessing of Might", spells = {19740, 25782} }
local wisdom = { label = "Wisdom", name = "Blessing of Wisdom", spells = {19742, 25894} }

local function public(value)
    return not issecretvalue or not issecretvalue(value)
end

-- Forever displays the three talent trees as groups of the active loadout's trait tree.
local profilesByTree = {
    DRUID = {"caster", "physical", "caster"},
    PALADIN = {"caster", "tank", "physical"},
    SHAMAN = {"caster", "physical", "caster"},
    WARRIOR = {"physical", "physical", "tank"},
}
local defaultProfiles = {
    MAGE = "caster", PRIEST = "caster", WARLOCK = "caster", SHAMAN = "caster",
    ROGUE = "physical", WARRIOR = "physical", HUNTER = "hunter",
}

local function dominantTalentTree()
    local specialization, traits = C_SpecializationInfo, C_Traits
    if not specialization or not traits then return end
    local configID = specialization.GetCombatConfigIDForSpecGroup(specialization.GetActiveSpecGroup())
    if not configID then return end
    local config = traits.GetConfigInfo(configID)
    local treeID = config and config.treeIDs[1]
    if not treeID then return end
    local groups = traits.GetGroupDisplayInfoByTreeID(treeID)
    if not groups or #groups < 3 then return end
    local treeByGroup, groupIDs = {}, {}
    for tree = 1, 3 do
        local groupID = groups[tree].groupID
        treeByGroup[groupID], groupIDs[tree] = tree, groupID
    end
    local groupCurrencies = traits.GetGroupCurrencyInfo(configID, groupIDs)
    if not groupCurrencies then return end
    local bestTree, bestPoints = nil, 0
    for _, group in ipairs(groupCurrencies) do
        local tree = treeByGroup[group.traitNodeGroupID]
        local currency = group.currencyInfos[1]
        local points = currency and currency.spent
        if tree and public(points) and type(points) == "number" and points > 0 then
            if points > bestPoints then
                bestTree, bestPoints = tree, points
            elseif points == bestPoints then
                bestTree = nil
            end
        end
    end
    return bestTree
end

local function usefulBuffs()
    local _, class = UnitClass("player")
    if not public(class) then class = nil end
    local profile = defaultProfiles[class]
    local profiles = profilesByTree[class]
    if profiles then
        local ok, tree = pcall(dominantTalentTree)
        if ok and tree then profile = profiles[tree] end
    end
    local caster = profile == "caster"
    local blessing = kings
    if profile == "physical" then blessing = might
    elseif caster then blessing = wisdom end
    return {
        PRIEST = caster and {fortitude, spirit} or {fortitude},
        MAGE = (caster or profile == "hunter") and {intellect} or nil,
        DRUID = {mark},
        PALADIN = {blessing},
    }
end

local function readHelpfulAuras(unit)
    local getAura = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not getAura then return end
    local buffs = {}
    local index = 1
    while true do
        local aura = getAura(unit, index, "HELPFUL")
        if not public(aura) then return end
        if not aura then break end
        local name = aura.name
        if not public(name) or type(name) ~= "string" then return end
        buffs[name] = true
        index = index + 1
    end

    return buffs
end

local function missingBuffs()
    local getName = C_Spell and C_Spell.GetSpellName
    local buffs = readHelpfulAuras("player")
    if not getName or not buffs then return end
    local missing = {}
    local knownBuffs = false
    for class, useful in pairs(usefulBuffs()) do
        local labels, names = {}, {}
        for _, buff in ipairs(useful) do
            local hasBuff, known = false, false
            for _, spellID in ipairs(buff.spells) do
                local name = getName(spellID)
                if public(name) and type(name) == "string" and name ~= "" then
                    known = true
                    if buffs[name] then hasBuff = true; break end
                end
            end
            knownBuffs = knownBuffs or known
            if known and not hasBuff then
                labels[#labels + 1], names[#names + 1] = buff.label, buff.name
            end
        end
        if #names > 0 then
            missing[class] = { label = table.concat(labels, " + "), name = table.concat(names, " and ") }
        end
    end
    if not knownBuffs then return end
    return missing
end

-- UnitDistanceSquared uses yards.
local buffRangeSquared = (10 / 0.9144)^2
local function nearbyBuffDistance(unit)
    if UnitIsConnected and not UnitIsConnected(unit) then return end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit) then return end
    local distance, checked = UnitDistanceSquared(unit)
    if not public(checked) or not public(distance) or not checked or type(distance) ~= "number" then return end
    if distance >= 0 and distance <= buffRangeSquared then return distance end
end

function K.NearbyBuffRecipients()
    if not UnitClass then return {} end
    local ok, missing = pcall(missingBuffs)
    if not ok or not missing then return {} end
    if not next(missing) then return {}, false end
    if not UnitDistanceSquared then return {}, true end
    local nearby = {}
    for _, recipient in ipairs(K.GetOrderRecipients()) do
        local measured, class, distance = pcall(function(unit)
            local range = nearbyBuffDistance(unit)
            if not range then return end
            local _, token = UnitClass(unit)
            if public(token) and type(token) == "string" then return token, range end
        end, recipient.unit)
        if measured and missing[class] and (not nearby[class] or distance < nearby[class].distance) then
            recipient.distance = distance
            recipient.buff = missing[class]
            nearby[class] = recipient
        end
    end
    return nearby, true
end

-- One icon per effect, with the group version first where the class learns both.
local respawnBuffsByClass = {
    PRIEST = {
        {{id = fortitude.spells[2], label = "Prayer of Fortitude"}, {id = fortitude.spells[1], label = "Power Word: Fortitude", friendlyTarget = true}},
        {{id = spirit.spells[2], label = "Prayer of Spirit"}, {id = spirit.spells[1], label = "Divine Spirit", friendlyTarget = true}},
        {{id = 27683, label = "Prayer of Shadow Protection"}, {id = 976, label = "Shadow Protection", friendlyTarget = true}},
        {{id = 6346, label = "Fear Ward", friendlyTarget = true}},
    },
    MAGE = {
        {{id = intellect.spells[2], label = "Arcane Brilliance"}, {id = intellect.spells[1], label = "Arcane Intellect", friendlyTarget = true}},
        {{id = 604, label = "Dampen Magic", friendlyTarget = true, detail = "Reduces magic damage taken and healing received."}},
        {{id = 1008, label = "Amplify Magic", friendlyTarget = true, detail = "Increases magic damage taken and healing received."}},
    },
    DRUID = {
        {{id = mark.spells[2], label = "Gift of the Wild"}, {id = mark.spells[1], label = "Mark of the Wild", friendlyTarget = true}},
        {{id = 467, label = "Thorns", friendlyTarget = true}},
    },
    PALADIN = {
        {{id = kings.spells[2], label = "Greater Blessing of Kings", classTarget = true}, {id = kings.spells[1], label = "Blessing of Kings", friendlyTarget = true}},
        {{id = might.spells[2], label = "Greater Blessing of Might", classTarget = true}, {id = might.spells[1], label = "Blessing of Might", friendlyTarget = true}},
        {{id = wisdom.spells[2], label = "Greater Blessing of Wisdom", classTarget = true}, {id = wisdom.spells[1], label = "Blessing of Wisdom", friendlyTarget = true}},
    },
    SHAMAN = {
        {{id = 8512, label = "Windfury Totem"}},
        {{id = 8075, label = "Strength of Earth Totem"}},
        {{id = 8835, label = "Grace of Air Totem"}},
        {{id = 5675, label = "Mana Spring Totem"}},
    },
    WARRIOR = {{{id = 6673, label = "Battle Shout"}}},
}

local function learnedRespawnBuff(buff)
    local book = C_SpellBook
    local name = C_Spell.GetSpellName(buff.id)
    if not public(name) or type(name) ~= "string" or name == "" or name:find("[%c;]") then return end
    local isKnown = book.IsSpellKnownOrInSpellBook or book.IsSpellKnown
    local known = isKnown and isKnown(buff.id)
    local slot, bank
    if not public(known) or known ~= true then
        if book.FindSpellBookSlotForSpell then slot, bank = book.FindSpellBookSlotForSpell(name, false, false, false, false) end
        if not public(slot) or type(slot) ~= "number" or slot < 1 then return end
    end
    local icon = C_Spell.GetSpellTexture(buff.id)
    if not icon and slot and public(bank) and bank and book.GetSpellBookItemTexture then
        icon = book.GetSpellBookItemTexture(slot, bank)
    end
    if public(icon) and (type(icon) == "number" or type(icon) == "string") then
        return {id = buff.id, name = name, label = buff.label, icon = icon,
            friendlyTarget = buff.friendlyTarget, classTarget = buff.classTarget, detail = buff.detail}
    end
end

function K.RespawnBuffSpells()
    if not UnitClass or not C_SpellBook or not C_Spell or not C_Spell.GetSpellName or not C_Spell.GetSpellTexture then
        return {}
    end
    local _, class = UnitClass("player")
    local available = {}
    for _, variants in ipairs(public(class) and respawnBuffsByClass[class] or {}) do
        for _, buff in ipairs(variants) do
            local ok, spell = pcall(learnedRespawnBuff, buff)
            if ok and spell then
                available[#available + 1] = spell
                break
            end
        end
    end
    return available
end

function K.OrderMessage(mapID,pointID,verb,withIntel)
    local point=K.Point(mapID,pointID)
    if not point or not verbs[verb] then return nil end
    local parts={K.CalloutText(unpack(verbs[verb])) .. " " .. point.name .. "."}
    if withIntel then
        local now=GetTime()
        local row=K.State().reports[mapID .. ":" .. pointID]
        if row and row.attack and row.attack.expires>now then parts[#parts+1]="Under attack." end
        if row and row.enemies and row.enemies.expires>now then
            local n=row.enemies.count
            parts[#parts+1]=n==0 and K.CalloutText("Reported clear.", "Clear reported.")
                or (n .. K.CalloutText(" enemies reported.", " seen."))
        end
        if mapID==K.DisplayMap() then
            local track=K.captureTracks[pointID]
            if track and track.faction then
                if track.contested then
                    local seconds=track.deadline and math.ceil(track.deadline-now)
                    if seconds and seconds>0 then
                        parts[#parts+1]=track.faction .. K.CalloutText(" capturing in ", " caps in ") .. (track.estimated and "~" or "") .. seconds .. "s."
                    else
                        parts[#parts+1]=track.faction .. K.CalloutText(" capture in progress; time unknown.", " capping, no ETA.")
                    end
                else parts[#parts+1]=track.faction .. K.CalloutText(" controls this base.", " holds it.") end
            end
        end
    end
    return K.FormatMessage(table.concat(parts," "))
end
function K.SendOrder(identity,mapID,pointID,verb,withIntel,useWhisperMacro)
    if not K.BGEnabled(mapID, "enabled") then return false end
    if not K.demo and K.CurrentMap()~=mapID then K.Print("Private orders require the current battleground."); return false end
    if not K.demo and K.ChatBlockedInCombat("WHISPER") then return false end
    local recipient
    for _,candidate in ipairs(K.GetOrderRecipients()) do
        if candidate.identity==identity then recipient=candidate; break end
    end
    if not recipient then K.Print("This player is no longer in your group."); return false end
    if not K.demo and UnitIsConnected and not UnitIsConnected(recipient.unit) then
        K.Print("This player is offline."); return false
    end
    local message=K.OrderMessage(mapID,pointID,verb,withIntel)
    if not message or #message>255 then K.Print("Select a valid objective and action."); return false end
    if K.demo then
        K.Print("[SIMULATION whisper to " .. recipient.name .. "] " .. message)
        return true
    end
    -- Explicit click only. No addon packets, broadcast, queue or automatic retry.
    if useWhisperMacro then
        return true, (SLASH_WHISPER1 or "/w") .. " " .. recipient.name .. " " .. message
    end
    if not K.SubmitChat(message,"WHISPER",recipient.name) then
        K.Print("Whisper could not be sent. Check /kord status.")
        return false
    end
    K.Print("Whisper submitted to " .. recipient.name .. ".")
    return true
end
local function pane(parent,x,y,width,height)
    local scroll=CreateFrame("ScrollFrame",nil,parent,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",x,y); scroll:SetSize(width,height)
    local content=CreateFrame("Frame",nil,scroll)
    content:SetSize(width-4,1); scroll:SetScrollChild(content)
    return content
end
function K.RefreshOrderPreview()
    local f=K.orders
    if not f or not f:IsShown() then return end
    local recipient=f.selectedName or "Choose a player"
    f.recipientLabel:SetText("To: " .. recipient)
    local point=f.pointID and K.Point(f.mapID,f.pointID)
    f.selectionLabel:SetText((point and point.name or "Choose an objective") .. " / " .. (f.verb or "defend"))
    f.preview:SetText(K.OrderMessage(f.mapID,f.pointID,f.verb,f.withIntel) or "Choose a player and an objective. Nothing is sent until you click Send whisper.")
    f.intel.caption:SetText("Include current intel: " .. (f.withIntel and "ON" or "OFF"))
    if f.selectedIdentity and point then f.send:Enable() else f.send:Disable() end
    for _,b in ipairs(f.peopleButtons) do
        if b.recipient.identity==f.selectedIdentity then b:SetBackdropBorderColor(0.9,0.75,0.35,1)
        else b:SetBackdropBorderColor(0.2,0.45,0.42,0.65) end
    end
    for _,b in ipairs(f.placeButtons) do
        if b.pointID==f.pointID then b:SetBackdropBorderColor(0.9,0.75,0.35,1)
        else b:SetBackdropBorderColor(0.2,0.45,0.42,0.65) end
    end
end
function K.OpenOrders(preselected, candidates)
    local mapID=K.DisplayMap()
    if not mapID then K.Print("Enter a battleground or start /kord test."); return end
    if not K.orders then
        local f=K.MakeWindow("KORDOrders","KORD / Private orders",470,580)
        K.orders=f
        f.verb="defend"; f.withIntel=true
        f.recipientLabel=K.MakeLabel(f,"",18,-55)
        f.recipientLabel:SetWidth(430)
        K.MakeLabel(f,"PLAYER",18,-86,"GameFontHighlightSmall")
        K.MakeLabel(f,"OBJECTIVE",242,-86,"GameFontHighlightSmall")
        f.people=pane(f,18,-106,190,190)
        f.places=pane(f,242,-106,190,190)
        f.peopleButtons={}; f.placeButtons={}
        for i,verb in ipairs({"move","attack","defend"}) do
            K.MakeButton(f,({move="Move to",attack="Attack",defend="Defend"})[verb],18+(i-1)*146,-314,138,function()
                f.verb=verb; K.RefreshOrderPreview()
            end)
        end
        f.selectionLabel=K.MakeLabel(f,"",18,-355,"GameFontHighlightSmall")
        f.selectionLabel:SetWidth(432)
        f.intel=K.MakeButton(f,"",18,-378,432,function() f.withIntel=not f.withIntel; K.RefreshOrderPreview() end)
        f.preview=K.MakeLabel(f,"",18,-422,"GameFontHighlightSmall")
        f.preview:SetWidth(432)
        f.send = K.MakeChatButton(f, "Send whisper", 18, -516, 210, "WHISPER", function()
            return K.SendOrder(f.selectedIdentity, f.mapID, f.pointID, f.verb, f.withIntel, true)
        end, function() f:Hide() end)
        K.MakeButton(f,"Cancel",240,-516,210,function() f:Hide() end)
        K.MakeLabel(f,"Private message / English",18,-555,"GameFontHighlightSmall")
    end
    local f=K.orders
    f.mapID=mapID; f.pointID=false; f.selectedIdentity=false; f.selectedName=false
    for _,b in ipairs(f.peopleButtons) do b:Hide() end
    for _,b in ipairs(f.placeButtons) do b:Hide() end
    local recipients=candidates or K.GetOrderRecipients()
    for i,recipient in ipairs(recipients) do
        local b=f.peopleButtons[i]
        if not b then
            b=K.MakeButton(f.people,"",0,-(i-1)*34,180,function(self)
                f.selectedIdentity=self.recipient.identity; f.selectedName=self.recipient.name; K.RefreshOrderPreview()
            end)
            f.peopleButtons[i]=b
        end
        b.recipient=recipient; b.caption:SetText(recipient.name); b.caption:SetWidth(170); b:Show()
        if recipient.identity==preselected then f.selectedIdentity=recipient.identity; f.selectedName=recipient.name end
    end
    f.people:SetHeight(math.max(1,#recipients*34))
    for i,point in ipairs(K.maps[mapID].points) do
        local b=f.placeButtons[i]
        if not b then
            b=K.MakeButton(f.places,"",0,-(i-1)*34,180,function(self) f.pointID=self.pointID; K.RefreshOrderPreview() end)
            f.placeButtons[i]=b
        end
        b.pointID=point.id; b.caption:SetText(point.name); b.caption:SetWidth(170); b:Show()
    end
    f.places:SetHeight(#K.maps[mapID].points*34)
    f:Show(); K.RefreshOrderPreview()
    if #recipients==0 then f.recipientLabel:SetText("No eligible teammates in your group.") end
end
function K.HandlePlayerMapClick(button)
    if button~="LeftButton" or K.editPositions then return false end
    local map=WorldMapFrame
    local mapID=K.DisplayMap()
    if not mapID or not map or not map.GetMapID or map:GetMapID()~=mapID or not map.EnumeratePinsByTemplate then return false end
    local byUnit={}
    for _,recipient in ipairs(K.GetOrderRecipients()) do if recipient.unit then byUnit[recipient.unit]=recipient end end
    local hovered,seen={},{}
    local ok=pcall(function()
        for pin in map:EnumeratePinsByTemplate("GroupMembersPinTemplate") do
            if pin:IsShown() then
                local units={}
                if pin.GetMouseOverUnits then
                    local results={pcall(pin.GetMouseOverUnits,pin)}
                    if results[1] then for i=2,#results do units[results[i]]=true end end
                elseif pin.GetCurrentMouseOverUnits then
                    local valid,result=pcall(pin.GetCurrentMouseOverUnits,pin)
                    if valid and type(result)=="table" then units=result end
                end
                for unit in pairs(units) do
                    local recipient=byUnit[unit]
                    if recipient and not seen[recipient.identity] then
                        seen[recipient.identity]=true; hovered[#hovered+1]=recipient
                    end
                end
            end
        end
    end)
    if not ok or #hovered==0 then return false end
    table.sort(hovered,function(a,b) return a.name<b.name end)
    K.OpenOrders(#hovered==1 and hovered[1].identity or nil,hovered)
    return true
end
function K.InstallPlayerMapMenu()
    local map=WorldMapFrame
    if not map or not map.AddCanvasClickHandler or K.orderMap==map then return end
    map:AddCanvasClickHandler(function(_,button) return K.HandlePlayerMapClick(button) end)
    K.orderMap=map
end
