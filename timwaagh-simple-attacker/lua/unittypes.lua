            -- for functions governing unit types
local li = require("listutil")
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
    if typename == nil then
        return nil -- this should not happen, returning nil so it crashes soon
    end
    local unitTypes = {...}
    return li.isOneOutOfList(typename, unitTypes)
end

function moduletable.isOneOutOfTypenameList(typename, unitTypes)
    return li.isOneOutOfList(typename, unitTypes)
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

function moduletable.iswater(building_name)
    return units[building_name].minwaterdepth > 0
end

local unitnametable = {}

local function fillunitnametablewithdefault(rolename)
    unitnametable[rolename] = {}
    unitnametable[rolename]["ta-3.1c"] = {}
end
local function fillunitnametablewithdefaulttazero(rolename)
    unitnametable[rolename] = {}
    unitnametable[rolename]["ta-zero"] = {}
end

local function fillunitnametablewith(rolename, armname, corename)
    unitnametable[rolename] = {}
    unitnametable[rolename]["ta-3.1c"] = {}
    unitnametable[rolename]["ta-3.1c"]["ARM"] = armname
    unitnametable[rolename]["ta-3.1c"]["CORE"] = corename
end
local function fillunitnametablewithtazero(rolename, armname, corename, gokname)
    unitnametable[rolename]["ta-zero"] = {}
    unitnametable[rolename]["ta-zero"]["ARM"] = armname
    unitnametable[rolename]["ta-zero"]["CORE"] = corename
    unitnametable[rolename]["ta-zero"]["GOK"] = gokname
end

fillunitnametablewithdefault("metalextractor")
unitnametable["metalextractor"]["ta-3.1c"]["ARM"] = "ARMMEX"
unitnametable["metalextractor"]["ta-3.1c"]["CORE"] = "CORMEX"
unitnametable["metalextractor"]["taucp"] = {}
unitnametable["metalextractor"]["taucp"]["ARM"] = "AAIMEX"
unitnametable["metalextractor"]["taucp"]["CORE"] = "CAIMEX"
fillunitnametablewithtazero("metalextractor", "ArmT1Mex_AI", "CoreT1Mex_AI", "GoKT1Mex_AI")

fillunitnametablewith("underwatermetalextractor", "ARMUWMEX", "CORUWMEX")
fillunitnametablewithtazero("underwatermetalextractor", "ArmT1UMex_AI", "CoreT1UMex_AI", "GoKT1UMex_AI")

fillunitnametablewith("metalmaker", "ARMMAKR", "CORMAKR")
fillunitnametablewith("floatingmetalmaker", "ARMFMKR", "CORFMKR")

fillunitnametablewithdefault("solarcollector")
unitnametable["solarcollector"]["ta-3.1c"]["ARM"] = "ARMSOLAR"
unitnametable["solarcollector"]["ta-3.1c"]["CORE"] = "CORSOLAR"
unitnametable["solarcollector"]["taucp"] = {}
unitnametable["solarcollector"]["taucp"]["ARM"] = "AAISOLAR"
unitnametable["solarcollector"]["taucp"]["CORE"] = "CAISOLAR"
fillunitnametablewithtazero("solarcollector", "ArmT1Solar_AI", "CoreT1PGen_AI", "GoKT1PGen_AI")
fillunitnametablewith("tidalgenerator", "ARMTIDE", "CORTIDE")
fillunitnametablewithdefault("bomber")
unitnametable["bomber"]["ta-3.1c"]["ARM"] = "ARMTHUND"
unitnametable["bomber"]["ta-3.1c"]["CORE"] = "CORSHAD"
fillunitnametablewithtazero("bomber", "ArmT1Bomber", "CoreT1LasBomber", "GoKT1Bomber")
fillunitnametablewithdefault("strategicbomber")
unitnametable["strategicbomber"]["ta-3.1c"]["ARM"] = "ARMPNIX"
unitnametable["strategicbomber"]["ta-3.1c"]["CORE"] = "CORHURC"
unitnametable["strategicbomber"]["ta-zero"] = {}
unitnametable["strategicbomber"]["ta-zero"]["ARM"] = "ArmT2Bomber"
fillunitnametablewithdefault("fighter")
unitnametable["fighter"]["ta-3.1c"]["ARM"] = "ARMFIG"
unitnametable["fighter"]["ta-3.1c"]["CORE"] = "CORVENG"
fillunitnametablewithtazero("fighter", "ArmT1Fighter", "CoreT1Fighter", "GoKT1Gunship")
fillunitnametablewithdefault("stealthfighter")
unitnametable["stealthfighter"]["ta-3.1c"]["ARM"] = "ARMHAWK"
unitnametable["stealthfighter"]["ta-3.1c"]["CORE"] = "CORVAMP"
fillunitnametablewithtazero("stealthfighter", "ArmT2Fighter", "CoreT2AAGunship", "GoKT2Fighter")
fillunitnametablewithdefault("seaplanefighter")
unitnametable["seaplanefighter"]["ta-3.1c"]["ARM"] = "ARMSFIG"
unitnametable["seaplanefighter"]["ta-3.1c"]["CORE"] = "CORSFIG"
fillunitnametablewithdefault("gunship")
unitnametable["gunship"]["ta-3.1c"]["ARM"] = "ARMBRAWL"
unitnametable["gunship"]["ta-3.1c"]["CORE"] = "CORAPE"
fillunitnametablewithtazero("gunship", "ArmT2Gunship_AI", "CoreT2Gunship", "GoKT2Gunship")

