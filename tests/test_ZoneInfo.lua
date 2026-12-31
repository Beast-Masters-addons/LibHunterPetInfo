local lu = require('luaunit')
loadfile('wow_functions.lua')()
loadfile('../scripts/build_utils/utils/load_toc.lua')('../LibHunterPetInfo.toc', { 'BeastLoreEvents.lua' })

_G['test'] = {}
local test = _G['test']
---@type ZoneInfo
local ZoneInfo = _G.LibStub('ZoneInfo')

function test.testGetZoneId()
    local zoneId = ZoneInfo.getZoneId(1433)
    lu.assertEquals(zoneId, 44)
end

function test.testGetCurrentZoneId()
    local zoneId = ZoneInfo.getCurrentZoneId()
    lu.assertEquals(zoneId, 33)
end

os.exit(lu.LuaUnit.run())