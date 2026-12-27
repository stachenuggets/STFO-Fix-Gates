-- STFO's turret only takes rounds whose ammo type exactly matches its gun, so a Guns of Marz gun ignores
-- vanilla ammo and hollow point, armor piercing, subsonic and slug rounds. Count any round of the same calibre.
require "SimpleTraps"

-- vanilla ids and the Marz ids for the same cartridge
local VANILLA = { ["9mm"] = "9x19", ["556"] = "556x45" }

local function family(ammoType)
    local id = string.lower(tostring(ammoType or ""))
    if string.find(id, "shotgun_shells", 1, true) or string.find(id, "12g", 1, true) then return "12gauge" end
    local calibre = string.match(id, "[:%.]bullets?_([^_]+)")
    if not calibre then return nil end
    return VANILLA[calibre] or calibre
end

local function roundFamily(item)
    if not item:hasTag(ItemTag.AMMO) then return nil end
    local ammoType = AmmoType.getByItemKey(item:getFullType())
    return ammoType and family(ammoType) or nil
end

local turretGun = SimpleTraps.turretGun
function SimpleTraps.turretGun(turret, quick)
    local gun, total, sources = turretGun(turret, quick)
    if not gun or (quick and total > 0) then return gun, total, sources end
    local want = family(gun:getAmmoType())
    local container = turret:getContainer()
    if not want or not container then return gun, total, sources end

    local counted = {}
    for _, source in ipairs(sources) do counted[source.item] = true end
    local function add(item)
        if item ~= gun and not counted[item] and roundFamily(item) == want then
            table.insert(sources, { kind = "round", item = item, n = 1 })
            total = total + 1
        end
    end

    local items = container:getItems()
    for i = 0, items:size() - 1 do
        local item = items:get(i)
        if item:getFullType() == SimpleTraps.AMMO_BOX then
            local inside = item:getInventory():getItems()
            for j = 0, inside:size() - 1 do add(inside:get(j)) end
        else
            add(item)
        end
        if quick and total > 0 then return gun, 1, sources end
    end
    return gun, total, sources
end
