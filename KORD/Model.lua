local _, K = ...
local M = {}
K.Model = M
function M.Identity(name, realm)
    if type(name) ~= "string" then return nil end
    name = name:match("^%s*(.-)%s*$")
    if name == "" or #name > 100 or name:find("[%s|;%c]") then return nil end
    if not name:find("-", 1, true) then
        name = name .. "-" .. (realm or ""):gsub("[%s%-]", "")
    end
    return name:lower()
end
function M.New()
    return {reports = {}, seen = {}, responses = {}, history = {},
        objectives = {}, answeredRequests = {}, confirmedArrivals = {}}
end
function M.Valid(mapID, pointID, kind, count)
    if not K.Point(mapID, pointID) or not K.text[kind] or type(count) ~= "number" or count ~= math.floor(count) then return false end
    if kind == "enemies" or kind == "help" or kind == "defend" then return count >= 1 and count <= 40 end
    if kind=="tank" or kind=="heal" then return count==0 and K.Point(mapID,pointID).boss==true end
    if kind == "flag" then return K.maps[mapID].flags and count == 0 end
    for _, spec in ipairs(K.tacticalSignals) do
        if kind == spec[1] then return count == 0 end
    end
    return count == 0 and (kind == "clean" or kind == "target" or kind == "avoid" or kind == "rally" or kind == "incoming" or kind == "attack" or K.requestActions[kind] ~= nil)
