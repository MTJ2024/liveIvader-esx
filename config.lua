Config = {}

-- General Settings
Config.Locale = 'de'

-- Command to open the LiveInvader menu
Config.OpenCommand = 'liveinvader'
Config.OpenKey = 'F7' -- Keyboard key to open the menu (set to false to disable)

-- NPC Settings (set to false to disable NPC)
Config.UseNPC = true
Config.NPCModel = 'a_m_y_business_03'
Config.NPCCoords = vector4(-1076.26, -247.84, 37.76, 208.41) -- Location of the LiveInvader NPC
Config.NPCBlip = true
Config.BlipSprite = 350
Config.BlipColor = 1
Config.BlipScale = 0.8
Config.BlipLabel = 'LiveInvader'

-- Ad Display Settings
Config.DisplayInterval = 15000  -- Time in ms between ad rotations (15 seconds)
Config.DisplayDuration = 8000   -- Time in ms each ad is shown (8 seconds)
Config.MaxAdsPerPlayer = 3      -- Maximum active ads per player
Config.MaxTitleLength = 50      -- Maximum characters for ad title
Config.MaxMessageLength = 200   -- Maximum characters for ad message

-- Ad Categories
Config.Categories = {
    { name = 'Verkauf',      label = 'Verkauf',           icon = '🛒' },
    { name = 'Suche',        label = 'Suche',             icon = '🔍' },
    { name = 'Job',          label = 'Jobangebot',        icon = '💼' },
    { name = 'Immobilien',   label = 'Immobilien',        icon = '🏠' },
    { name = 'Fahrzeuge',    label = 'Fahrzeuge',         icon = '🚗' },
    { name = 'Dienstleistung', label = 'Dienstleistung',  icon = '🔧' },
    { name = 'Event',        label = 'Event',             icon = '🎉' },
    { name = 'Sonstiges',    label = 'Sonstiges',         icon = '📋' },
}

-- Pricing (in $) based on duration
Config.Prices = {
    { duration = 15,  label = '15 Minuten',  price = 500   },
    { duration = 30,  label = '30 Minuten',  price = 800   },
    { duration = 60,  label = '1 Stunde',    price = 1500  },
    { duration = 120, label = '2 Stunden',   price = 2500  },
    { duration = 360, label = '6 Stunden',   price = 5000  },
    { duration = 720, label = '12 Stunden',  price = 8000  },
}

-- Phone Number Display
Config.ShowPhoneNumber = true  -- Show player phone number on ads
