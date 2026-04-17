
fx_version('cerulean')
games({ 'gta5' })


shared_script('shared/config.lua');

server_scripts({
'server/server.lua'
});

client_scripts({
'@PolyZone/client.lua',
'@PolyZone/BoxZone.lua',
'@PolyZone/EntityZone.lua',
'@PolyZone/CircleZone.lua',
'@PolyZone/ComboZone.lua',
'client/client.lua',
});


dependency ({
'novajob-core',
'PolyZone'
})