end
function M.Decode(message)
    if type(message) ~= "string" or #message > 240 then return nil end
    local serial, map, point, kind, count, reference = message:match("^1;([%w%-]+);(%d+);([a-z]+);([a-z]+);(%d+);([^;]+)$")
    if not serial then serial, map, point, kind, count = message:match("^1;([%w%-]+);(%d+);([a-z]+);([a-z]+);(%d+)$") end
    map, count = tonumber(map), tonumber(count)
    if not serial or #serial > 40 or not M.Valid(map, point, kind, count) then return nil end
    if K.requestActions[kind] and (not reference or #reference > 145 or reference:find("[%c|]")) then return nil end
    if not K.requestActions[kind] and reference then return nil end
    return { serial=serial, map=map, point=point, kind=kind, count=count, reference=reference }
end
function M.Encode(report)
    local message = table.concat({"1",report.serial,report.map,report.point,report.kind,report.count}, ";")
    return report.reference and (message .. ";" .. report.reference) or message
end
function M.Responders(state, mapID, pointID, category, now, selfName)
    local key = mapID .. ":" .. pointID
    local row = state.reports[key]
    local request = row and row[category]
    local entry = state.responses[key] and state.responses[key][category]
    if not request or request.expires <= now or not entry or entry.token ~= request.token then return 0, false end
    local onWay, onSite = 0, 0
    for _, status in pairs(entry.players) do
        if status == "arrive" then onSite = onSite + 1
        else onWay = onWay + 1 end
    end
    local status = selfName and entry.players[selfName]
    return onWay, status ~= nil, onSite, status == "arrive"
end
function M.RequestProgress(state, mapID, pointID, category, now, requested)
    local onWay, _, onSite = M.Responders(state, mapID, pointID, category, now)
    return string.format("%d/%d on site / %d on way", onSite or 0, requested, onWay)
end
function M.Apply(state, report, sender, now, muted, ttl, localReport)
    if not sender or (muted and muted[sender]) then return false, "muted" end
    if not M.Valid(report.map, report.point, report.kind, report.count) then return false, "invalid" end
    local id = report.map .. ":" .. report.point
    local row = state.reports[id] or {}
    local action = K.requestActions[report.kind]
    local request = action and row[action[1]]
    if action then
        if not request or request.expires <= now or request.token ~= report.reference then return false, "request expired or replaced" end
        if action[2] == "cancel" and sender ~= request.sender then return false, "only the requester can cancel" end
    end
    local key = sender .. ":" .. report.serial
    if state.seen[key] then return false, "duplicate" end
    state.seen[key] = now
    if action then
        local category, verb = action[1], action[2]
        if verb == "join" or verb == "arrive" then
            local requestKey = id .. ":" .. category .. ":" .. request.token
            if localReport then state.answeredRequests[requestKey] = true end
            if verb == "arrive" then state.confirmedArrivals[requestKey .. "/" .. sender] = true end
        end
        state.responses[id] = state.responses[id] or {}
        local entry = state.responses[id][category]
        if not entry or entry.token ~= request.token then entry = {token=request.token, players={}} end
        if verb == "cancel" then
            row[category] = nil; state.responses[id][category] = nil
            if not next(row) then state.reports[id] = nil end
        else
            if verb == "leave" then entry.players[sender] = nil
            elseif verb == "arrive" or entry.players[sender] ~= "arrive" then entry.players[sender] = verb end
            state.responses[id][category] = entry
        end
        return true
    end
    if (report.kind == "help" or report.kind == "defend") and state.responses[id] then state.responses[id][report.kind] = nil end
    -- One priority target per map; other report categories remain independent.
    if report.kind == "target" then
        local prefix = report.map .. ":"
        for otherID, other in pairs(state.reports) do
            if otherID:sub(1, #prefix) == prefix then
                other.target = nil
                if not next(other) then state.reports[otherID] = nil end
            end
        end
    end
    if report.kind == "avoid" then row.target=nil elseif report.kind == "target" then row.avoid=nil end
    if report.kind == "retreat" then
        row.target, row.focushere, row.focushealers, row.rally = nil, nil, nil, nil
    elseif report.kind == "target" or report.kind == "focushere" or report.kind == "focushealers" or report.kind == "rally" then
        row.retreat = nil
    end
    local field = report.kind == "clean" and "enemies" or report.kind
    local lifetime = report.kind == "target" and 120
        or ((report.kind == "help" or report.kind == "defend" or report.kind=="tank" or report.kind=="heal") and 60 or ttl)
    row[field] = { count = report.count, sender = sender, at = now, token = sender .. "/" .. report.serial,
        expires = now + lifetime }
    state.reports[id] = row
    state.objectives[id] = true
    local history = state.history[id] or {}
    table.insert(history, 1, {kind = report.kind, count = report.count, sender = sender, at = now})
    if #history > 4 then table.remove(history) end
    state.history[id] = history
    return true
end
local function countKeys(entries)
    local total = 0
    for _ in pairs(entries) do total = total + 1 end
    return total
end
function M.MatchRecap(state)
    return {
        objectives = countKeys(state.objectives),
        answered = countKeys(state.answeredRequests),
        arrivals = countKeys(state.confirmedArrivals),
    }
end
function M.History(state, mapID, pointID, now)
    local recent = {}
    for _, report in ipairs(state.history[mapID .. ":" .. pointID] or {}) do
        if now - report.at < 120 then recent[#recent + 1] = report end
    end
    return recent
end
local function removeHistory(state, shouldRemove)
    for id, entries in pairs(state.history) do
        for i = #entries, 1, -1 do
            if shouldRemove(entries[i]) then table.remove(entries, i) end
        end
        if #entries == 0 then state.history[id] = nil end
    end
end
function M.Prune(state, now)
    if next(state.history) then removeHistory(state, function(entry) return now - entry.at >= 120 end) end
    for id, row in pairs(state.reports) do
        for field, value in pairs(row) do
            if now >= value.expires then row[field] = nil end
        end
        if not next(row) then state.reports[id] = nil end
    end
    for id, categories in pairs(state.responses) do
        for category, entry in pairs(categories) do
            local request = state.reports[id] and state.reports[id][category]
            if not request or request.expires <= now or request.token ~= entry.token then categories[category] = nil end
        end
        if not next(categories) then state.responses[id] = nil end
    end
    for id, at in pairs(state.seen) do
        if now - at >= 120 then state.seen[id] = nil end
    end
end
function M.Mute(state, sender)
    removeHistory(state, function(entry) return entry.sender == sender end)
    for _, categories in pairs(state.responses) do
        for _, entry in pairs(categories) do entry.players[sender] = nil end
    end
    for id, row in pairs(state.reports) do
        for field, value in pairs(row) do
            if value.sender == sender then row[field] = nil end
        end
        if not next(row) then state.reports[id] = nil end
    end
end
function M.Announcement(report)
    local template = K.CalloutText(K.text[report.kind], K.shortSignals[report.kind])
    local message = string.format(template, K.Point(report.map, report.point).name, report.count)
    return K.FormatMessage(message)
end
