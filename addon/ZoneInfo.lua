---Most map related functions in WoW work with uiMapId which is different from the zone id used on Wowhead
---This is a library to help with that

---@class ZoneInfo
local ZoneInfo = _G.LibStub:NewLibrary("ZoneInfo", 0)
if not ZoneInfo then
    return
end

local MapToZone = _G['MapToZone'.._G.WOW_PROJECT_ID]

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

