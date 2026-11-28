local moduletable = {}

function moduletable.islospermanent()
    return me:sees(0, 0) and me:sees(game.map.world_width, game.map.world_height)
end

return moduletable