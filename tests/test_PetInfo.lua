local lu = require('luaunit')

loadfile('wow_functions.lua')()
--loadfile('Util.lua')()
--loadfile('../libs/LibStub/LibStub.lua')()

_G['locale'] = 'deDE'
loadfile('../scripts/build_utils/utils/load_toc.lua')('../LibHunterPetInfo.toc', { 'BeastLoreEvents.lua' })

--print(_G['PetInfo']['Pets']['Snow Leopard']['family'])

_G['test'] = {}
local test = _G['test']
local LibPet = _G['LibPet']

function test.testFamilyInfo()
	local info = LibPet.familyInfo(4)
	lu.assertEquals(info['name'], 'Bear')
end

function test.testFamilyName()
	lu.assertEquals(LibPet.getLocalizedFamilyName(4), 'Bär')
	lu.assertEquals(LibPet.familyName(4), 'Bear')
end

function test.testPetSkills()
	local skills = LibPet.petSkills(2731)
	lu.assertEquals(skills, {ability_druid_cower=4, ability_druid_supriseattack=1})
end

function test.testPetNoSkills()
	local skills = LibPet.petSkills(686)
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