fillunitnametablewithdefault("lighttank")
unitnametable["lighttank"]["ta-3.1c"]["ARM"] = "ARMFLASH"
unitnametable["lighttank"]["ta-3.1c"]["CORE"] = "CORGATOR"
unitnametable["lighttank"]["ta-zero"]= {}
unitnametable["lighttank"]["ta-zero"]["ARM"] = "ArmT1AsTank"
fillunitnametablewithtazero("lighttank", "ArmT1AsTank", "CoreT1LasTank", "GoKT1ATHover")
fillunitnametablewithdefault("tank")
unitnametable["tank"]["ta-3.1c"]["ARM"] = "ARMSTUMP"
unitnametable["tank"]["ta-3.1c"]["CORE"] = "CORRAID"
fillunitnametablewithtazero("tank", "ArmT1MBTank", "CoreT1LasTank", "GoKT1ATHover")
fillunitnametablewith("amphibioustank", "ARMCROC", "CORSEAL")
unitnametable["amphibioustank"]["ta-zero"]= {}
unitnametable["amphibioustank"]["ta-zero"]["CORE"]= "CoreT2AmpTank"
fillunitnametablewithdefault("superheavytank")
unitnametable["superheavytank"]["ta-3.1c"]["CORE"] = "CORGOL"
fillunitnametablewithdefault("lightningtank")
unitnametable["lightningtank"]["ta-3.1c"]["ARM"] = "ARMLATNK"
fillunitnametablewithdefault("riottank")
unitnametable["riottank"]["ta-3.1c"]["CORE"] = "CORLEVLR"

fillunitnametablewith("scoutship", "ARMPT", "CORPT")
fillunitnametablewith("battleship", "ARMBATS", "CORBATS")
fillunitnametablewith("missileship", "ARMMSHIP", "CORMSHIP")
fillunitnametablewith("cruiser", "ARMCRUS", "CORCRUS")
fillunitnametablewith("destroyer", "ARMROY", "CORROY")
fillunitnametablewithtazero("destroyer", "ArmT1Destroyer", "CoreT1Destroyer", "GoKT1Destroyer")
fillunitnametablewith("antiairship", "ARMAAS", "CORARCH")
fillunitnametablewith("submarine", "ARMSUB", "CORSUB")
fillunitnametablewithtazero("submarine", "ArmT1Sub", "CoreT1Sub", "GoKT1Sub")

