-- ============================================================================
-- [CASE STUDY v2-OPTIMIZED] Client Script
-- Fixes Issue #1 (Resmon Spike) and Issue #4 (Stuck NUI Focus & Event Spam).
-- ============================================================================

local isMenuOpen = false
local activeZoneId = nil

local function closeMenu()
    if not isMenuOpen then return end
    isMenuOpen = false
    activeZoneId = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

local function openMenu(zone)
    if isMenuOpen then return end
    isMenuOpen = true
    activeZoneId = zone.id

    ESX.TriggerServerCallback('kuro_farm_v2:getSummary', function(summary)
        if not isMenuOpen then return end -- Guard if closed/died while waiting for callback
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'open',
            zoneId = zone.id,
            zoneLabel = zone.label,
            items = Config.Items,
            summary = summary or { totalEarned = 0, totalSold = 0 }
        })
    end)
end

-- [FIX #1] Dynamic Sleep + Vector Math + Cached Ped/Coords
-- Idle resmon drops from ~0.35-0.70ms (v1) to 0.00-0.01ms (v2) when away from zones.
CreateThread(function()
    local zones = Config.SellZones
    local zoneCount = #zones

    while true do
        local sleep = 1000

        if not isMenuOpen then
            local ped = PlayerPedId()              -- Cached ONCE per tick
            local pCoords = GetEntityCoords(ped)   -- Cached ONCE per tick
            local nearestZone = nil
            local nearestDist = 999999.0

            for i = 1, zoneCount do
                local zone = zones[i]
                local dist = #(pCoords - zone.coords) -- Fast C-level vector math
                if dist < nearestDist then
                    nearestDist = dist
                    nearestZone = zone
                end
            end

            if nearestZone then
                if nearestDist <= Config.DrawDistance then
                    sleep = 0
                    DrawMarker(
                        1,
                        nearestZone.coords.x, nearestZone.coords.y, nearestZone.coords.z - 1.0,
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        1.5, 1.5, 0.8,
                        220, 38, 38, 160,
                        false, true, 2, false, nil, nil, false
                    )

                    if nearestDist <= Config.InteractDistance then
                        ESX.ShowHelpNotification(('กด ~INPUT_CONTEXT~ เพื่อขายผลผลิต (%s)'):format(nearestZone.label))
                        if IsControlJustReleased(0, 38) then
                            openMenu(nearestZone)
                        end
                    end
                elseif nearestDist <= Config.MidCheckDistance then
                    sleep = 250
                end
            end
        end

        Wait(sleep)
    end
end)

-- [FIX #2] Client sends ONLY zoneId, itemKey, amount (NEVER price!)
RegisterNUICallback('sellItem', function(data, cb)
    if not isMenuOpen or not activeZoneId then
        return cb({ ok = false, message = 'หน้าต่างถูกปิดแล้ว' })
    end

    ESX.TriggerServerCallback('kuro_farm_v2:sellItem', function(res)
        cb(res or { ok = false, message = 'ไม่สามารถติดต่อเซิร์ฟเวอร์ได้' })
    end, activeZoneId, data.item, data.amount)
end)

RegisterNUICallback('close', function(_, cb)
    closeMenu()
    cb({ ok = true })
end)

-- [FIX #4] Prevent stuck NUI cursor on player death or resource restart
AddEventHandler('esx:onPlayerDeath', function()
    closeMenu()
end)

AddEventHandler('onResourceStop', function(resName)
    if resName == GetCurrentResourceName() and isMenuOpen then
        SetNuiFocus(false, false)
        isMenuOpen = false
    end
end)
