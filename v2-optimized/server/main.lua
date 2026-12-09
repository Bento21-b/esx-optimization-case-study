local processingLock = {}
local lastSellAt = {}
local summaryCache = {}
local playerIdentifiers = {} -- จำ identifier ไว้เอง เพราะตอน playerDropped ตัว xPlayer อาจถูก ESX เคลียร์ไปแล้ว

AddEventHandler('playerDropped', function()
    local src = source
    processingLock[src] = nil
    lastSellAt[src] = nil

    local identifier = playerIdentifiers[src]
    if identifier then
        summaryCache[identifier] = nil
        playerIdentifiers[src] = nil
    end
end)

local function getPlayerSummary(src, identifier)
    playerIdentifiers[src] = identifier

    if summaryCache[identifier] then
        return summaryCache[identifier]
    end

    local row = MySQL.single.await(
        [[
            SELECT
                COALESCE(SUM(total_price), 0) AS totalEarned,
                COALESCE(SUM(amount), 0) AS totalSold
            FROM kuro_farm_sales_log
            WHERE identifier = ?
        ]],
        { identifier }
    )

    local summary = {
        totalEarned = tonumber(row and row.totalEarned) or 0,
        totalSold = tonumber(row and row.totalSold) or 0
    }
    summaryCache[identifier] = summary
    return summary
end

ESX.RegisterServerCallback('kuro_farm_v2:getSummary', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return cb({ totalEarned = 0, totalSold = 0 })
    end
    cb(getPlayerSummary(source, xPlayer.getIdentifier()))
end)

ESX.RegisterServerCallback('kuro_farm_v2:sellItem', function(source, cb, zoneId, itemKey, rawAmount)
    local src = source

    if processingLock[src] then
        return cb({ ok = false, message = 'กำลังทำรายการ กรุณารอสักครู่' })
    end
    processingLock[src] = true

    local function finish(payload)
        processingLock[src] = nil
        cb(payload)
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        return finish({ ok = false, message = 'ไม่พบข้อมูลผู้เล่น' })
    end

    local now = GetGameTimer()
    if lastSellAt[src] and (now - lastSellAt[src]) < Config.SellCooldownMs then
        return finish({ ok = false, message = 'ทำรายการเร็วเกินไป กรุณารอสักครู่' })
    end

    local itemCfg = type(itemKey) == 'string' and Config.Items[itemKey] or nil
    if not itemCfg then
        return finish({ ok = false, message = 'ไม่พบไอเทมนี้ในรายการรับซื้อ' })
    end

    local amount = tonumber(rawAmount)
    if not amount or amount < 1 or amount > Config.MaxSellAmount or math.floor(amount) ~= amount then
        return finish({ ok = false, message = 'จำนวนไอเทมไม่ถูกต้อง' })
    end

    local zone = type(zoneId) == 'string' and Config.ZoneById[zoneId] or nil
    if not zone then
        return finish({ ok = false, message = 'ไม่พบจุดรับซื้อที่ระบุ' })
    end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then
        return finish({ ok = false, message = 'ไม่สามารถตรวจสอบตำแหน่งตัวละครได้' })
    end

    local serverCoords = GetEntityCoords(ped)
    if #(serverCoords - zone.coords) > Config.ServerMaxDistance then
        print(('[kuro_farm_v2] Remote sell blocked: %s (%s)'):format(xPlayer.getName(), xPlayer.getIdentifier()))
        return finish({ ok = false, message = 'คุณอยู่ไกลจากจุดรับซื้อเกินไป' })
    end

    local invItem = xPlayer.getInventoryItem(itemKey)
    if not invItem or invItem.count < amount then
        return finish({ ok = false, message = 'ไอเทมในกระเป๋าไม่เพียงพอ' })
    end

    local payout = amount * itemCfg.price
    xPlayer.removeInventoryItem(itemKey, amount)
    xPlayer.addMoney(payout)
    lastSellAt[src] = now

    local identifier = xPlayer.getIdentifier()
    local cached = getPlayerSummary(src, identifier)
    cached.totalEarned = cached.totalEarned + payout
    cached.totalSold = cached.totalSold + amount

    -- ยิง Async INSERT ครั้งเดียว ไม่บล็อกการตอบกลับผู้เล่น
    MySQL.insert(
        'INSERT INTO kuro_farm_sales_log (identifier, item_name, amount, total_price) VALUES (?, ?, ?, ?)',
        { identifier, itemKey, amount, payout }
    )

    xPlayer.showNotification(('ขาย %s x%d ได้รับ $%d'):format(itemCfg.label, amount, payout))
    return finish({
        ok = true,
        summary = cached,
        message = ('ขาย %s x%d ได้รับ $%d'):format(itemCfg.label, amount, payout)
    })
end)
