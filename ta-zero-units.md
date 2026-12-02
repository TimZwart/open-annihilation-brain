# TA: Zero units (Alpha 5b)

Read from `Mods/ta-zero/TAZ31.gp3` (folders `ZUnits` and `ZBuildMenu`). `game.mod.id` is `"ta-zero"`. The sides in `game.mod.sides` are `GOK` (SIDE0), then `ARM` and `CORE`; their commanders are `GoKCommander`, `ArmCommander` and `CoreCommander`.

Names are longer than 8 letters and mixed case. `units[...]` lookups ignore case, but `==` does not, so compare `unitname` in one case on both sides.

Every unit with an `_AI` twin: the twin is the mod's simplified copy for TA's built-in computer player (its file says `Side=Arm`; the normal one says `Side=NotForAI_Arm`). The twins drop abilities such as the D-gun, capture and transport. The tables below list the normal units; a brain can build those.


## ARM

### COMMANDER

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmCommander` | Commander | Commander of Arm Rebellion | 3720 | commander, builder, makes metal, energy +8, armed |

### CNSTR

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1FEKbot` | Settler | T1 Field Engineer Kbot | 104 | builder, armed |
| `ArmT1AirCon` | Overseer | T1 Transport/Construction Aircraft | 162 | builder, energy +1, air, armed |
| `ArmT1ConHover` | Custodian | T1 Construction Hovercraft | 168 | builder, energy +1, hover |
| `ArmT2AirCon` | Atlas | T2 Transport/Construction Aircraft | 288 | builder, energy +2, air, armed |
| `ArmT2ConTank` | Machinist | T2 Construction Vehicle | 300 | builder, energy +2 |
| `ArmT2FEKbot` | Sapper | T2 Field Engineer Kbot | 324 | builder, armed |

### PLANT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1LGF` | T1 Light Ground Factory | Builds T1 Light Units | 300 | builder |
| `ArmT1AF` | T1 Aircraft Factory | Builds T1 Air Units | 430 | builder |
| `ArmT1NF` | T1 Naval Factory | Builds T1 Naval Units | 500 | builder, water depth >= 25 |
| `ArmT1HGF` | T1 Heavy Ground Factory | Builds T1 Heavy Units | 520 | builder |
| `ArmT2AF` | T2 Aircraft Factory | Builds T2 Air Units | 700 | builder |
| `ArmT2GF` | T2 Ground Factory | Builds T2 Ground Units | 1100 | builder |

### METAL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1MS` | Metal Storage | Increases Metal Storage By 1000 | 100 |  |
| `ArmT1FMex` | Frontier Extractor | Extracts 2 Metal Per Second | 140 | extracts metal, armed |
| `ArmT1Mex` | Metal Extractor | Extracts 3 Metal Per Second | 200 | extracts metal |
| `ArmT1UMex` | Underwater Metal Extractor | Extracts 3 Metal Per Second | 200 | extracts metal, water depth >= 12 |
| `ArmT2Mex` | High Yield Metal Extractor | Extracts 6 Metal Per Second | 600 | extracts metal |

### ENERGY

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1Solar` | Solar Panel | Produces 4 Energy Per Second | 60 |  |
| `ArmT1FSolar` | Floating Solar Panel | Produces 4 Energy Per Second | 65 | water depth >= 5 |
| `ArmT1ES` | Energy Storage | Increases Energy Storage By 1000 | 90 |  |
| `ArmT1Geo` | Geothermal Power Plant | Produces 30 Energy Per Second | 300 |  |
| `ArmT2PGen` | Fusion Reactor | Produces 80 Energy Per Second | 960 |  |

### TANK

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1ReconHover` | Outrider | T1 Reconnaissance Hovercraft | 36 | hover, armed |
| `ArmT1ScoutTank` | Harasser | T1 Light Attack Half-Track | 60 | armed |
| `ArmT1AsTank` | Scorpion | T1 Skirmish Tank | 96 | armed |
| `ArmT1AAHover` | Stinger | T1 Anti-Air Hovercraft | 126 | hover, armed |
| `ArmT1MBTank` | Havoc | T1 Battle Tank | 216 | armed |
| `ArmT1ArtTank` | Ballista | T1 Mobile Rocket Launcher | 225 | armed |
| `ArmT1RGHover` | Viking | T1 Attack Hovercraft | 234 | hover, armed |
| `ArmT2RadarHover` | Spotter | T2 Radar Hovercraft | 360 | hover, armed |
| `ArmT2JammerHover` | Scrambler | T2 Radar Jammer Hovercraft | 378 | hover, armed |
| `ArmT2AATank` | Anarchist | T2 Anti-Air Tank | 405 | armed |
| `ArmT2ArtTank` | Mauler | T2 Artillery Vehicle | 900 | armed |
| `ArmT2RGTank` | Devastator | T2 Heavy Assault Tank | 1152 | armed |

