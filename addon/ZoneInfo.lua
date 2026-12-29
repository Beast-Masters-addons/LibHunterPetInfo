---Most map related functions in WoW work with uiMapId which is different from the zone id used on Wowhead
---This is a library to help with that

---@class ZoneInfo
local ZoneInfo = _G.LibStub:NewLibrary("ZoneInfo", 0)

local ZoneData = _G.ZoneData
local MapToZone = _G.MapToZone
local ZonesNameToId = _G.ZonesNameToId

function ZoneInfo.getZoneInfo(zoneId)
    return ZoneData[zoneId]
end

function ZoneInfo.getZoneId(mapId)
    local zoneId = MapToZone[mapId]
    --@debug@
    if zoneId == nil then
        print(zoneId, 'zoneId not found for mapId ' .. mapId)
    end
    --@end-debug@
    return zoneId
end

function ZoneInfo.getCurrentZoneId()
    local mapId = _G.C_Map.GetBestMapForUnit("player")
    if mapId == nil then
        return
    end
    return ZoneInfo.getZoneId(mapId)
end

function ZoneInfo.getZoneName(zoneId)
    return _G.C_Map.GetAreaInfo(zoneId)
end

---Get zone id by english name
---@param zoneName string
function ZoneInfo.getZoneIdByName(zoneName)
    return ZonesNameToId[zoneName]
end