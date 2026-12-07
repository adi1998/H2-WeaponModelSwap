mod.ModelData = {}

mod.AspectModelDisplayNameMap = {}

mod.WeaponModelDisplayNameMap = {}

mod.PrefixSuffixMap = {
    WeaponTorchR = "Right",
    WeaponTorchL = "Left",
    WeaponSuitR = "Right",
    WeaponSuitL = "Left",
    WeaponSuitB = "Base",
    WeaponDaggerA = "Sickle",
    WeaponDaggerB = "Dagger",
}

local function getDisplaySuffix(modelName)
    for prefix, suffix in pairs(mod.PrefixSuffixMap) do
        if string.find(modelName, prefix) then
            return suffix
        end
    end
end

function BuildModelDataTable()
    for traitName, traitData in pairs(game.TraitSetData.Aspects) do
        if traitData.ReplacementGrannyModels then
            local weaponName = traitData.RequiredWeapon
            mod.ModelData[weaponName] = mod.ModelData[weaponName] or {}
            mod.ModelData[weaponName].ModelSets = mod.ModelData[weaponName].ModelSets or {}
            for orig, new in pairs(traitData.ReplacementGrannyModels) do
                local suffix = getDisplaySuffix(new)
                local displayName = game.GetDisplayName({ Text = traitName })
                mod.ModelData[weaponName].ModelSets[orig] = mod.ModelData[weaponName].ModelSets[orig] or {}
                if not game.Contains(mod.ModelData[weaponName].ModelSets[orig], new) then
                    table.insert(mod.ModelData[weaponName].ModelSets[orig], new)
                end
                mod.AspectModelDisplayNameMap[new] = displayName
                if orig == new then -- base aspects
                    mod.WeaponModelDisplayNameMap[new] = suffix
                end
            end
        end
    end
end

if game.CurrentRun and game.CurrentRun.Hero then
    BuildModelDataTable()
end

function mod.ApplyAllTraitWeapons(hero)
    for k, traitData in pairs( hero.Traits ) do
		if traitData.ReplacementGrannyModels ~= nil then
			for originalModel, attachmentModel in pairs(traitData.ReplacementGrannyModels) do
				Original_SetThingProperty({ Property = "GrannyAlternateModelAttachment", Value = attachmentModel, OriginalAttachmentModel = originalModel, DestinationId = hero.ObjectId })
			end
		end
	end
end

function mod.SwapWeaponMesh()
    if ConfigRead.enabled then
        mod.ApplyAllTraitWeapons(game.CurrentRun.Hero)
        for _, modelSwapData in pairs(ConfigRead) do
            if type(modelSwapData) == "table" and modelSwapData.Enabled then
                for key, value in pairs(modelSwapData.ReplacementGrannyModels) do
                    Original_SetThingProperty({
                        Property = "GrannyAlternateModelAttachment",
                        Value = value,
                        OriginalAttachmentModel = key,
                        DestinationId = game.CurrentRun.Hero.ObjectId,
                    })
                end
            end
        end
    end
end