### KBOT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1InfKbot` | Marine | T1 Infantry Kbot | 20 | armed |
| `ArmT1ArtKbot` | Broadside | T1 Artillery Kbot | 189 | armed |
| `ArmT2SaboKbot` | Infiltrator | T2 Sniper/Saboteur Kbot | 198 | armed |
| `ArmT2JumpKbot` | Raptor | T2 Fast Attack Jumpjet Kbot | 279 | armed |
| `ArmT2AsKbot` | Varjag | T2 Shock Assault Kbot | 306 | armed |

### VTOL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1Recon` | Predator | T1 Reconnaissance Aircraft | 54 | air, armed |
| `ArmT1Fighter` | Rebel | T1 Fighter | 60 | air, armed |
| `ArmT1Dropship` | Hercules | T1 Transport Aircraft | 95 | air, armed |
| `ArmT2Recon` | Visitant | T2 Reconnaissance Aircraft | 210 | air, armed |
| `ArmT2Fighter` | Falcon | T2 Interceptor | 225 | air, armed |
| `ArmT1Bomber` | Corsair | T1 Bomber | 255 | air, armed |
| `ArmT2Gunship` | Liberator | T2 Gunship | 348 | air, armed |
| `ArmT2Bomber` | Vindicator | T2 Tactical Bomber | 765 | air, armed |

### SHIP

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1ConSub` | Underling | T1 Construction Submarine | 369 | builder, energy +2, armed |
| `ArmT1Sub` | Steelhead | T1 Submarine | 840 | armed |
| `ArmT1Destroyer` | Patriot | T1 Destroyer | 960 | floats, armed |

### FORT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1PD` | Wall | T1 Perimeter Defence | 20 |  |
| `ArmT1FPD` | Blockade | T1 Floating Perimeter Defence | 30 | water depth >= 5 |
| `ArmT1PDTurret` | Autogun | T1 Perimeter Defence Turret | 150 | armed |
| `ArmT1AATurret` | Watchtower | T1 Anti-Air Turret | 180 | armed |
| `ArmT1FAATurret` | Watchtower NS | T1 Floating Anti-Air Turret | 180 | water depth >= 5, armed |
| `ArmT1FPDTurret` | Harpoon | T1 Floating Perimeter Defence Turret | 180 | water depth >= 5, armed |
| `ArmT1HDTurret` | Hammer | T1 Artillery Turret | 300 | armed |
| `ArmT1FTLTurret` | Trident | T1 Floating Torpedo Turret | 500 | water depth >= 15, armed |
| `ArmT2AATurret` | Radical | T2 Anti-Air Turret | 550 | armed |
| `ArmT2PDTurret` | Dauntless | T2 Perimeter Defence Turret | 630 | armed |
| `ArmT2Launcher` | Retaliator | T2 Tactical Missile Silo (Consumes 40 Energy Per Second) | 1200 | armed |
| `ArmT2HDTurret` | Defiant | T2 Heavy Defence Turret | 1400 | armed |

### SPECIAL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `ArmT1Mine` | Caltrop | T1 Proximity Mine | 10 |  |
| `ArmT1FMine` | Riptide | T1 Submerged Mine | 32 | water depth >= 5 |
| `ArmT2Mine` | Buster | T2 Anti-Armor Mine | 32 |  |
| `ArmT2Jammer` | Blindspot | T2 Radar Jammer (Consumes 4 Energy Per Second) | 50 |  |
| `ArmT1Radar` | Vigilant | T1 Radar Tower (Consumes 8 Energy Per Second) | 200 |  |
| `ArmT1Sonar` | Sentinel | T1 Naval Sensor Station (Consumes 8 Energy Per Second) | 225 | water depth >= 15 |
| `ArmT1AirPad` | Aircraft Repair Center | Automatic Aircraft Repairing | 400 | builder |
| `ArmT2Radar` | Cognizant | T2 Radar Tower (Consumes 48 Energy Per Second) | 450 |  |
| `ArmT2Stealth` | Enigma | T2 Stealth Field Generator (Consumes 40 Energy Per Second) | 500 |  |

## CORE

### COMMANDER

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreCommander` | Commander | Commander of Core's Tactical Division | 3840 | commander, builder, makes metal, energy +5, armed |

### CNSTR

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1SupHover` | Monitor | T1 Support Hovercraft | 120 | builder, hover, armed |
| `CoreT1ConTank` | Laborer | T1 Construction Vehicle | 168 | builder, energy +1 |
| `CoreT1AirCon` | Curator | T1 Transport/Construction Aircraft | 171 | builder, energy +1, air, armed |
| `CoreT2AirCon` | Envoy | T2 Transport/Construction Aircraft | 324 | builder, energy +2, air, armed |
| `CoreT2ConTank` | Artificer | T2 Construction Vehicle | 336 | builder, energy +2 |