fillunitnametablewith("commander", "ARMCOM", "CORCOM")
fillunitnametablewithtazero("commander", "ArmCommander", "CoreCommander", "GoKCommander")
fillunitnametablewith("constructionvehicle", "ARMCV", "CORCV")
unitnametable["constructionvehicle"]["ta-zero"]= {}
unitnametable["constructionvehicle"]["ta-zero"]["CORE"]= "CoreT1ConTank_AI"
fillunitnametablewith("advancedconstructionvehicle", "ARMACV", "CORACV")
unitnametable["advancedconstructionvehicle"]["ta-zero"]= {}
unitnametable["advancedconstructionvehicle"]["ta-zero"]["ARM"]= "ArmT2ConTank_AI"
unitnametable["advancedconstructionvehicle"]["ta-zero"]["CORE"]= "CoreT2ConTank_AI"
fillunitnametablewith("advancedconstructionsubmarine", "ARMACSUB", "CORACSUB")
fillunitnametablewith("constructionaircraft", "ARMCA", "CORCA")
fillunitnametablewithtazero("constructionaircraft", "ArmT1AirCon_AI", "CoreT1AirCon_AI", "GoKT1AirCon_AI")
fillunitnametablewith("advancedconstructionaircraft", "ARMACA", "CORACA")
fillunitnametablewithtazero("advancedconstructionaircraft", "ArmT2AirCon_AI", "CoreT2AirCon_AI", "GoKT2AirCon_AI")
fillunitnametablewith("constructionhovercraft", "ARMCH", "CORCH")
unitnametable["constructionhovercraft"]["ta-zero"]= {}
unitnametable["constructionhovercraft"]["ta-zero"]["ARM"]= "ArmT1ConHover_AI"
unitnametable["constructionhovercraft"]["ta-zero"]["GOK"]= "GoKT1ConHover_AI"
fillunitnametablewith("constructionkbot", "ARMCK", "CORCK")
fillunitnametablewith("advancedconstructionkbot", "ARMACK", "CORACK")
fillunitnametablewith("constructionseaplane", "ARMCSA", "CORCSA")
fillunitnametablewith("constructionship", "ARMCS", "CORCS")
unitnametable["constructionship"]["ta-zero"]= {}
unitnametable["constructionship"]["ta-zero"]["CORE"]= "CoreT1ConShip_AI"
fillunitnametablewithdefaulttazero("constructionsubmarine")
unitnametable["constructionsubmarine"]["ta-zero"]["ARM"]= "ArmT1ConSub_AI"
unitnametable["constructionsubmarine"]["ta-zero"]["GOK"]= "GoKT1ConSub_AI"

fillunitnametablewith("vehicleplant", "ARMVP", "CORVP")
fillunitnametablewithtazero("vehicleplant", "ArmT1HGF_AI", "CoreT1GF_AI", "GoKT1GF_AI")
fillunitnametablewith("advancedvehicleplant", "ARMAVP", "CORAVP")
fillunitnametablewithtazero("advancedvehicleplant", "ArmT2GF_AI", "CoreT2GF_AI", "GoKT2GF_AI")
fillunitnametablewith("shipyard", "ARMSY", "CORSY")
fillunitnametablewithtazero("shipyard", "ArmT1NF_AI", "CoreT1NF_AI", "GoKT1NF_AI")
fillunitnametablewith("advancedshipyard", "ARMASY", "CORASY")
fillunitnametablewith("floatingmissiletower", "ARMFRT", "CORFRT")
fillunitnametablewithtazero("floatingmissiletower", "ArmT1FAATurret", "CoreT1FAATurret", "GoKT1FAATurret")

fillunitnametablewith("missiletower", "ARMRL", "CORRL")
fillunitnametablewithtazero("missiletower", "ArmT1AATurret", "CoreT1AATurret", "GoKT1AATurret")

--    return moduletable.isOneOutOfTypes(unit, "ARMCOM", "CORCOM", "ARMCV", "CORCV", "ARMACV", "CORACV", "ARMACSUB", "CORACSUB", "ARMCA", "CORCA", "ARMCH", "CORCH", "ARMCK", "CORCK", "ARMACK", "CORACK", "ARMCSA", "CORCSA", "ARMCS", "CORCS", "ARMACA", "CORACA")
function moduletable.determinetypenames(unittype)
    local fortype = unitnametable[unittype]
    local modid = game.mod.id
    local formod = fortype[modid]
    if formod == nil then
        if modid == "ta-zero" then
            return nil -- ta zero does not fall back onto ota
        end
        formod = fortype["ta-3.1c"] -- lots of things are just the same so default to base game unit
    end
    return formod
end

