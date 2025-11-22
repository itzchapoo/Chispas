-- CHISPAS - Balas contra vehículos (metal)
-- Muestra chispas grandes estilo metal SOLO cuando las balas pegan en vehículos.
-- Standalone (compatible con ESX, no requiere framework).

local CHISPAS_ACTIVADAS = true

-- Ajustes del efecto de partículas
local fxDict  = "core"
-- Efecto de fragmentos/chaspa de metal (no eléctrico)
local fxName  = "ent_brk_metal_frag"
local fxScale = 0.9          -- tamaño de la chispa
local RACHAS_CHISPAS = 3     -- cuántas chispas por impacto

-- Cargar el diccionario de partículas una sola vez
CreateThread(function()
    RequestNamedPtfxAsset(fxDict)
    while not HasNamedPtfxAssetLoaded(fxDict) do
        Wait(0)
    end
    print("[CHISPAS] Diccionario de partículas cargado para vehículos.")
end)

-- Raycast en el punto de impacto para detectar si se golpeó un vehículo
local function obtenerVehiculoImpacto(ped, impactCoords)
    if not impactCoords then return nil end

    local fromX = impactCoords.x
    local fromY = impactCoords.y
    local fromZ = impactCoords.z + 0.3

    local toX = impactCoords.x
    local toY = impactCoords.y
    local toZ = impactCoords.z - 0.7

    -- 10 = solo vehículos
    local rayHandle = StartShapeTestRay(fromX, fromY, fromZ, toX, toY, toZ, 10, ped, 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)

    if hit and entityHit ~= 0 and IsEntityAVehicle(entityHit) then
        return entityHit, endCoords, surfaceNormal
    end

    return nil
end

-- Bucle principal: revisar disparos y crear chispas solo al pegarle a vehículos
CreateThread(function()
    while true do
        local sleep = 0

        if CHISPAS_ACTIVADAS then
            local ped = PlayerPedId()

            -- 4 = armas de fuego (no melee)
            if IsPedArmed(ped, 4) and IsPedShooting(ped) then
                local hit, impactCoords = GetPedLastWeaponImpactCoord(ped)

                if hit and impactCoords then
                    local veh, hitCoords = obtenerVehiculoImpacto(ped, impactCoords)

                    if veh and hitCoords then
                        for i = 1, RACHAS_CHISPAS do
                            local offsetX = (math.random() - 0.5) * 0.06
                            local offsetY = (math.random() - 0.5) * 0.06
                            local offsetZ = (math.random() - 0.5) * 0.04

                            UseParticleFxAssetNextCall(fxDict)
                            StartNetworkedParticleFxNonLoopedAtCoord(
                                fxName,
                                hitCoords.x + offsetX,
                                hitCoords.y + offsetY,
                                hitCoords.z + offsetZ,
                                0.0, 0.0, 0.0,
                                fxScale,
                                false, false, false, true
                            )
                        end
                    end
                end
            end
        else
            sleep = 500
        end

        Wait(sleep)
    end
end)

-- Comandos opcionales para activar/desactivar las chispas
RegisterCommand("chispason", function()
    CHISPAS_ACTIVADAS = true
    print("[CHISPAS] Chispas activadas.")
end, false)

RegisterCommand("chispasoff", function()
    CHISPAS_ACTIVADAS = false
    print("[CHISPAS] Chispas desactivadas.")
end, false)
