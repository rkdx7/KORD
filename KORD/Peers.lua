local _, K = ...
local peers, responders = {}, {}
local scan, sequence, notice = nil, 0, nil

function K.ResetPeers()
    peers, responders, scan, notice = {}, {}, nil, nil
end

function K.NotePeer(identity, name, mapID)
    local peer = peers[identity]
    if not peer or peer.mapID ~= mapID then
        peer = {name = name, mapID = mapID}
        peers[identity] = peer
    end
    peer.seenAt = GetTime()
    return peer
end

function K.ScanPeers()
    local mapID = not K.demo and K.CurrentMap()
    if not mapID then return end
    local now = GetTime()
    if scan and scan.mapID == mapID and now < scan.expires then return end
    sequence = sequence + 1
    local nonce = tostring(math.floor(now * 1000)) .. "-" .. sequence
    scan = {mapID = mapID, nonce = nonce, expires = now + 8, confirmed = {}}
    if K.SendPeerPacket("E1;H;" .. mapID .. ";" .. nonce .. ";" .. K.version .. ";-") then
        notice = nil
    else
        notice = "WoW did not accept the communication check."
    end
end

function K.ReceivePeerPacket(message, identity, name, mapID)
    if type(message) ~= "string" or #message > 240 then return end
    local kind, map, nonce, version, target = message:match("^E1;([HAC]);(%d+);([%w%-]+);(%d+%.%d+%.%d+);([^;]+)$")
    if tonumber(map) ~= mapID or #nonce > 40 or #version > 20 then return end
    if (kind == "H" and target ~= "-") or (kind ~= "H" and target ~= K.Self()) then return end

    local now = GetTime()
    local pending = responders[identity]
    local replyVersion = mapID .. ";" .. nonce .. ";" .. K.version .. ";" .. identity
    if kind == "H" then
        local peer = K.NotePeer(identity, name, mapID)
        peer.version = version
        if not pending or pending.mapID ~= mapID or now >= pending.expires then
            responders[identity] = {mapID = mapID, nonce = nonce, expires = now + 8}
            K.SendPeerPacket("E1;A;" .. replyVersion)
        end
    elseif kind == "A" and scan and scan.mapID == mapID and scan.nonce == nonce
        and now < scan.expires and not scan.confirmed[identity] then
        local peer = K.NotePeer(identity, name, mapID)
        peer.version, peer.confirmedAt = version, now
        scan.confirmed[identity] = true
        K.SendPeerPacket("E1;C;" .. replyVersion)
    elseif kind == "C" and pending and pending.mapID == mapID and pending.nonce == nonce
        and now < pending.expires and not pending.confirmed then
        local peer = K.NotePeer(identity, name, mapID)
        peer.version, peer.confirmedAt = version, now
        pending.confirmed = true
    end
end

function K.PeerList()
    local mapID = not K.demo and K.CurrentMap()
    if not mapID then return {}, "Join an enabled battleground to check for teammates." end
    local now, result = GetTime(), {}
    for identity, peer in pairs(peers) do
        if peer.mapID == mapID and now - peer.seenAt < 120 and K.IsBattlegroundTeammate(identity) then
            result[#result + 1] = {
                name = peer.name, version = peer.version,
                confirmed = peer.confirmedAt ~= nil and now - peer.confirmedAt < 120,
            }
        end
    end
    table.sort(result, function(a, b) return a.name < b.name end)
    if notice then return result, notice end
    if scan and scan.mapID == mapID and now < scan.expires then return result, "Checking for KORD teammates…" end
    if #result == 0 then return result, "No KORD response received. Try Refresh." end
    return result, "Two-way confirmed means both addons received messages."
end
