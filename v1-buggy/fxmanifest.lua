fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Supawit Sukprasert (Ball)'
description 'Case Study v1 (Before Refactor): legacy ESX farm market script with performance, security, DB, and NUI issues'
version '1.0.0'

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
