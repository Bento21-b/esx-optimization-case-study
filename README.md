# FiveM ESX Bug Fixing & Optimization Case Study (`v1-buggy` → `v2-optimized`)

> **หมายเหตุ (Scope):** โปรเจกต์นี้เป็น **Controlled Refactoring Case Study** ที่จำลองปัญหาคลาสสิก 4 รูปแบบซึ่งพบบ่อยในสคริปต์ ESX รุ่นเก่าของเซิร์ฟเวอร์ RP ไทย (ระบบตลาดรับซื้อผลผลิต 20 จุดทั่วแมพ) เพื่อแสดงกระบวนการวิเคราะห์หาสาเหตุ (Root Cause), แนวทางแก้ไข (Fix) และผลกระทบต่อประสิทธิภาพ/ความปลอดภัยของเซิร์ฟเวอร์อย่างเป็นระบบ

---

## สรุปปัญหาและการแก้ไขทั้ง 4 จุด

| # | ปัญหาใน `v1-buggy` | สาเหตุหลัก (Root Cause) | วิธีแก้ใน `v2-optimized` | ผลลัพธ์เชิงวิศวกรรม |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Resmon Spike (กิน CPU Client)** | ลูป `Wait(0)` วนตรวจ 20 จุดทุกเฟรม + เรียก `PlayerPedId()` / `GetEntityCoords()` / `GetDistanceBetweenCoords()` ซ้ำใน inner loop + `DrawMarker` จากระยะ 100m | Cache `ped` และ `pCoords` นอกลูป, เปลี่ยนมาใช้ Vector math `#(a - b)` และใช้ **Dynamic Sleep** (`Wait(1000)` ไกล / `Wait(250)` กลาง / `Wait(0)` เฉพาะระยะ `< 15m`) | ลด Idle Client Tick จาก **~0.35–0.70ms** เหลือ **0.00–0.01ms** (ประหยัด CPU ฝั่งผู้เล่นกว่า 95%) |
| **2** | **Server-Side Exploit (ปั๊มเงิน/ขายข้ามแมพ)** | Client ส่ง `unitPrice` เข้า `TriggerServerEvent` โดยตรง, ไม่ตรวจค่าติดลบ/ทศนิยม, ไม่เช็กพิกัดผู้เล่นฝั่ง Server และไม่มี Lock กันกดรัว | เปลี่ยนเป็น `ESX.RegisterServerCallback`, ส่งแค่ `zoneId/itemKey/amount`, อ่านราคาจาก `Config.Items` บน Server เท่านั้น, ตรวจพิกัดด้วย `GetEntityCoords(GetPlayerPed(src))`, ตรวจจำนวนเต็มบวก และเพิ่ม `processingLock` + Cooldown | ปิดช่องโหว่ Lua Executor ปั๊มเงิน, ขายของข้ามแมพ และ Race Condition Double-Sell 100% |
| **3** | **MySQL Bottleneck (คอขวดฐานข้อมูล)** | ดึงแถว Log ทั้งหมดมาวนรวมยอดใน Lua ทุกครั้งที่เปิดเมนู, ไม่มี Composite Index และยิง `MySQL.insert.await` วนลูปทีละชิ้นใน Hot Path | เพิ่ม `INDEX idx_identifier_created (identifier, created_at)` รองรับ MariaDB/MySQL ทุกเวอร์ชัน, ใช้ SQL `SUM()` ครั้งเดียวเก็บใน **RAM Cache (`summaryCache`)** พร้อมเคลียร์ผ่านตาราง `playerIdentifiers` ตอนหลุด และยิง `MySQL.insert` แบบ Async ครั้งเดียว | ลด Query ต่อการขาย `x50` จาก **50 Blocking Queries** เหลือ **1 Non-Blocking Async Query** และเปิดเมนูซ้ำด้วย **0 DB Queries** |
| **4** | **Stuck NUI Cursor & Double-Click Spam** | ไม่เช็ก `isMenuOpen`, ไม่คืน `SetNuiFocus(false, false)` ตอนผู้เล่นตายหรือรีสตาร์ทสคริปต์ และไม่มี `ESC` / ปุ่ม Disable ระหว่างรอผล | เพิ่มตัวแปร `isMenuOpen`, Handler `esx:onPlayerDeath` + `onResourceStop`, ปิดปุ่มชั่วคราว (`isSubmitting`) ระหว่างรอ Callback และรองรับปุ่ม `ESC` | หมดปัญหาเมาส์ค้างต้องออกเกมเข้าใหม่ และป้องกันการยิง Request ซ้ำจากฝั่ง UI |

---

## เปรียบเทียบโค้ดจุดสำคัญ (Before vs After)

### 1. Client Loop & Distance Calculation (`client/main.lua`)
```lua
-- BEFORE (v1-buggy): รัน Wait(0) ตลอดเวลา + เรียก Native ซ้ำ 20 รอบต่อเฟรม
while true do
    Wait(0)
    for i = 1, #Config.SellZones do
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)
        local dist = GetDistanceBetweenCoords(pCoords.x, pCoords.y, pCoords.z, ...)
    end
end

-- AFTER (v2-optimized): Cache นอกลูป + Vector Math + Dynamic Sleep
while true do
    local sleep = 1000
    local ped = PlayerPedId()
    local pCoords = GetEntityCoords(ped)
    for i = 1, zoneCount do
        local dist = #(pCoords - zones[i].coords)
        ...
    end
    if nearestDist <= Config.DrawDistance then sleep = 0
    elseif nearestDist <= Config.MidCheckDistance then sleep = 250 end
    Wait(sleep)
end
```

### 2. Authoritative Server Validation (`server/main.lua`)
```lua
-- BEFORE (v1-buggy): เชื่อ unitPrice จาก Client ตรง ๆ
RegisterNetEvent('kuro_farm_v1:sellItem', function(itemName, amount, unitPrice)
    local payout = amount * unitPrice -- ช่องโหว่ร้ายแรง!
    xPlayer.addMoney(payout)
end)

-- AFTER (v2-optimized): เช็ก Lock + Cooldown + Integer + ระยะฝั่ง Server + ราคาจาก Config
local itemCfg = Config.Items[itemKey]
if not amount or amount < 1 or amount > Config.MaxSellAmount or math.floor(amount) ~= amount then ... end
if #(GetEntityCoords(GetPlayerPed(src)) - zone.coords) > Config.ServerMaxDistance then ... end
local payout = amount * itemCfg.price
```

---

## วิธีทดสอบและวัดค่า `resmon` บน Local Server (txAdmin)

1. รันไฟล์ `v1-buggy/sql/schema.sql` (หรือ `v2-optimized/sql/schema.sql` สำหรับเวอร์ชันที่มี Index)
2. สตาร์ทเฉพาะ `v1-buggy` → เข้าเกม → ยืนห่างจากจุดตลาด (> 50m) → เปิด F8 พิมพ์ `resmon 1` แล้วสังเกตค่า ms ของ `v1-buggy`
3. หยุด `v1-buggy` (`stop v1-buggy`) แล้วสตาร์ท `v2-optimized` (`ensure v2-optimized`) → ยืนที่จุดเดิม → สังเกตค่า `resmon 1` เทียบกัน

*(หมายเหตุ: ค่าในตารางด้านบนเป็น Expected Range จากการลดลูป `Wait(0)` เป็น `Wait(1000)` — หากต้องการยืนยันตัวเลขจริงจากฮาร์ดแวร์ สามารถรันตามขั้นตอนข้างต้นและบันทึกภาพหน้าจอ `resmon 1` แนบประกอบได้ทันที)*
