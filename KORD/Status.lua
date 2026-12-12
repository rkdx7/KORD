local _,K = ...
-- Separate frame keeps target pulses independent of capture sweeps and pin dragging.
function K.CreateTargetEffect(parent)
    local f=CreateFrame("Frame",nil,parent)
    f:SetAllPoints(parent)
    f.rings={}
    for i=1,2 do
        local ring=f:CreateTexture(nil,"OVERLAY")
        ring:SetTexture("Interface\\Minimap\\UI-Minimap-Ping")
        ring:SetVertexColor(1,0.72,0.12)
        ring:SetPoint("CENTER")
        f.rings[i]=ring
    end
    f:Hide()
    return f
end
local function pulseTarget(f)
    if not K.db.animations or K.editPositions then f:Hide(); return end
    for i,ring in ipairs(f.rings) do
        local phase=(GetTime()/1.8+(i-1)*0.5)%1
        local diameter=f.diameter*(1.1+phase*0.8)
        ring:SetSize(diameter,diameter)
        ring:SetAlpha((1-phase)*0.8)
    end
end
function K.RefreshTargetEffect(f,mapID,pointID,size)
    local row=K.State().reports[mapID .. ":" .. pointID]
    local target=row and row.target
    if target and target.expires>GetTime() and K.db.animations and not K.editPositions then
        f.diameter=size
        f:Show(); f:SetScript("OnUpdate",pulseTarget); pulseTarget(f)
    else f:SetScript("OnUpdate",nil); f:Hide() end
end
-- A looping activity sweep, independent of estimated capture time.
local function animateCapture(frame)
    if not K.db or not K.db.animations then
        frame.sweep:Hide(); frame:SetScript("OnUpdate",nil)
        return
    end
    local size = frame.sweepSize
    local band = 0.26
    local phase = (GetTime() % 1.4) / 1.4
    local x = 1 - phase * (1 + band)
    local left, right = math.max(0,x), math.min(1,x+band)
    if right <= left then frame.sweep:Hide(); return end
    frame.sweep:ClearAllPoints()
    frame.sweep:SetPoint("TOPLEFT",frame,"TOPLEFT",left*size,0)
    frame.sweep:SetSize((right-left)*size,size)
    -- Sample the same slice of the emblem, including its transparent outline.
    frame.sweep:SetTexCoord(left,right,0,1)
    frame.sweep:SetAlpha(0.65 + 0.35*math.sin(phase*math.pi))
    frame.sweep:Show()
end
local function animateFlag(frame)
    animateCapture(frame)
    if not K.db.animations then
        frame.flagHalo:SetSize(frame.sweepSize*frame.flagGlowScale,frame.sweepSize*frame.flagGlowScale)
        frame.flagHalo:SetAlpha(frame.flagGlowAlpha)
        return
    end
    local wave = (1+math.sin(GetTime()*math.pi*2/1.15))/2
    local diameter = frame.sweepSize*(frame.flagGlowScale+wave*0.25)
    frame.flagHalo:SetSize(diameter,diameter)
    frame.flagHalo:SetAlpha(frame.flagGlowAlpha*(0.78+0.22*wave))
end

function K.CreateEmblem(parent,size)
    local f=CreateFrame("Frame",nil,parent)
    f:SetSize(size,size)
    f.gray=f:CreateTexture(nil,"ARTWORK")
    f.gray:SetAllPoints(f)
    f.color=f:CreateTexture(nil,"OVERLAY")
    f.color:SetPoint("TOPLEFT",f,"TOPLEFT")
    f.sweep=f:CreateTexture(nil,"OVERLAY",nil,2)
    f.sweep:Hide()
    f.flagHalo = false
    return f
