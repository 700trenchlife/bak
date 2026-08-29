fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'bannzstudio_gem_blackmarket'
author 'Love District RP'
description 'Gem Black Market buy items with gems'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/script.js',
    'html/img/logo.png'
}

dependencies {
    'es_extended',
    'oxmysql',
    'ox_target',
    'ox_inventory'
}