### PLANT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1AF` | T1 Air Laboratory | Builds T1 Air Units | 450 | builder |
| `CoreT1GF` | T1 Ground Laboratory | Builds T1 Ground Units | 500 | builder |
| `CoreT1NF` | T1 Sea Laboratory | Builds T1 Naval Units | 500 | builder, water depth >= 25 |
| `CoreT2AF` | T2 Air Laboratory | Builds T2 Air Units | 725 | builder |
| `CoreT2GF` | T2 Ground Laboratory | Builds T2 Ground Units | 1050 | builder |

### METAL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1MS` | Metal Storage | Increases Metal Storage By 2000 | 190 |  |
| `CoreT1Mex` | Metal Extractor | Extracts 3 Metal Per Second | 200 | extracts metal |
| `CoreT1UMex` | Underwater Metal Extractor | Extracts 3 Metal Per Second | 200 | extracts metal, water depth >= 12 |
| `CoreT2Mex` | Heavy Metal Extractor | Extracts 6 Metal Per Second | 650 | extracts metal |

### ENERGY

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1FPGen` | Tidal Generator | Produces 5 Energy Per Second | 80 | water depth >= 20 |
| `CoreT1PGen` | Power Generator | Produces 10 Energy Per Second | 145 |  |
| `CoreT1ES` | Energy Storage | Increases Energy Storage By 2000 | 160 |  |
| `CoreT1Geo` | Geothermal Power Plant | Produces 30 Energy Per Second | 305 |  |
| `CoreT2PGen` | Fusion Power Plant | Produces 100 Energy Per Second | 1200 |  |

### TANK

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1ScoutBike` | Errant | T1 Light Attack Bike | 54 | armed |
| `CoreT2Spy` | Inquisitor | T2 Spy Kbot | 120 | builder, armed |
| `CoreT1AATank` | Tracker | T1 Anti-Air Half-Track | 144 | armed |
| `CoreT1LasHover` | Marauder | T1 Assault Hovercraft | 243 | hover, armed |
| `CoreT1LasTank` | Aegis | T1 Assault Tank | 300 | armed |
| `CoreT1ArtTank` | Arclite | T1 Artillery Tank | 336 | armed |
| `CoreT2AmpTank` | Raider | T2 Amphibious Stealth Tank | 432 | armed |
| `CoreT2EWHover` | Blackout | T2 Electronic Warfare Hovercraft | 720 | hover, armed |
| `CoreT2ArtTank` | Mediator | T2 Artillery Tank | 1170 | armed |
| `CoreT2BTank` | Behemoth | T2 Siege Tank | 1224 | armed |

### KBOT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1ScoutKbot` | Pathfinder | T1 Scout Kbot | 63 | armed |
| `CoreT1AsKbot` | Grunt | T1 Assault Kbot | 78 | armed |
| `CoreT1RocKbot` | Enforcer | T1 Fire Support Kbot | 180 | armed |
| `CoreT2AsKbot` | Nephilim | T2 Anti-Assault Kbot | 312 | armed |
| `CoreT2AASpider` | Crasher | T2 Anti-Air Kbot | 396 | armed |
| `CoreT2LasKbot` | Titan | T2 Anti-Armor Kbot | 423 | armed |

### VTOL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1Fighter` | Hornet | T1 Interceptor | 72 | air, armed |
| `CoreT1Dropship` | Vector | T1 Transport Aircraft | 140 | air, armed |
| `CoreT1Gunship` | Hunter | T1 Gunship | 150 | air, armed |
| `CoreT1LasBomber` | Aurora | T1 Laser Bomber | 235 | air, armed |
| `CoreT2AAGunship` | Loki | T2 Anti-Air Gunship | 420 | air, armed |
| `CoreT2Recon` | Beholder | T2 Surveillance/Electronic Warfare Aircraft | 504 | air, armed |
| `CoreT2Gunship` | Thor | T2 Gunship | 588 | air, armed |

### SHIP

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1ConShip` | Executor | T1 Construction Frigate | 360 | builder, energy +2, floats, armed |
| `CoreT1AAShip` | Sky Sweeper | T1 Anti-Air Frigate | 540 | floats, armed |
| `CoreT1RocShip` | Triton | T1 Assault Frigate | 720 | floats, armed |
| `CoreT1Sub` | Neptune | T1 Submarine | 1008 | armed |
| `CoreT1Destroyer` | Proteus | T1 Destroyer | 1128 | floats, armed |

### FORT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1PD` | Hex | T1 Perimeter Defence | 20 |  |
| `CoreT1FPD` | Ward | T1 Floating Perimeter Defence | 30 | water depth >= 5 |
| `CoreT1AATurret` | Sentry | T1 Anti-Air Turret | 189 | armed |
| `CoreT1FAATurret` | Sentry NS | T1 Floating Anti-Air Turret | 189 | water depth >= 5, armed |
| `CoreT1FPDTurret` | Perforator | T1 Floating Perimeter Defence Turret | 190 | water depth >= 5, armed |
| `CoreT1PDTurret` | Puncturer | T1 Perimeter Defence Turret | 200 | armed |
| `CoreT1ADTurret` | Incinerator | T1 Area Denial Pillbox | 228 | armed |
| `CoreT1FTLTurret` | Submerger | T1 Floating Torpedo Turret | 515 | water depth >= 15, armed |
| `CoreT2AATurret` | Artemis | T2 Anti-Air Turret | 610 | armed |
| `CoreT1ArtTurret` | Retributor | T1 Artillery Turret | 650 | armed |
| `CoreT2PDTurret` | Adamant | T2 Perimeter Defence Turret | 760 | armed |
| `CoreT2HDTurret` | Tyrant | T2 Heavy Defence Turret | 1600 | armed |
| `CoreT2ArtTurret` | Arbiter | T2 Artillery Turret | 2200 | armed |

