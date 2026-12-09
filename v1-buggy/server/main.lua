-- ============================================================================
-- [CASE STUDY v1-BUGGY] Server Script
-- Contains intentional security and database bottlenecks.
-- ============================================================================

-- [ISSUE #3] MySQL Bottleneck:
-- Queries the entire sales log table on EVERY menu open without any caching
-- or proper composite index. Under 200+ players, this causes DB thread stalls.
ESX.RegisterServerCallback('kuro_farm_v1:getSummary', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({ totalEarned = 0, totalSold = 0 }) end

    local rows = MySQL.query.await(
        'SELECT total_price, amount FROM kuro_farm_sales_log WHERE identifier = ? ORDER BY created_at DESC',
        { xPlayer.getIdentifier() }
    )

    -- Aggregates thousands of rows in Lua instead of SQL/cache!
    local totalEarned, totalSold = 0, 0
    for i = 1, #(rows or {}) do
        totalEarned = totalEarned + (rows[i].total_price or 0)
        totalSold = totalSold + (rows[i].amount or 0)
    end

    cb({ totalEarned = totalEarned, totalSold = totalSold })
end)

-- [ISSUE #2] Critical Server-Side Exploits:
-- 1. Trusts client-supplied `unitPrice` (executor can pass price = 9999999!)
-- 2. Does NOT verify `amount > 0` or integer (negative amount / NaN exploit!)
-- 3. Does NOT verify player distance to any SellZone (sell from anywhere on map!)
-- 4. No server-side lock/cooldown (rapid double-trigger race condition!)
RegisterNetEvent('kuro_farm_v1:sellItem', function(itemName, amount, unitPrice)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local invItem = xPlayer.getInventoryItem(itemName)
    if invItem and invItem.count >= amount then
        xPlayer.removeInventoryItem(itemName, amount)
        local payout = amount * unitPrice -- EXPLOITABLE!
        xPlayer.addMoney(payout)

        -- [ISSUE #3] Synchronous-style repeated INSERT inside hot path per item
        for _ = 1, amount do
            MySQL.insert.await(
                'INSERT INTO kuro_farm_sales_log (identifier, item_name, amount, total_price) VALUES (?, ?, ?, ?)',
                { xPlayer.getIdentifier(), itemName, 1, unitPrice }
            )
        end

        xPlayer.showNotification(('ขาย %s x%d ได้รับ $%d'):format(itemName, amount, payout))
    end
end)
