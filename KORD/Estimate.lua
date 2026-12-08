local _,K=...
-- Classic Arathi Basin resource ticks by number of controlled bases.
local rates={10/12,1,10/8,10/6,30}
local timer=CreateFrame("Frame",nil,UIParent)
local text=timer:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
text:SetAllPoints(timer); text:SetJustifyH("CENTER"); timer:SetSize(125,18)
local label=timer:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
label:SetPoint("RIGHT",timer,"CENTER",-26,0)
label:SetText("ETA")
timer:SetClampedToScreen(true)
timer:Hide()
local function update()
    timer:Hide()
    local api=C_UIWidgetManager
    if not K.db or not K.BGEnabled(1461,"eta") or K.demo or K.CurrentMap()~=1461 or not api or not UIWidgetTopCenterContainerFrame then return end
    local container=UIWidgetTopCenterContainerFrame
    local set=api.GetTopCenterWidgetSetID and api.GetTopCenterWidgetSetID()
    if not set then return end
    for _,entry in ipairs(api.GetAllWidgetsBySetID(set) or {}) do
        if entry.widgetType==Enum.UIWidgetVisualizationType.DoubleStatusBar then
            local info=api.GetDoubleStatusBarWidgetVisualizationInfo(entry.widgetID)
            if info and info.shownState==1 and info.leftBarValue~=info.rightBarValue then
                local left=info.leftBarValue>info.rightBarValue
                local faction=left and "Alliance" or "Horde"
                local bases=0
                for _,track in pairs(K.captureTracks) do
                    if track.faction==faction and not track.contested then bases=bases+1 end
                end
                local rate=rates[bases]
                local remaining=left and (info.leftBarMax-info.leftBarValue) or (info.rightBarMax-info.rightBarValue)
                if remaining<=0 then return end
                local seconds=rate and math.ceil(remaining/rate)
                text:SetText(seconds and string.format("~%d:%02d",math.floor(seconds/60),seconds%60) or "--")
                timer:ClearAllPoints(); timer:SetPoint("BOTTOM",container,"TOP",0,3)
                timer:Show(); return
            end
        end
    end
end
function K.RefreshETA()
    if not pcall(update) then timer:Hide() end
end
local poll=CreateFrame("Frame")
local elapsed=0
poll:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed>=1 then elapsed=0; K.RefreshETA() end
end)