### SPECIAL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `CoreT1Sensor` | Warning Beacon | T1 Sensor | 10 |  |
| `CoreT2Sensor` | Voyeur | T2 Cloaked Sensor | 25 |  |
| `CoreT2Mine` | Extinguisher | T2 Plasma Mine | 32 |  |
| `CoreT2Jammer` | Umbra | T2 Radar Jammer (Consumes 5 Energy Per Second) | 70 |  |
| `CoreT1Radar` | Argus | T1 Radar Tower (Consumes 10 Energy Per Second) | 205 |  |
| `CoreT1Sonar` | Observatory | T1 Naval Sensor Station (Consumes 10 Energy Per Second) | 230 | water depth >= 15 |
| `CoreT1AirPad` | Aircraft Repair Center | Automatic Aircraft Repairing | 400 | builder |
| `CoreT2Shield` | Patron | T2 Shield Generator (Consumes 25 Energy Per Second) | 400 |  |
| `CoreT2Radar` | Omniscient | T2 Radar Tower (Consumes 30 Energy Per Second) | 450 |  |
| `CoreT2Stealth` | Arcanum | T2 Stealth Field Generator (Consumes 50 Energy Per Second) | 550 |  |
| `CoreT2Shield2` | Bastion | T2 Shield Generator (Consumes 50 Energy Per Second) | 650 |  |

## GOK

### COMMANDER

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKCommander` | Guardian | Guardian of Kadesh | 3600 | commander, builder, makes metal, energy +6, armed |

### CNSTR

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1FEHover` | Emissary | T1 Field Engineer Hovercraft | 156 | builder, hover, armed |
| `GoKT1ConHover` | Protector | T1 Construction Hovercraft | 180 | builder, energy +1, hover |
| `GoKT1AirCon` | Eudaemon | T1 Transport/Construction Aircraft | 192 | builder, energy +1, air, armed |
| `GoKT2ConHover` | Creator | T2 Construction Hovercraft | 324 | builder, energy +2, hover |
| `GoKT2AirCon` | Rapture | T2 Transport/Construction Aircraft | 348 | builder, energy +2, air, armed |
| `GoKT2AirJammer` | Deceiver | T2 Field Engineer/Radar Jammer Aircraft | 450 | builder, air, armed |

### PLANT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1AF` | T1 Aero Platform | Builds T1 Air Units | 450 | builder |
| `GoKT1GF` | T1 Terra Platform | Builds T1 Ground Units | 500 | builder |
| `GoKT1NF` | T1 Hydro Platform | Builds T1 Naval Units | 500 | builder, water depth >= 25 |
| `GoKT2AF` | T2 Aero Platform | Builds T2 Air Units | 750 | builder |
| `GoKT2GF` | T2 Terra Platform | Builds T2 Ground Units | 1000 | builder |

### METAL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1MS` | Metal Storage | Increases Metal Storage By 2000 | 195 |  |
| `GoKT1Mex` | Extractor | Extracts 3 Metal Per Second | 200 | extracts metal |
| `GoKT1UMex` | Underwater Extractor | Extracts 3 Metal Per Second | 200 | extracts metal, water depth >= 12 |
| `GoKT2Mex` | Exploiter | Extracts 6 Metal Per Second | 600 | extracts metal |

### ENERGY

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1SNode` | Shield Node | T1 Perimeter Shield | 12 |  |
| `GoKT1FSNode` | Shield Node NS | T1 Floating Perimeter Shield | 18 | water depth >= 5 |
| `GoKT1FSolar` | Floating Solar Panel | Produces 4 Energy Per Second | 60 | water depth >= 5 |
| `GoKT1ES` | Energy Storage | Increases Energy Storage By 2000 | 150 |  |
| `GoKT1PGen` | Dynamo | Produces 12 Energy Per Second | 170 |  |
| `GoKT1Geo` | Geothermal Power Plant | Produces 30 Energy Per Second | 310 |  |
| `GoKT2PGen` | Furnace | Produces 120 Energy Per Second | 1440 |  |

### TANK

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1ScoutHover` | Faerie | T1 Scout Hovercraft | 72 | hover, armed |
| `GoKT1AAHover` | Harbinger | T1 Anti-Air/Artillery Hovercraft | 162 | hover, armed |
| `GoKT1SupHover` | Domina | T1 Support Hovercraft | 252 | hover, armed |
| `GoKT1ATHover` | Scourge | T1 Anti-Tank Hovercraft | 333 | hover, armed |
| `GoKT2SupHover` | Magus | T2 Area Denial Hovercraft | 828 | hover, armed |

