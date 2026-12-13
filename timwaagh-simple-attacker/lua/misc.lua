local moduletable = {}

function moduletable.islospermanent()
    local retval = me:sees(100, 100) and me:sees(game.map.world_width-100, game.map.world_height-100)
    return retval
end

return moduletable