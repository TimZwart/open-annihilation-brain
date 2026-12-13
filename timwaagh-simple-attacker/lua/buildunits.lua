local ut = require("unittypes")

local moduletable = {}

function moduletable.buildThingWithFactory2(vehicle_plant, armthingname, corethingname)
    local unit_name = nil
    if(me.side_name == "ARM") then
        unit_name = armthingname
    end
    if(me.side_name == "CORE") then
        unit_name = corethingname
    end
    vehicle_plant:queue(unit_name)
end

function moduletable.buildThingWithFactory(vehicle_plant, unitname)
    vehicle_plant:queue(unitname)
end

function moduletable.buildThingWithVehiclePlant(vehicle_plant, armthingname, corethingname)
    moduletable.buildThingWithFactory2(vehicle_plant, armthingname, corethingname)
end


function moduletable.buildTank(vehicle_plant)
    moduletable.buildThingWithFactory(vehicle_plant, ut.determinelighttankname())
end

function moduletable.buildAntiSwarm(vehicle_plant)
    if game.mod.id == "ta-zero" then
        moduletable.buildThingWithFactory(vehicle_plant, ut.determinetankname())
    else
        moduletable.buildThingWithVehiclePlant(vehicle_plant, "ARMFLASH", "CORLEVLR")
    end
end

function moduletable.buildMediumTank(vehicle_plant)
    moduletable.buildThingWithFactory(vehicle_plant, ut.determinetankname())
end

local function getunittypestobuild(factory)
    local factorytypename = factory.type.unitname
    return game.build_list(factorytypename)
--    local trythis = unittypenamesbyfactory[game.mod.id][factorytypename]
--    if trythis == nil then
--        trythis = unittypenamesbyfactory["ta-3.1c"][factorytypename]
--    end
--    return trythis
end

local defaultunittypesbyfactory = {}
defaultunittypesbyfactory["ta-3.1c"] = {}
defaultunittypesbyfactory["ta-3.1c"]["ARM"] = {}
defaultunittypesbyfactory["ta-3.1c"]["CORE"] = {}
local function adddefaultunitroleforfactory(factoryrole, rolename)
    defaultunittypesbyfactory["ta-3.1c"]["ARM"][factoryrole] = rolename 
    defaultunittypesbyfactory["ta-3.1c"]["CORE"][factoryrole] = rolename
end

local function adddefaultunitroleforfactoryanddifferentiatebyside(factoryrole, rolenamearm, rolenamecore)
    defaultunittypesbyfactory["ta-3.1c"]["ARM"][factoryrole] = rolenamearm
    defaultunittypesbyfactory["ta-3.1c"]["CORE"][factoryrole] = rolenamecore
end

adddefaultunitroleforfactory("vehicleplant", "lighttank")
adddefaultunitroleforfactory("shipyard", "scoutship")
adddefaultunitroleforfactory("advancedshipyard", "battleship")
adddefaultunitroleforfactoryanddifferentiatebyside("advancedvehicleplant", "lightningtank", "superheavytank")
defaultunittypesbyfactory["ta-zero"] = {}
defaultunittypesbyfactory["ta-zero"]["ARM"] = {}
defaultunittypesbyfactory["ta-zero"]["CORE"] = {}
defaultunittypesbyfactory["ta-zero"]["GOK"] = {}
local function adddefaultunitroleforfactorytazero(factoryrole, defaultunitrolename) --if it needs to be different than for ta-3.1c, then it can be set here, otherwise it will be the same as for ta-3.1c because roles are more or less mod agnostic
    defaultunittypesbyfactory["ta-zero"]["ARM"][factoryrole] = defaultunitrolename
    defaultunittypesbyfactory["ta-zero"]["CORE"][factoryrole] = defaultunitrolename
    defaultunittypesbyfactory["ta-zero"]["GOK"][factoryrole] = defaultunitrolename
end
local function adddefaultunitroleforfactorytazeroanddifferentiatebyside(factoryrole, rolenamearm, rolenamecore, rolenamegok) --if it needs to be different than for ta-3.1c, then it can be set here, otherwise it will be the same as for ta-3.1c because roles are more or less mod agnostic
    defaultunittypesbyfactory["ta-zero"]["ARM"][factoryrole] = rolenamearm
    defaultunittypesbyfactory["ta-zero"]["CORE"][factoryrole] = rolenamecore
    defaultunittypesbyfactory["ta-zero"]["GOK"][factoryrole] = rolenamegok
end

adddefaultunitroleforfactorytazero("vehicleplant", "tank")
adddefaultunitroleforfactorytazero("shipyard", "destroyer")
adddefaultunitroleforfactorytazeroanddifferentiatebyside("advancedvehicleplant", "heavytank", "heavytank", "areadenialhovercraft")

