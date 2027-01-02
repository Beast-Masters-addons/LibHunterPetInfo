---@class LibHunterPetTraining
local lib = _G.LibStub:NewLibrary("LibHunterPetTraining", 0)
if not lib then
    return
end

lib.use_trainer_api = _G.GetNumCrafts == nil and _G.GetNumTrainerServices ~= nil

---@type LibHunterPetSpells
local PetSpells = _G.LibStub('LibHunterPetSpells')
---@type BMUtilsTable
local table_utils = _G.LibStub('BMUtilsTable')

function lib.parseRank(rankText)
    if not rankText then
        return 1
    end
    local rankNum = tonumber(rankText:match(_G.RANK .. ' (%d+)'))
    if not rankNum then
        --@debug@
        print(('Unable to parse rank text %s'):format(rankText))
        --@end-debug@
        rankNum = 1
    end
    return rankNum
end

---Get known spells using craft API
function lib:getKnownSpellsCraft()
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
        print(craftName, rankText)
        local rankNum = self.parseRank(rankText)
        local spell = PetSpells.getSpellFromTexture(_G.GetCraftIcon(craftIndex), rankNum)

        table_utils.subTableCheck(spells, spell['icon'], rankNum)
        spells[spell['icon']][rankNum] = {
            ['spellId'] = spell['SpellID'],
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

---Get known spells using trainer API
function lib:getKnownSpellsTrainer()
    --local name, rankText, category, iconID, requiredLevel, expanded
    local spells = {}
    for i = 1, _G.GetNumTrainerServices() do
        local name, category, iconID, requiredLevel, rankText = _G.GetTrainerServiceInfo(i);
        if (name == nil) then
            break -- GetNumTrainerServices() does not check if you're talking to a trainer or not.
        end
        local info = _G.C_Spell.GetSpellInfo(name)
        local rankNum = self.parseRank(rankText)
        local spell = PetSpells.getSpellFromTexture(iconID, rankNum)

        table_utils.subTableCheck(spells, spell['icon'], rankNum)
        spells[spell['icon']][rankNum] = {
            ['spellId'] = spell['SpellID'],
            ['spellIcon'] = spell['icon'],
            ['rankNum'] = rankNum,
            ['spellname'] = info['name'],
            ['petKnows'] = category == 'used',
            ['requiredLevel'] = requiredLevel,
            ['trainingPointCost'] = nil,
            ['craftIndex'] = i
        }
    end
    return spells
end

function lib:isPetTraining()
    if self.use_trainer_api then
        local trainer_type = _G.C_Trainer.GetTrainerType()
        print('TRAINER_SHOW', trainer_type)
        return true --TODO: Find condition to check
    else
        return _G.GetCraftButtonToken() == 'TRAIN'
    end
end

function lib:getKnownSpells()
    if self.use_trainer_api then
        return self:getKnownSpellsTrainer()
    else
        return self:getKnownSpellsCraft()
    end
end