### KBOT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1AsKbot` | Disciple | T1 Assault Kbot | 81 | armed |
| `GoKT1HSKbot` | Reaper | T1 Heavy Support Kbot | 207 | armed |
| `GoKT2JumpKbot` | Valkyrie | T2 Fast Attack Jumpjet Kbot | 384 | hover, armed |
| `GoKT2AARpod` | Daybreak | T2 Anti-Air Runnerpod | 504 | armed |
| `GoKT2ATRpod` | Immortal | T2 Anti-Armor Runnerpod | 1026 | armed |
| `GoKT2ArtRpod` | Nightfall | T2 Artillery Runnerpod | 1080 | armed |
| `GoKT3SupRpod` | Matriarch | T3 Battlefield Control Runnerpod | 6120 | armed |

### VTOL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1Recon` | Phantasm | T1 Reconnaissance Probe | 117 | air |
| `GoKT1Dropship` | Herald | T1 Transport Aircraft | 120 | air, armed |
| `GoKT1Gunship` | Spectre | T1 Fighter/Gunship | 168 | air, armed |
| `GoKT1Bomber` | Dirgesinger | T1 Bomber | 230 | air, armed |
| `GoKT2Fighter` | Wraith | T2 Interceptor | 240 | air, armed |
| `GoKT2Gunship` | Radiant | T2 Gunship | 567 | air, armed |

### SHIP

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1ConSub` | Preserver | T1 Construction Submarine | 396 | builder, energy +2, armed |
| `GoKT1Sub` | Siren | T1 Scout Submarine | 744 | armed |
| `GoKT1Destroyer` | Sea Dragon | T1 Destroyer | 1176 | floats, armed |

### FORT

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1PD` | Star | T1 Perimeter Defence | 15 |  |
| `GoKT2DecoyFPDT` | Illusion NS | Mimics T1 Floating Perimeter Defence Turret | 25 | water depth >= 5, armed |
| `GoKT2DecoyPDT` | Illusion | Mimics T1 Perimeter Defence Turret | 25 | armed |
| `GoKT1AATurret` | Stargazer | T1 Anti-Air Turret | 184 | armed |
| `GoKT1FAATurret` | Stargazer NS | T1 Floating Anti-Air Turret | 184 | water depth >= 5, armed |
| `GoKT1FPDTurret` | Admonisher NS | T1 Floating Perimeter Defence Turret | 190 | water depth >= 5, armed |
| `GoKT1PDTurret` | Admonisher | T1 Perimeter Defence Turret | 190 | armed |
| `GoKT1HDTurret` | Black Dawn | T1 Artillery Turret | 425 | armed |
| `GoKT2AATurret` | Fermata | T2 Anti-Air Stasis Device | 560 | armed |
| `GoKT1FTLTurret` | Nix Rose | T1 Floating Torpedo Turret | 590 | water depth >= 15, armed |
| `GoKT2AALauncher` | Starburst | T2 Anti-Air Silo | 630 | armed |
| `GoKT2PDTurret` | Pillar of Light | T2 Perimeter Defence Turret | 810 | armed |
| `GoKT2ArtTurret` | Blazing Orchid | T2 Artillery Turret | 1950 | armed |

### SPECIAL

| unitname | name | description | metal | notes |
|---|---|---|---|---|
| `GoKT1PMine` | Jinx | T1 Photon Torpedo Mine | 20 | armed |
| `GoKT2SMine` | Caesura | T2 Stasis Mine | 40 |  |
| `GoKT2Jammer` | Raveller | T2 Cloaked Radar Jammer (Consumes 6 Energy Per Second) | 75 |  |
| `GoKT1Radar` | Pylon | T1 Radar Tower (Consumes 12 Energy Per Second) | 215 |  |
| `GoKT1Sonar` | Pharos | T1 Naval Sensor Station (Consumes 12 Energy Per Second) | 235 | water depth >= 15 |
| `GoKT1AirPad` | Aircraft Repair Center | Automatic Aircraft Repairing | 420 | builder |
| `GoKT2Radar` | Beacon | T2 Radar Tower (Consumes 24 Energy Per Second) | 450 |  |
| `GoKT2Stealth` | Eclipse | T2 Stealth Field Generator (Consumes 60 Energy Per Second) | 520 |  |
| `GoKT2Shield` | Haven | T2 Shield Generator (Consumes 40 Energy Per Second) | 600 | armed |
| `GoKT2Shield2` | Sanctuary | T2 Shield Generator (Consumes 60 Energy Per Second) | 800 |  |

## Build lists (normal units only)

