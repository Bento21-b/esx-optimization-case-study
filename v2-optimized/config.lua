Config = {}

-- Distance thresholds for dynamic sleep tiers
Config.MidCheckDistance  = 50.0  -- Wait(250) inside this range
Config.DrawDistance      = 15.0  -- Wait(0) + DrawMarker only inside this range
Config.InteractDistance  = 2.0   -- Press [E] range
Config.ServerMaxDistance = 5.0   -- Server-side anti-remote-sell check (with latency tolerance)

-- Security & Rate Limits
Config.SellCooldownMs = 1500
Config.MaxSellAmount  = 100

Config.SellZones = {
    { id = 'market_pier',      label = 'ตลาดท่าเรือ',        coords = vector3(-1819.45, -1211.20, 13.02) },
    { id = 'market_paleto',    label = 'ตลาดพาเลโต้',        coords = vector3(-110.22, 6468.80, 31.62) },
    { id = 'market_sandy',     label = 'ตลาดแซนดี้',         coords = vector3(1961.40, 3740.50, 32.34) },
    { id = 'market_grapeseed', label = 'ตลาดเกรปซีด',        coords = vector3(1698.10, 4924.20, 42.06) },
    { id = 'market_downtown',  label = 'ตลาดกลางเมือง',      coords = vector3(244.18, -862.55, 29.50) },
    { id = 'market_vespucci',  label = 'ตลาดเวสปุชชี่',       coords = vector3(-1222.80, -907.10, 12.32) },
    { id = 'market_mirror',    label = 'ตลาดมิเรอร์พาร์ค',    coords = vector3(1163.40, -323.90, 69.20) },
    { id = 'market_cypress',   label = 'ตลาดท่าเรือใต้',      coords = vector3(842.10, -2352.40, 30.33) },
    { id = 'market_chumash',   label = 'ตลาดชูแมช',          coords = vector3(-3039.20, 585.80, 7.90) },
    { id = 'market_harmony',   label = 'ตลาดฮาร์โมนี่',       coords = vector3(547.50, 2671.20, 42.15) },
    { id = 'market_vinewood',  label = 'ตลาดไวน์วูด',         coords = vector3(373.80, 325.80, 103.56) },
    { id = 'market_elburro',   label = 'ตลาดเอลเบอร์โร',      coords = vector3(1392.50, -2078.40, 52.00) },
    { id = 'market_la_mesa',   label = 'ตลาดลาเมซ่า',         coords = vector3(721.40, -1088.60, 22.17) },
    { id = 'market_delperro',  label = 'ตลาดเดลเพอร์โร',      coords = vector3(-1487.50, -379.10, 40.16) },
    { id = 'market_rockford',  label = 'ตลาดร็อกฟอร์ด',       coords = vector3(-707.40, -914.20, 19.21) },
    { id = 'market_grove',     label = 'ตลาดโกรฟสตรีท',       coords = vector3(-48.40, -1757.50, 29.42) },
    { id = 'market_airport',   label = 'ตลาดสนามบิน',        coords = vector3(-1037.60, -2737.90, 20.16) },
    { id = 'market_senora',    label = 'ตลาดเซโนร่า',         coords = vector3(2678.90, 3280.60, 55.24) },
    { id = 'market_tataviam',  label = 'ตลาดทาทาเวียม',       coords = vector3(2557.20, 382.20, 108.62) },
    { id = 'market_banham',    label = 'ตลาดแบนแฮม',         coords = vector3(-3241.90, 1001.40, 12.83) }
}

-- Pre-indexed O(1) lookup table for server-side zone verification
Config.ZoneById = {}
for i = 1, #Config.SellZones do
    local z = Config.SellZones[i]
    Config.ZoneById[z.id] = z
end

-- Server-authoritative item prices (client CANNOT override these)
Config.Items = {
    rice = { label = 'ข้าวหอมมะลิ', price = 150 },
    tuna = { label = 'ปลาทูน่าสด', price = 320 },
    wood = { label = 'ไม้แปรรูป',  price = 210 }
}
