local moduletable = {}
function moduletable.hasT2Naval()
    if game.mod.id == "ta-zero" then
        return false
    end
    return true
end
return moduletable
