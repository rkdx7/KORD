local _,K=...
local badges={}
local ranks={}
local function badge(parent,side,value)
    if not parent then return end
    local text=badges[parent]
    if not value then if text then text:Hide() end; return end
    if not text then
        text=parent:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        if side then text:SetPoint("LEFT",parent,"RIGHT",3,0)
        else text:SetPoint("BOTTOM",parent,"BOTTOM",0,2) end
        badges[parent]=text
    end
    text:SetText(value); text:Show()
end
local function rank(unit)
    if not unit then return end
    local name,realm=UnitFullName(unit)
    if name then return ranks[K.Identity(realm and realm~="" and name.."-"..realm or name)] end
end
local function draw()
    for _,text in pairs(badges) do text:Hide() end
    if not K.db or not K.db.showRanks or not K.CurrentMap() then return end
    for _,item in ipairs({{PlayerFrame,"player"},{TargetFrame,"target"},{FocusFrame,"focus"}}) do
        local f=item[1]
        if f then
            local portrait=f.portrait or _G[f:GetName().."Portrait"]
            if portrait then badge(portrait:GetParent(),false,rank(item[2]))
                local t=badges[portrait:GetParent()]
                if t then t:ClearAllPoints(); t:SetPoint("BOTTOM",portrait,"BOTTOM",0,2) end
            end
        end
    end
    for _,plate in ipairs(C_NamePlate and C_NamePlate.GetNamePlates() or {}) do
        badge(plate.UnitFrame or plate,true,rank(plate.namePlateUnitToken))
    end
end
function K.RefreshRanks()
    ranks={}
    if K.db and K.db.showRanks and K.CurrentMap() and GetNumBattlefieldScores then
        local list={}
        for i=1,GetNumBattlefieldScores() do
            local name,honor
            if C_PvP and C_PvP.GetScoreInfo then
                local info=C_PvP.GetScoreInfo(i)
                if info then name,honor=info.name,info.honorGained end
            elseif GetBattlefieldScore then
                local kills,hk,deaths
                name,kills,hk,deaths,honor=GetBattlefieldScore(i)
            end
            if name and type(honor)=="number" then list[#list+1]={id=K.Identity(name),honor=honor} end
        end
        table.sort(list,function(a,b) return a.honor>b.honor end)
        local place
        for i,row in ipairs(list) do
            if i==1 or row.honor~=list[i-1].honor then place=i end
            if row.id then ranks[row.id]=place end
        end
    end
    draw()
end
local f=CreateFrame("Frame")
for _,e in ipairs({"UPDATE_BATTLEFIELD_SCORE","PLAYER_ENTERING_WORLD","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","PLAYER_TARGET_CHANGED","PLAYER_FOCUS_CHANGED"}) do f:RegisterEvent(e) end
f:SetScript("OnEvent",function(_,event)
    if event=="UPDATE_BATTLEFIELD_SCORE" or event=="PLAYER_ENTERING_WORLD" then K.RefreshRanks() else draw() end
end)
