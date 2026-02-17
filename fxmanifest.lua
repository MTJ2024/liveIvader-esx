fx_version 'cerulean'
game 'gta5'

name 'liveInvader-esx'
description 'LiveInvader Anzeigen-System für ESX Legacy'
author 'MTJ2024'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/app.js',
}

lua54 'yes'

dependencies {
    'es_extended',
    'oxmysql',
}