- `ArmCommander`: `ArmT1Geo`, `ArmT1Mex`, `ArmT1Solar`, `ArmT1PD`, `ArmT1PDTurret`, `ArmT1AATurret`, `ArmT1HDTurret`, `ArmT1LGF`, `ArmT1AF`, `ArmT1HGF`, `ArmT1AirPad`, `ArmT2GF`, `ArmT1UMex`, `ArmT1FSolar`, `ArmT1MS`, `ArmT1ES`, `ArmT1FPDTurret`, `ArmT1FAATurret`, `ArmT1FTLTurret`, `ArmT1FPD`, `ArmT1NF`, `ArmT1Radar`, `ArmT1Sonar`
- `ArmT1AF`: `ArmT1AirCon`, `ArmT1Dropship`, `ArmT1Recon`, `ArmT1Fighter`, `ArmT1Bomber`
- `ArmT1AirCon`: `ArmT1Mex`, `ArmT1Solar`, `ArmT1Geo`, `ArmT1PD`, `ArmT1PDTurret`, `ArmT1AATurret`, `ArmT1HDTurret`, `ArmT1LGF`, `ArmT1AF`, `ArmT1HGF`, `ArmT1AirPad`, `ArmT2AF`, `ArmT1UMex`, `ArmT1FSolar`, `ArmT1MS`, `ArmT1ES`, `ArmT1FPDTurret`, `ArmT1FAATurret`, `ArmT1FTLTurret`, `ArmT1FPD`, `ArmT1NF`, `ArmT1Radar`, `ArmT1Sonar`
- `ArmT1ConHover`: `ArmT1Mex`, `ArmT1Solar`, `ArmT1Geo`, `ArmT1PD`, `ArmT1PDTurret`, `ArmT1AATurret`, `ArmT1HDTurret`, `ArmT1LGF`, `ArmT1AF`, `ArmT1HGF`, `ArmT1AirPad`, `ArmT2GF`, `ArmT1UMex`, `ArmT1FSolar`, `ArmT1MS`, `ArmT1ES`, `ArmT1FPDTurret`, `ArmT1FAATurret`, `ArmT1FTLTurret`, `ArmT1FPD`, `ArmT1NF`, `ArmT1Radar`, `ArmT1Sonar`
- `ArmT1ConSub`: `ArmT1UMex`, `ArmT1FSolar`, `ArmT1FPDTurret`, `ArmT1FAATurret`, `ArmT1FTLTurret`, `ArmT1FPD`, `ArmT1FMine`, `ArmT1NF`, `ArmT1Sonar`
- `ArmT1FEKbot`: `ArmT1Mex`, `ArmT1Solar`, `ArmT1FMex`, `ArmT1Geo`, `ArmT1PDTurret`, `ArmT1AATurret`, `ArmT1FPDTurret`, `ArmT1FAATurret`, `ArmT1PD`, `ArmT1FPD`, `ArmT1Mine`, `ArmT1UMex`, `ArmT1FSolar`
- `ArmT1HGF`: `ArmT1ConHover`, `ArmT1AsTank`, `ArmT1ArtKbot`, `ArmT1MBTank`, `ArmT1RGHover`, `ArmT1AAHover`, `ArmT1ArtTank`
- `ArmT1LGF`: `ArmT1FEKbot`, `ArmT1ReconHover`, `ArmT1InfKbot`, `ArmT1ScoutTank`
- `ArmT1NF`: `ArmT1ConSub`, `ArmT1ConHover`, `ArmT1ReconHover`, `ArmT1RGHover`, `ArmT1AAHover`, `ArmT1Destroyer`, `ArmT1Sub`
- `ArmT2AF`: `ArmT2AirCon`, `ArmT2Recon`, `ArmT2Fighter`, `ArmT2Gunship`, `ArmT2Bomber`
- `ArmT2AirCon`: `ArmT2Mex`, `ArmT2PGen`, `ArmT2PDTurret`, `ArmT2AATurret`, `ArmT2HDTurret`, `ArmT2Launcher`, `ArmT2AF`, `ArmT2GF`, `ArmT1AF`, `ArmT3AF`, `ArmT2Radar`, `ArmT2Stealth`
- `ArmT2ConTank`: `ArmT2Mex`, `ArmT2PGen`, `ArmT2PDTurret`, `ArmT2AATurret`, `ArmT2HDTurret`, `ArmT2Launcher`, `ArmT2AF`, `ArmT2GF`, `ArmT1HGF`, `ArmT3GF`, `ArmT2Radar`, `ArmT2Stealth`
- `ArmT2FEKbot`: `ArmT2Mex`, `ArmT1Solar`, `ArmT2PDTurret`, `ArmT2AATurret`, `ArmT1PDTurret`, `ArmT1AATurret`, `ArmT1HDTurret`, `ArmT2Jammer`, `ArmT1PD`, `ArmT1FPD`, `ArmT1Mine`, `ArmT2Mine`
- `ArmT2GF`: `ArmT2ConTank`, `ArmT2FEKbot`, `ArmT2JumpKbot`, `ArmT2SaboKbot`, `ArmT2AsKbot`, `ArmT2RGTank`, `ArmT2ArtTank`, `ArmT2AATank`, `ArmT2RadarHover`, `ArmT2JammerHover`
- `CoreCommander`: `CoreT1Geo`, `CoreT1Mex`, `CoreT1PGen`, `CoreT1PD`, `CoreT1PDTurret`, `CoreT1AATurret`, `CoreT1ArtTurret`, `CoreT1ADTurret`, `CoreT1AF`, `CoreT1GF`, `CoreT1AirPad`, `CoreT2GF`, `CoreT1UMex`, `CoreT1FPGen`, `CoreT1MS`, `CoreT1ES`, `CoreT1FPDTurret`, `CoreT1FAATurret`, `CoreT1FTLTurret`, `CoreT1FPD`, `CoreT1NF`, `CoreT1Radar`, `CoreT1Sonar`
- `CoreT1AF`: `CoreT1AirCon`, `CoreT1Dropship`, `CoreT1Fighter`, `CoreT1Gunship`, `CoreT1LasBomber`
- `CoreT1AirCon`: `CoreT1Mex`, `CoreT1PGen`, `CoreT1Geo`, `CoreT1PD`, `CoreT1PDTurret`, `CoreT1AATurret`, `CoreT1ArtTurret`, `CoreT1ADTurret`, `CoreT1AF`, `CoreT1GF`, `CoreT1AirPad`, `CoreT2AF`, `CoreT1UMex`, `CoreT1FPGen`, `CoreT1MS`, `CoreT1ES`, `CoreT1FPDTurret`, `CoreT1FAATurret`, `CoreT1FTLTurret`, `CoreT1FPD`, `CoreT1NF`, `CoreT1Radar`, `CoreT1Sonar`
- `CoreT1ConShip`: `CoreT1UMex`, `CoreT1FPGen`, `CoreT1FPDTurret`, `CoreT1FAATurret`, `CoreT1FTLTurret`, `CoreT1FPD`, `CoreT1Sonar`, `CoreT1NF`
- `CoreT1ConTank`: `CoreT1Mex`, `CoreT1PGen`, `CoreT1Geo`, `CoreT1PD`, `CoreT1PDTurret`, `CoreT1AATurret`, `CoreT1ArtTurret`, `CoreT1ADTurret`, `CoreT1AF`, `CoreT1GF`, `CoreT1AirPad`, `CoreT2GF`, `CoreT1UMex`, `CoreT1FPGen`, `CoreT1MS`, `CoreT1ES`, `CoreT1FPDTurret`, `CoreT1FAATurret`, `CoreT1FTLTurret`, `CoreT1FPD`, `CoreT1NF`, `CoreT1Radar`, `CoreT1Sonar`
- `CoreT1GF`: `CoreT1ConTank`, `CoreT1SupHover`, `CoreT1ScoutBike`, `CoreT1ScoutKBot`, `CoreT1AsKbot`, `CoreT1RocKbot`, `CoreT1LasHover`, `CoreT1LasTank`, `CoreT1ArtTank`, `CoreT1AATank`
- `CoreT1NF`: `CoreT1ConShip`, `CoreT1SupHover`, `CoreT1LasHover`, `CoreT1RocShip`, `CoreT1AAShip`, `CoreT1Destroyer`, `CoreT1Sub`
- `CoreT1SupHover`: `CoreT1Sensor`
- `CoreT2AF`: `CoreT2AirCon`, `CoreT2Recon`, `CoreT2AAGunship`, `CoreT2Gunship`
- `CoreT2AirCon`: `CoreT2Mex`, `CoreT2PGen`, `CoreT2PDTurret`, `CoreT2AATurret`, `CoreT2HDTurret`, `CoreT2ArtTurret`, `CoreT2AF`, `CoreT2GF`, `CoreT1AF`, `CoreT3AF`, `CoreT2Radar`, `CoreT2Stealth`, `CoreT2Shield`, `CoreT2Shield2`
- `CoreT2ConTank`: `CoreT2Mex`, `CoreT2PGen`, `CoreT2PDTurret`, `CoreT2AATurret`, `CoreT2HDTurret`, `CoreT2ArtTurret`, `CoreT2AF`, `CoreT2GF`, `CoreT1GF`, `CoreT3GF`, `CoreT2Radar`, `CoreT2Stealth`, `CoreT2Shield`, `CoreT2Shield2`
- `CoreT2GF`: `CoreT2ConTank`, `CoreT2Spy`, `CoreT2AsKbot`, `CoreT2LasKbot`, `CoreT2AmpTank`, `CoreT2BTank`, `CoreT2ArtTank`, `CoreT2AASpider`, `CoreT2EWHover`
- `CoreT2Spy`: `CoreT2Sensor`, `CoreT2Jammer`, `CoreT2Mine`
- `GoKCommander`: `GoKT1Geo`, `GoKT1Mex`, `GoKT1PGen`, `GoKT1PD`, `GoKT1PDTurret`, `GoKT1AATurret`, `GoKT1HDTurret`, `GoKT1SNode`, `GoKT1AF`, `GoKT1GF`, `GoKT1AirPad`, `GoKT2GF`, `GoKT1UMex`, `GoKT1FSolar`, `GoKT1MS`, `GoKT1ES`, `GoKT1FPDTurret`, `GoKT1FAATurret`, `GoKT1FTLTurret`, `GoKT1FSNode`, `GoKT1NF`, `GoKT1Radar`, `GoKT1Sonar`
- `GoKT1AF`: `GoKT1AirCon`, `GoKT1Dropship`, `GoKT1Recon`, `GoKT1Gunship`, `GoKT1Bomber`
- `GoKT1AirCon`: `GoKT1Mex`, `GoKT1PGen`, `GoKT1Geo`, `GoKT1PD`, `GoKT1PDTurret`, `GoKT1AATurret`, `GoKT1HDTurret`, `GoKT1SNode`, `GoKT1AF`, `GoKT1GF`, `GoKT1AirPad`, `GoKT2AF`, `GoKT1UMex`, `GoKT1FSolar`, `GoKT1MS`, `GoKT1ES`, `GoKT1FPDTurret`, `GoKT1FAATurret`, `GoKT1FTLTurret`, `GoKT1FSNode`, `GoKT1NF`, `GoKT1Radar`, `GoKT1Sonar`
- `GoKT1ConHover`: `GoKT1Mex`, `GoKT1PGen`, `GoKT1Geo`, `GoKT1PD`, `GoKT1PDTurret`, `GoKT1AATurret`, `GoKT1HDTurret`, `GoKT1SNode`, `GoKT1AF`, `GoKT1GF`, `GoKT1AirPad`, `GoKT2GF`, `GoKT1UMex`, `GoKT1FSolar`, `GoKT1MS`, `GoKT1ES`, `GoKT1FPDTurret`, `GoKT1FAATurret`, `GoKT1FTLTurret`, `GoKT1FSNode`, `GoKT1NF`, `GoKT1Radar`, `GoKT1Sonar`
- `GoKT1ConSub`: `GoKT1UMex`, `GoKT1FSolar`, `GoKT1FPDTurret`, `GoKT1FAATurret`, `GoKT1FTLTurret`, `GoKT1FSNode`, `GoKT1Sonar`, `GoKT1NF`
- `GoKT1FEHover`: `GoKT1PDTurret`, `GoKT1AATurret`, `GoKT1FPDTurret`, `GoKT1FAATurret`, `GoKT1SNode`, `GoKT1FSNode`, `GoKT1PD`, `GoKT1PMine`
- `GoKT1GF`: `GoKT1ConHover`, `GoKT1FEHover`, `GoKT1ScoutHover`, `GoKT1ASKbot`, `GoKT1HSKbot`, `GoKT1ATHover`, `GoKT1SupHover`, `GoKT1AAHover`
- `GoKT1NF`: `GoKT1ConHover`, `GoKT1FEHover`, `GoKT1ScoutHover`, `GoKT1ATHover`, `GoKT1SupHover`, `GoKT1AAHover`, `GoKT1ConSub`, `GoKT1Destroyer`, `GoKT1Sub`
- `GoKT2AF`: `GoKT2AirCon`, `GoKT2AirJammer`, `GoKT2Fighter`, `GoKT2Gunship`
- `GoKT2AirCon`: `GoKT2Mex`, `GoKT2PGen`, `GoKT2PDTurret`, `GoKT2AALauncher`, `GoKT2ArtTurret`, `GoKT2AATurret`, `GoKT2AF`, `GoKT2GF`, `GoKT1AF`, `GoKT3AF`, `GoKT2Radar`, `GoKT2Stealth`, `GoKT2Shield`, `GoKT2Shield2`
- `GoKT2AirJammer`: `GoKT1PDTurret`, `GoKT1AATurret`, `GoKT1FPDTurret`, `GoKT1FAATurret`, `GoKT1SNode`, `GoKT1FSNode`, `GoKT1PD`, `GoKT2Jammer`, `GoKT1PMine`, `GoKT2SMine`, `GoKT2DecoyPDT`, `GoKT2DecoyFPDT`
- `GoKT2ConHover`: `GoKT2Mex`, `GoKT2PGen`, `GoKT2PDTurret`, `GoKT2AALauncher`, `GoKT2ArtTurret`, `GoKT2AATurret`, `GoKT2AF`, `GoKT2GF`, `GoKT1GF`, `GoKT3GF`, `GoKT2Radar`, `GoKT2Stealth`, `GoKT2Shield`, `GoKT2Shield2`
- `GoKT2GF`: `GoKT2ConHover`, `GoKT2JumpKbot`, `GoKT2ATRpod`, `GoKT2SupHover`, `GoKT2AARpod`, `GoKT2ArtRpod`

Named in a build menu but with no unit file (not in this build): `ArmT3AF`, `ArmT3GF`, `CoreT3AF`, `CoreT3GF`, `GoKT3AF`, `GoKT3GF`
