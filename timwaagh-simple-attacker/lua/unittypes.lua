-- for functions governing unit types
local moduletable = {}

function moduletable.isOneOutOfTwoTypes(unit, armthingname, corethingname)
   return unit.type.unitname == armthingname or unit.type.unitname == corethingname
end

function moduletable.isOneOutOfTypes(unit, ...)
    local unitTypes = {...}
    for _, unitType in ipairs(unitTypes) do
        if unit.type.unitname == unitType then
            return true
        end
    end
    return false
end

function moduletable.isOneOutOfTypenames(typename, ...)
    local unitTypes = {...}
    for _, unitType in ipairs(unitTypes) do
        if typename == unitType then
            return true
        end
    end
    return false
end

function moduletable.isgroundcombatunit(unit)
    return unit.type.unitname == "ARMFLASH" or unit.type.unitname == "CORGATOR" or unit.type.unitname == "ARMSTUMP" or unit.type.unitname == "CORRAID" or unit.type.unitname == "CORLEVLR" or unit.type.unitname == "ARMLATNK" or unit.type.unitname == "CORGOL" or moduletable.isOneOutOfTypes(unit, "ARMCROC", "CORSEAL")
end

function moduletable.iscombataircraft(unit)
    return unit.type.unitname == "ARMBRAWL" or unit.type.unitname == "ARMHAWK" or unit.type.unitname == "ARMPNIX" or unit.type.unitname == "ARMFIG" or unit.type.unitname == "ARMSFIG" or unit.type.unitname == "CORVAMP" or unit.type.unitname == "CORVENG" or unit.type.unitname == "CORSHAD" or unit.type.unitname == "CORAPE" or unit.type.unitname == "CORHURC" or unit.type.unitname == "CORSFIG"
end

function moduletable.isnavalcombatunit(unit)
    return moduletable.isOneOutOfTwoTypes(unit, "ARMPT", "CORPT") or moduletable.isOneOutOfTwoTypes(unit, "ARMBATS", "CORBATS") or moduletable.isOneOutOfTwoTypes(unit, "ARMMSHIP", "CORMSHIP") or moduletable.isOneOutOfTwoTypes(unit, "ARMCRUS", "CORCRUS")
end

function moduletable.isConstructionUnit(unit)
    return moduletable.isOneOutOfTypes(unit, "ARMCOM", "CORCOM", "ARMCV", "CORCV", "ARMACV", "CORACV", "ARMACSUB", "CORACSUB", "ARMCA", "CORCA", "ARMCH", "CORCH", "ARMCK", "CORCK", "ARMACK", "CORACK", "ARMCSA", "CORCSA", "ARMCS", "CORCS", "ARMACA", "CORACA")
end

function moduletable.isresourcebuilding(unit)
    return moduletable.isOneOutOfTypes(unit, "AAIMEX", "CAIMEX", "AAISOLAR", "ARMSOLAR", "CAISOLAR", "CORSOLAR")
end

function moduletable.isresourcebuildingname(typename)
    return moduletable.isOneOutOfTypenames(typename, "AAIMEX", "CAIMEX", "AAISOLAR", "ARMSOLAR", "CAISOLAR", "CORSOLAR")
end

-- unit type name related functions

function moduletable.determinename(armthingname, corethingname)
    if(me.side_name == "ARM") then
        return armthingname
    end
    if (me.side_name == "CORE") then
        return corethingname
    end
end

function moduletable.determinemetalextractorname()
    if game.mod.id == "taucp" then
        return moduletable.determinename("AAIMEX", "CAIMEX")
    end
    return moduletable.determinename("ARMMEX", "CORMEX")
end

function moduletable.determineunderwatermetalextractorname()
    return moduletable.determinename("ARMUWMEX", "CORUWMEX")
end

function moduletable.iswater(building_name)
    return units[building_name].minwaterdepth > 0
end

return moduletable