function moduletable.determinetypename(unittype)
    local typenames = moduletable.determinetypenames(unittype)
    if typenames == nil then
        -- we got too many logs print("no typename for unit type " .. unittype .. " in mod " .. game.mod.id .. " for side " .. me.side_name)
        return nil -- this means no typename for this unit type in the current mod/side context
    end
    return typenames[me.side_name]
end

function moduletable.determinemetalextractorname()
    return moduletable.determinetypename("metalextractor")
end
function moduletable.determinemetalextractornames()
    return moduletable.determinetypenames("metalextractor")
end

function moduletable.determinesolarcollectorname()
    return moduletable.determinetypename("solarcollector")
end
function moduletable.determinesolarcollectornames()
    return moduletable.determinetypenames("solarcollector")
end

function moduletable.isresourcebuildingname(typename)
    return moduletable.isOneOutOfTypenameList(typename, li.flatten({moduletable.determinemetalextractornames(), moduletable.determinesolarcollectornames()}))
end


function moduletable.determinebombername()
    return moduletable.determinetypename("bomber")
end
function moduletable.determinebombernames()
    return moduletable.determinetypenames("bomber")
end

function moduletable.determinefightername()
    return moduletable.determinetypename("fighter")
end
function moduletable.determinefighternames()
    return moduletable.determinetypenames("fighter")
end

function moduletable.determinestealthfightername()
    return moduletable.determinetypename("stealthfighter")
end
function moduletable.determinestealthfighternames()
    return moduletable.determinetypenames("stealthfighter")
end

function moduletable.determineseaplanefightername()
    return moduletable.determinetypename("seaplanefighter")
end
function moduletable.determineseaplanefighternames()
    return moduletable.determinetypenames("seaplanefighter")
end

function moduletable.determinegunshipname()
    return moduletable.determinetypename("gunship")
end
function moduletable.determinegunshipnames()
    return moduletable.determinetypenames("gunship")
end

function moduletable.determinestrategicbombername()
    return moduletable.determinetypename("strategicbomber")
end
function moduletable.determinestrategicbombernames()
    return moduletable.determinetypenames("strategicbomber")
end

function moduletable.iscombataircraft(unit)
    return moduletable.isOneOutOfTypenameList(unit.type.unitname, li.flatten({moduletable.determinebombernames(), moduletable.determinefighternames(), moduletable.determinegunshipnames(), moduletable.determinestealthfighternames(), moduletable.determineseaplanefighternames(), moduletable.determinegunshipnames(), moduletable.determinestrategicbombernames()}))
end


function moduletable.determinecruisername()
    return moduletable.determinetypename("cruiser")
end
function moduletable.determinecruisernames()
    return moduletable.determinetypenames("cruiser")
end

function moduletable.determinebattleshipname()
    return moduletable.determinetypename("battleship")
end
function moduletable.determinebattleshipnames()
    return moduletable.determinetypenames("battleship")
end

function moduletable.determinescoutshipname()
    return moduletable.determinetypename("scoutship")
end
function moduletable.determinescoutshipnames()
    return moduletable.determinetypenames("scoutship")
end

function moduletable.determinedestroyername()
    return moduletable.determinetypename("destroyer")
end
function moduletable.determinedestroyernames()
    return moduletable.determinetypenames("destroyer")
end

function moduletable.determinesubmarinename()
    return moduletable.determinetypename("submarine")
end
function moduletable.determinesubmarinenames()
    return moduletable.determinetypenames("submarine")
end
function moduletable.determinemissileshipname()
    return moduletable.determinetypename("missileship")
end
function moduletable.determinemissileshipnames()
    return moduletable.determinetypenames("missileship")
end

function moduletable.determineantiairshipname()
    return moduletable.determinetypename("antiairship")
end
function moduletable.determineantiairshipnames()
    return moduletable.determinetypenames("antiairship")
end

function moduletable.isnavalcombatunit(unit)
    return moduletable.isOneOutOfTypenameList(unit.type.unitname, li.flatten({moduletable.determinecruisernames(), moduletable.determinebattleshipnames(), moduletable.determinescoutshipnames(), moduletable.determineantiairshipnames(), moduletable.determinedestroyernames(), moduletable.determinemissileshipnames(), moduletable.determinesubmarinenames()}))
end


function moduletable.determineunderwatermetalextractorname()
    return moduletable.determinetypename("underwatermetalextractor")
end


