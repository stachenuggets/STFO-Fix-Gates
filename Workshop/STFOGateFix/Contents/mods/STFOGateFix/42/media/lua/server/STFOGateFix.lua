-- Two faults in STFO's gate box:
-- 1. It marks the gate CustomLock, so no hand can unlock it, but the game then also
--    refuses the box's own toggle. Lift the mark for the toggle, then put it back.
-- 2. The middle panels of a double gate move and are recreated when it swings, so a
--    box wired to one loses the gate. Always use an end panel.

require "SimpleTrapsServer"

local function endPanel(door)
    if not door then return nil end
    return IsoDoor.getDoubleDoorObject(door, 1) or IsoDoor.getDoubleDoorObject(door, 4) or door
end

local findGate = SimpleTraps.findGate
function SimpleTraps.findGate(box)
    return endPanel(findGate(box))
end

local gateOf = SimpleTraps.gateOf
function SimpleTraps.gateOf(box)
    local door = gateOf(box)
    local panel = endPanel(door)
    -- a box wired before this fix may point at a middle panel: move it to the end one
    if panel ~= door and not isClient() then
        local square = panel:getSquare()
        box:getModData().SimpleTrapsGate = { x = square:getX(), y = square:getY(), z = square:getZ() }
        box:transmitModData()
    end
    return panel
end

local function leavesOf(door)
    local list = { door }
    for _, obj in ipairs(buildUtil.getDoubleDoorObjects(door)) do table.insert(list, obj) end
    for _, obj in ipairs(buildUtil.getGarageDoorObjects(door)) do
        if obj ~= door then table.insert(list, obj) end
    end
    return list
end

local function unmark(box)
    local gate = SimpleTraps.gateOf(box)
    if not gate or not gate:getModData().CustomLock then return false end
    for _, leaf in ipairs(leavesOf(gate)) do
        leaf:getModData().CustomLock = nil
    end
    return true
end

-- panels recreated by the swing have no mod data or key ID, so set all of it again
local function remark(box)
    local gate = SimpleTraps.gateOf(box)
    if not gate then
        print("[STFOGateFix] gate not found after toggle; unlink and link the box again")
        return
    end
    local square = box:getSquare()
    local keyId = gate:getKeyId()
    for _, leaf in ipairs(leavesOf(gate)) do
        local data = leaf:getModData()
        data.CustomLock = true
        data.SimpleTrapsBox = { x = square:getX(), y = square:getY(), z = square:getZ() }
        leaf:transmitModData()
        pcall(function() leaf:setKeyId(keyId) end)
        leaf:setLockedByKey(true)
        pcall(function() leaf:syncIsoObject(false, 0, nil, nil) end)
    end
end

local function withBoxesOpen(boxes, action)
    local opened = {}
    for _, box in ipairs(boxes) do
        if unmark(box) then table.insert(opened, box) end
    end
    local ok, result = pcall(action)
    for _, box in ipairs(opened) do remark(box) end
    if not ok then
        print("[STFOGateFix] gate action failed: " .. tostring(result))
        return false
    end
    return result
end

local serverGate = SimpleTraps.serverGate
function SimpleTraps.serverGate(player, mode, box, remoteId)
    if mode ~= "press" then return serverGate(player, mode, box, remoteId) end
    return withBoxesOpen({ box }, function() return serverGate(player, mode, box, remoteId) end)
end

-- STFO picks which box the remote works, so lift the mark on every box in range
local function boxesInRange(player)
    local boxes = {}
    local range = SimpleTraps.GATE_REMOTE_RANGE
    for _, entry in pairs(ModData.getOrCreate("SimpleTrapsBoxes")) do
        local dx, dy = entry.x + 0.5 - player:getX(), entry.y + 0.5 - player:getY()
        if math.sqrt(dx * dx + dy * dy) <= range then
            local square = getCell():getGridSquare(entry.x, entry.y, entry.z)
            local box = square and SimpleTraps.boxOn(square)
            if box then table.insert(boxes, box) end
        end
    end
    return boxes
end

local serverRemote = SimpleTraps.serverRemote
function SimpleTraps.serverRemote(player, args)
    if not player then return serverRemote(player, args) end
    return withBoxesOpen(boxesInRange(player), function() return serverRemote(player, args) end)
end
