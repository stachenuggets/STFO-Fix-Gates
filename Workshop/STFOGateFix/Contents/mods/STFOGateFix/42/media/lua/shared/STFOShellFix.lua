-- STFO's spring gun only takes the exact shell its shotgun is chambered for, so with Guns of Marz a
-- 12 gauge shotgun refuses vanilla shells and slugs. Let any 12 gauge shell arm a 12 gauge spring gun.
require "SimpleTraps"

local function is12Gauge(fullType)
    return fullType == "Base.ShotgunShells" or string.find(fullType, "12Gauge_Shell", 1, true) ~= nil
end

local function takes12Gauge(gunType)
    local ok, yes = pcall(function()
        local ammo = string.lower(tostring(instanceItem(gunType):getAmmoType()))
        return string.find(ammo, "shotgun_shells", 1, true) ~= nil or string.find(ammo, "12g", 1, true) ~= nil
    end)
    return ok and yes == true
end

local shellFor = SimpleTraps.shellFor
function SimpleTraps.shellFor(character, gunType)
    local shell = shellFor(character, gunType)
    if shell or not gunType or not takes12Gauge(gunType) then return shell end
    local items = character:getInventory():getAllEvalRecurse(function(item) return is12Gauge(item:getFullType()) end)
    return items:size() > 0 and items:get(0) or nil
end