function moduletable.determineCommanderName()
    return moduletable.determinetypename("commander")
end
function moduletable.determineCommanderNames()
    return moduletable.determinetypenames("commander")
end

function moduletable.determineConstructionVehicleName()
    return moduletable.determinetypename("constructionvehicle")
end
function moduletable.determineConstructionVehicleNames()
    return moduletable.determinetypenames("constructionvehicle")
end

function moduletable.determineAdvancedConstructionSubmarineName()
    return moduletable.determinetypename("advancedconstructionsubmarine")
end
function moduletable.determineAdvancedConstructionSubmarineNames()
    return moduletable.determinetypenames("advancedconstructionsubmarine")
end

function moduletable.determineadvancedconstructionvehiclename()
    return moduletable.determinetypename("advancedconstructionvehicle")
end
function moduletable.determineAdvancedConstructionVehicleNames()
    return moduletable.determinetypenames("advancedconstructionvehicle")
end

function moduletable.determineconstructionaircraftname()
    return moduletable.determinetypename("constructionaircraft")
end
function moduletable.determineConstructionAircraftNames()
    return moduletable.determinetypenames("constructionaircraft")
end

function moduletable.determineadvancedconstructionaircraftname()
    return moduletable.determinetypename("advancedconstructionaircraft")
end
function moduletable.determineAdvancedConstructionAircraftNames()
    return moduletable.determinetypenames("advancedconstructionaircraft")
end

function moduletable.determineconstructionkbotname()
    return moduletable.determinetypename("constructionkbot")
end
function moduletable.determineConstructionKbotNames()
    return moduletable.determinetypenames("constructionkbot")
end

function moduletable.determineadvancedconstructionkbotname()
    return moduletable.determinetypename("advancedconstructionkbot")
end
function moduletable.determineAdvancedConstructionKbotNames()
    return moduletable.determinetypenames   ("advancedconstructionkbot")
end

function moduletable.determineconstructionhovercraftname()
    return moduletable.determinetypename("constructionhovercraft")
end
function moduletable.determineConstructionHovercraftNames()
    return moduletable.determinetypenames("constructionhovercraft")
end

function moduletable.determineconstructionseaplanename()
    return moduletable.determinetypename("constructionseaplane")
end
function moduletable.determineConstructionSeaplaneNames()
    return moduletable.determinetypenames("constructionseaplane")
end

function moduletable.determineconstructionshipname()
    return moduletable.determinetypename("constructionship")
end
function moduletable.determineConstructionshipnames()
    return moduletable.determinetypenames("constructionship")
end
function moduletable.determineconstructionsubmarinename()
    return moduletable.determinetypename("constructionsubmarine")
end
function moduletable.determineConstructionSubmarineNames()
    return moduletable.determinetypenames("constructionsubmarine")
end

function moduletable.isConstructionUnit(unit)
    return moduletable.isOneOutOfTypenameList(unit.type.unitname, li.flatten({moduletable.determineCommanderNames(), moduletable.determineConstructionVehicleNames(), moduletable.determineAdvancedConstructionSubmarineNames(), moduletable.determineAdvancedConstructionAircraftNames(), 
    moduletable.determineAdvancedConstructionKbotNames(), moduletable.determineConstructionAircraftNames(), moduletable.determineConstructionHovercraftNames(), moduletable.determineAdvancedConstructionVehicleNames(), moduletable.determineConstructionKbotNames(), moduletable.determineConstructionSeaplaneNames(), moduletable.determineConstructionshipnames()}))
--    return moduletable.isOneOutOfTypes(unit, "ARMCOM", "CORCOM", "ARMCV", "CORCV", "ARMACV", "CORACV", "ARMACSUB", "CORACSUB", "ARMCA", "CORCA", "ARMCH", "CORCH", "ARMCK", "CORCK", "ARMACK", "CORACK", "ARMCSA", "CORCSA", "ARMCS", "CORCS", "ARMACA", "CORACA")
end

function moduletable.determinelighttankname()
    return moduletable.determinetypename("lighttank")
end
function moduletable.determinelighttanknames()
    return moduletable.determinetypenames("lighttank")
end


function moduletable.determinetankname()
    return moduletable.determinetypename("tank")
end
function moduletable.determinetanknames()
    return moduletable.determinetypenames("tank")