local function getDefaultRoleToBuildGivenFactory(factory, mod)
    local modtouse = mod.id
    if defaultunittypesbyfactory[modtouse] == nil then
        modtouse = "ta-3.1c"
    end
    local trythis = defaultunittypesbyfactory[modtouse][me.side_name][ut.giveunitrolegivenunitname(factory.type.unitname)]
    if trythis ~= nil then
        return trythis
    end
    trythis = defaultunittypesbyfactory["ta-3.1c"][me.side_name][ut.giveunitrolegivenunitname(factory.type.unitname)]
    if trythis ~= nil then
        return trythis
    end
    local unittypenames = getunittypestobuild(factory)
    if #unittypenames > 0 then
        local unittype = unittypenames[1]
        local unitrole = ut.giveunitrolegivenunitname(unittype)
        return unitrole
    else
        return nil
    end
end

local function computeBuildPriorityPointsGivenUnitType(targetPlayerCompositionWithUnitType, unittypename)
    --supposed to use a table that maps units of the enemy to priority points for each unit type, but for now it just returns 0 so we can test the default units get built
    return 0
end

function moduletable.unitroletobuildGivenfactory(targetPlayerCompositionWithUnitType, factory, mod)
    local highestunittypename = getDefaultRoleToBuildGivenFactory(factory, mod)
    local highestprioritypoints = 0
    for _, unittypename in ipairs(getunittypestobuild(factory)) do
        local prioritypoints = computeBuildPriorityPointsGivenUnitType(targetPlayerCompositionWithUnitType, unittypename)
        if prioritypoints > highestprioritypoints then
            highestprioritypoints = prioritypoints
            highestunittypename = unittypename
        end
    end
    return highestunittypename
end

local builderunitroletable = {}
builderunitroletable["ta-3.1c"] = {}
builderunitroletable["ta-3.1c"]["ARM"] = {}
builderunitroletable["ta-3.1c"]["CORE"] = {}
local function addbuilderrole(factoryrole, builderunitrole)
    builderunitroletable["ta-3.1c"]["ARM"][factoryrole] = builderunitrole
    builderunitroletable["ta-3.1c"]["CORE"][factoryrole] = builderunitrole
end

addbuilderrole("vehicleplant", "constructionvehicle")
addbuilderrole("advancedvehicleplant", "advancedconstructionvehicle")
addbuilderrole("kbotlab", "constructionkbot")
addbuilderrole("advancedkbotlab", "advancedconstructionkbot")
addbuilderrole("shipyard", "constructionship")
addbuilderrole("advancedshipyard", "advancedconstructionsub")

builderunitroletable["ta-zero"] = {}
builderunitroletable["ta-zero"]["ARM"] = {}
builderunitroletable["ta-zero"]["CORE"] = {}
builderunitroletable["ta-zero"]["GOK"] = {}

local function addbuilderroletazero(factoryrole, builderunitrole)
    builderunitroletable["ta-zero"]["ARM"][factoryrole] = builderunitrole
    builderunitroletable["ta-zero"]["CORE"][factoryrole] = builderunitrole
    builderunitroletable["ta-zero"]["GOK"][factoryrole] = builderunitrole
end

local function addbuilderroletazeroanddifferentiatebyside(factoryrole, armbuilderunitrole, corebuilderunitrole, gokbuilderunitrole)
    builderunitroletable["ta-zero"]["ARM"][factoryrole] = armbuilderunitrole
    builderunitroletable["ta-zero"]["CORE"][factoryrole] = corebuilderunitrole
    builderunitroletable["ta-zero"]["GOK"][factoryrole] = gokbuilderunitrole
end
addbuilderroletazeroanddifferentiatebyside("vehicleplant", "constructionhovercraft", "constructionvehicle", "constructionhovercraft")
addbuilderroletazeroanddifferentiatebyside("shipyard", "constructionsubmarine", "constructionship", "constructionsubmarine")

function moduletable.builderunittobuildgivenfactory(factory, mod)
    local factoryrole = ut.giveunitrolegivenunitname(factory.type.unitname)
    local modtouse = mod.id
    if builderunitroletable[modtouse] == nil then
        modtouse = "ta-3.1c"
    end
    local builderunitrole = builderunitroletable[modtouse][me.side_name][factoryrole]
    if builderunitrole == nil then
        builderunitrole = builderunitroletable["ta-3.1c"][me.side_name][factoryrole] --this is fine because the only factories that do not have a builder unit are t3 gantries and those do not have a builder unit in their ta-3.1c version either, so it is fine to use that as a fallback
    end
    return ut.determinetypename(builderunitrole)
end

return moduletable