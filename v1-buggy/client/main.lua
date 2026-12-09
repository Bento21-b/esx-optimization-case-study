-- v1 (Before): ตั้งใจคงโครงสร้างแบบเก่าที่เจอบ่อยในสคริปต์ RP เพื่อใช้เทียบก่อน/หลังแก้

CreateThread(function()
    while true do
        Wait(0)

        for i = 1, #Config.SellZones do
            local zone = Config.SellZones[i]
            local ped = PlayerPedId()
            local pCoords = GetEntityCoords(ped)

            local dist = GetDistanceBetweenCoords(
                pCoords.x, pCoords.y, pCoords.z,
                zone.coords.x, zone.coords.y, zone.coords.z,
                true
            )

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

RegisterNUICallback('sellItem', function(data, cb)
    TriggerServerEvent('kuro_farm_v1:sellItem', data.item, data.amount, data.price)
    cb({ ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb({ ok = true })
end)