end
function K.PaintEmblem(frame,track,size,point)
    if not track and point and point.tower then track={faction=point.tower} end
    local flagFaction = point and point.flagFaction
    local flagState = flagFaction and K.DisplayMap()==1460 and K.WarsongFlagStatus(flagFaction)
    local flagLit = flagState=="Taken" or flagState=="Scored"
    local faction=flagFaction or (track and track.faction)
    local contested = not flagFaction and faction and track.contested or false
    local texture = faction and ("Interface\\Icons\\PVPCurrency-Honor-" .. faction) or "Interface\\AddOns\\KORD\\Media\\Icon.tga"
    local red, green, blue = 1, 1, 1
    if point and (point.icon or point.tower or point.graveyard or point.mine) then
        local icon = point.icon or (point.tower and "Tower.tga") or (point.mine and "Mine.tga") or "Graveyard.tga"
        texture = "Interface\\AddOns\\KORD\\Media\\" .. icon
        if faction == "Alliance" then red, green, blue = 0.4, 0.68, 1
        elseif faction == "Horde" then red, green, blue = 1, 0.43, 0.43 end
    end
    if flagFaction then
        texture="Interface\\AddOns\\KORD\\Media\\CenterFlag.tga"
        if flagFaction == "Alliance" then red, green, blue = 0.45, 0.72, 1
        else red, green, blue = 1, 0.45, 0.43 end
    end
    if point and point.flagMarker then texture="Interface\\AddOns\\KORD\\Media\\CenterFlag.tga"; faction=nil end
    if point and point.boss then texture="Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"; faction=nil end
    frame:SetSize(size,size)
    frame.gray:SetBlendMode(flagLit and "ADD" or "BLEND")
    frame.gray:SetTexture(texture)
    frame.gray:SetDesaturated(flagFaction ~= nil or contested)
    if contested then frame.gray:SetVertexColor(1,1,1,1)
    else frame.gray:SetVertexColor(red,green,blue,1) end
    frame.color:SetTexture(texture)
    frame.color:SetVertexColor(red,green,blue,1)
    frame.color:SetSize(size/2,size)
    frame.color:SetTexCoord(0,0.5,0,1)
    if contested then frame.color:Show() else frame.color:Hide() end
    if flagFaction then
        if not frame.flagHalo then
            frame.flagHalo = frame:CreateTexture(nil,"BACKGROUND")
            frame.flagHalo:SetTexture("Interface\\AddOns\\KORD\\Media\\FlagGlow.tga")
            frame.flagHalo:SetBlendMode("ADD")
            frame.flagHalo:SetPoint("CENTER")
        end
        frame.flagHalo:SetVertexColor(red,green,blue)
        frame.flagGlowScale = flagLit and 1.65 or 1.12
        frame.flagGlowAlpha = flagLit and 1 or 0.20
        frame.flagHalo:SetSize(size*frame.flagGlowScale,size*frame.flagGlowScale)
        frame.flagHalo:SetAlpha(frame.flagGlowAlpha)
        frame.flagHalo:Show()
    elseif frame.flagHalo then
        frame.flagHalo:Hide()
    end
    if (contested or flagState=="Taken" or flagState=="Dropped" or flagState=="Scored") and K.db and K.db.animations then
        frame.sweepSize=size
        frame.sweep:SetTexture(texture)
        frame.sweep:SetDesaturated(flagFaction ~= nil)
        if faction=="Horde" then frame.sweep:SetVertexColor(1,0.46,0.4)
        else frame.sweep:SetVertexColor(0.48,0.73,1) end
        local animation = flagFaction and animateFlag or animateCapture
        frame:SetScript("OnUpdate",animation)
        animation(frame)
    else
        frame:SetScript("OnUpdate",nil); frame.sweep:Hide()
    end
end
function K.CreateDestroyedMark(parent, anchor)
    local mark = CreateFrame("Frame",nil,parent)
    mark:SetFrameLevel(parent:GetFrameLevel()+5)
    mark:SetPoint("CENTER",anchor,"CENTER")
    local cross = mark:CreateTexture(nil,"OVERLAY")
    cross:SetAllPoints()
    cross:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
    mark:Hide()
    return mark
end

function K.BaseStatus(mapID,pointID)
    if mapID ~= K.DisplayMap() then return "Status unavailable" end
    local point = K.Point(mapID,pointID)
    if point and point.flagFaction then return K.WarsongFlagStatus(point.flagFaction) or "Flag status unavailable" end
    local track=K.captureTracks[pointID]
    if not track then return K.maps[mapID].flags and "Flag objective" or "Status unavailable" end
    if track.destroyed then return "Destroyed" end
    if not track.faction then return "Neutral / uncontrolled" end
    local playerFaction=K.demo and "Alliance" or ((GetPlayerFactionGroup and GetPlayerFactionGroup("player")) or (UnitFactionGroup and UnitFactionGroup("player")))
    local relation=track.faction==playerFaction and "ours" or "enemy"
    return track.faction .. (track.contested and " capturing" or " controlled") .. " (" .. relation .. ")"