end

function moduletable.determinesuperheavytankname()
    return moduletable.determinetypename("superheavytank")
end
function moduletable.determinesuperheavytanknames()
    return moduletable.determinetypenames("superheavytank")
end

function moduletable.determinelightningtankname()
    return moduletable.determinetypename("lightningtank")
end
function moduletable.determinelightningtanknames()
    return moduletable.determinetypenames("lightningtank")
end

function moduletable.determineriottankname()
    return moduletable.determinetypename("riottank")
end
function moduletable.determineriottanknames()
    return moduletable.determinetypenames("riottank")
end

function moduletable.determineamphibioustankname()
    return moduletable.determinetypename("amphibioustank")
end
function moduletable.determineamphibioustanknames()
    return moduletable.determinetypenames("amphibioustank")
end


function moduletable.isgroundcombatunit(unit)
    return moduletable.isOneOutOfTypenameList(unit.type.unitname, li.flatten({moduletable.determinetanknames(), moduletable.determinelighttanknames(), moduletable.determinelightningtanknames(), moduletable.determinesuperheavytanknames(), moduletable.determineriottanknames(), moduletable.determineamphibioustanknames()}))
end

function moduletable.determinefloatingmissiletowername()
    return moduletable.determinetypename("floatingmissiletower")
end
function moduletable.determinefloatingmissiletowernames()
    return moduletable.determinetypenames("floatingmissiletower")
end
function moduletable.determinevehicleplantname()
    return moduletable.determinetypename("vehicleplant")
end
function moduletable.determinevehicleplantnames()
    return moduletable.determinetypenames("vehicleplant")
end
function moduletable.determineadvancedvehicleplantname()
    return moduletable.determinetypename("advancedvehicleplant")
end
function moduletable.determineadvancedvehicleplantnames()
    return moduletable.determinetypenames("advancedvehicleplant")
end
function moduletable.determineshipyardname()
    return moduletable.determinetypename("shipyard")
end
function moduletable.determineshipyardnames()
    return moduletable.determinetypenames("shipyard")
end
function moduletable.determineadvancedshipyardname()
    return moduletable.determinetypename("advancedshipyard")
end
function moduletable.determineadvancedshipyardnames()
    return moduletable.determinetypenames("advancedshipyard")
end
function moduletable.determinemetalmakername()
    return moduletable.determinetypename("metalmaker")
end
function moduletable.determinemetalmakernames()
    return moduletable.determinetypenames("metalmaker")
end
function moduletable.determinetidalgeneratorname()
   return moduletable.determinetypename("tidalgenerator")
end
function moduletable.determinetidalgeneratornames()
    return moduletable.determinetypenames("tidalgenerator")
end
function moduletable.determinefloatingmetalmakername()
    return moduletable.determinetypename("floatingmetalmaker")
end
function moduletable.determinefloatingmetalmakernames()
    return moduletable.determinetypenames("floatingmetalmaker")
end
function moduletable.determinemissiletowernames()
    return moduletable.determinetypenames("missiletower")
end
function moduletable.determinemissiletowername()
    return moduletable.determinetypename("missiletower")
end

function moduletable.giveunitrolegivenunitname(unitname)
    for rolename, modtable in pairs(unitnametable) do
        if modtable[game.mod.id] and modtable[game.mod.id][me.side_name] == unitname then
            return rolename
        end
    end
    for rolename, modtable in pairs(unitnametable) do
        if modtable["ta-3.1c"] and modtable["ta-3.1c"][me.side_name] == unitname then
            return rolename
        end
    end
    return nil -- no role found for this unit name
end

function moduletable.givedefaultt1groundbuildername(factorytypename)
    if factorytypename == moduletable.determinevehicleplantname() then
        return moduletable.determineConstructionVehicleName()
    elseif factorytypename == moduletable.determineshipyardname() then
        return moduletable.determineAdvancedConstructionSubmarineName()
    elseif factorytypename == moduletable.determineadvancedvehicleplantname() then
        return moduletable.determineadvancedconstructionvehiclename()
    elseif factorytypename == moduletable.determineadvancedshipyardname() then
        return moduletable.determineAdvancedConstructionSubmarineName()
    else
        return nil -- no t1 ground builder for this factory type
    end
    
end
return moduletable