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
    return moduletable.isOneOutOfTypenameList(typename, unitTypes)
end
function moduletable.isOneOutOfTypenameList(typename, unitTypes)
    if typename == nil then
        return nil -- this should not happen, returning nil so it crashes soon
    end
    for i=1,#unitTypes do -- prevents cutting the loop short when a nil is encountered
        local unitType = unitTypes[i]
        if typename == unitType then
            return true
        end
    end
    return false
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
local function fillunitnametablewith(rolename, armname, corename)
    unitnametable[rolename] = {}
    unitnametable[rolename]["ta-3.1c"] = {}
    unitnametable[rolename]["ta-3.1c"]["ARM"] = armname
    unitnametable[rolename]["ta-3.1c"]["CORE"] = corename
end
local function fillunitnametablewithtazero(rolename, armname, corename, gokname)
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

fillunitnametablewith("underwatermetalextractor", "ARMUWMEX", "CORUWMEX")

fillunitnametablewithdefault("solarcollector")
unitnametable["solarcollector"]["ta-3.1c"]["ARM"] = "ARMSOLAR"
unitnametable["solarcollector"]["ta-3.1c"]["CORE"] = "CORSOLAR"
unitnametable["solarcollector"]["taucp"] = {}
unitnametable["solarcollector"]["taucp"]["ARM"] = "AAISOLAR"
unitnametable["solarcollector"]["taucp"]["CORE"] = "CAISOLAR"

fillunitnametablewithdefault("bomber")
unitnametable["bomber"]["ta-3.1c"]["ARM"] = "ARMTHUND"
unitnametable["bomber"]["ta-3.1c"]["CORE"] = "CORSHAD"
fillunitnametablewithdefault("strategicbomber")
unitnametable["strategicbomber"]["ta-3.1c"]["ARM"] = "ARMPNIX"
unitnametable["strategicbomber"]["ta-3.1c"]["CORE"] = "CORHURC"
fillunitnametablewithdefault("fighter")
unitnametable["fighter"]["ta-3.1c"]["ARM"] = "ARMFIG"
unitnametable["fighter"]["ta-3.1c"]["CORE"] = "CORVENG"
fillunitnametablewithdefault("stealthfighter")
unitnametable["stealthfighter"]["ta-3.1c"]["ARM"] = "ARMHAWK"
unitnametable["stealthfighter"]["ta-3.1c"]["CORE"] = "CORVAMP"
fillunitnametablewithdefault("seaplanefighter")
unitnametable["seaplanefighter"]["ta-3.1c"]["ARM"] = "ARMSFIG"
unitnametable["seaplanefighter"]["ta-3.1c"]["CORE"] = "CORSFIG"
fillunitnametablewithdefault("gunship")
unitnametable["gunship"]["ta-3.1c"]["ARM"] = "ARMBRAWL"
unitnametable["gunship"]["ta-3.1c"]["CORE"] = "CORAPE"

fillunitnametablewithdefault("lighttank")
unitnametable["lighttank"]["ta-3.1c"]["ARM"] = "ARMFLASH"
unitnametable["lighttank"]["ta-3.1c"]["CORE"] = "CORGATOR"
fillunitnametablewithdefault("tank")
unitnametable["tank"]["ta-3.1c"]["ARM"] = "ARMSTUMP"
unitnametable["tank"]["ta-3.1c"]["CORE"] = "CORRAID"
fillunitnametablewith("amphibioustank", "ARMCROC", "CORSEAL")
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
fillunitnametablewith("antiairship", "ARMAAS", "CORARCH")
fillunitnametablewith("submarine", "ARMSUB", "CORSUB")

fillunitnametablewith("commander", "ARMCOM", "CORCOM")
fillunitnametablewith("constructionvehicle", "ARMCV", "CORCV")
fillunitnametablewith("advancedconstructionvehicle", "ARMACV", "CORACV")
fillunitnametablewith("advancedconstructionvehicle", "ARMACV", "CORACV")
fillunitnametablewith("advancedconstructionsubmarine", "ARMACSUB", "CORACSUB")
fillunitnametablewith("advancedconstructionsubmarine", "ARMACSUB", "CORACSUB")
fillunitnametablewith("constructionaircraft", "ARMCA", "CORCA")
fillunitnametablewith("advancedconstructionaircraft", "ARMACA", "CORACA")
fillunitnametablewith("constructionhovercraft", "ARMCH", "CORCH")
fillunitnametablewith("constructionkbot", "ARMCK", "CORCK")
fillunitnametablewith("advancedconstructionkbot", "ARMACK", "CORACK")
fillunitnametablewith("constructionseaplane", "ARMCSA", "CORCSA") 
fillunitnametablewith("constructionship", "ARMCS", "CORCS") 

--    return moduletable.isOneOutOfTypes(unit, "ARMCOM", "CORCOM", "ARMCV", "CORCV", "ARMACV", "CORACV", "ARMACSUB", "CORACSUB", "ARMCA", "CORCA", "ARMCH", "CORCH", "ARMCK", "CORCK", "ARMACK", "CORACK", "ARMCSA", "CORCSA", "ARMCS", "CORCS", "ARMACA", "CORACA")
function moduletable.determinetypenames(unittype)
    local fortype = unitnametable[unittype]
    local modid = game.mod.id
    local formod = fortype[modid]
    if formod == nil then
        if modid == "tazero" then
            return nil -- ta zero does not fall back onto ota
        end
        formod = fortype["ta-3.1c"] -- lots of things are just the same so default to base game unit
    end
    return formod
end

function moduletable.determinetypename(unittype)
    return moduletable.determinetypenames(unittype)[me.side_name]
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

return moduletable