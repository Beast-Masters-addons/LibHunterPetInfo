_G['locale'] = 'deDE'
local lu = require('luaunit')
loadfile('wow_functions.lua')()
loadfile('../scripts/build_utils/utils/load_toc.lua')('../LibHunterPetInfo.toc', { 'BeastLoreEvents.lua' })

_G['test'] = {}
local test = _G['test']
---@type LibHunterPetInfo
local LibPet = _G.LibStub('LibHunterPetInfo')

function test.testFamilyInfo()
	local info = LibPet.familyInfo(4)
	lu.assertEquals(info['name'], 'Bear')
end

function test.testFamilyName()
	lu.assertEquals(LibPet.familyName(4), 'Bear')
end

function test.testPetSpells()
    local spells = LibPet.petSpells(2731)
    lu.assertEquals(spells, { 1755, 24450 })
end

function test.testPetSpells2()
    local spells = LibPet.petSpells(1195)
    lu.assertEquals(spells, { 17255 })
end

function test.testPetNoSpells()
	local skills = LibPet.petSpells(686)
	lu.assertEquals(skills, nil)
end

function test.testZoneNoPets()
	local pets = LibPet.zonePets(722)
	lu.assertEquals(pets, nil)
end

function test.testGetDiet()
	local diet = LibPet.getDiet(26)
	lu.assertEquals({1}, diet)
end

function test.testGetDietStrings()
	_G['locale'] = 'enUS'
	lu.assertEquals({'Meat'}, LibPet.getDietStrings(26))
    _G['locale'] = 'deDE'
    lu.assertEquals({'Fleisch'}, LibPet.getDietStrings(26))
end

function test.testPetLevelString()
	_G.ELITE = 'Elite'
	_G.ITEM_QUALITY3_DESC = 'Rare'

    lu.assertEquals(LibPet.petLevelString(LibPet.petProperties(2560)), 'Highland Thrasher (33-34)')
    lu.assertEquals(LibPet.petLevelString(LibPet.petProperties(5428)), 'Roc (|cffff202041|r-|cffff202043|r)')
    lu.assertEquals(LibPet.petLevelString(LibPet.petProperties(8207)), "Greater Firebird (|cffff202046|r-|cffff202046|r Rare)")
    lu.assertEquals(LibPet.petLevelString(LibPet.petProperties(2931)), "Zaricotl (|cffff202055|r-|cffff202055|r Rare Elite)")
end

os.exit( lu.LuaUnit.run() )