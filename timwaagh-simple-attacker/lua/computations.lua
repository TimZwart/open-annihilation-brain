local moduletable = {}
function moduletable.square ( x )
    return x * x
end

function moduletable.worldpostocellpos (x, z) 
    return {x=x:floor()//16, z=z:floor()//16}
end

return moduletable