Config = {}

Config.Debug = true

Config.Locations = {
    Zone1 = {
        [1] = "-84.9023, -1195.1018, 37.2667, 265.5210",
        [2] = "-105.6894, -1195.2518, 37.2644, 86.6319",
        [3] = "-127.8137, -1194.9929, 37.2685, 87.9301"
    },

    Zone2 = {
        [1] = "-84.9023, -1195.1018, 37.2667, 265.5210",
        [2] = "-105.6894, -1195.2518, 37.2644, 86.6319",
        [3] = "-127.8137, -1194.9929, 37.2685, 87.9301"
    },

}

Config.Peds = {{
    model = "a_m_o_genstreet_01",
    coords = vector4(109.4644, -1090.5631, 29.3025, 348.0423),
    label = "Receive Tablet",
    icon = "fas fa-briefcase",
    event = "novajob-GiveTablet",
    job = "all",
    distance = 2.5
}}

Config.CollectSize = {
    ["x"] = 2,
    ["y"] = 2,
    ["z"] = 2
} -- Radius

Config.CollectDuration = 5 -- In Seconds

Config.CopsEnabled = true
Config.ChanceForCops = 80 -- %

Config.Vehicle = {
    'minivan',
}

Config.VehLocation = {
    '724.7433, -1194.1741, 24.2795, 358.0069',
    '748.8406, -1226.8213, 24.7690, 296.7029',
    '772.2516, -1196.4022, 24.2876, 282.2716',
    '831.2899, -1174.5875, 26.8549, 183.6228',
}

Config.PlateString = "HWY"

Config.JobVehicle = 'minivan'