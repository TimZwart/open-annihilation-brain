local moduletable = {}
function moduletable.square ( x )
    return x * x
end

function moduletable.worldpostocellpos (x, z) 
    return {x=x:floor()//16, z=z:floor()//16}
end
function moduletable.worldpostocellpos_respectsconvention (x, z) 
    local cellpos = moduletable.worldpostocellpos(x, z)
    return {cx=cellpos.x, cz=cellpos.z}
end

function moduletable.distsquared_in_cells (a, b)
    return moduletable.square(a.cx - b.cx) + moduletable.square(a.cz - b.cz)
end

function moduletable.cellposcentretoworldpos(cx, cz)
    return {x=cx*16+8, z=cz*16+8}
end

function moduletable.distsquared(a, b)
    return moduletable.square(a.x - b.x) + moduletable.square(a.z- b.z)
end

function moduletable.positiontonumber(position)
    return {x=position.x:tonumber(), z=position.z:tonumber()}
end

function moduletable.floorxz(position)
    return {x=math.floor(position.x), z=math.floor(position.z)}
end

function moduletable.vectorminus(a, b)
    return {x=a.x - b.x, z=a.z - b.z}
end

function moduletable.vectorplus(a,b)
    return {x=a.x+b.x, z=a.z+b.z} 
end

function moduletable.scalarmul(s,v)
    return {x=s*v.x, z=s*v.z}
end
return moduletable