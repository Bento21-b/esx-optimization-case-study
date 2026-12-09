fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Your Name'
description '[CASE STUDY v2-OPTIMIZED] Refactored ESX Farm Market: 0.00-0.01ms idle resmon, hardened server validation, cached async oxmysql, clean NUI lifecycle'
version '2.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/app.js'
}

dependencies {
    'es_extended',
    'oxmysql'
}
