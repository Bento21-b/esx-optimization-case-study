-- v1 (Before): ยิง query ซ้ำทุกครั้งที่เปิดเมนู, เชื่อราคาจาก client และวน insert ทีละชิ้น

ESX.RegisterServerCallback('kuro_farm_v1:getSummary', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({ totalEarned = 0, totalSold = 0 }) end

    local rows = MySQL.query.await(
        'SELECT total_price, amount FROM kuro_farm_sales_log WHERE identifier = ? ORDER BY created_at DESC',
        { xPlayer.getIdentifier() }
    )

    local totalEarned, totalSold = 0, 0
    for i = 1, #(rows or {}) do
        totalEarned = totalEarned + (rows[i].total_price or 0)
        totalSold = totalSold + (rows[i].amount or 0)
    end

    cb({ totalEarned = totalEarned, totalSold = totalSold })
end)

RegisterNetEvent('kuro_farm_v1:sellItem', function(itemName, amount, unitPrice)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local invItem = xPlayer.getInventoryItem(itemName)
    if invItem and invItem.count >= amount then
        xPlayer.removeInventoryItem(itemName, amount)
        local payout = amount * unitPrice
        xPlayer.addMoney(payout)

        for _ = 1, amount do
            MySQL.insert.await(
                'INSERT INTO kuro_farm_sales_log (identifier, item_name, amount, total_price) VALUES (?, ?, ?, ?)',
                { xPlayer.getIdentifier(), itemName, 1, unitPrice }
            )
        end

        xPlayer.showNotification(('ขาย %s x%d ได้รับ $%d'):format(itemName, amount, payout))
    end
end)
