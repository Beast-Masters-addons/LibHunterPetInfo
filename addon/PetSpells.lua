---@class LibHunterPetSpells
local PetSpells = _G.LibStub:NewLibrary("LibHunterPetSpells", 0)
if not PetSpells then
    return
end

---@type LibHunterPetInfo
local LibPet = _G.LibStub('LibHunterPetInfo')
---@type BMUtilsText
local text_utils = _G.LibStub('BMUtilsText')
---@type BMUtilsTable
local table_utils = _G.LibStub('BMUtilsTable')
--Data tables
local PetSpellInfo = _G.PetSpellInfo
local PetSpellRanks = _G.PetSpellRanks
local PetSpellRanksId = _G.PetSpellRanksId
local PetSpellProperties = _G.PetSpellProperties
local PetSpellTextureToID = _G.PetSpellTextureToID
local PetFamilySpellsId = _G.PetFamilySpellsId
local PetAbilitySource = _G.PetAbilitySource
--Built-in functions
local GetCraftIcon = _G.GetCraftIcon

---Get all hunter pet spells
---@param base_only boolean Only get base spells
---@return table Spell information
function PetSpells.getAllSpells(base_only)
    if not base_only then
        return PetSpellInfo
    else
        local spells = {}
        for spellId, spell in pairs(PetSpellInfo) do
            if spell['rank'] == 1 then
                table.insert(spells, spellId, spell)
            end
        end
        return spells
    end
end

---Get spell info from spell id
---@param spellId number
---@return table Spell info
function PetSpells.getSpellInfo(spellId)
    if not PetSpellInfo[spellId] then
        error(('Spell %s not found'):format(spellId))
    end
    return PetSpellInfo[spellId]
end

---Get spell id from icon texture and rank
---@param iconTexture number Icon texture id
---@param rank number Rank
---@return number Spell id
function PetSpells.getSpellIdFromTexture(iconTexture, rank)
    local base_id = PetSpellTextureToID[iconTexture]
    if not base_id then
        error('ID not found for spell icon')
    end
    if not rank then
        return base_id
    end
    return PetSpellRanksId[base_id][rank]
end

---Get base spell id from superseding spell id
---@param spellId number
---@return number Base spell id
function PetSpells.getBaseSpellId(spellId)
    local spell = PetSpells.getSpellInfo(spellId)
    if spell['rank'] == 1 then
        return spell['SpellID']
    else
        return spell['BaseSpellID']
    end
end

---Get spell info for a given spell id and rank
---@return table
function PetSpells.getSpellRank(baseSpellId, rank)
    assert(PetSpellRanksId[baseSpellId], 'Invalid spell')
    assert(PetSpellRanksId[baseSpellId][rank], 'Invalid rank')
    local spellId = PetSpellRanksId[baseSpellId][rank]
    return PetSpells.getSpellInfo(spellId)
end

---Get all ranks for a given spell
---@param spell number|string Base spell id or icon
---@return table Spell ranks
function PetSpells.getSpellRanks(spell)
    if type(spell) == "number" then
        return PetSpellRanksId[spell]
    else
        return PetSpellRanks[spell]
    end
end

function PetSpells.getSpellProperties(spellId)
    local properties = PetSpellProperties[spellId]
    local localizedName = _G.C_Spell.GetSpellInfo(properties['id'])
    if localizedName ~= nil then
        properties['name'] = localizedName['name']
    end
    return properties
end

function PetSpells.getSpellPropertiesByIcon(spellIcon, rank)
    local spellId = PetSpells.getSpellFromIcon(spellIcon, rank)
    return PetSpells.getSpellProperties(spellId)
end

---Get spell from icon name and rank
---@param icon string
---@param rank string Rank (optional, defaults to 1)
---@return string spellId, spellName, GetSpellInfo
function PetSpells.getSpellFromIcon(icon, rank)
    for _, spell in pairs(PetSpellInfo) do
        if spell['icon'] == icon and spell['rank'] == (rank or 1) then
            return spell['SpellID'], spell['name'], spell['texture']
        end
    end
    error(('Spell with icon %s and rank %s not found'):format(icon, rank or 1))
end

function PetSpells.getSpellIconFromTexture(texture)
    for _, spell in pairs(PetSpellInfo) do
        if spell['texture'] == texture then
            return spell['icon']
        end
    end
    error('Texture not found')
end

function PetSpells.getSpellFromTexture(texture, rank)
    local spellId = PetSpells.getSpellIdFromTexture(texture, rank)
    return PetSpells.getSpellInfo(spellId)
end

--/dump PetSkills.getSkillSource('ability_druid_supriseattack', 1)
function PetSpells.getSkillSource(icon, rank)
    if rank == nil then
        rank = 1
    end
    if PetAbilitySource[icon] == nil then
        --@debug@
        print('No source information for ' .. icon)
        --@end-debug@
        return
    end
    return PetAbilitySource[icon][rank]
