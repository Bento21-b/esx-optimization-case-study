-- ============================================================================
-- [CASE STUDY v1-BUGGY] Client Script
-- Contains intentional legacy RP anti-patterns for debugging demonstration.
-- ============================================================================

-- [ISSUE #1] Resmon Spike:
-- Unconditional Wait(0) loop iterating 20 zones EVERY SINGLE FRAME,
-- calling PlayerPedId(), GetEntityCoords(), GetDistanceBetweenCoords(),
-- and DrawMarker() even when the player is kilometers away!
CreateThread(function()
    while true do
        Wait(0)

        for i = 1, #Config.SellZones do
            local zone = Config.SellZones[i]
            local ped = PlayerPedId() -- Called 20x per frame unnecessarily!
            local pCoords = GetEntityCoords(ped) -- Called 20x per frame unnecessarily!

            -- Legacy native slower than Lua vector math #(a - b)
            local dist = GetDistanceBetweenCoords(
                pCoords.x, pCoords.y, pCoords.z,
                zone.coords.x, zone.coords.y, zone.coords.z,
                true
            )

            -- Draws marker from 100m away on every frame
            if dist < 100.0 then
                DrawMarker(
                    1,
                    zone.coords.x, zone.coords.y, zone.coords.z - 1.0,
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    1.5, 1.5, 0.8,
                    220, 38, 38, 150,
                    false, true, 2, false, nil, nil, false
                )
            end

            if dist < 2.0 then
                ESX.ShowHelpNotification('กด ~INPUT_CONTEXT~ เพื่อขายผลผลิต')
                if IsControlJustReleased(0, 38) then
                    -- [ISSUE #4] No open-state guard & no cleanup on death/resource stop!
                    SetNuiFocus(true, true)
                    ESX.TriggerServerCallback('kuro_farm_v1:getSummary', function(summary)
                        SendNUIMessage({
                            action = 'open',
                            zoneLabel = zone.label,
                            items = Config.Items,
                            summary = summary
                        })
                    end)
                end
            end
        end
    end
end)

-- [ISSUE #2] Client sends price directly to server (easily spoofed via Lua Executor!)
-- [ISSUE #4] No rate-limit / processing lock on UI clicks (double-click spam)
RegisterNUICallback('sellItem', function(data, cb)
    TriggerServerEvent('kuro_farm_v1:sellItem', data.item, data.amount, data.price)
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb({ ok = true })
end)
