-- A minimal WoW harness checks lifecycle and transport boundaries, not rendering.
local frames, sent, printed, saved = {}, {}, {}, { muted = { ['muted-realm'] = true } }
local now, inBG = 0, false
local methods = {}
local function frame(name)
    local f = { scripts = {}, shown = false, text = '', checked = false }
    setmetatable(f, {__index = function(_, key)
        return methods[key] or function() end
    end})
    if name then _G[name] = f end
    frames[#frames + 1] = f
    return f
end
function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:CreateFontString()
    local font = frame()
    font.parent = self
    return font
end
function methods:SetTexture(value) self.texture=value end
function methods:SetDesaturated(value) self.desaturated=value end
function methods:SetTexCoord(...) self.texCoords={...} end
function methods:SetScale(value) self.scale = value end
function methods:SetAlpha(value) self.alpha = value end
function methods:Enable() self.enabled = true end
function methods:Disable() self.enabled = false end
function methods:CreateTexture() return frame() end
function methods:CreateLine() return frame() end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:GetStringHeight() return 20 end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(shown) self.shown = shown end
function methods:IsShown() return self.shown end
function methods:SetChecked(value) self.checked = value end
function methods:GetChecked() return self.checked end
function methods:GetLeft() return 400 end
function methods:GetTop() return 300 end
function methods:GetBottom() return 249 end
function methods:SetAttribute(key, value)
    local attributes = rawget(self, "attributes") or {}
    self.attributes = attributes
    attributes[key] = value
end
function methods:GetCenter() return 100, 100 end
function methods:GetEffectiveScale() return 2 end
function methods:SetPoint(...) self.anchor = {...} end
function methods:GetWidth() return 1000 end
function methods:GetHeight() return 700 end
function methods:GetFrameLevel() return 1 end
function methods:GetMapID() return 1461 end
function methods:EnumeratePinsByTemplate() return function() end end
function methods:GetCanvas() return self end
CreateFrame = function(_, name) return frame(name) end
UIParent, UIErrorsFrame, GameTooltip, WorldMapFrame = frame(), frame(), frame(), frame()
DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) printed[#printed + 1] = message end }
local cursorX, cursorY = 400, 200
GetCursorPosition = function() return cursorX, cursorY end
Minimap = frame()
UISpecialFrames, SlashCmdList, KORDDB = {}, {}, saved
GetTime = function() return now end
time = function() return 123456 end
GetNormalizedRealmName = function() return 'Realm' end
GetRealmName = GetNormalizedRealmName
UnitFullName = function(unit)
    if unit == 'player' or unit == 'raid1' then return 'Self', 'Realm' end
    if unit == 'raid2' then return 'Friend', 'Realm' end
    if unit == 'raid3' then return 'Muted', 'Realm' end
end
IsInInstance = function() return inBG, inBG and 'pvp' or 'none' end
GetInstanceInfo = function() return '', '', 0, '', 0, 0, false, inBG and 529 or 0 end
GetNumGroupMembers = function() return 3 end
IsInRaid = function() return true end
IsInGroup = function() return inBG end
GetBuildInfo = function() return '1.60.1', '71309', '', 16001 end
OpenWorldMap = function() WorldMapFrame:Show() end
PlaySound = function() end
C_ChatInfo = {
    RegisterAddonMessagePrefix = function(prefix) assert(prefix == 'KORD1'); return true end,
    SendAddonMessage = function(...) sent[#sent + 1] = {...}; return 0 end,
}
SendChatMessage = function(...) sent[#sent + 1] = {...} end
local K = {}
for _, file in ipairs({'Data', 'Model', 'Capture', 'Status', 'UI', 'Pings', 'Orders', 'HUD', 'Strategy', 'Ranks', 'Estimate', 'Peers', 'Core'}) do assert(loadfile('KORD/' .. file .. '.lua'))('KORD', K) end
local currentMapForInstance = K.CurrentMap
local function event(name, ...)
    for _, f in ipairs(frames) do
        if f.scripts.OnEvent then f.scripts.OnEvent(f, name, ...) end
    end
end
local inCombat = false
InCombatLockdown = function() return inCombat end
local function clickMacro(button, runMacro)
    local macro
    button.SetAttribute = function(_, key, value)
        if key == "macrotext1" then macro = value end
    end
    button.scripts.PreClick(button)
    local action = macro
    if action and runMacro then runMacro() end
    button.scripts.PostClick(button)
    assert(macro == nil)
    return action
end
event('ADDON_LOADED', 'KORD')
assert(K.db == saved and K.db.muted['muted-realm'])
assert(saved.hideMessagePrefix == false and saved.shortCallouts == false)
local prefixToggle, calloutToggle
for _, candidate in ipairs(frames) do
    if candidate:GetText() == 'Hide [KORD] prefix' then prefixToggle = candidate.parent end
    if candidate:GetText() == 'Short PvP callouts' then calloutToggle = candidate.parent end
end
assert(prefixToggle and prefixToggle.scripts.OnClick and calloutToggle and calloutToggle.scripts.OnClick)
assert(K.minimapButton and K.minimapButton:IsShown())
K.minimapButton.scripts.OnClick(K.minimapButton)
assert(K.settings:IsShown())
K.minimapButton.scripts.OnClick(K.minimapButton)
assert(not K.settings:IsShown())
local minimapButton = K.minimapButton
K.BuildMinimapButton()
assert(K.minimapButton == minimapButton)
minimapButton.scripts.OnMouseDown(minimapButton)
minimapButton.scripts.OnDragStart(minimapButton)
assert(K.db.minimapAngle == 0)
assert(minimapButton.anchor[4] > 0 and math.abs(minimapButton.anchor[5]) < 0.001)
cursorX, cursorY = 200, 400
minimapButton.scripts.OnUpdate(minimapButton, 0.1)
assert(K.db.minimapAngle == 90 and saved.minimapAngle == 90)
minimapButton.scripts.OnDragStop(minimapButton)
assert(not minimapButton.scripts.OnUpdate)
minimapButton.scripts.OnClick(minimapButton)
assert(not K.settings:IsShown(), 'drag release must not open settings')
minimapButton.scripts.OnMouseDown(minimapButton)
minimapButton.scripts.OnClick(minimapButton)
assert(K.settings:IsShown())
K.settings:Hide()
K.minimapButton = nil
K.BuildMinimapButton()
assert(K.db.minimapAngle == 90, 'saved angle must survive reconstruction')
print('PASS minimap: click, scaled dragging, saved position and no click after drag')
event('PLAYER_ENTERING_WORLD')
SlashCmdList.KORD('')
assert(K.settings:IsShown())
SlashCmdList.KORD('test')
assert(K.demo and #K.pins == 5)
K.Send(1461, 'farm', 'enemies', 4)
assert(#sent == 0 and K.sim.reports['1461:farm'].enemies.count == 4)
assert(not next(K.live.reports))
local farm = K.pins[5]
assert(farm.scripts.OnUpdate, 'accepted reports should start an effect')
local runningEffect = farm.scripts.OnUpdate
K.RefreshMap()
assert(farm.scripts.OnUpdate == runningEffect, 'map refresh must not restart effects')
farm.scripts.OnUpdate(farm, 0.4)
assert(farm.ring:IsShown())
farm.scripts.OnUpdate(farm, 0.5)
assert(not farm.scripts.OnUpdate and not farm.ring:IsShown())
K.PlayEffect({map=1461, point='farm', kind='help'})
farm.scripts.OnUpdate(farm, 0.4)
assert(farm.ring:IsShown() and farm.ring2:IsShown())
K.PlayEffect({map=1461, point='farm', kind='clean'})
assert(not farm.ring:IsShown() and not farm.ring2:IsShown())
farm.scripts.OnUpdate(farm, 0.3)
assert(farm.check:IsShown() and farm.sweep:IsShown())
K.db.animations = false
K.StopEffects()
K.PlayEffect({map=1461, point='farm', kind='enemies'})
assert(not farm.scripts.OnUpdate and not farm.check:IsShown() and not farm.sweep:IsShown())
K.db.animations = true
farm.scripts.OnClick(farm)
assert(K.action:IsShown() and K.action.point.id == 'farm')
K.action.scripts.OnShow(K.action)
assert(K.action.scripts.OnUpdate)
K.action.scripts.OnUpdate(K.action, 0.2)
assert(not K.action.scripts.OnUpdate)
K.SetMute('Sample-Realm', true)
local found = false
for _, row in ipairs(K.mutedRows) do
    if row.playerName == 'sample-realm' and row:IsShown() then found = true end
end
assert(found, 'mute list must display individual rows')
K.SetMute('Sample-Realm', false)
print('PASS UI: finite effects, no polling replay, effect replacement, animation toggle, opening and mute rows')
SlashCmdList.KORD('test')
K.Send(1461, 'farm', 'enemies', 4)
assert(#sent == 0) -- outside a BG must not transmit
inBG = true; event('PLAYER_ENTERING_WORLD')
K.Send(1461, 'farm', 'enemies', 4)
assert(#sent == 2 and sent[1][3] == 'INSTANCE_CHAT' and sent[2][2] == 'INSTANCE_CHAT')
local packet = '1;a;1461;farm;enemies;8'
event('CHAT_MSG_ADDON', 'KORD1', packet, 'INSTANCE_CHAT', 'Stranger-Realm')
assert(K.live.reports['1461:farm'].enemies.count == 4)
event('CHAT_MSG_ADDON', 'KORD1', packet, 'WHISPER', 'Friend-Realm')
assert(K.live.reports['1461:farm'].enemies.count == 4)
event('CHAT_MSG_ADDON', 'KORD1', packet, 'INSTANCE_CHAT', 'Muted-Realm')
assert(K.live.reports['1461:farm'].enemies.count == 4)
event('CHAT_MSG_ADDON', 'KORD1', packet, 'INSTANCE_CHAT', 'Friend-Realm')
assert(K.live.reports['1461:farm'].enemies.count == 8)
K.SetMute('Friend-Realm', true)
assert(not K.live.reports['1461:farm'])
K.SetMute('Friend-Realm', false)
event('CHAT_MSG_ADDON', 'KORD1', '1;b;1461;farm;help;3', 'INSTANCE_CHAT', 'Friend-Realm')
assert(K.live.reports['1461:farm'].help.count == 3)
now = 59
for _, f in ipairs(frames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 1) end end
assert(K.live.reports['1461:farm'].help)
local sentBeforeExpiry = #sent
now = 60
for _, f in ipairs(frames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f, 1) end end
assert(not next(K.live.reports) and K.pins[5].help:GetText() == '')
assert(#sent == sentBeforeExpiry, 'expiration must not send Clean or any message')
event('CHAT_MSG_ADDON', 'KORD1', '1;objective;1461;mine;target;0', 'INSTANCE_CHAT', 'Friend-Realm')
assert(K.live.reports['1461:mine'].target)
assert(K.pins[2].help:GetText():find('TARGET', 1, true))
event('CHAT_MSG_ADDON', 'KORD1', '1;defense;1461;farm;defend;3', 'INSTANCE_CHAT', 'Friend-Realm')
assert(K.pins[5].help:GetText() == 'Defend: 0/3 on site / 0 on way')
K.SetMute('Friend-Realm', true)
assert(not K.live.reports['1461:mine'] and not K.live.reports['1461:farm'])
print('PASS runtime: target and defense transport, markers and mute')
SlashCmdList.KORD('status')
print('PASS runtime: initialization, settings, simulation isolation, channel and roster validation, mute/unmute, expiry')
-- Capture tracking is driven by client POIs, never by player announcements.
UnitFactionGroup = function() return 'Alliance' end
local observed = { farm = { faction = 'Alliance', contested = true } }
local tracks = K.CaptureSnapshot({}, observed, 0)
assert(not tracks.farm.deadline, 'mid-capture load must not invent a full timer')
tracks = K.CaptureSnapshot({farm={contested=false}}, observed, 10)
assert(tracks.farm.deadline == 71 and tracks.farm.estimated)
tracks = K.CaptureSnapshot(tracks, observed, 20)
assert(tracks.farm.deadline == 71, 'polling must not restart a timer')
local reversed = {farm={faction='Horde', contested=true}}
tracks = K.CaptureSnapshot(tracks, reversed, 21)
assert(tracks.farm.deadline == 82)
K.captureTracks = tracks
assert(not K.CaptureLabel('farm'), 'only friendly captures should be displayed')
observed.farm.seconds = 12
tracks = K.CaptureSnapshot(tracks, observed, 30)
assert(tracks.farm.deadline == 42 and not tracks.farm.estimated)
K.captureTracks = tracks; now = 40
assert(K.CaptureLabel('farm') == '0:02')
K.RefreshMap(); K.RefreshHUD()
assert(K.hud:IsShown() and K.pins[5].help:GetText():find('Capture: 0:02',1,true))
now = 42; assert(K.CaptureLabel('farm') == 'Confirming')
K.captureTracks = K.CaptureSnapshot(tracks, {farm={faction='Alliance', contested=false}}, now)
K.RefreshHUD(); assert(K.CaptureLabel('farm', true) == 'Secured')
now = 45
K.captureTracks = K.CaptureSnapshot(K.captureTracks, {farm={faction='Alliance', contested=false}}, now)
assert(K.captureTracks.farm.completedAt == 42, 'polling must not restart completion delay')
assert(K.CaptureLabel('farm', true) == 'Secured')
now = 46; K.RefreshHUD(); assert(K.hud.empty:IsShown())
now = 46
-- Read actual API-shaped observations and recognize locale-independent icon IDs.
C_AreaPoiInfo = {
    GetAreaPOIForMap = function(id) assert(id == 1461); return {123} end,
    GetAreaPOIInfo = function() return {textureIndex=33, name='Ferme'} end,
}
K.ResetCaptures(); K.PollCaptures()
assert(K.captureTracks.farm and not K.captureTracks.farm.contested)
C_AreaPoiInfo.GetAreaPOIInfo = function() return {textureIndex=32, name='Ferme'} end
now = 48; K.PollCaptures()
assert(K.captureTracks.farm.deadline == 109)
K.demo = true; K.DemoCaptures(); K.RefreshHUD()
assert(K.hud:IsShown())
K.demo = false; inBG = false; K.PollCaptures(); K.RefreshHUD()
assert(not next(K.captureTracks) and not K.hud:IsShown())
print('PASS captures: partial capture, transitions, timer stability, reversal, authoritative timing, completion, French POIs and both displays')

K.demo = true
inBG = true
K.db.hudVisible = true
K.DemoCaptures()
WorldMapFrame:Hide()
K.Model.Apply(K.sim, {serial='hud1', map=1461, point='farm', kind='defend', count=3}, 'hud-realm', now, {}, 30)
K.RefreshHUD()
assert(K.hud:IsShown(), 'HUD must work while world map is closed')
local shownRows = 0
for _, row in ipairs(K.hud.rows) do
    if row:IsShown() then
        shownRows = shownRows + 1
        assert(row.nameLabel:GetText() == 'Farm', 'captures alone must not create signal rows')
        assert(row.details:GetText():find('Defend: 0/3',1,true))
        assert(rawget(row, 'bar') == nil, 'signal rows must not contain capture bars')
    end
end
assert(shownRows == 1)
K.hud.minimize.scripts.OnClick()
assert(K.db.hudCollapsed and not K.hud.scroll:IsShown())
now = now + 10
K.RefreshHUD()
assert(K.db.hudCollapsed)
K.hud.minimize.scripts.OnClick()
assert(not K.db.hudCollapsed and K.hud.scroll:IsShown())
K.hud.header.scripts.OnDragStop()
assert(saved.hudX == 300 and saved.hudY == 200)
assert(K.hud.anchor[1] == 'TOPLEFT', 'header must stay anchored when collapsing')
SlashCmdList.KORD('hud'); assert(not K.hud:IsShown())
SlashCmdList.KORD('hud'); assert(K.hud:IsShown())
print('PASS HUD: map-independent signal rows without capture bars, collapse, saved position and visibility')

inBG = false
K.demo = false
K.RefreshHUD()
assert(not K.hud:IsShown(), 'live HUD must hide outside battlegrounds')
SlashCmdList.KORD('hud'); SlashCmdList.KORD('hud')
assert(not K.hud:IsShown(), 'visibility toggle must not bypass battleground restriction')
inBG = true
K.RefreshHUD()
assert(K.hud:IsShown(), 'HUD should reappear when entering a battleground')
K.db.hudCollapsed = true
inBG = false; K.RefreshHUD()
assert(not K.hud:IsShown(), 'collapsed HUD must also hide outside battlegrounds')
print('PASS HUD: battleground-only visibility, entry, exit and simulation restriction')

inBG = true; K.demo = false; K.db.hudVisible = true; K.db.hudCollapsed = false
now = 200
K.live = K.Model.New()
K.Model.Apply(K.live, {serial='keep-defense', map=1461, point='farm', kind='defend', count=3}, 'friend-realm', now, {}, 30)
K.captureTracks = K.CaptureSnapshot({farm={contested=true, faction='Horde'}}, {farm={contested=false, faction='Horde'}}, now)
K.RefreshHUD()
assert(K.CaptureLabel('farm', true) == 'Secured')
now = 203; K.RefreshHUD()
assert(K.CaptureLabel('farm', true) == 'Secured')
K.Model.Apply(K.live, {serial='renew-defense', map=1461, point='farm', kind='defend', count=3}, 'friend-realm', now, {}, 30)
now = 204; K.RefreshHUD()
assert(not K.CaptureLabel('farm', true))
assert(K.hud.rows[1]:IsShown() and K.hud.rows[1].details:GetText():find('Defend: 0/3',1,true))
local initial = K.CaptureSnapshot({}, {mine={contested=false, faction='Alliance'}}, now)
assert(not initial.mine.completedAt, 'initially owned bases must not appear as newly secured')
local renewed = K.CaptureSnapshot(K.captureTracks, {farm={contested=true, faction='Alliance'}}, now)
assert(not renewed.farm.completedAt and renewed.farm.deadline)
print('PASS capture completion: four-second delay, stable polling, retained defense and new assault')

inBG = false; K.db.hudCollapsed = false; K.db.hudVisible = true
K.SetDemo(true)
assert(K.hud:IsShown(), 'simulation must show HUD outside BG immediately')
assert(K.hudToggle.caption:GetText() == 'Battlefield panel: ON')
K.hudToggle.scripts.OnClick()
assert(not K.hud:IsShown() and saved.hudVisible == false)
assert(K.hudToggle.caption:GetText() == 'Battlefield panel: OFF')
K.SetDemo(false); K.SetDemo(true)
assert(not K.hud:IsShown(), 'simulation must respect disabled panel setting')
K.hudToggle.scripts.OnClick()
assert(K.hud:IsShown() and saved.hudVisible == true)
K.SetDemo(false)
assert(not K.hud:IsShown(), 'ending simulation outside BG must hide HUD')
inBG = true; K.RefreshHUD(); assert(K.hud:IsShown())
SlashCmdList.KORD('hud')
assert(K.hudToggle.caption:GetText() == 'Battlefield panel: OFF')
print('PASS HUD settings: simulation outside BG, immediate ON/OFF, persistence and slash synchronization')

K.db.hudVisible=true; K.db.hudCollapsed=false
K.SetDemo(true,1461)
K.RefreshMap(); K.RefreshMinimapBases()
assert(K.baseTray:IsShown() and #K.baseTray.buttons>=5)
local emblem=K.baseTray.buttons[1].emblem
assert(emblem.gray.desaturated and emblem.color:IsShown())
assert(emblem.color.texCoords[2]==0.5)
assert(emblem.gray.texture:find('Horseshoe.tga',1,true))
K.PaintEmblem(emblem,{faction='Horde',contested=false},26)
assert(not emblem.gray.desaturated and not emblem.color:IsShown())
assert(emblem.gray.texture:find('Horde',1,true))
WorldMapFrame:Hide()
K.baseTray.buttons[1].scripts.OnClick(K.baseTray.buttons[1])
K.RefreshMap()
assert(K.action:IsShown(), 'minimap action panel must work with world map closed')
K.Send(1461,'stables','defend',3)
K.RefreshAction()
assert(K.action.responseButtons.defend.join:IsShown())
assert(K.action.responseButtons.defend.cancel:IsShown())
assert(clickMacro(K.action.responseButtons.defend.join) == nil)
assert(K.Model.Responders(K.sim,1461,'stables','defend',now,K.Self())==1)
assert(clickMacro(K.action.responseButtons.defend.arrive) == nil)
local travelling, _, onSite = K.Model.Responders(K.sim,1461,'stables','defend',now,K.Self())
assert(travelling == 0 and onSite == 1)
assert(clickMacro(K.action.responseButtons.defend.cancel) == nil)
assert(not K.sim.reports['1461:stables'])
K.OpenMapOptions()
K.mapOptions.scripts.OnUpdate()
K.db.positions[1461]={stables={x=0.4,y=0.25}}
local x,y=K.MarkerPosition(1461,K.Point(1461,'stables'))
assert(x==0.4 and y==0.25)
K.db.positions[1461].stables={x=9,y=-1}
x,y=K.MarkerPosition(1461,K.Point(1461,'stables'))
assert(x==0.385 and y==0.284)
local alerts, alertText = 0
UIErrorsFrame.AddMessage = function(_, message) alerts, alertText = alerts + 1, message end
K.db.captureAlerts=true; K.db.captureSound=false
K.captureTracks={farm={faction='Alliance',contested=true,deadline=now+9,estimated=true}}
K.CheckCaptureAlerts(); K.CheckCaptureAlerts(); assert(alerts==1)
K.captureTracks=K.CaptureSnapshot(K.captureTracks,{farm={faction='Alliance',contested=true}},now+1)
K.CheckCaptureAlerts(); assert(alerts==1, 'polling must not repeat pre-capture alert')
prefixToggle.scripts.OnClick()
calloutToggle.scripts.OnClick()
K.captureTracks.mine={faction='Horde',contested=true,deadline=now+8}
K.CheckCaptureAlerts(); assert(alerts==2 and alertText=='Mine: Horde caps in 8s')
calloutToggle.scripts.OnClick()
prefixToggle.scripts.OnClick()
K.db.captureAlerts=false
K.captureTracks.mine={faction='Horde',contested=true,deadline=now+8}
K.CheckCaptureAlerts(); assert(alerts==2)
for _,mapID in ipairs({1460,1459,2524}) do
    K.SetDemo(true,mapID)
    assert(K.DisplayMap()==mapID)
    K.OpenObjectives(); assert(K.objectives:IsShown())
    K.RefreshMinimapBases(); assert(K.baseTray:IsShown())
    local point=K.maps[mapID].points[1]
    K.Send(mapID,point.id,'help',2)
    assert(K.sim.reports[mapID .. ':' .. point.id].help.count==2)
end
-- Darkspear POI positions and widget ownership work with localized names.
K.demo=false
local currentMap=K.CurrentMap
K.CurrentMap=function() return 2524 end
K.ResetCaptures()
C_AreaPoiInfo.GetAreaPOIForMap=function() return {} end
C_AreaPoiInfo.GetAreaPOIInfo=function(_,id)
    return {name=({[8768]='Campement',[8771]='Ruines',[8772]='Tour',[8773]='Crique'})[id],position={GetXY=function() return 0.3,0.4 end}}
end
C_UIWidgetManager={GetDoubleStateIconRowVisualizationInfo=function() return {
    leftIcons={{iconState=2,state2Tooltip='Alliance a capturé |cff00aaffCAMPEMENT|r'}},
    rightIcons={{iconState=1,state1Tooltip='Horde attaque Ruines',state2Tooltip=''}}} end}
K.PollCaptures()
assert(K.captureTracks.camp.faction=='Alliance' and not K.captureTracks.camp.contested)
assert(K.captureTracks.ruins.faction=='Horde' and K.captureTracks.ruins.contested)
assert(not K.captureTracks.ruins.deadline, 'mid-capture load cannot invent remaining time')
assert(K.Point(2524,'camp').liveX==0.3)
K.CurrentMap=currentMap
print('PASS coordination: half-colored emblems, map-closed actions, cancellation, editor, capture alerts, four-map actions and localized Darkspear states')

K.CurrentMap=function() return 1459 end
K.ResetCaptures()
GetAreaInfo=function(id) if id==3303 then return 'Cimetière Foudrepique' end end
C_AreaPoiInfo.GetAreaPOIForMap=function() return {800} end
C_AreaPoiInfo.GetAreaPOIInfo=function() return {name='Cimetière Foudrepique',textureIndex=15,position={GetXY=function() return 0.4,0.2 end}} end
K.PollCaptures()
assert(K.captureTracks.stormpike.faction=='Alliance' and not K.captureTracks.stormpike.contested)
assert(K.Point(1459, "stormpike").liveName == "Cimetière Foudrepique")
C_AreaPoiInfo.GetAreaPOIInfo=function() return {name='Cimetière Foudrepique',textureIndex=14} end
now=now+2; K.PollCaptures()
assert(K.captureTracks.stormpike.deadline==now+301 and K.captureTracks.stormpike.faction=='Horde')
local mineIcons = {1, 2}
C_AreaPoiInfo.GetAreaPOIForMap = function() return {801, 802} end
C_AreaPoiInfo.GetAreaPOIInfo = function(_, id)
    local point = K.Point(1459, id == 801 and "irondeep" or "coldtooth")
    return {name = id == 801 and "Mine de Gouffrefer" or point.name,
        textureIndex = mineIcons[id - 800], position = {GetXY = function()
            return point.fallbackX, point.fallbackY
        end}}
end
now = now + 2; K.PollCaptures()
assert(not K.captureTracks.irondeep.faction and K.captureTracks.coldtooth.faction == "Horde")
mineIcons = {3, 3}
now = now + 2; K.PollCaptures()
assert(K.captureTracks.irondeep.faction == "Alliance" and K.captureTracks.coldtooth.faction == "Alliance")
mineIcons = {2, 1}
now = now + 2; K.PollCaptures()
assert(K.captureTracks.irondeep.faction == "Horde" and not K.captureTracks.coldtooth.faction)
assert(not K.captureTracks.irondeep.contested and not K.captureTracks.irondeep.deadline)
K.CurrentMap=currentMap
print('PASS Alterac: localized POI positions, ownership, 301-second estimate and no invented mine timer')

-- No live services are involved: SendChatMessage records packets in `sent`.
K.demo=false; inBG=true; now=1000
K.live=K.Model.New()
K.captureTracks={farm={faction='Horde',contested=true,deadline=now+12,estimated=true}}
K.Model.Apply(K.live,{serial='intel1',map=1461,point='farm',kind='enemies',count=4},'friend-realm',now,{},30)
K.Model.Apply(K.live,{serial='intel2',map=1461,point='farm',kind='attack',count=0},'friend-realm',now,{},30)
local message=K.OrderMessage(1461,'farm','defend',true)
assert(message=='[KORD] Please defend Farm. Under attack. 4 enemies reported. Horde capturing in ~12s.')
assert(K.OrderMessage(1461,'farm','defend',false)=='[KORD] Please defend Farm.')
assert(not K.OrderMessage(1461,'unknown','defend',true))
local before=#sent
assert(K.SendOrder('friend-realm',1461,'farm','defend',true))
assert(#sent==before+1 and sent[#sent][2]=='WHISPER' and sent[#sent][4]=='Friend-Realm')
for i = 1, 10 do assert(K.SendOrder('friend-realm',1461,'farm','move',true)) end
assert(#sent == before + 11, 'all eleven whispers must reach the chat API')
assert(not K.SendOrder('stranger-realm',1461,'farm','attack',false))
now=1031
message=K.OrderMessage(1461,'farm','defend',true)
assert(not message:find('4 enemies',1,true) and not message:find('Under attack',1,true))
assert(message:find('time unknown',1,true), 'expired estimate must not announce capture success')
K.demo=true; K.demoMap=1461; K.sim=K.Model.New()
before=#sent
assert(K.SendOrder('friend-realm',1461,'farm','defend',true))
assert(#sent==before, 'simulation must not send real whispers')
K.demo=false; inBG=false
assert(not K.SendOrder('friend-realm',1461,'farm','defend',true))
-- Inspect native player hits without replacing the native right-click behavior.
inBG=true; K.editPositions=false
local nativePin=frame(); nativePin:Show()
nativePin.GetMouseOverUnits=function() return 'raid2','raid3','player' end
WorldMapFrame.EnumeratePinsByTemplate=function(_,template)
    if template=="AreaPOIPinTemplate" then return function() end end
    assert(template=='GroupMembersPinTemplate')
    local done=false
    return function() if not done then done=true; return nativePin end end
end
WorldMapFrame:Show()
assert(not K.HandlePlayerMapClick('RightButton'))
assert(K.HandlePlayerMapClick('LeftButton'))
assert(K.orders:IsShown() and not K.orders.selectedIdentity, 'overlapping players require recipient choice')
K.orders.peopleButtons[1].scripts.OnClick(K.orders.peopleButtons[1])
assert(K.orders.selectedIdentity=='friend-realm')
K.orders.placeButtons[5].scripts.OnClick(K.orders.placeButtons[5])
assert(K.orders.pointID=='farm')
nativePin.GetMouseOverUnits=function() return 'raid2' end
assert(K.HandlePlayerMapClick('LeftButton'))
assert(K.orders.selectedIdentity=='friend-realm')
local callbacks=0
K.orderMap=nil
WorldMapFrame.AddCanvasClickHandler=function(_,callback) callbacks=callbacks+1; assert(type(callback)=='function') end
K.InstallPlayerMapMenu(); K.InstallPlayerMapMenu(); assert(callbacks==1)
local oldUnitFullName=UnitFullName
K.orders.placeButtons[5].scripts.OnClick(K.orders.placeButtons[5])
K.orders.withIntel = false
SLASH_WHISPER1 = "/chuchoter"
before = #sent
local expectedOrder = "/chuchoter Friend-Realm [KORD] Please defend Farm."
assert(clickMacro(K.orders.send, function() event("ADDON_ACTION_BLOCKED", "KORD") end) == expectedOrder)
assert(K.orders:IsShown() and K.lastChat == "WHISPER macro blocked by WoW (ADDON_ACTION_BLOCKED)")
prefixToggle.scripts.OnClick()
assert(K.orders.preview:GetText() == "Please defend Farm.")
calloutToggle.scripts.OnClick()
assert(K.orders.preview:GetText() == "Defend Farm.")
assert(clickMacro(K.orders.send) == "/chuchoter Friend-Realm Defend Farm.")
calloutToggle.scripts.OnClick()
prefixToggle.scripts.OnClick()
assert(not K.orders:IsShown() and K.lastChat == "WHISPER macro invoked" and #sent == before)
SLASH_WHISPER1 = nil
K.OpenOrders("friend-realm")
K.orders.placeButtons[5].scripts.OnClick(K.orders.placeButtons[5])
UnitFullName=function(unit) if unit=='raid2' then return 'Replacement','Realm' end; return oldUnitFullName(unit) end
before=#sent
assert(not K.SendOrder('friend-realm',1461,'farm','defend',true))
assert(clickMacro(K.orders.send) == nil)
assert(#sent==before, 'raid token reuse must not redirect a whisper')
UnitFullName=oldUnitFullName
print('PASS private orders: precise intel, plain messages, whisper-only transport, simulation, overlapping dots and roster revalidation')


-- Demo captures must complete, retain faction ownership and clear the HUD grace period.
K.demo=true; K.demoMap=1461; now=2000
K.DemoCaptures()
local mineDeadline=K.captureTracks.mine.deadline
now=mineDeadline
K.PollCaptures()
assert(K.CaptureLabel('mine',true)=='Confirming')
now=mineDeadline+1
K.PollCaptures()
assert(K.CaptureLabel('mine',true)=='Secured')
assert(not K.captureTracks.mine.contested and K.captureTracks.mine.faction=='Horde')
local completed=K.captureTracks.mine.completedAt
local icon=K.CreateEmblem(UIParent,26)
K.PaintEmblem(icon,K.captureTracks.mine,26)
assert(not icon.gray.desaturated and not icon.color:IsShown() and not icon.sweep:IsShown())
assert(not icon.scripts.OnUpdate)
now=completed+3.9; K.PollCaptures()
assert(K.CaptureLabel('mine',true)=='Secured')
now=completed+4; K.PollCaptures()
assert(K.CaptureLabel('mine',true)==nil)
assert(K.captureTracks.mine.completedAt==completed)
print('PASS demo completion: confirmation, faction emblem, stopped sweep and four-second removal')


-- A remote accepted packet updates the HUD immediately, even with the map closed.
K.demo=false; inBG=true; now=3000; K.live=K.Model.New(); K.ResetCaptures()
K.db.muted={}; K.db.chat=false; K.db.hudVisible=true; K.db.hudCollapsed=false
WorldMapFrame:Hide(); event('GROUP_ROSTER_UPDATE')
local received=K.sync.received
local networkBefore=#sent
local shared='1;sharedhud;1461;farm;defend;7'
event('CHAT_MSG_ADDON','KORD1',shared,'INSTANCE_CHAT','Friend-Realm')
assert(K.sync.received==received+1 and K.sync.lastSender=='friend-realm')
assert(K.hud.rows[1].details:GetText():find('Defend: 0/7',1,true))
assert(#sent==networkBefore, 'receiving must not rebroadcast')
event('CHAT_MSG_ADDON','KORD1',shared,'INSTANCE_CHAT','Friend-Realm')
assert(K.sync.received==received+1, 'duplicates cannot count as new shared reports')
K.SetMute('Friend-Realm',true)
assert(K.hud.empty:IsShown(), 'mute must refresh the HUD immediately')
local submitted=K.sync.submitted
K.Send(1461,'farm','enemies',2)
assert(#sent==networkBefore+1 and K.sync.submitted==submitted+1, 'chat OFF must still share addon data')
C_ChatInfo.AreOutgoingAddonChatMessagesRestricted=function() return true end
local failures=K.sync.failures
networkBefore=#sent
K.Send(1461,'mine','enemies',3)
assert(#sent==networkBefore and K.sync.failures==failures+1)
assert(K.live.reports['1461:mine'].enemies.count==3, 'blocked sharing keeps the local report')
C_ChatInfo.SendChatMessage = function(...) sent[#sent + 1] = {...} end
K.db.chat=true
K.Send(1461,'farm','enemies',4)
assert(#sent==networkBefore+1 and sent[#sent][1]=='[KORD] Farm: 4 enemies' and sent[#sent][2]=='INSTANCE_CHAT',
    'send one regular chat message even when addon sharing is restricted')
assert(K.lastChat=="INSTANCE_CHAT submitted")
assert(K.db.verboseLogging == false)
for _, blockedEvent in ipairs({"ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN"}) do
    local previousLines = #printed
    C_ChatInfo.SendChatMessage = function() event(blockedEvent,"KORD","UNKNOWN()") end
    assert(not K.SubmitChat("[KORD] To battle!", "YELL"))
    assert(K.lastChat=="YELL blocked by WoW (" .. blockedEvent .. ": UNKNOWN())")
    if K.db.verboseLogging then
        assert(#printed == previousLines + 1 and printed[#printed]:find("[Debug] " .. K.lastChat, 1, true))
    else
        assert(#printed == previousLines)
    end
    K.db.verboseLogging = true
end
K.db.verboseLogging = false
C_ChatInfo.SendChatMessage = function() event("ADDON_ACTION_BLOCKED","OtherAddon","UNKNOWN()") end
assert(K.SubmitChat("[KORD] To battle!", "YELL") and K.lastChat=="YELL submitted")
C_ChatInfo.SendChatMessage = function() error('chat denied') end
K.Send(1461,'farm','enemies',2)
assert(#sent==networkBefore+1 and K.lastChat=="INSTANCE_CHAT rejected")
assert(printed[#printed]:find('Battleground chat failed',1,true))
C_ChatInfo.AreOutgoingAddonChatMessagesRestricted=nil
C_ChatInfo.SendChatMessage = function(...) sent[#sent + 1] = {...} end
prefixToggle.scripts.OnClick()
assert(saved.hideMessagePrefix == true)
calloutToggle.scripts.OnClick()
assert(saved.shortCallouts == true and K.Model.Announcement({map=1461, point='farm', kind='incoming', count=0}) == 'Inc Farm')
K.Send(1461,'farm','enemies',3)
assert(#sent==networkBefore+3 and sent[#sent][1]=='Farm: 3 spotted' and sent[#sent][2]=='INSTANCE_CHAT')
assert(sent[#sent-1][1]=='KORD1', 'removing the display prefix must preserve addon synchronization')
K.Notify({map=1461, point='farm', kind='enemies', count=3})
assert(alertText=='Farm: 3 spotted')
K.Print('Local chat message')
assert(printed[#printed]=='Local chat message')
calloutToggle.scripts.OnClick()
prefixToggle.scripts.OnClick()
C_ChatInfo.SendChatMessage=function() return false end
K.Send(1461,'farm','enemies',6)
assert(K.lastChat=="INSTANCE_CHAT rejected" and #sent==networkBefore+4, 'rejected chat does not repeat addon sync')
C_ChatInfo.SendChatMessage=nil
K.db.chat=false
do
    local savedLive = K.live
    K.live = K.Model.New()
    K.OpenAction({mapID=1461, point=K.Point(1461, "mine")})
    local introduceButton
    for _, candidate in ipairs(frames) do
        local caption = rawget(candidate, "caption")
        if caption and caption:GetText() == "Introduce KORD to team" then introduceButton = candidate; break end
    end
    assert(introduceButton)
    K.db.chat = true
    C_ChatInfo.AreOutgoingAddonChatMessagesRestricted = function() return true end
    local before = #sent
    assert(clickMacro(K.action.cleanButton) == "/i [KORD] Mine: clear")
    assert(K.lastChat == "INSTANCE_CHAT macro invoked" and #sent == before)
    local chatOpened = false
    ChatFrameUtil = {
        OpenChat = function() chatOpened = true end,
        GetActiveWindow = function() return false end,
    }
    clickMacro(K.action.cleanButton, function() event("ADDON_ACTION_BLOCKED", "KORD") end)
    assert(not chatOpened and #sent == before + 1 and sent[#sent][1] == '[KORD] Mine: clear')
    assert(sent[#sent][2] == 'INSTANCE_CHAT' and K.lastChat == 'INSTANCE_CHAT macro blocked by WoW (ADDON_ACTION_BLOCKED); API fallback: INSTANCE_CHAT submitted')
    before = #sent
    assert(clickMacro(introduceButton) ==
        "/i [KORD] Coordinate attacks and defense for a better chance to win. Search for KORD on CurseForge.")
    prefixToggle.scripts.OnClick()
    assert(clickMacro(K.action.cleanButton) == "/i Mine: clear")
    assert(clickMacro(introduceButton) ==
        "/i Coordinate attacks and defense for a better chance to win. Search for KORD on CurseForge.")
    prefixToggle.scripts.OnClick()
    calloutToggle.scripts.OnClick()
    assert(clickMacro(K.action.cleanButton) == "/i [KORD] Mine clear")
    assert(clickMacro(introduceButton) == "/i [KORD] Quick BG calls with KORD. Find it on CurseForge!")
    calloutToggle.scripts.OnClick()
    assert(#sent == before)
    K.demo = true
    assert(clickMacro(introduceButton) == nil and #sent == before)
    K.demo = false
    K.db.chat = false
    assert(clickMacro(K.action.cleanButton) == nil and #sent == before)
    K.db.chat = true
    inCombat = true
    assert(clickMacro(K.action.cleanButton) == nil and #sent == before and not chatOpened)
    assert(K.live.reports["1461:mine"].enemies.count == 0)
    assert(printed[#printed]:find("chat cannot be sent in combat.", 1, true))
    assert(clickMacro(introduceButton) == nil and #sent == before)
    ChatFrameUtil = nil
    inCombat = false
    K.db.chat = false
    C_ChatInfo.AreOutgoingAddonChatMessagesRestricted = nil
    K.live = savedLive
end
print('PASS sharing: immediate HUD, mute, chat-independent sync, direct instance chat and rejection diagnostics')

do
    local originalLive = K.live
    local chatCalls, lastMessage = 0, nil
    K.live = K.Model.New()
    K.db.chat = true
    SLASH_INSTANCE_CHAT1 = '/instance'
    C_ChatInfo.SendChatMessage = function(message, channel)
        assert(channel == 'INSTANCE_CHAT')
        chatCalls, lastMessage = chatCalls + 1, message
    end
    local before = #sent
    local signal = K.action.cleanButton
    assert(clickMacro(signal, function() event('ADDON_ACTION_BLOCKED', 'KORD') end) == '/instance [KORD] Mine: clear')
    assert(chatCalls == 1 and lastMessage == '[KORD] Mine: clear')
    assert(#sent == before + 1 and sent[#sent][1] == 'KORD1')

    C_ChatInfo.SendChatMessage = function()
        chatCalls = chatCalls + 1
        event('ADDON_ACTION_FORBIDDEN', 'KORD', 'C_ChatInfo.SendChatMessage()')
    end
    clickMacro(signal, function() event('ADDON_ACTION_BLOCKED', 'KORD', 'C_Macro.RunMacroText()') end)
    assert(chatCalls == 2 and K.lastChat ==
        'INSTANCE_CHAT macro blocked by WoW (ADDON_ACTION_BLOCKED: C_Macro.RunMacroText()); API fallback: INSTANCE_CHAT blocked by WoW (ADDON_ACTION_FORBIDDEN: C_ChatInfo.SendChatMessage())')
    local draft = K.instanceChatDraft
    assert(draft:IsShown() and draft.input:GetText() == '/instance [KORD] Mine: clear')
    local existingChat, openedMessage = {}, nil
    ChatFrameUtil = {
        GetActiveWindow = function() return existingChat end,
        OpenChat = function(message) openedMessage = message end,
    }
    assert(openedMessage == nil)
    draft.openChat.scripts.OnClick()
    assert(draft:IsShown() and openedMessage == nil, 'an active chat draft must be preserved')
    existingChat = nil
    draft.openChat.scripts.OnClick()
    assert(not draft:IsShown() and openedMessage == '/instance [KORD] Mine: clear' and chatCalls == 2)
    ChatFrameUtil = nil
    clickMacro(signal, function()
        inCombat = true
        event('ADDON_ACTION_BLOCKED', 'KORD')
    end)
    assert(chatCalls == 2 and K.lastChat == 'INSTANCE_CHAT unavailable in combat' and not draft:IsShown())
    inCombat = false
    SLASH_INSTANCE_CHAT1 = nil
    C_ChatInfo.SendChatMessage = nil
    K.db.chat = false
    K.live = originalLive
    print('PASS instance-chat fallback: one report, exact manual draft, active chat preservation and combat gating')
end

-- Preview must select AV even when the map opens on another zone and live POIs are unavailable.
local shownMap=1461
WorldMapFrame.GetMapID=function() return shownMap end
WorldMapFrame.SetMapID=function(_,id) shownMap=id end
K.SetDemo(true,1459)
assert(shownMap==1459)
for i,point in ipairs(K.maps[1459].points) do
    assert(K.pins[i]:IsShown(),point.name.." missing from AV preview")
end
assert(K.captureTracks.icewing.contested and K.captureTracks.icewing.duration==301)

-- OpenMap can place its terrain above the old fixed canvas offset.
local oldAddOns=C_AddOns
C_AddOns={IsAddOnLoaded=function(name) return name=="OpenMap" end}
WorldMapFrame.GetPinFrameLevelsManager=function()
    return {GetValidFrameLevel=function(_,key)
        assert(key=="PIN_FRAME_LEVEL_OPENMAP_ICONS")
        return 500
    end}
end
local enumerateWithoutPlayers = WorldMapFrame.EnumeratePinsByTemplate
WorldMapFrame.EnumeratePinsByTemplate = function() return function() end end
local raised
K.pins[1].SetFrameLevel=function(_,level) raised=level end
K.RefreshMap()
assert(raised==502 and K.pins[1]:IsShown())
local players = frame()
players:Show()
players.GetFrameLevel = function() return 500 end
players.GetFrameStrata = function() return "MEDIUM" end
WorldMapFrame.EnumeratePinsByTemplate = function(_, template)
    local pin = template == "GroupMembersPinTemplate" and players or nil
    return function()
        local result = pin
        pin = nil
        return result
    end
end
local objectiveStrata
K.pins[1].SetFrameStrata = function(_, strata) objectiveStrata = strata end
WorldMapFrame.GetFrameStrata = function() return "HIGH" end
K.RefreshMap()
assert(raised == 494 and objectiveStrata == "MEDIUM" and K.pins[1]:IsShown())
WorldMapFrame.GetFrameStrata = nil
WorldMapFrame.EnumeratePinsByTemplate = enumerateWithoutPlayers
C_AddOns=oldAddOns

-- Darkspear icons must render even when outside the BG with neither pins nor POI data.
WorldMapFrame.EnumeratePinsByTemplate=function() return function() end end
C_AreaPoiInfo.GetAreaPOIInfo=function() return nil end
for _,point in ipairs(K.maps[2524].points) do point.liveX=nil; point.liveY=nil end
K.SetDemo(true,2524)
for i,point in ipairs(K.maps[2524].points) do
    assert(K.pins[i]:IsShown() and K.pins[i].emblem:IsShown(),point.name.." missing from Darkspear preview")
    assert(K.MarkerPosition(2524,point)==(point.x or point.fallbackX))
end
print('PASS Darkspear preview: four visible emblems without native pins or POI coordinates')

local flag=K.pins[#K.maps[2524].points]
assert(flag.point.id=="centerflag" and not K.captureTracks.centerflag)
flag.scripts.OnClick(flag)
assert(K.action:IsShown() and K.action.point.id=="centerflag")
K.Send(2524,"centerflag","help",3)
assert(K.sim.reports["2524:centerflag"].help.count==3)

K.SetDemo(true,1459)
K.Send(1459,"icewing","help",3)
K.Send(1459,"icewing","defend",2)
K.Send(1459,"icewing","target",0)
for i,point in ipairs(K.maps[1459].points) do
    if point.id=="icewing" then
        local text=K.pins[i].help:GetText()
        assert(text:find("Help: 0/3",1,true) and text:find("Defend: 0/2",1,true) and text:find("TARGET",1,true))
        assert(text:find("~5:01",1,true), "AV timer must coexist with shared reports")
    end
end

K.db.warCries=true
K.db.hudVisible=true
K.db.hudCollapsed=false
for _, mapID in ipairs({1461,1460,1459,2524}) do
    K.SetDemo(true,mapID)
    assert(K.hud.warCryButton:IsShown())
    K.hud.warCryButton.scripts.OnClick()
    assert(K.warCryMenu:IsShown() and #K.warCryMenu.buttons==4)
    local before=#sent
    local button=K.warCryMenu.buttons[1]
    assert(clickMacro(button)==nil)
    assert(#sent==before and not K.warCryMenu:IsShown())
end
-- The connected character controls the cry even when the BG faction differs.
local oldFactionGroup = UnitFactionGroup
local oldPlayerFactionGroup = GetPlayerFactionGroup
GetPlayerFactionGroup = function() return "Alliance" end
for faction, expected in pairs({Alliance="For the Alliance!", Horde="For the Horde!"}) do
    UnitFactionGroup = function(unit) if unit=="player" then return faction end end
    K.hud.warCryButton.scripts.OnClick()
    assert(K.warCryMenu.buttons[1].cry==expected)
    K.warCryMenu:Hide()
end
UnitFactionGroup, GetPlayerFactionGroup = oldFactionGroup, oldPlayerFactionGroup
K.db.warCries=false
K.RefreshHUD()
assert(not K.hud.warCryButton:IsShown())

K.db.warCries=true
K.SetDemo(true,1461)
K.db.hudCollapsed=true
K.RefreshHUD()
assert(K.hud.warCryButton:IsShown() and K.hud.tacticsButton:IsShown())
K.hud.tacticsButton.scripts.OnClick()
local cryMenu=K.warCryMenu
assert(cryMenu.tactics:IsShown() and not cryMenu.cries:IsShown())
local beforeTactics=#sent
assert(clickMacro(cryMenu.tacticsButtons[1])==nil)
assert(#sent==beforeTactics and not next(K.sim.reports) and not cryMenu:IsShown())

-- Left-click submits a nearby yell immediately in either menu.
K.SetDemo(false)
local previousLive=K.live
K.live=K.Model.New()
K.hud.warCryButton.scripts.OnClick()
local cryButton=cryMenu.buttons[2]
SLASH_YELL1="/crier"
assert(clickMacro(cryButton)=="/crier [KORD] To battle!")
assert(#sent==beforeTactics)
assert(not cryMenu:IsShown())
K.hud.tacticsButton.scripts.OnClick()
prefixToggle.scripts.OnClick()
calloutToggle.scripts.OnClick()
assert(clickMacro(cryMenu.tacticsButtons[1])=="/crier Focus heals!")
calloutToggle.scripts.OnClick()
prefixToggle.scripts.OnClick()
assert(#sent==beforeTactics)
inCombat=true
K.hud.tacticsButton.scripts.OnClick()
assert(clickMacro(cryMenu.tacticsButtons[1])==nil)
assert(cryMenu:IsShown() and #sent==beforeTactics and K.lastChat=="YELL unavailable in combat")
assert(printed[#printed]:find("chat cannot be sent in combat.", 1, true))
cryMenu:Hide()
inCombat=false
SLASH_YELL1=nil
K.live=previousLive

-- Match the scoreboard by GUID and display the result on a modern portrait and plate.
K.demo=false; inBG=true; K.db.showRanks=true
local portraitParent, portrait, plate = frame(), frame(), frame()
portrait.GetParent=function() return portraitParent end
PlayerFrame=frame()
PlayerFrame.portrait=false
PlayerFrame.PlayerFrameContainer={PlayerPortrait=portrait}
plate.namePlateUnitToken="nameplate1"
C_NamePlate={GetNamePlates=function() return {plate} end}
UnitGUID=function(unit) return ({player="guid-a",nameplate1="guid-b"})[unit] end
GetNumBattlefieldScores=function() return 2 end
C_PvP={GetScoreInfo=function(index)
    return ({ {name="Alias-Realm",guid="guid-a",killingBlows=4,honorGained=200},
              {name="Opponent-Realm",guid="guid-b",killingBlows=20,honorGained=100} })[index]
end}
local firstBadge=#frames+1
K.RefreshRanks()
assert(frames[firstBadge]:IsShown() and frames[firstBadge].caption:GetText()=="#2")
assert(frames[firstBadge+2]:IsShown() and frames[firstBadge+2].caption:GetText()=="#1")
K.db.showRanks=false
K.RefreshRanks()
assert(not frames[firstBadge]:IsShown() and not frames[firstBadge+2]:IsShown())

SlashCmdList.KORD("ranks on")
assert(K.db.showRanks and K.RankStatus():find("Scoreboard players: 2",1,true))
SlashCmdList.KORD("ranks off")
assert(not K.db.showRanks)

-- A partially protected scoreboard must never produce a misleading ranking.
local publicScores=C_PvP.GetScoreInfo
C_PvP.GetScoreInfo=function(index)
    if index==2 then return {name="Opponent-Realm",killingBlows=999} end
    return publicScores(index)
end
issecretvalue=function(value) return value==999 end
SlashCmdList.KORD("ranks on")
assert(K.RankStatus():find("restricting",1,true))
assert(not frames[firstBadge]:IsShown() and not frames[firstBadge+2]:IsShown())
issecretvalue=nil
C_PvP.GetScoreInfo=publicScores
K.RefreshRanks()
assert(K.RankStatus():find("Scoreboard players: 2",1,true))

-- The capture band samples the icon's own transparent texture as it moves.
local mineEmblem=K.CreateEmblem(UIParent,26)
K.db.animations=true
now=0.35
K.PaintEmblem(mineEmblem,{faction="Alliance",contested=true},26,K.Point(1461,"mine"))
assert(mineEmblem.sweep:IsShown() and mineEmblem.sweep.texture==mineEmblem.gray.texture)
local startU=mineEmblem.sweep.texCoords[1]
now=0.7
mineEmblem.scripts.OnUpdate(mineEmblem)
assert(mineEmblem.sweep.texCoords[1]<startU and mineEmblem.sweep.texCoords[2]<1)

-- Only the art of recognized base pins is hidden and the original alpha is restored.
K.SetDemo(true,1461)
local basePin, unrelatedPin = frame(), frame()
local baseAlpha, unrelatedAlpha = 0.8, 1
basePin.poiInfo={areaPoiID=123,textureIndex=18}
basePin.Texture={GetAlpha=function() return baseAlpha end, SetAlpha=function(_,a) baseAlpha=a end}
unrelatedPin.poiInfo={areaPoiID=124,textureIndex=99}
unrelatedPin.Texture={GetAlpha=function() return unrelatedAlpha end, SetAlpha=function(_,a) unrelatedAlpha=a end}
basePin:Show(); unrelatedPin:Show()
WorldMapFrame.EnumeratePinsByTemplate=function(_,template)
    local pins=template=="AreaPOIPinTemplate" and {basePin,unrelatedPin} or {}
    local i=0
    return function() i=i+1; return pins[i] end
end
K.db.hideNativeObjectives=true
K.RefreshMap()
assert(baseAlpha==0 and unrelatedAlpha==1 and K.pins[2]:IsShown())
K.db.hideNativeObjectives=false
K.RefreshMap()
assert(baseAlpha==0.8 and unrelatedAlpha==1)

K.SetDemo(true,1459)
local originalAnchors={}
for i,point in ipairs(K.maps[1459].points) do
    originalAnchors[i]=table.concat(K.baseTray.buttons[i].anchor,",")
    K.captureTracks[point.id]={faction=i%2==0 and "Horde" or "Alliance",contested=true}
end
K.RefreshMinimapBases()
for i,anchor in ipairs(originalAnchors) do
    assert(table.concat(K.baseTray.buttons[i].anchor,",")==anchor)
end

K.SetDemo(true,1459)
for i,point in ipairs(K.maps[1459].points) do
    if point.id=="icewing" then
        assert(K.baseTray.buttons[i].signal:GetText():find("~5:01",1,true))
    elseif point.id=="towerpoint" then
        assert(K.baseTray.buttons[i].destroyed:IsShown() and K.pins[i].destroyed:IsShown())
        assert(not K.CaptureLabel("towerpoint",true))
    elseif point.id=="eastfrostwolf" then
        assert(K.baseTray.buttons[i].title:GetText()=="East Tower")
    elseif point.id=="westfrostwolf" then
        assert(K.baseTray.buttons[i].title:GetText()=="West Tower")
    end
end
K.demo=false; K.CurrentMap=function() return 1459 end
K.ResetCaptures()
C_AreaPoiInfo.GetAreaPOIForMap=function() return {110} end
C_AreaPoiInfo.GetAreaPOIInfo=function() return {name="Tour de test",textureIndex=53,
    position={GetXY=function() return 0.502,0.653 end}} end
now=10; K.PollCaptures()
assert(K.captureTracks.towerpoint.destroyed and not K.captureTracks.towerpoint.contested)


C_AreaPoiInfo.GetAreaPOIInfo=function() return {name="Tower Point",textureIndex=9,
    position={GetXY=function() return 0.502,0.653 end}} end
K.ResetCaptures()
now=20; K.PollCaptures()
K.RefreshMinimapBases()
local towerButton
for i, point in ipairs(K.maps[1459].points) do
    if point.id=="towerpoint" then towerButton=K.baseTray.buttons[i] end
end
assert(towerButton.signal:GetText():find("--:--",1,true))
C_AreaPoiInfo.GetAreaPOISecondsLeft=function() return nil end
C_AreaPoiInfo.GetAreaPOITimeLeft=function() return 2 end
now=21; K.PollCaptures()
K.RefreshMinimapBases()
assert(towerButton.signal:GetText():find("~2:00",1,true))
now=22; K.PollCaptures()
K.RefreshMinimapBases()
assert(towerButton.signal:GetText():find("~1:59",1,true))

do
    local originalTracks, originalLive = K.captureTracks, K.live
    K.live = K.Model.New()
    K.captureTracks = {
        northbunker = {faction="Horde", contested=true, deadline=now+62, estimated=true},
        southbunker = {faction="Horde", contested=true},
        stonebunker = {faction="Horde", contested=true, deadline=now-1},
        icewing = {destroyed=true},
        towerpoint = {faction="Alliance", contested=true, deadline=now+38},
        eastfrostwolf = {faction="Alliance", contested=true, deadline=now+90, estimated=true},
        stormpike = {faction="Horde", contested=true, deadline=now+55},
    }
    K.db.hudVisible, K.db.hudCollapsed = true, false
    K.RefreshHUD()
    local announce = K.hud.towerAnnouncements
    assert(announce:IsShown() and K.hud.scroll.anchor[3] == -110)
    local networkBefore = #sent
    assert(clickMacro(announce.Alliance) == "/i [KORD] Alliance bunkers fall in: North Bunker ~1:02")
    prefixToggle.scripts.OnClick()
    calloutToggle.scripts.OnClick()
    assert(clickMacro(announce.Horde) == "/i Horde towers ETA: Tower Point 0:38, East Frostwolf Tower ~1:30")
    calloutToggle.scripts.OnClick()
    prefixToggle.scripts.OnClick()
    inCombat = true
    assert(clickMacro(announce.Horde) == nil and K.lastChat == "INSTANCE_CHAT unavailable in combat")
    inCombat = false
    K.demo, K.demoMap = true, 1459
    assert(clickMacro(announce.Alliance) == nil and printed[#printed]:find("[SIMULATION]", 1, true))
    K.demo = false
    K.captureTracks.northbunker.deadline = now
    assert(clickMacro(announce.Alliance) == nil and printed[#printed]:find("No active destruction timers", 1, true))
    assert(#sent == networkBefore)
    K.captureTracks, K.live = originalTracks, originalLive
end

K.SetDemo(true,1460)
assert(not K.hud.towerAnnouncements:IsShown() and K.hud.scroll.anchor[3] == -51)
assert(K.baseTray.buttons[1].emblem.gray.texture:find("CenterFlag",1,true))
assert(K.baseTray.buttons[3].emblem.gray.texture:find("CenterFlag",1,true))
assert(K.baseTray.buttons[1].emblem.scripts.OnUpdate and not K.baseTray.buttons[3].emblem.scripts.OnUpdate)
K.demo=false; K.CurrentMap=function() return 1460 end
K.ResetCaptures()
event("CHAT_MSG_BG_SYSTEM_HORDE","Le drapeau de l’Alliance a été ramassé par Test !")
assert(K.WarsongFlagStatus("Alliance")=="Taken")
event("CHAT_MSG_BG_SYSTEM_HORDE","Test captured the Alliance flag!")
assert(K.WarsongFlagStatus("Alliance")=="Scored")
now=now+5
assert(not K.WarsongFlagStatus("Alliance"))
event("CHAT_MSG_BG_SYSTEM_ALLIANCE","The Horde flag was picked up by Test!")
assert(K.WarsongFlagStatus("Horde")=="Taken")
event("CHAT_MSG_BG_SYSTEM_NEUTRAL","The flags are now placed at their bases.")
assert(K.WarsongFlagStatus("Horde")=="At base")
event("CHAT_MSG_BG_SYSTEM_ALLIANCE","The Horde flag was picked up by Test!")
event("CHAT_MSG_BG_SYSTEM_HORDE","The Horde flag was returned to its base.")
assert(K.WarsongFlagStatus("Horde")=="At base")

K.db.hudVisible=true; K.db.hudCollapsed=false; K.db.warCries=true
local liveBeforeFlagCalls = K.live
K.live = K.Model.New()
K.SetDemo(true,1460)
local carrierRow=K.hud.flagRows.Alliance
local quickFlags=K.nearbySignal
assert(quickFlags:IsShown() and quickFlags.flagCalls:IsShown() and not quickFlags.enemyButtons[1]:IsShown())
local beforeFlagCalls = #sent
do
    local actions = quickFlags.warsongButtons
    K.db.chat = true
    assert(quickFlags.title:GetText() == "Our flag taken" and actions.exit[1]:IsShown())
    assert(clickMacro(actions.exit[1]) == nil and #sent == beforeFlagCalls)
    assert(quickFlags.hint:GetText() == "Tunnel · 0s ago")
    K.demo=false
    K.db.hudVisible = false
    K.RefreshHUD()
    assert(not K.hud:IsShown() and quickFlags:IsShown())
    assert(clickMacro(actions.exit[2]) == "/i [KORD] Enemy flag carrier leaving our base through ramp!")
    assert(K.WarsongExitLabel("Alliance") == "Ramp · 0s ago")
    now = now + 20
    K.RefreshNearbySignal()
    assert(quickFlags.hint:GetText() == "Report exit")
    K.SetMute("Friend-Realm", false)
    event("CHAT_MSG_ADDON","KORD1","W1;Alliance;exit;Graveyard","INSTANCE_CHAT","Friend-Realm")
    assert(quickFlags.hint:GetText() == "Graveyard · 0s ago")
    inCombat = true
    K.RefreshNearbySignal()
    assert(quickFlags.hint:GetText() == "Chat locked" and not clickMacro(actions.exit[3]))
    inCombat = false
    event("CHAT_MSG_BG_SYSTEM_ALLIANCE", "The Horde flag was picked up by Self!")
    assert(quickFlags.warsongMode == "carrier" and not actions.exit[1]:IsShown())
    assert(clickMacro(actions.exit[1]) == nil)
    assert(clickMacro(actions.carrier[1]) == "/i [KORD] Escort me! I have their flag.")
    assert(clickMacro(actions.carrier[2]) == "/i [KORD] Our flag carrier needs a healer!")
    K.db.hudVisible = true
    K.RefreshHUD()
    local roles = K.hud.rolesRow
    assert(roles:IsShown() and roles.Escort.caption:GetText() == "Escort · 0")
    roles.Escort.scripts.OnClick()
    assert(roles.Escort.caption:GetText() == "Escort · 1 (you)")
    event("CHAT_MSG_ADDON","KORD1","W1;Alliance;role;Return","INSTANCE_CHAT","Friend-Realm")
    assert(roles.Return.caption:GetText() == "Return · 1")
    roles.Return.scripts.OnClick()
    assert(roles.Escort.caption:GetText() == "Escort · 0" and roles.Return.caption:GetText() == "Return · 2 (you)")
    roles.Return.scripts.OnClick()
    assert(roles.Return.caption:GetText() == "Return · 1")
    event("CHAT_MSG_BG_SYSTEM_HORDE", "The Alliance flag was dropped by Test!")
    event("CHAT_MSG_BG_SYSTEM_ALLIANCE", "The Alliance flag was returned to its base.")
    assert(quickFlags.title:GetText() == "You can score!" and not roles:IsShown())
    now = now + 3
    event("CHAT_MSG_BG_SYSTEM_ALLIANCE", "The Alliance flag was returned to its base.")
    now = now + 1
    K.RefreshNearbySignal()
    assert(quickFlags.title:GetText() == "You have their flag")
    GetPlayerFactionGroup = function() return "Horde" end
    K.RefreshNearbySignal()
    assert(quickFlags.warsongMode == "exit")
    event("CHAT_MSG_BG_SYSTEM_ALLIANCE", "The Horde flag was dropped by Self!")
    assert(K.WarsongFlagStatus("Horde") == "Dropped")
    assert(not quickFlags:IsShown() and actions.returnFlag == nil)
    event("CHAT_MSG_BG_SYSTEM_ALLIANCE", "The Horde flag was returned to its base.")
    assert(not quickFlags:IsShown())
    GetPlayerFactionGroup = nil
end
K.db.hudVisible = true
K.SetDemo(true,1460)
carrierRow=K.hud.flagRows.Alliance
assert(carrierRow:IsShown() and carrierRow.detail:GetText()=="Being carried")
local sentBeforeCarrier=#sent
assert(clickMacro(carrierRow.action) == nil)
assert(#sent==sentBeforeCarrier)
K.demo = false
assert(clickMacro(carrierRow.action) == "/yell [KORD] " .. carrierRow.cry)
assert(K.lastChat == "YELL macro invoked" and #sent==sentBeforeCarrier)
K.live = liveBeforeFlagCalls
K.SetDemo(true,1461)
assert(not carrierRow:IsShown())

do
    K.demo = false
    K.CurrentMap = function() return 1461 end
    K.live = K.Model.New()
    K.db.chat = true
    local x, y = 0.60, 0.60
    C_Map = {
        GetPlayerMapPosition = function(mapID, unit)
            assert(mapID == 1461 and unit == "player")
            return {GetXY = function() return x, y end}
        end,
        GetMapWorldSize = function() return 1000, 1000 end,
    }
    K.RefreshNearbySignal()
    local panel = K.nearbySignal
    assert(panel:IsShown() and panel.title:GetText() == "Farm")
    local enemies, clean = panel.enemyButtons[3], panel.enemyButtons[#panel.enemyButtons]
    assert(clickMacro(enemies) == "/i [KORD] Farm: 3 enemies")
    assert(K.live.reports["1461:farm"].enemies.count == 3)
    inCombat = true
    K.RefreshNearbySignal()
    assert(panel.hint:GetText() == "Chat locked" and not enemies.enabled and not clean.enabled)
    assert(clickMacro(enemies) == nil)
    K.db.chat = false
    K.RefreshNearbySignal()
    assert(enemies.enabled and panel.hint:GetText() == "Signal Enemies")
    K.db.chat = true
    inCombat = false
    K.RefreshNearbySignal()
    assert(enemies.enabled and clean.enabled)
    assert(clickMacro(clean) == "/i [KORD] Farm: clear")
    x = 0.68
    K.RefreshNearbySignal()
    assert(panel:IsShown(), "use a wider exit radius")
    x, y = 0.59, 0.30
    assert(clickMacro(enemies) == nil, "do not send to a different objective than the one shown at click")
    assert(panel.title:GetText() == "Mine")
    assert(clickMacro(enemies) == "/i [KORD] Mine: 3 enemies")
    x, y = 0.01, 0.01
    K.RefreshNearbySignal()
    assert(not panel:IsShown())
    x, y = 0.60, 0.60
    K.db.nearbySignals = false
    K.RefreshNearbySignal()
    assert(not panel:IsShown())
    K.db.nearbySignals = true
    C_Map.GetPlayerMapPosition = function() return nil end
    K.RefreshNearbySignal()
    assert(not panel:IsShown())
    print("PASS nearby signals: range, objective switches, shared actions and unavailable coordinates")

    K.CurrentMap = function() return 1459 end
    local zone = "Cimetière Foudrepique"
    GetSubZoneText = function() return zone end
    K.RefreshNearbySignal()
    assert(panel:IsShown() and panel.title:GetText() == "Stormpike Graveyard")
    assert(clickMacro(enemies) == "/i [KORD] Stormpike Graveyard: 3 enemies")
    zone = "Vallée d'Alterac"
    GetMinimapZoneText = function() return "Icewing Bunker" end
    K.RefreshNearbySignal()
    assert(panel:IsShown() and panel.title:GetText() == "Icewing Bunker")
    GetMinimapZoneText = GetSubZoneText
    K.RefreshNearbySignal()
    assert(not panel:IsShown(), "a generic battleground name cannot identify an objective")
    GetSubZoneText, GetMinimapZoneText = nil, nil
    print("PASS Alterac nearby signals: localized subzone and minimap fallback without coordinates")
end

do
    K.CurrentMap = function() return 2524 end
    K.ResetCaptures()
    K.live = K.Model.New()
    local left, right, score, active = 0, 0, 0, false
    C_PvP.IsMatchActive = function() return active end
    C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo = function(id)
        assert(id == 7860)
        return {
            leftIcons = {{iconState=2, state2Tooltip="Campement"}, {iconState=left, state2Tooltip=""}},
            rightIcons = {{iconState=right, state2Tooltip=""}},
        }
    end
    C_UIWidgetManager.GetDoubleStatusBarWidgetVisualizationInfo = function(id)
        assert(id == 7467)
        return {leftBarValue=score, rightBarValue=0}
    end
    local function step(time)
        now = time
        K.PollCaptures()
        K.RefreshNearbySignal()
        K.RefreshMinimapBases()
    end
    local panel = K.nearbySignal
    local calls = panel.flagCalls
    step(100)
    assert(not panel:IsShown())
    active = true
    step(101)
    assert(panel:IsShown() and calls.Get:IsShown() and not calls.Protect:IsShown())
    prefixToggle.scripts.OnClick()
    calloutToggle.scripts.OnClick()
    assert(clickMacro(calls.Get) == "/i Grab flag mid!")
    calloutToggle.scripts.OnClick()
    prefixToggle.scripts.OnClick()
    left = 1
    step(102)
    assert(not calls.Get:IsShown() and clickMacro(calls.Catch) == nil)
    assert(clickMacro(calls.Protect) == "/i [KORD] Protect our flag carrier!")
    left = 0
    step(103)
    assert(not panel:IsShown())
    assert(K.baseTray.buttons[5].signal:GetText():find("~0:12", 1, true))
    score = 75
    step(104)
    assert(K.baseTray.buttons[5].signal:GetText():find("~0:23", 1, true))
    step(126)
    assert(not panel:IsShown() and clickMacro(calls.Get) == nil)
    step(127)
    assert(calls.Get:IsShown() and panel:IsShown())
    assert(not K.baseTray.buttons[5].signal:GetText():find("~", 1, true))
    right = 1
    step(128)
    assert(clickMacro(calls.Catch) == "/i [KORD] Catch the enemy flag carrier!")
    assert(clickMacro(calls.Recover) == "/i [KORD] Let's get the flag back!")
    right = 0
    step(129)
    step(140)
    assert(not panel:IsShown())
    step(141)
    assert(panel:IsShown() and calls.Get:IsShown())
    active = false
    step(142)
    assert(not panel:IsShown())
    print("PASS Darkspear quick flag calls: carrier faction, drop and capture respawns, and match end")
end

for _, mapID in ipairs({1461, 2524}) do
    K.SetDemo(true, mapID)
    local point = K.maps[mapID].points[1]
    K.captureTracks[point.id] = {faction="Horde", contested=true, deadline=now+35, estimated=true}
    K.RefreshHUD()
    local button = K.baseTray.buttons[1]
    assert(button.signal:GetText():find("|cffff8888~0:35|r", 1, true))
    assert(button.signal.anchor[1] == "BOTTOM" and button.signal.anchor[2] == button.emblem and button.signal.anchor[3] == "TOP")
    assert(K.hud.empty:IsShown() and K.hud.empty:GetText() == 'No active signals.')
    K.captureTracks[point.id].contested = false
    K.RefreshMinimapBases()
    assert(button.signal:GetText() == "")
end
print("PASS Arathi and Darkspear countdowns above objective icons")

do
    K.demo = false
    K.db.nearbySignals = true
    K.live = K.Model.New()
    local mapID
    K.CurrentMap = function() return mapID end
    C_Map.GetPlayerMapPosition = function() return nil end
    local states = {Inactive=0, Waiting=1, StartUp=2, Engaged=3, Complete=5}
    Enum = Enum or {}
    Enum.PvPMatchState = states
    local state = states.Waiting
    C_PvP.GetActiveMatchState = function() return state end
    local panel = K.nearbySignal
    local greeting
    local actualDarkspearFlagStatus = K.DarkspearFlagStatus
    K.DarkspearFlagStatus = function() return "Ready" end
    for _, id in ipairs({1460, 1461, 1459, 2524}) do
        mapID = id
        K.RefreshNearbySignal()
        assert(panel:IsShown() and panel.greeting:IsShown())
        assert(panel.greeting.caption:GetText() == 'Hello team!')
        for index, plan in ipairs(panel.plans) do
            assert(plan:IsShown() and clickMacro(plan) == '/i [KORD] ' .. K.openingPlans[mapID][index])
        end
        assert(not rawget(panel, "motivation") and not rawget(panel, "joke"))
        assert(not panel.flagCalls:IsShown() and not panel.flagCalls.Get:IsShown())
        local nextGreeting = clickMacro(panel.greeting)
        assert(nextGreeting and nextGreeting:sub(1, 3) == '/i ' and not nextGreeting:find('[KORD]', 1, true))
        assert(nextGreeting ~= greeting, 'consecutive matches must get different greetings')
        greeting = nextGreeting
    end

    state = states.StartUp
    K.RefreshNearbySignal()
    assert(panel.greeting:IsShown() and not panel.flagCalls.Get:IsShown())
    assert(clickMacro(panel.flagCalls.Get) == nil)
    C_ChatInfo.SendChatMessage = function() return false end
    assert(clickMacro(panel.greeting, function() event('ADDON_ACTION_BLOCKED', 'KORD') end) == greeting)
    local draft = K.instanceChatDraft
    assert(draft:IsShown() and draft.input:GetText() == greeting)
    event('PLAYER_REGEN_DISABLED')
    assert(not draft:IsShown())
    C_ChatInfo.SendChatMessage = nil
    for _ = 1, 12 do assert(clickMacro(panel.greeting) == greeting) end

    state = states.Engaged
    assert(clickMacro(panel.greeting) == nil, 'recheck the match state before the UI refreshes')
    assert(clickMacro(panel.plans[1]) == nil)
    K.RefreshNearbySignal()
    assert(panel:IsShown() and not panel.greeting:IsShown() and panel.flagCalls.Get:IsShown())
    assert(not panel.plans[1]:IsShown() and not panel.plans[2]:IsShown())
    assert(clickMacro(panel.flagCalls.Get) == "/i [KORD] Let's get the flag at mid!")
    state = states.Waiting
    assert(clickMacro(panel.flagCalls.Get) == nil, 'block a stale flag button during preparation')
    K.DarkspearFlagStatus = actualDarkspearFlagStatus

    mapID = 1461
    C_Map.GetPlayerMapPosition = function() return {GetXY = function() return 0.60, 0.60 end} end
    K.RefreshNearbySignal()
    assert(panel.greeting:IsShown() and not panel.enemyButtons[1]:IsShown())
    state = states.Engaged
    K.RefreshNearbySignal()
    assert(panel:IsShown() and panel.enemyButtons[1]:IsShown() and not panel.greeting:IsShown())
    C_Map.GetPlayerMapPosition = function() return nil end
    K.RefreshNearbySignal()
    assert(not panel:IsShown())

    state = states.Waiting
    K.db.nearbySignals = false
    K.RefreshNearbySignal()
    assert(not panel:IsShown() and clickMacro(panel.greeting) == nil)
    K.db.nearbySignals = true
    K.RefreshNearbySignal()
    assert(panel.greeting:IsShown())
    K.SetDemo(true, 1461)
    assert(not panel.greeting:IsShown() and clickMacro(panel.greeting) == nil)
    K.demo = false
    mapID = nil
    K.RefreshNearbySignal()
    assert(not panel:IsShown() and clickMacro(panel.greeting) == nil)
    print('PASS pre-match greeting and Darkspear flag availability by phase')
end

do
    assert(K.ArathiBasesToWin(0, 2000, 0, 2000) == 3)
    assert(K.ArathiBasesToWin(1700, 2000, 1600, 2000) == 2)
    assert(K.ArathiBasesToWin(0, 2000, 1999, 2000) == 5)
    assert(not K.ArathiBasesToWin(2000, 2000, 1900, 2000))
    local switches, eta = {}, nil
    for _, frame in ipairs(frames) do
        local caption = rawget(frame, 'caption')
        if caption and caption:GetText() == 'KORD: ON' and frame.anchor[1] == 'TOPLEFT' then switches[#switches + 1] = frame end
        if frame:GetText() == 'ETA' then eta = frame.parent end
    end
    assert(#switches == 4 and eta)
    local mapID = 1461
    K.CurrentMap = currentMapForInstance
    GetInstanceInfo = function() return '', '', 0, '', 0, 0, false, K.maps[mapID].instance end
    inBG = true
    K.demo = false
    K.live = K.Model.New()
    K.db.chat, K.db.hudVisible, K.db.hudCollapsed = true, true, false
    K.db.hideNativeObjectives = true
    WorldMapFrame.GetMapID = function() return mapID end
    WorldMapFrame.EnumeratePinsByTemplate = function(_, template)
        local nextPin = template == 'AreaPOIPinTemplate' and basePin or nil
        return function() local pin = nextPin; nextPin = nil; return pin end
    end
    C_Map.GetPlayerMapPosition = function() return {GetXY = function() return 0.60, 0.60 end} end
    C_PvP.GetActiveMatchState = function() return Enum.PvPMatchState.Engaged end
    UIWidgetTopCenterContainerFrame = frame()
    Enum.UIWidgetVisualizationType = {DoubleStatusBar=2}
    C_UIWidgetManager.GetTopCenterWidgetSetID = function() return 1 end
    C_UIWidgetManager.GetAllWidgetsBySetID = function() return {{widgetType=2, widgetID=1}} end
    C_UIWidgetManager.GetDoubleStatusBarWidgetVisualizationInfo = function()
        return {shownState=1, leftBarValue=200, rightBarValue=100, leftBarMax=2000, rightBarMax=2000}
    end
    WorldMapFrame:Show()
    K.RefreshMap(); K.RefreshHUD(); K.RefreshNearbySignal(); K.RefreshETA()
    K.OpenObjectives()
    K.OpenAction(K.pins[5])
    K.OpenOrders('friend-realm')
    assert(K.hud:IsShown() and K.nearbySignal:IsShown() and K.pins[5]:IsShown() and eta:IsShown())
    assert(K.objectives:IsShown() and K.action:IsShown() and K.orders:IsShown() and baseAlpha == 0)
    local mapSwitch
    for _, candidate in ipairs(frames) do
        if rawget(candidate, "anchor") and candidate.anchor[1] == "TOPRIGHT" and candidate.anchor[2] == WorldMapFrame
            and rawget(candidate, "caption") and candidate.caption:GetText() == "KORD: ON" then
            mapSwitch = candidate
            break
        end
    end
    assert(mapSwitch and mapSwitch:IsShown())
    local ab = switches[1]
    mapSwitch.scripts.OnClick(mapSwitch)
    assert(mapSwitch:IsShown() and mapSwitch.caption:GetText() == "KORD: OFF")
    assert(ab.caption:GetText() == 'KORD: OFF' and saved.bgOptions[1461].enabled == false)
    assert(K.CurrentMap() == nil and K.CurrentMap(true) == 1461)
    assert(not K.hud:IsShown() and not K.nearbySignal:IsShown() and not K.pins[5]:IsShown() and not eta:IsShown())
    assert(not K.objectives:IsShown() and not K.action:IsShown() and not K.orders:IsShown() and baseAlpha == 0.8)
    assert(K.minimapButton:IsShown() and K.SetDemo(true, 1461) == false and not K.demo)

    local sentBefore, receivedBefore = #sent, K.sync.received
    assert(clickMacro(K.action.cleanButton) == nil)
    assert(not K.SendOrder('friend-realm', 1461, 'farm', 'defend', false))
    event('CHAT_MSG_ADDON', 'KORD1', '1;disabled;1461;farm;enemies;3', 'INSTANCE_CHAT', 'Friend-Realm')
    assert(#sent == sentBefore and K.sync.received == receivedBefore and not next(K.live.reports))

    for index, id in ipairs({1460, 1459, 2524}) do
        mapID = id
        local switch = switches[index + 1]
        assert(K.CurrentMap() == id and switch.caption:GetText() == 'KORD: ON')
        switch.scripts.OnClick(switch)
        assert(K.CurrentMap() == nil and saved.bgOptions[id].enabled == false)
        switch.scripts.OnClick(switch)
        assert(K.CurrentMap() == id and saved.bgOptions[1461].enabled == false)
    end
    mapID = 947
    K.RefreshMap()
    assert(not mapSwitch:IsShown())
    mapID = 1461
    K.RefreshMap()
    assert(mapSwitch:IsShown() and mapSwitch.caption:GetText() == "KORD: OFF")
    ab.scripts.OnClick(ab)
    assert(mapSwitch.caption:GetText() == "KORD: ON")
    assert(K.CurrentMap() == 1461 and K.hud:IsShown() and K.pins[5]:IsShown() and eta:IsShown())
    assert(K.SetDemo(true, 1461) and K.demo)
    ab.scripts.OnClick(ab)
    assert(not K.demo and not K.hud:IsShown() and not K.pins[5]:IsShown())
    ab.scripts.OnClick(ab)
    print('PASS battleground switches: four independent settings, panels and native icons, preview, ETA and chat gates')
end

do
    K.CurrentMap = function() return 1459 end
    K.demo = false
    local alliance, horde = KORDAllianceTowerTimer, KORDHordeTowerTimer
    local heading = KORDTowerTimerHeading
    local towerRow = KORDAlteracTowerRow
    local order = {"stonebunker", "icewing", "southbunker", "northbunker",
        "icebloodtower", "towerpoint", "westfrostwolf", "eastfrostwolf"}
    assert(#towerRow.icons == #order)
    for index, entry in ipairs(towerRow.icons) do
        assert(entry.point.id == order[index])
        local side = index <= 4 and -1 or 1
        local group = entry.icon.anchor[2]
        assert(group.anchor[2] == towerRow and group.anchor[4] == side * 146.5)
        assert(entry.icon.anchor[4] == side * (((index - 1) % 4) - 1.5) * 23)
    end
    towerRow.icons[1].icon.scripts.OnEnter(towerRow.icons[1].icon)
    assert(GameTooltip:GetText() == "Stonehearth Bunker")
    towerRow.icons[1].icon.scripts.OnLeave()
    local allianceText, hordeText
    for _, candidate in ipairs(frames) do
        if candidate.parent == alliance then allianceText = candidate end
        if candidate.parent == horde then hordeText = candidate end
    end

    K.captureTracks = {
        icewing = {destroyed = true},
        northbunker = {contested = true, deadline = now + 30},
        southbunker = {contested = true, deadline = now + 72, estimated = true},
        towerpoint = {destroyed = true},
        icebloodtower = {contested = true, deadline = now + 46},
        eastfrostwolf = {contested = true, deadline = now + 0.1},
        westfrostwolf = {destroyed = true},
    }
    K.RefreshETA()
    assert(towerRow:IsShown() and towerRow.icons[2].icon.destroyed:IsShown())
    assert(heading:IsShown() and not alliance:IsShown() and horde:IsShown() and hordeText:GetText() == "0:46")
    assert(horde.anchor[2] == towerRow.icons[5].icon.anchor[2] and horde.anchor[3] == "TOP")
    K.captureTracks.stonebunker = {contested = true}
    K.RefreshETA()
    assert(not alliance:IsShown(), "an unknown deadline might belong to the last bunker")
    K.captureTracks.stonebunker.deadline = now + 21
    K.RefreshETA()
    assert(alliance:IsShown() and allianceText:GetText() == "~1:12")
    assert(alliance.anchor[2] == towerRow.icons[1].icon.anchor[2])
    assert(alliance.anchor[4] == 0 and horde.anchor[4] == 0 and alliance.anchor[5] == horde.anchor[5])
    K.captureTracks.southbunker = {destroyed = true}
    K.RefreshETA()
    assert(allianceText:GetText() == "0:30" and alliance.anchor[2] == towerRow.icons[1].icon.anchor[2])
    K.captureTracks.northbunker = {contested = false}
    K.RefreshETA()
    assert(not alliance:IsShown(), "a defended bunker cancels the group countdown")
    K.captureTracks.icebloodtower = {destroyed = true}
    now = now + 1
    K.RefreshETA()
    assert(horde:IsShown() and hordeText:GetText() == "Confirming")
    K.captureTracks.eastfrostwolf = {destroyed = true}
    K.RefreshETA()
    assert(not horde:IsShown() and not heading:IsShown() and towerRow:IsShown())
    K.CurrentMap = function() return 1461 end
    K.RefreshETA()
    assert(not towerRow:IsShown())
    K.CurrentMap = function() return 1459 end
    print("PASS Alterac tower timers: separate factions, latest deadline, defense and destruction")
end

do
    local x, y = 0.423, 0.129
    C_Map.GetPlayerMapPosition = function()
        return { GetXY = function() return x, y end }
    end
    GetLocale = function() return "frFR" end
    K.RefreshNearbySignal()
    local bossButton
    for _, candidate in ipairs(frames) do
        if rawget(candidate, "caption") and candidate.caption:GetText() == "Target Vanndar" then
            bossButton = candidate
            break
        end
    end
    assert(bossButton and bossButton:IsShown())
    assert(bossButton.attributes.type1 == "macro")
    assert(bossButton.attributes.macrotext1 == "/targetexact Vanndar Foudrepique")
    inCombat = true
    x, y = 0.472, 0.870
    K.RefreshNearbySignal()
    assert(bossButton.attributes.macrotext1 == "/targetexact Vanndar Foudrepique")
    inCombat = false
    K.RefreshNearbySignal()
    assert(bossButton:IsShown() and bossButton.attributes.macrotext1 == "/targetexact Drek'Thar")
    x, y = 0.488, 0.405
    K.RefreshNearbySignal()
    assert(not bossButton:IsShown(), "captains must not show the final boss target button")
    GetLocale = nil
    print("PASS nearby boss targeting: French Vanndar, Drek'Thar, combat lockdown and captain exclusion")
end

do
    local mapID, dead = 1460, false
    K.CurrentMap = function() return mapID end
    K.demo = false
    K.db.nearbySignals = true
    C_Map.GetPlayerMapPosition = function() return nil end
    UnitIsDeadOrGhost = function(unit) assert(unit == "player"); return dead end
    local panel = K.nearbySignal
    event("PLAYER_ALIVE")
    assert(not panel.buffs:IsShown())
    dead = true
    event("PLAYER_DEAD")
    event("PLAYER_ALIVE")
    assert(not panel.buffs:IsShown(), "releasing as a ghost must not start the timer")
    mapID = nil
    event("PLAYER_ENTERING_WORLD", false, false)
    assert(not panel.buffs:IsShown(), "loading must not open the buff window")
    dead, mapID = false, 1460
    event("PLAYER_UNGHOST")
    local respawnAt = now
    assert(panel:IsShown() and panel.buffs:IsShown())
    assert(clickMacro(panel.buffs) == "/say [KORD] Could I get some buffs, please?")
    now = respawnAt + 19.9
    event("PLAYER_ALIVE")
    assert(panel.buffs:IsShown())
    now = respawnAt + 20
    assert(clickMacro(panel.buffs) == nil, "an expired button cannot send before the next refresh")
    K.RefreshNearbySignal()
    assert(not panel.buffs:IsShown() and not panel:IsShown())

    dead = true
    event("PLAYER_ENTERING_WORLD", false, false)
    assert(not panel.buffs:IsShown())
    dead = false
    event("PLAYER_ALIVE")
    assert(panel.buffs:IsShown())
    dead = true
    event("PLAYER_DEAD")
    assert(not panel.buffs:IsShown(), "another death immediately hides the request")
    dead = false
    event("PLAYER_UNGHOST")
    assert(panel.buffs:IsShown())
    mapID = nil
    event("PLAYER_ENTERING_WORLD")
    assert(not panel.buffs:IsShown() and clickMacro(panel.buffs) == nil)
    UnitIsDeadOrGhost = nil
    print("PASS respawn buffs: ghosts, live resurrection, 20-second expiry and reset on death or leaving")
end

do
    K.CurrentMap = function() return 1461 end
    K.buffRequest = { mapID = 1461, expires = now + 20 }
    local oldUnitFullName = UnitFullName
    local oldCount = GetNumGroupMembers
    UnitFullName = function(unit)
        if unit == "raid4" then return "Another", "Realm" end
        return oldUnitFullName(unit)
    end
    GetNumGroupMembers = function() return 4 end
    local distances = { raid2 = 25, raid3 = 120, raid4 = 119 }
    UnitDistanceSquared = function(unit) return distances[unit], distances[unit] ~= nil end
    UnitClass = function(unit) return "Test", unit == "raid3" and "MAGE" or "PRIEST" end
    C_Spell = { GetSpellName = function(id)
        return ({[1243] = "Mot de pouvoir : Robustesse", [21562] = "Prière de robustesse",
            [1459] = "Intelligence des Arcanes"})[id]
    end }
    local activeAura
    C_UnitAuras = { GetAuraDataByIndex = function(unit, index, filter)
        assert(unit == "player" and filter == "HELPFUL")
        if activeAura and index == 1 then return {name = activeAura, spellId = 9999} end
    end }
    local panel = K.nearbySignal
    K.RefreshNearbySignal()
    local fortitude = panel.nearbyBuffs.PRIEST
    SLASH_SAY1 = "/dire"
    assert(fortitude:IsShown() and not panel.nearbyBuffs.MAGE:IsShown() and not panel.buffs:IsShown())
    assert(clickMacro(fortitude) == "/dire [KORD] Friend-Realm, could I get Power Word: Fortitude, please?")
    activeAura = "Prière de robustesse"
    assert(clickMacro(fortitude) == nil, "recheck the player's buff before sending")
    K.RefreshNearbySignal()
    assert(not fortitude:IsShown() and panel.buffs:IsShown())
    activeAura = nil
    K.RefreshNearbySignal()
    distances.raid2 = nil
    assert(clickMacro(fortitude) == nil, "the current button must not redirect to another player")
    K.RefreshNearbySignal()
    assert(clickMacro(fortitude) == "/dire [KORD] Another-Realm, could I get Power Word: Fortitude, please?")
    now = now + 20
    assert(clickMacro(fortitude) == nil)
    K.RefreshNearbySignal()
    assert(not fortitude:IsShown())
    UnitFullName, GetNumGroupMembers = oldUnitFullName, oldCount
    SLASH_SAY1 = nil
    print("PASS local buff requests: nearest teammate, range boundary, localized aura and stale click validation")
end

do
    local playerClass, specGroup = "DRUID", 1
    UnitClass = function(unit)
        local class = ({raid2 = "PRIEST", raid3 = "PALADIN", raid4 = "MAGE"})[unit]
        return "Test", unit == "player" and playerClass or class
    end
    local oldUnitFullName, oldCount = UnitFullName, GetNumGroupMembers
    UnitFullName = function(unit)
        if unit == "raid4" then return "Mage", "Realm" end
        return oldUnitFullName(unit)
    end
    GetNumGroupMembers = function() return 4 end
    UnitDistanceSquared = function() return 25, true end
    C_SpecializationInfo = {
        GetActiveSpecGroup = function() return specGroup end,
        GetCombatConfigIDForSpecGroup = function(group) return group end,
    }
    C_Traits = {
        GetConfigInfo = function() return {treeIDs = {123}} end,
        GetGroupDisplayInfoByTreeID = function() return {{groupID = 5}, {groupID = 6}, {groupID = 7}} end,
        GetGroupCurrencyInfo = function(config)
            local points = config == 1 and {10, 0, 0} or {0, 20, 0}
            return {
                {traitNodeGroupID = 7, currencyInfos = {{spent = points[3]}}},
                {traitNodeGroupID = 5, currencyInfos = {{spent = points[1]}}},
                {traitNodeGroupID = 6, currencyInfos = {{spent = points[2]}}},
            }
        end,
    }
    local spells = {[1243] = "Fortitude", [14752] = "Spirit", [27681] = "Prayer of Spirit",
        [1459] = "Intellect", [19740] = "Might", [19742] = "Wisdom", [20217] = "Kings"}
    C_Spell.GetSpellName = function(id) return spells[id] end
    local auras = {}
    C_UnitAuras.GetAuraDataByIndex = function(_, index)
        if auras[index] then return {name = auras[index]} end
    end
    K.buffRequest = { mapID = 1461, expires = now + 20 }
    K.RefreshNearbySignal()
    local priest = K.nearbySignal.nearbyBuffs.PRIEST
    assert(clickMacro(priest) == "/say [KORD] Friend-Realm, could I get Power Word: Fortitude and Divine Spirit, please?")
    local nearby = K.NearbyBuffRecipients()
    assert(nearby.MAGE and nearby.PALADIN.buff.label == "Wisdom")
    auras = {"Prayer of Spirit"}
    assert(K.NearbyBuffRecipients().PRIEST.buff.label == "Fortitude")

    specGroup = 2
    nearby = K.NearbyBuffRecipients()
    assert(not nearby.MAGE and nearby.PALADIN.buff.label == "Might" and nearby.PRIEST.buff.label == "Fortitude")
    playerClass = "PALADIN"
    assert(K.NearbyBuffRecipients().PALADIN.buff.label == "Kings")
    auras = {"Fortitude", "Kings"}
    K.RefreshNearbySignal()
    assert(not priest:IsShown() and not K.nearbySignal.buffs:IsShown())
    UnitFullName, GetNumGroupMembers = oldUnitFullName, oldCount
    print("PASS buff profiles: active talent group, caster/physical/tank requests and existing group auras")
end

do
    local playerClass = "PRIEST"
    K.CurrentMap = function() return 1460 end
    K.buffRequest = nil
    K.demo = false
    K.db.nearbySignals = true
    C_PvP.GetActiveMatchState = function() return Enum.PvPMatchState.Engaged end
    UnitClass = function() return "Test", playerClass end
    local known = {[21562] = true, [1243] = true, [976] = true, [6346] = true, [25898] = true, [19742] = true}
    local names = {[21562] = "Prière de robustesse", [1243] = "Mot de pouvoir : Robustesse",
        [27681] = "Prière d’esprit", [27683] = "Prière de protection contre l’Ombre",
        [976] = "Protection contre l’Ombre", [6346] = "Gardien de peur",
        [25898] = "Bénédiction des rois supérieure", [19742] = "Bénédiction de sagesse"}
    C_SpellBook = {
        IsSpellKnown = function(id) return known[id] == true end,
        FindSpellBookSlotForSpell = function(name)
            if name == names[27681] then return 7 end
        end,
    }
    C_Spell.GetSpellName = function(id) return names[id] end
    C_Spell.GetSpellTexture = function(id) return id + 100000 end
    local row
    RegisterStateDriver = function(frame, state, condition)
        assert(state == "kordcombat" and condition == "[combat] combat; ready")
        row = frame
    end
    K.RefreshNearbySignal()
    assert(not row, "group buffs only appear after respawn")
    K.buffRequest = {mapID = 1460, expires = now + 20}
    K.RefreshNearbySignal()
    assert(row:IsShown() and #row.buttons == 4, "show one icon per learned buff effect")
    local fortitude, spirit = row.buttons[1], row.buttons[2]
    assert(fortitude.spellIcon.texture == 121562 and spirit.spellIcon.texture == 127681)
    assert(fortitude.attributes.macrotext1 == nil, "preparing icons must not arm a spell")
    SLASH_CAST1 = "/lancer"
    assert(clickMacro(fortitude) == "/lancer [nocombat,@player] " .. names[21562])
    assert(clickMacro(spirit) == "/lancer [nocombat,@player] " .. names[27681])
    assert(row.buttons[3].spell.id == 976 and row.buttons[4].spell.id == 6346)
    assert(clickMacro(row.buttons[3]) == "/lancer [nocombat,@target,help,nodead][nocombat,@player] " .. names[976])

    playerClass = "PALADIN"
    K.RefreshNearbySignal()
    assert(row.buttons[1].spell.id == 25898 and row.buttons[2].spell.id == 19742)
    assert(not row.buttons[3]:IsShown() and not row.buttons[4]:IsShown())
    assert(clickMacro(row.buttons[1]) == "/lancer [nocombat,@target,help,nodead][nocombat,@player] " .. names[25898])
    now = now + 20
    assert(clickMacro(row.buttons[1]) == nil, "an expired icon cannot cast before the next refresh")
    K.RefreshNearbySignal()
    assert(not row:IsShown())

    K.buffRequest = {mapID = 1460, expires = now + 20}
    K.RefreshNearbySignal()
    assert(row:IsShown())
    inCombat = true
    local runState = assert(loadstring("local self, newstate = ...\n" .. row.attributes["_onstate-kordcombat"]))
    runState(row, "combat")
    assert(clickMacro(row.buttons[1]) == nil and not row:IsShown())
    inCombat = false
    SLASH_CAST1 = nil
    print("PASS respawn buff spells: group priority, individual fallback, multiple buffs, class targeting and expiry")
end

do
    K.demo, inBG = false, true
    K.CurrentMap = function() return 1461 end
    K.ResetPeers()
    event("GROUP_ROSTER_UPDATE")
    K.ScanPeers()
    local nonce = sent[#sent][2]:match("^E1;H;1461;([%d%-]+);")
    assert(nonce and sent[#sent][3] == "INSTANCE_CHAT")
    event("CHAT_MSG_ADDON", "KORD1", "E1;A;1461;" .. nonce .. ";1.0.57;self-realm", "INSTANCE_CHAT", "Stranger-Realm")
    assert(#K.PeerList() == 0)
    event("CHAT_MSG_ADDON", "KORD1", "E1;A;1461;bad;1.0.57;self-realm", "INSTANCE_CHAT", "Friend-Realm")
    assert(#K.PeerList() == 0)
    event("CHAT_MSG_ADDON", "KORD1", "E1;A;1461;" .. nonce .. ";1.0.57;self-realm", "INSTANCE_CHAT", "Friend-Realm")
    assert(K.PeerList()[1].confirmed and sent[#sent][2]:match("^E1;C;"))
    K.ResetPeers()
    event("CHAT_MSG_ADDON", "KORD1", "E1;H;1461;abc;1.0.57;-", "INSTANCE_CHAT", "Friend-Realm")
    assert(K.PeerList()[1] and not K.PeerList()[1].confirmed and sent[#sent][2]:match("^E1;A;"))
    event("CHAT_MSG_ADDON", "KORD1", "E1;C;1461;abc;1.0.57;self-realm", "INSTANCE_CHAT", "Friend-Realm")
    assert(K.PeerList()[1].confirmed)
    now = now + 121
    assert(#K.PeerList() == 0)
    local networkBefore = #sent
    K.demo = true
    K.ScanPeers()
    assert(#sent == networkBefore)
    K.demo = false
    print("PASS KORD discovery: roster validation, matching challenge, two-way proof, expiry and simulation")
end

do
    K.CurrentMap = currentMapForInstance
    inBG = false
    K.db.hudVisible, K.db.nearbySignals = true, true
    K.db.bgOptions[1459].enabled = true
    K.db.panelAppearance = {hud={scale=1.2, alpha=0.6}, nearby={scale=0.9}, towers={scale=0.8, alpha=0.8}}
    local sentBefore = #sent
    WorldMapFrame:Hide()
    K.SetDemo(true, 1459, true)
    K.RefreshETA()
    assert(K.hud:IsShown() and K.hud.scale == 1.2 and K.hud.alpha == 0.6)
    assert(K.nearbySignal:IsShown() and K.nearbySignal.scale == 0.9 and K.nearbySignal.alpha == 1)
    assert(KORDAlteracTowerRow:IsShown() and KORDAlteracTowerRow.scale == 0.8 and KORDAlteracTowerRow.alpha == 0.8)
    assert(KORDTowerTimerHeading:IsShown() and not WorldMapFrame:IsShown())
    K.SetDemo(false)
    K.RefreshETA()
    assert(not K.appearancePreview and not K.nearbySignal:IsShown() and not KORDAlteracTowerRow:IsShown())
    assert(#sent == sentBefore)
    print('PASS display: independent scale, opacity and offline preview')
end

do
    K.CurrentMap = currentMapForInstance
    inBG = true
    K.db.bgOptions[1461].enabled = true
    event('PLAYER_ENTERING_WORLD')
    local model = K.Model
    local help = {serial='recap-help', map=1461, point='farm', kind='help', count=2}
    assert(model.Apply(K.live, help, 'friend-realm', now, nil, 30))
    local response = {serial='recap-way', map=1461, point='farm', kind='onwayhelp', count=0, reference='friend-realm/recap-help'}
    assert(model.Apply(K.live, response, K.Self(), now, nil, 30, true))
    response.kind, response.serial = 'arrivedhelp', 'recap-arrive'
    assert(model.Apply(K.live, response, K.Self(), now, nil, 30, true))
    response.serial = 'recap-arrive-again'
    assert(model.Apply(K.live, response, K.Self(), now, nil, 30, true))
    local sentBefore = #sent
    event('PVP_MATCH_COMPLETE')
    assert(K.matchRecap:IsShown() and K.lastMatchRecap.mapName == 'Arathi Basin')
    assert(K.lastMatchRecap.objectives == 1 and K.lastMatchRecap.answered == 1 and K.lastMatchRecap.arrivals == 1)
    K.matchRecap:Hide()
    event('PVP_MATCH_COMPLETE')
    assert(not K.matchRecap:IsShown())
    SlashCmdList.KORD('recap')
    assert(K.matchRecap:IsShown() and #sent == sentBefore)
    print('PASS match recap: accepted activity counted once, duplicate completion ignored, local reopening')
end

do
    local ids = {1461, 1460, 1459, 2524}
    local current = 1460
    K.CurrentMap = function() return current end
    K.demo, inBG, inCombat = false, true, false
    for _, id in ipairs(ids) do K.db.bgOptions[id].enabled = true end
    K.db.warCries, K.db.hudVisible = false, true
    K.RefreshHUD()
    assert(not K.hud.strategyButton:IsShown())
    SlashCmdList.KORD("strategy")
    assert(K.strategy == nil and printed[#printed]:find("Strategy is temporarily disabled", 1, true))
    K.strategyEnabled = true
    K.RefreshHUD()
    assert(K.hud.strategyButton:IsShown() and not K.hud.warCryButton:IsShown())
    K.hud.strategyButton.scripts.OnClick()
    local f = K.strategy
    local before = #sent
    assert(f:IsShown() and f.mapID == 1460)
    C_Map.GetMapArtLayers = function()
        return {{layerWidth=450, layerHeight=300, tileWidth=256, tileHeight=256}}
    end
    C_Map.GetMapArtLayerTextures = function(mapID, layerIndex)
        assert(layerIndex == 1)
        if mapID ~= 1459 then return {mapID * 10, 2, 3, 4} end
    end
    local texts = {}
    for i, id in ipairs(ids) do
        f.maps[i].scripts.OnClick()
        for j = 1, 3 do
            f.plans[j].scripts.OnClick()
            local message = f.preview:GetText()
            assert(#message < 255 and not texts[message])
            texts[message] = true
            assert(f.mapID == id and f.index == j and f.board.lines[1]:IsShown())
            assert(f.details:GetText():find("If the plan stalls", 1, true))
            if id == 1459 then
                assert(f.board.artNotice:IsShown() and not f.board.tiles[1]:IsShown())
            else
                assert(not f.board.artNotice:IsShown() and f.board.tiles[1].texture == id * 10)
                assert(f.board.tiles[4].texCoords[2] == 194 / 256)
                assert(f.board.tiles[4].texCoords[4] == 44 / 256)
            end
            local expected = id == current and ("/i " .. message) or nil
            assert(clickMacro(f.share) == expected)
        end
    end
    local function marker(prefix)
        for _, node in ipairs(f.board.nodes) do
            if node:IsShown() and node.name:GetText():find(prefix, 1, true) then return node end
        end
    end
    f.maps[2].scripts.OnClick()
    for _, plan in ipairs(f.plans) do
        plan.scripts.OnClick()
        for _, name in ipairs({"Tunnel", "Ramp", "Graveyard"}) do
            local visible = 0
            for _, node in ipairs(f.board.nodes) do
                if node:IsShown() and node.name:GetText():find(name, 1, true) then visible = visible + 1 end
            end
            assert(visible == 2, name)
        end
    end
    local getMapID = WorldMapFrame.GetMapID
    WorldMapFrame.GetMapID = function() return 1460 end
    WorldMapFrame:Show()
    K.RefreshMap()
    local routeMarkers = {}
    for _, frame in ipairs(frames) do
        local caption = rawget(frame, "caption")
        if caption and frame:IsShown() and caption:GetText():match("^[%a]+$") then
            local title = caption:GetText()
            if title == "Tunnel" or title == "Ramp" or title == "Graveyard" then
                if frame.anchor and frame.anchor[2] == WorldMapFrame then
                    routeMarkers[#routeMarkers + 1] = frame
                end
            end
        end
    end
    assert(#routeMarkers == 6)
    WorldMapFrame.GetMapID = getMapID
    K.RefreshMap()
    for _, frame in ipairs(routeMarkers) do assert(not frame:IsShown()) end
    local expectedStarts = {
        {"Trollbane Hall", "Defiler's Den"}, {"Alliance Flag", "Horde Flag"},
        {"Dun Baldar", "Frostwolf Keep"}, {"Alliance start", "Horde start"},
    }
    for i, starts in ipairs(expectedStarts) do
        f.maps[i].scripts.OnClick()
        local alliance = assert(marker("Alliance · " .. starts[1]))
        local horde = assert(marker("Horde · " .. starts[2]))
        assert(alliance.anchor[5] > horde.anchor[5])
        f.factionButton.scripts.OnClick()
        assert(marker("Alliance · " .. starts[1]).anchor[5] > marker("Horde · " .. starts[2]).anchor[5])
    end
    f.maps[4].scripts.OnClick()
    if f.faction ~= "Alliance" then f.factionButton.scripts.OnClick() end
    assert(marker("Abandoned Tower") and marker("Shipwreck Cove"))
    assert(not marker("Camp") and not marker("Ruins"))
    f.factionButton.scripts.OnClick()
    assert(marker("Camp") and marker("Ruins"))
    assert(#sent == before)
    f.maps[2].scripts.OnClick()
    local previous = f.faction
    f.factionButton.scripts.OnClick()
    assert(f.faction ~= previous and f.share.caption:GetText() == "Share in BG chat")
    inCombat = true
    event("PLAYER_REGEN_DISABLED")
    assert(f.share.caption:GetText() == "Chat locked" and clickMacro(f.share) == nil)
    inCombat = false
    current = nil
    event("PLAYER_ENTERING_WORLD")
    assert(not f:IsShown())
    SlashCmdList.KORD("strategy")
    assert(f:IsShown() and f.share.caption:GetText() == "Preview only" and clickMacro(f.share) == nil)
    K.SetDemo(true, 1460)
    K.OpenStrategy()
    f.plans[3].scripts.OnClick()
    assert(clickMacro(f.share) == nil and printed[#printed]:find("[SIMULATION]", 1, true) and #sent == before)
    K.db.bgOptions[1460].enabled = false
    assert(clickMacro(f.share) == nil)
    K.strategyEnabled = false
    print("PASS strategy: twelve diagrams and previews, matching BG, locked combat and local simulation")
end

do
    local ready, savedSet = true, nil
    local mapID = 1461
    K.CurrentMap = function() return mapID end
    K.demo, inCombat = false, false
    local states = {Waiting=1, StartUp=2, Engaged=3}
    Enum.PvPMatchState = states
    C_PvP.GetActiveMatchState = function() return ready and states.Waiting or states.Engaged end
    C_Ping = {}
    local keys = {G="TOGGLEPINGLISTENER", W="MOVEFORWARD"}
    GetBindingKey = function(action)
        local found = {}
        for k, item in pairs(keys) do
            if item == action then found[#found + 1] = k end
        end
        return unpack(found)
    end
    GetBindingAction = function(key) return keys[key] or "" end
    SetBinding = function(key, action) keys[key] = action; return true end
    GetCurrentBindingSet = function() return 2 end
    SaveBindings = function(value) savedSet = value end
    IsShiftKeyDown, IsControlKeyDown, IsAltKeyDown = function() return false end, function() return false end, function() return false end
    K.RefreshPingReminder(nil)
    K.RefreshNearbySignal()
    assert(K.pingReminder:IsShown())
    ready = false
    K.RefreshNearbySignal()
    assert(not K.pingReminder:IsShown())
    SlashCmdList.KORD("pings")
    local setup = K.pingSetup
    assert(setup:IsShown() and #setup.keys == 5)
    assert(setup.keys[1].caption:GetText() == "G")
    setup.keys[2].scripts.OnClick()
    setup.scripts.OnKeyDown(setup, "W")
    assert(keys.W == "MOVEFORWARD" and savedSet == nil)
    setup.scripts.OnKeyDown(setup, "F8")
    assert(keys.F8 == "PINGATTACK" and setup.keys[2].caption:GetText() == "F8" and savedSet == 2)
    for i, action in ipairs({"PINGWARNING", "PINGONMYWAY", "PINGASSIST"}) do keys["F" .. (i + 8)] = action end
    setup:Hide()
    K.RefreshPingReminder(nil)
    K.RefreshPingReminder(mapID)
    assert(not K.pingReminder:IsShown(), "all native shortcuts are already bound")
    print("PASS ping setup: waiting popup, five native shortcuts, conflicts and current profile")
end