end

function PetSpells.generateNamesToIcons()
    local iconNames = {}
    for icon, ranks in pairs(PetSpellRanks) do
        for _, spellId in pairs(ranks) do
            local info = _G.C_Spell.GetSpellInfo(spellId);
            if info ~= nil and not iconNames[info['name']] then
                iconNames[info['name']] = icon
            end
        end
    end
    return iconNames
end

function PetSpells.idToName(localize)
    local idNames = {}
    for id, spell in pairs(PetSpellInfo) do
        if spell['rank'] == 1 or not spell['rank'] then
            if localize then
                local info = _G.C_Spell.GetSpellInfo(id);
                if info == nil then
                    text_utils.error('Name not found for spell with id ' .. id)
                    idNames[spell['name']] = id
                else
                    local name = info['name']
                    idNames[name] = id
                end
            else
                idNames[spell['name']] = id
            end
        end
    end
    return idNames
end

---Check if the given spell is learnable by the given family
---@param spell string|number
---@param family number
function PetSpells.learnableByFamily(spell, family)
    if type(spell) == "string" then
        spell = PetSpells.getSpellFromIcon(spell)
    else
        spell = PetSpells.getBaseSpellId(spell)
    end
    local familyInfo = LibPet.familyInfo(family)
    for _, spell_iter in ipairs(familyInfo['spells_id']) do
        if spell_iter == spell then
            return true
        end
    end
    return false
end

function PetSpells.learnableByFamilies(spellIcon)
    local spellId
    if type(spellIcon) == "string" then
        spellId = PetSpells.getSpellFromIcon(spellIcon)
    else
        spellId = PetSpells.getBaseSpellId(spellIcon)
    end
    local families = {}
    for familyId, familySpells in pairs(PetFamilySpellsId) do
        for _, family_spellId in ipairs(familySpells) do
            if family_spellId == spellId then
                table.insert(families, familyId)
                break
            end
        end
    end
    return families
end

function PetSpells.getFamilySpells(familyId)
    local spells = {}
    for _, spell in ipairs(PetFamilySpellsId[familyId]) do
        table.insert(spells, PetSpells.getSpellInfo(spell))
    end
    return spells
end

--/dump PetSpells.getPetsWithSpell(1754, 33)
function PetSpells.getPetsWithSpell(spellId, zone)
    assert(spellId > 0, 'spellId is zero')
    assert(zone > 0, 'zone is zero')
    --utils:printf('Get pets with spell %d in zone %d', spellId, zone)
    local spell = PetSpells.getSpellProperties(spellId)
    if spell['source'] == nil then
        print('No source for spellId ' .. spellId)
        return {}
    end
    if type(spell['source']) ~= 'table' then
        print(('%s source is %s'):format(spellId, spell['source']))
        --return spell['source']
        return {}
    end

    assert(spell, 'No info found for spellId ' .. spellId)
    local pets = {}
    if zone == nil then
        for _, petId in ipairs(spell['source']) do
            table.insert(pets, LibPet.petProperties(petId))
        end
    else
        for _, petId in ipairs(spell['source']) do
            local petInfo = LibPet.petProperties(petId)
            if petInfo ~= nil then
                for _, zone_check in ipairs(petInfo['location']) do
                    if zone_check == zone then
                        table.insert(pets, petInfo)
                    end
                end
            end
        end
    end
    return pets
end

--/dump PetSpells.getKnownSpells()
function PetSpells.getKnownSpells()
    if (not _G.CraftFrame or not _G.CraftFrame:IsVisible()) then
        --@debug@
        print('CraftFrame is not active')
        --@end-debug@
        return
    end
    local numCrafts = _G.GetNumCrafts();

    local spells = {}

    for craftIndex = 1, numCrafts do
        local craftName, rankText, craftType, _, _, trainingPointCost, requiredLevel = _G.GetCraftInfo(craftIndex);
        local rankNum
        if rankText then
            rankNum = tonumber(rankText:match('Rank (%d+)'))
            if not rankNum then
                --@debug@
                print(('Unable to parse rank text %s for %s'):format(rankText, craftName))
                --@end-debug@
                rankNum = 1
            end
        else
            --@debug@
            print(('%s has no rank'):format(craftName))
            --@end-debug@
            rankNum = 1
        end

        local spell = PetSpells.getSpellFromTexture(GetCraftIcon(craftIndex), rankNum)

        table_utils.subTableCheck(spells, spell['icon'], rankNum)
        spells[spell['icon']][rankNum] = {
            ['spellIcon'] = spell['icon'],
            ['rankNum'] = rankNum,
            ['spellname'] = craftName,
            ['petKnows'] = craftType == 'used',
            ['requiredLevel'] = requiredLevel,
            ['trainingPointCost'] = trainingPointCost,
            ['craftIndex'] = craftIndex
        }
    end
    return spells
end