end
function K.MarkerPosition(mapID,point)
    local saved=K.db.positions[mapID] and K.db.positions[mapID][point.id]
    if type(saved)=="table" and type(saved.x)=="number" and type(saved.y)=="number" and saved.x>=0 and saved.x<=1 and saved.y>=0 and saved.y<=1 then return saved.x,saved.y end
    if K.demo and mapID==1459 and not point.liveX and point.previewX then
        return point.previewX,point.previewY
    end
    -- Keep user-calibrated AB defaults until explicitly edited.
    return point.x or point.liveX or point.fallbackX,point.y or point.liveY or point.fallbackY
end
local signalBadges = {
    {"target", "T", "Target", "ffffcc66"},
    {"avoid", "X", "Do not attack", "ffff7777"},
    {"rally", "R", "Regroup", "ff88eedd"},
    {"help", "H", "Help needed", "ff88eedd", true},
    {"defend", "D", "Defenders needed", "ff88bbff", true},
    {"enemies", "E", "Enemies reported", "ffff8888", true},
    {"incoming", "I", "Incoming", "ffff8888"},
    {"attack", "!", "Under attack", "ffff8888"},
    {"flag", "F", "Flag carrier spotted", "ffffcc66"},
    {"tank", "T+", "Need tank", "ff88eedd"},
    {"heal", "H+", "Need healer", "ff88eedd"},
}

for i, spec in ipairs(K.tacticalSignals) do
    table.insert(signalBadges, i, {spec[1], spec[3], spec[2], spec[4]})
end

