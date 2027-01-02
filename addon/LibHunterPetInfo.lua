---@class LibHunterPetInfo
local LibPet = _G.LibStub:NewLibrary("LibHunterPetInfo", 0)
if not LibPet then
    return
end

LibPet.version = '@project-version@@classic@'
local project = _G.WOW_PROJECT_ID

---@type BMUtilsText
local text_utils = _G.LibStub('BMUtilsText')
local PetFamilySpells = _G['PetFamilySpells' .. project]
local PetFamilySpellsId = _G['PetFamilySpellsId' .. project]
local PetFamilies = _G['PetFamilies' .. project]
local PetProperties = _G.PetProperties
local PetSpellSources = _G['PetSpellSources' .. project]

function LibPet.petFamilies()
    return PetFamilies
end

function LibPet.familyInfo(familyId)
    local family = PetFamilies[familyId]
    family['spells'] = PetFamilySpells[family['icon']]
    family['spells_id'] = PetFamilySpellsId[familyId]
    return family
end

function LibPet.familyName(familyId)
    return LibPet.familyInfo(familyId)['name']
end

function LibPet.getDiet(familyId)
    return LibPet.familyInfo(familyId)['diet']
end

function LibPet.getDietStrings(familyId)
    local locale = _G.GetLocale()
    local strings
    if _G.PetDietLocale[locale] == nil then
        --@debug@
        print(('No strings for %s found, falling back to enUS'):format(locale))
        --@end-debug@
        strings = _G.PetDietLocale['enUS']
    else
        strings = _G.PetDietLocale[locale]
    end

    local diets = LibPet.getDiet(familyId)
    local dietStrings = {}
    for _, diet_id in ipairs(diets) do
        table.insert(dietStrings, strings[diet_id])
    end
    return dietStrings
end

function LibPet.getFamilyInfoFromTexture(texture)
    assert(texture, 'Texture is empty')
    for _, family in pairs(PetFamilies) do
        if family['icon_texture'] == texture then
            return family
        end
    end
    error('No pet family found with icon texture ' .. texture)
end

function LibPet.getFamilyInfoFromIcon(icon)
    assert(icon, 'Icon is empty')
    for _, family in pairs(PetFamilies) do
        if family['icon'] == icon then
            return family
        end
    end
    error('No pet family found with icon ' .. icon)
end

function LibPet.petProperties(id)
    return PetProperties[id]
end

function LibPet.zonePets(zoneId)
    local pets = {}
    for petId, petInfo in pairs(PetProperties) do
        for _, location in ipairs(petInfo['location']) do
            if location == zoneId then
                table.insert(pets, petId, petInfo)
            end
        end
    end
    if next(pets) ~= nil then
        return pets
    end
end

---Get spells the given pet knows
---@param npcId number
---@return table List of spell ids
function LibPet.petSpells(npcId)
    assert(npcId, 'Missing NPC id')
    local skills = {}
    for spellId, npcList in pairs(PetSpellSources) do
        if type(npcList) == 'table' then
            for _, npc in ipairs(npcList) do
                if npc == npcId then
                    table.insert(skills, spellId)
                end
            end
        end
    end
    if next(skills) ~= nil then
        return skills
    end
end

function LibPet.levelRange(low, high, check)
    if check and low > check then
        low = text_utils.colorize(low, 0xff, 0x20, 0x20)
    end
    if high and high~=low then
        if check and high > check then
            high = text_utils.colorize(high, 0xff, 0x20, 0x20)
        end
        return ('%s-%s'):format(low, high)
    else
        return low
    end
end

function LibPet.getClassificationString(classification)
    if (classification == 1) then
        -- Elite
        return _G.ELITE
    elseif (classification == 4) then
        -- Rare
        return _G.ITEM_QUALITY3_DESC
    elseif (classification == 2) then
        -- Rare Elite
        return _G.ITEM_QUALITY3_DESC .. ' ' .. _G.ELITE
    end
end

function LibPet.getClassificationDecoration(classification)
    if (classification == 1) then
        -- Elite
        return "Interface\\DialogFrame\\UI-DialogBox-Gold-Dragon"
    elseif (classification == 4) then
        -- Rare
        return "Interface\\AddOns\\GFW_HuntersHelperUI\\Rare"
    elseif (classification == 2) then
        -- Rare Elite
        return "Interface\\AddOns\\GFW_HuntersHelperUI\\Rare-Elite"
    end
end

function LibPet.petLevelString(petInfo)
	local range = ''
	if petInfo['minlevel'] ~= nil then
		range = LibPet.levelRange(petInfo['minlevel'], petInfo['maxlevel'], _G.UnitLevel("player"))
	end

	local classification = ''
    if petInfo['classification'] > 0 then
        classification = LibPet.getClassificationString(petInfo['classification'])
    end

	if classification ~= '' and range ~= '' then
        return ('%s (%s %s)'):format(petInfo['name'], range, classification)
	elseif (range or classification) ~= '' then
		return ('%s (%s)'):format(petInfo['name'], range or classification)
	else
		return petInfo['name']
	end
end