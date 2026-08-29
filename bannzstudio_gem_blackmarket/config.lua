Config = {}

-- ============================
--  Ped
-- ============================
Config.Ped = {
    model = 'g_m_y_mexgoon_01',
    coords = vector3(244.378021, 374.057159, 105.727417),
    heading = 0.0,
    scenario = 'WORLD_HUMAN_STAND_IMPATIENT', -- set to nil/false for no scenario
    blip = {
        enabled = true,
        sprite = 431, -- heart icon
        color = 3,    -- blue
        scale = 0.8,
        label = 'Gem Black Market',
    },
}

-- ============================
--  ox_target interaction
-- ============================
Config.Target = {
    distance = 2.5,
    icon = 'fa-solid fa-gem',
    label = 'Browse Gem Black Market',
}

-- The inventory item name your gems currency uses (should match your other scripts,
-- e.g. Config.GemsItemName in love_district_vip's config.lua)
Config.GemsItemName = 'gem'

-- ============================
--  Stock (items purchasable with gems)
-- ============================
-- type: 'item' -> xPlayer.addInventoryItem(id, 1)
--       'weapon' -> xPlayer.addWeapon(id, 0)
--       'ammo' -> xPlayer.addWeaponAmmo(id, amount)
-- Icons are pulled live from ox_inventory (web/images/<id>.png), so `id` must match the
-- item/weapon name exactly as it exists in ox_inventory's items.lua / weapons list.
Config.Stock = {
    { id = 'WEAPON_RMBINARYDRACO', label = '(BINARY) MICRO DRACO',            price = 120, type = 'weapon' },
    { id = 'WEAPON_RM4FTARP',      label = '(FR-T) 10 INCH ARP',              price = 260, type = 'weapon' },
    { id = 'WEAPON_RMDRACOPISTOL2',label = '(SEMI) DRACO PISTOL (CUSTOM)',    price = 40,  type = 'weapon' },
    { id = 'WEAPON_RM78INARCS',    label = '(SEMI) 7.8 INCH ARP',             price = 15,  type = 'weapon' },
    { id = 'WEAPON_RM4INCHARP3',   label = '(SEMI) 4 INCH CUSTOM ARP',        price = 25,  type = 'weapon' },
    { id = 'WEAPON_RMG27GFLEX',    label = 'G27 (G-FLX)',                     price = 90,  type = 'weapon' },
    { id = 'WEAPON_RMFN57',        label = 'FN-5.7',                          price = 150, type = 'weapon' },
    { id = 'WEAPON_RMG17GENCS',    label = '(ILLEGAL) G17 GEN5 SWITCH',       price = 35,  type = 'weapon' },
}

-- Optional: sell gems items back to the market at a reduced rate (set enabled = false to disable)
Config.SellBack = {
    enabled = false,
    percent = 60, -- player receives this % of the listed price back, in gems
}