function K.RefreshMinimapBases()
    if not K.db then return end
    K.BuildHUD()
    local mapID=K.DisplayMap()
    local data=K.maps[mapID]
    if not K.baseTray then
        local f=CreateFrame("Frame","KORDBaseOverview",K.hud.content,"BackdropTemplate")
        K.baseTray=f
        f:SetPoint("TOPLEFT",0,0); f:SetWidth(270)
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
        f:SetBackdropColor(0.025,0.04,0.055,0.90)
        local title=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        title:SetPoint("TOPLEFT",8,-7); title:SetText("BASES / Click to coordinate")
        f.factions={}
        for i,heading in ipairs({{"Alliance",57,0.48,0.72,1},{"Neutral",135,0.75,0.75,0.75},{"Horde",213,1,0.49,0.49}}) do
            local caption=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            caption:SetPoint("TOPLEFT",heading[2]-32,-25); caption:SetWidth(64)
            caption:SetText(heading[1]); caption:SetTextColor(heading[3],heading[4],heading[5])
            f.factions[i]=caption
        end
        f.buttons={}
    end
    local f=K.baseTray
    if not data then f:Hide(); return end
    local now = GetTime()
    local reports = K.State().reports
    local split = mapID == 1459
    local showCaptureTimers = split or mapID == 1461 or mapID == 2524
    local flagRespawn
    if mapID == 2524 then
        local _, _, countdown = K.DarkspearFlagStatus()
        flagRespawn = countdown
    end
    local groups = {Alliance=0,Horde=0,Neutral=0}
    for _,caption in ipairs(f.factions) do
        if split then caption:Show() else caption:Hide() end
    end
    for i = #data.points+1, #f.buttons do f.buttons[i]:Hide() end
    for i,point in ipairs(data.points) do
        local b=f.buttons[i]
        if not b then
            b=CreateFrame("Button",nil,f); b:SetSize(50,64)
            b.emblem=K.CreateEmblem(b,26); b.emblem:SetPoint("TOP",0,-13)
            b.targetEffect=K.CreateTargetEffect(b.emblem)
            b.destroyed=K.CreateDestroyedMark(b,b.emblem)
            b.title=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            b.title:SetPoint("BOTTOM",0,0); b.title:SetWidth(50)
            b.signal=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            b.signal:SetPoint("BOTTOM",b.emblem,"TOP",0,1)
            b:SetScript("OnClick",function(self) K.OpenAction(self) end)
            b:SetScript("OnEnter",function(self)
                GameTooltip:SetOwner(self,"ANCHOR_LEFT")
                GameTooltip:AddLine(self.point.name)
                GameTooltip:AddLine(K.BaseStatus(self.mapID,self.point.id),1,1,1)
                local row = K.State().reports[self.mapID .. ":" .. self.point.id]
                for _, spec in ipairs(signalBadges) do
                    local report = row and row[spec[1]]
                    if report and report.expires > GetTime() then
                        local detail = spec[5] and (spec[3] .. ": " .. report.count) or spec[3]
                        if spec[1]=="enemies" and report.count==0 then detail="Reported clear" end
                        GameTooltip:AddLine(detail)
                    end
                end
                GameTooltip:AddLine("Click to coordinate this objective.",0.3,0.85,0.77)
                K.AddObjectiveHistory(self.mapID, self.point.id)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave",function() GameTooltip:Hide() end)
            f.buttons[i]=b
        end
        b.mapID,b.point=mapID,point
        b:ClearAllPoints()
        if split then
            -- Grid positions follow starting allegiance. Only the emblem follows ownership.
            local group = point.tower or point.homeFaction or "Neutral"
            local slot = groups[group]
            groups[group] = slot+1
            local columns = group == "Neutral" and 1 or 2
            local left = group == "Alliance" and 4 or (group == "Horde" and 163 or 110)
            b:SetPoint("TOPLEFT",left+(slot%columns)*53,-42-math.floor(slot/columns)*68)
        elseif mapID == 1460 then
            local rowWidth = 50 + (#data.points-1)*53
            b:SetPoint("TOPLEFT",(f:GetWidth()-rowWidth)/2+(i-1)*53,-25)
        else
            b:SetPoint("TOPLEFT",4+((i-1)%5)*53,-25-math.floor((i-1)/5)*68)
        end
        b.title:SetText(point.hudLabel or point.short or point.name)
        local row = reports[mapID .. ":" .. point.id]
        local badges = {}
        for _, spec in ipairs(signalBadges) do
            local report = row and row[spec[1]]
            if report and report.expires > now then
                local caption = spec[2] .. (spec[5] and tostring(report.count) or "")
                local color = report.count==0 and spec[1]=="enemies" and "ff77ee99" or spec[4]
                badges[#badges+1] = "|c" .. color .. caption .. "|r"
            end
        end
        local flagState = point.flagFaction and K.WarsongFlagStatus(point.flagFaction)
        if flagState and flagState ~= "At base" then table.insert(badges,1,flagState) end
        local remaining = #badges-2
        if remaining>0 then badges = {badges[1],badges[2],"+" .. remaining} end
        local track = K.captureTracks[point.id]
        local destroyed = split and point.tower and track and track.destroyed
        if destroyed then b.destroyed:SetSize(22,22); b.destroyed:Show()
        else b.destroyed:Hide() end
        local timer = showCaptureTimers and track and track.contested and K.CaptureLabel(point.id,true)
        if timer then
            if not timer:match("^~?%d+:%d%d$") then timer="--:--" end
            local color = track.faction == "Horde" and "ffff8888" or "ff88bbff"
            badges = {"|c" .. color .. timer .. "|r",badges[1]}
        elseif point.flagMarker and flagRespawn then
            badges = {"|cffffcc66" .. flagRespawn .. "|r", badges[1]}
        end
        b.signal:SetText(table.concat(badges," "))
        K.PaintEmblem(b.emblem,track,26,point)
        K.RefreshTargetEffect(b.targetEffect,mapID,point.id,26)
        b:Show()
    end
    f.layoutHeight=30+math.ceil(#data.points/5)*68
    if split then
        local rows = math.max(math.ceil(groups.Alliance/2), math.ceil(groups.Horde/2), groups.Neutral)
        f.layoutHeight=47+rows*68
    end
    f:SetHeight(f.layoutHeight); f:Show()
end
