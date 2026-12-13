-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/bugatti_tourbillon/cl_init.lua
 
 

include( "shared.lua" )

 
ENT.S2G = {
    class = "bugatti_tourbillon",
    groups = {
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 94.346, -48.1, 28.784 }, seq = false, s = { 92.346, -48.1, 28.784, 4.5, 1, 92.346, -48.1, 28.784, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.365, -44.143, 28.421 }, seq = false, s = { 93.042, -45.79, 28.629, 4.5, 1, 95.365, -43.319, 28.317, 4.5, 1, 95.365, -43.319, 28.317, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.08, -38.578, 27.889 }, seq = false, s = { 96.061, -41.009, 28.162, 4.5, 1, 98.384, -38.538, 27.85, 4.5, 1, 98.384, -38.538, 27.85, 8.5, 1, 99.08, -36.228, 27.695, 4.5, 1 }, lod = { 1, 4 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.1, -32.987, 27.331 }, seq = false, s = { 101.403, -33.757, 27.383, 4.5, 1, 101.403, -33.757, 27.383, 8.5, 1, 102.1, -31.447, 27.228, 4.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 94.346, 48.1, 28.784 }, seq = false, s = { 92.346, 48.1, 28.784, 4.5, 1, 92.346, 48.1, 28.784, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.365, 44.143, 28.421 }, seq = false, s = { 93.042, 45.79, 28.629, 4.5, 1, 95.365, 43.319, 28.317, 4.5, 1, 95.365, 43.319, 28.317, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.08, 38.578, 27.889 }, seq = false, s = { 96.061, 41.009, 28.162, 4.5, 1, 98.384, 38.538, 27.85, 4.5, 1, 98.384, 38.538, 27.85, 8.5, 1, 99.08, 36.228, 27.695, 4.5, 1 }, lod = { 1, 4 }, pal = { { 240, 240, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.1, 32.987, 27.331 }, seq = false, s = { 101.403, 33.757, 27.383, 4.5, 1, 101.403, 33.757, 27.383, 8.5, 1, 102.1, 31.447, 27.228, 4.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 94.346, -48.1, 28.784 }, seq = false, s = { 92.346, -48.1, 28.784, 4.5, 1, 92.346, -48.1, 28.784, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.365, -44.143, 28.421 }, seq = false, s = { 93.042, -45.79, 28.629, 4.5, 1, 95.365, -43.319, 28.317, 4.5, 1, 95.365, -43.319, 28.317, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.08, -38.578, 27.889 }, seq = false, s = { 96.061, -41.009, 28.162, 4.5, 1, 98.384, -38.538, 27.85, 4.5, 1, 98.384, -38.538, 27.85, 8.5, 1, 99.08, -36.228, 27.695, 4.5, 1 }, lod = { 1, 4 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.1, -32.987, 27.331 }, seq = false, s = { 101.403, -33.757, 27.383, 4.5, 1, 101.403, -33.757, 27.383, 8.5, 1, 102.1, -31.447, 27.228, 4.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 94.346, 48.1, 28.784 }, seq = false, s = { 92.346, 48.1, 28.784, 4.5, 1, 92.346, 48.1, 28.784, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.365, 44.143, 28.421 }, seq = false, s = { 93.042, 45.79, 28.629, 4.5, 1, 95.365, 43.319, 28.317, 4.5, 1, 95.365, 43.319, 28.317, 8.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.08, 38.578, 27.889 }, seq = false, s = { 96.061, 41.009, 28.162, 4.5, 1, 98.384, 38.538, 27.85, 4.5, 1, 98.384, 38.538, 27.85, 8.5, 1, 99.08, 36.228, 27.695, 4.5, 1 }, lod = { 1, 4 }, pal = { { 240, 240, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.1, 32.987, 27.331 }, seq = false, s = { 101.403, 33.757, 27.383, 4.5, 1, 101.403, 33.757, 27.383, 8.5, 1, 102.1, 31.447, 27.228, 4.5, 1 }, lod = { 1 }, pal = { { 240, 240, 255, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -119.535, 11.598, 39.437 }, seq = false, s = { -117.535, 11.598, 39.437, 6, 1 }, lod = { 1 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -119.133, 18.751, 40.011 }, seq = false, s = { -113.344, 23.52, 40.623, 6, 1, -114.514, 21.136, 40.27, 6, 1, -115.63, 18.751, 39.918, 6, 1, -116.55, 16.367, 39.696, 6, 1, -117.133, 13.982, 39.549, 6, 1 }, lod = { 1, 3, 5 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -114.124, 29.437, 41.582 }, seq = false, s = { -109.335, 30.656, 41.781, 6, 1, -110.812, 28.331, 41.393, 6, 1, -112.124, 25.93, 41.024, 6, 1, -108.277, 32.831, 42.132, 6, 1 }, lod = { 1, 3 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -108.815, 35.057, 42.447 }, seq = false, s = { -106.815, 35.057, 42.447, 6, 1 }, lod = { 1 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -107.386, 41.548, 40.555 }, seq = false, s = { -103.989, 39.495, 42.045, 6, 1, -101.055, 43.623, 39.507, 6, 1, -99.153, 45.791, 37.909, 6, 1, -105.386, 37.26, 42.523, 6, 1, -102.668, 41.571, 40.791, 6, 1 }, lod = { 1, 2 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -119.535, -11.598, 39.437 }, seq = false, s = { -117.535, -11.598, 39.437, 6, 1 }, lod = { 1 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -119.133, -18.751, 40.011 }, seq = false, s = { -113.344, -23.52, 40.623, 6, 1, -114.514, -21.136, 40.27, 6, 1, -115.63, -18.751, 39.918, 6, 1, -116.55, -16.367, 39.696, 6, 1, -117.133, -13.982, 39.549, 6, 1 }, lod = { 1, 3, 5 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -114.124, -29.437, 41.582 }, seq = false, s = { -109.335, -30.656, 41.781, 6, 1, -110.812, -28.331, 41.393, 6, 1, -112.124, -25.93, 41.024, 6, 1, -108.277, -32.831, 42.132, 6, 1 }, lod = { 1, 3 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -108.815, -35.057, 42.447 }, seq = false, s = { -106.815, -35.057, 42.447, 6, 1 }, lod = { 1 }, pal = { { 255, 15, 0, 255 } } },
        { state = "tail", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -107.386, -41.548, 40.555 }, seq = false, s = { -103.989, -39.495, 42.045, 6, 1, -101.055, -43.623, 39.507, 6, 1, -99.153, -45.791, 37.909, 6, 1, -105.386, -37.26, 42.523, 6, 1, -102.668, -41.571, 40.791, 6, 1 }, lod = { 1, 2 }, pal = { { 255, 15, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -106.053, 0.386, 43.861 }, seq = false, s = { -104.053, 0, 42.961, 4, 1, -104.053, 1.511, 42.869, 4, 1, -103.655, 0, 43.664, 5, 2, -101.688, 0, 44.181, 5, 2, -99.652, 0, 44.748, 5, 2, -97.474, 0, 45.31, 5, 2, -104.053, 0, 42.961, 7, 3, -104.053, 2.733, 42.793, 7, 3, -103.655, 0, 43.664, 7, 4, -101.206, 0, 44.303, 7, 4, -98.56, 0, 45.015, 7, 4 }, lod = { 1, 5 }, pal = { { 255, 82, 0, 255 }, { 200, 82, 0, 255 }, { 255, 12, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -106.053, -2.122, 42.831 }, seq = false, s = { -104.053, -1.511, 42.869, 4, 1, -104.053, -2.733, 42.793, 7, 2 }, lod = { 1 }, pal = { { 255, 82, 0, 255 }, { 255, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -97.844, 0, 46.827 }, seq = false, s = { -95.298, 0, 45.873, 5, 1, -87.52, 0, 47.783, 5, 1, -89.712, 0, 47.237, 5, 1, -91.722, 0, 46.76, 5, 1, -95.844, 0, 45.746, 7, 2, -88.605, 0, 47.516, 7, 2, -91.215, 0, 46.873, 7, 2 }, lod = { 1, 2 }, pal = { { 200, 82, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -85.197, 0, 50.107 }, seq = false, s = { -83.197, 0, 48.798, 5, 1, -72.162, 0, 51.34, 5, 1, -74.282, 0, 50.875, 5, 1, -76.475, 0, 50.38, 5, 1, -78.669, 0, 49.887, 5, 1, -80.722, 0, 49.383, 5, 1, -83.197, 0, 48.798, 7, 2, -72.162, 0, 51.34, 7, 2, -74.832, 0, 50.765, 7, 2, -77.57, 0, 50.12, 7, 2, -80.236, 0, 49.49, 7, 2 }, lod = { 1, 2, 4 }, pal = { { 200, 82, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -87.842, 0, 48.236 }, seq = false, s = { -85.335, 0, 48.299, 5, 1, -85.842, 0, 48.174, 7, 2 }, lod = { 1 }, pal = { { 200, 82, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -72.17, 0, 52.665 }, seq = false, s = { -70.17, 0, 51.748, 5, 1, -68.106, 0, 52.203, 5, 1, -65.901, 0, 52.645, 5, 1, -63.697, 0, 53.088, 5, 1, -61.609, 0, 53.53, 5, 1, -69.682, 0, 51.844, 7, 2, -67.001, 0, 52.41, 7, 2, -64.249, 0, 52.991, 7, 2, -61.609, 0, 53.53, 7, 2 }, lod = { 1, 3, 5 }, pal = { { 200, 82, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -61.608, 0, 54.826 }, seq = false, s = { -59.608, 0, 53.895, 5, 1, -57.534, 0, 54.304, 5, 1, -55.32, 0, 54.697, 5, 1, -53.107, 0, 55.092, 5, 1, -48.97, 0, 55.785, 5, 1, -51, 0, 55.462, 5, 1, -59.118, 0, 53.979, 7, 2, -56.425, 0, 54.487, 7, 2, -53.661, 0, 55.007, 7, 2, -50.479, 0, 55.552, 7, 2 }, lod = { 1, 3, 5 }, pal = { { 200, 82, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "brake", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -49.884, 0, 56.575 }, seq = false, s = { -42.379, 0, 56.869, 5, 1, -44.512, 0, 56.525, 5, 1, -46.771, 0, 56.152, 5, 1, -40.283, 0, 57.186, 5, 1, -42.379, 0, 56.869, 7, 2, -45.094, 0, 56.431, 7, 2, -47.884, 0, 55.993, 7, 2 }, lod = { 1, 3 }, pal = { { 200, 82, 0, 255 }, { 200, 12, 0, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -121.025, 0, 14.106 }, seq = false, s = { -119.025, 0, 14.866, 4, 1, -118.695, 0, 13.347, 4, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -120.306, 0, 11.075 }, seq = false, s = { -118.306, 0, 11.767, 4, 1, -117.979, 0, 10.384, 4, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.686, 45.275, 28.206 }, seq = false, s = { 93.293, 44.852, 28.846, 4, 1, 93.328, 46.083, 28.087, 4, 1, 92.68, 47.466, 28.192, 4, 1, 95.686, 42.699, 27.7, 4, 1 }, lod = { 1, 4 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.339, 38.971, 27.564 }, seq = false, s = { 96.299, 40.085, 28.353, 4, 1, 96.333, 41.316, 27.595, 4, 1, 99.339, 36.549, 27.102, 4, 1, 98.692, 37.932, 27.207, 4, 1 }, lod = { 1, 3 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.345, 32.704, 27.138 }, seq = false, s = { 99.305, 35.318, 27.861, 4, 1, 102.311, 30.551, 27.368, 4, 1, 102.345, 31.782, 26.61, 4, 1, 101.698, 33.166, 26.715, 4, 1 }, lod = { 1, 2 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = "door_lf", anchor = { 8.164, -12.929, -52.873 }, seq = false, s = { 5.912, -12.919, -50.873, 3, 1, 7.025, -12.931, -50.819, 3, 1, 8.177, -12.931, -50.716, 3, 1, 9.335, -12.931, -50.555, 3, 1, 10.37, -12.931, -50.37, 3, 1 }, lod = { 1, 4 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.686, -45.275, 28.206 }, seq = false, s = { 93.293, -44.852, 28.846, 4, 1, 93.328, -46.083, 28.087, 4, 1, 92.68, -47.466, 28.192, 4, 1, 95.686, -42.699, 27.7, 4, 1 }, lod = { 1, 4 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.339, -38.971, 27.564 }, seq = false, s = { 96.299, -40.085, 28.353, 4, 1, 96.333, -41.316, 27.595, 4, 1, 99.339, -36.549, 27.102, 4, 1, 98.692, -37.932, 27.207, 4, 1 }, lod = { 1, 3 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.345, -32.704, 27.138 }, seq = false, s = { 99.305, -35.318, 27.861, 4, 1, 102.311, -30.551, 27.368, 4, 1, 102.345, -31.782, 26.61, 4, 1, 101.698, -33.166, 26.715, 4, 1 }, lod = { 1, 2 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = "door_rf", anchor = { 8.164, -12.929, 52.873 }, seq = false, s = { 5.912, -12.92, 50.873, 3, 1, 7.025, -12.932, 50.819, 3, 1, 8.177, -12.932, 50.716, 3, 1, 9.335, -12.932, 50.556, 3, 1, 10.37, -12.932, 50.37, 3, 1 }, lod = { 1, 4 }, pal = { { 255, 120, 0, 255 } } },
        { state = "drl_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.686, 45.275, 28.206 }, seq = false, s = { 93.293, 44.852, 28.846, 4, 1, 93.328, 46.083, 28.087, 4, 1, 92.68, 47.466, 28.192, 4, 1, 95.686, 42.699, 27.7, 4, 1 }, lod = { 1, 4 }, pal = { { 240, 240, 255, 255 } } },
        { state = "drl_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.339, 38.971, 27.564 }, seq = false, s = { 96.299, 40.085, 28.353, 4, 1, 96.333, 41.316, 27.595, 4, 1, 99.339, 36.549, 27.102, 4, 1, 98.692, 37.932, 27.207, 4, 1 }, lod = { 1, 3 }, pal = { { 240, 240, 255, 255 } } },
        { state = "drl_left", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.345, 32.704, 27.138 }, seq = false, s = { 99.305, 35.318, 27.861, 4, 1, 102.311, 30.551, 27.368, 4, 1, 102.345, 31.782, 26.61, 4, 1, 101.698, 33.166, 26.715, 4, 1 }, lod = { 1, 2 }, pal = { { 240, 240, 255, 255 } } },
        { state = "drl_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 97.686, -45.275, 28.206 }, seq = false, s = { 93.293, -44.852, 28.846, 4, 1, 93.328, -46.083, 28.087, 4, 1, 92.68, -47.466, 28.192, 4, 1, 95.686, -42.699, 27.7, 4, 1 }, lod = { 1, 4 }, pal = { { 240, 240, 255, 255 } } },
        { state = "drl_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 101.339, -38.971, 27.564 }, seq = false, s = { 96.299, -40.085, 28.353, 4, 1, 96.333, -41.316, 27.595, 4, 1, 99.339, -36.549, 27.102, 4, 1, 98.692, -37.932, 27.207, 4, 1 }, lod = { 1, 3 }, pal = { { 240, 240, 255, 255 } } },
        { state = "drl_right", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { 104.345, -32.704, 27.138 }, seq = false, s = { 99.305, -35.318, 27.861, 4, 1, 102.311, -30.551, 27.368, 4, 1, 102.345, -31.782, 26.61, 4, 1, 101.698, -33.166, 26.715, 4, 1 }, lod = { 1, 2 }, pal = { { 240, 240, 255, 255 } } },
        { state = "signal_left_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -119.535, 11.598, 39.437 }, seq = true, s = { -117.535, 11.598, 39.437, 10, 1, 0 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -118.55, 19.871, 39.81 }, seq = true, s = { -116.55, 16.367, 39.696, 10, 1, 0.036, -115.664, 19.725, 39.111, 10, 1, 0.068, -113.344, 23.52, 40.623, 10, 1, 0.09 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -114.165, 28.779, 40.999 }, seq = true, s = { -112.165, 26.903, 40.216, 10, 1, 0.122, -109.335, 30.656, 41.781, 10, 1, 0.144 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -108.815, 35.057, 42.447 }, seq = true, s = { -106.815, 35.057, 42.447, 10, 1, 0.18 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -107.452, 42.291, 40.087 }, seq = true, s = { -105.452, 38.228, 41.733, 10, 1, 0.212, -102.9, 40.871, 41.2, 10, 1, 0.228, -101.055, 43.623, 39.507, 10, 1, 0.252, -99.153, 46.441, 37.909, 10, 1, 0.278 }, lod = { 1, 4 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -119.535, -11.598, 39.437 }, seq = true, s = { -117.535, -11.598, 39.437, 10, 1, 0 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -118.55, -19.871, 39.81 }, seq = true, s = { -116.55, -16.367, 39.696, 10, 1, 0.036, -115.664, -19.725, 39.111, 10, 1, 0.07, -113.344, -23.52, 40.623, 10, 1, 0.09 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -114.165, -28.779, 40.999 }, seq = true, s = { -112.165, -26.903, 40.216, 10, 1, 0.124, -109.335, -30.656, 41.781, 10, 1, 0.144 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -108.815, -35.057, 42.447 }, seq = true, s = { -106.815, -35.057, 42.447, 10, 1, 0.18 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right_seq", mat = "models/modernlyrp/bugatti_tourbillon/light_ignorez_new", bone = nil, anchor = { -107.452, -42.291, 40.087 }, seq = true, s = { -105.452, -38.228, 41.733, 10, 1, 0.214, -102.9, -40.871, 41.2, 10, 1, 0.228, -101.055, -43.623, 39.507, 10, 1, 0.252, -99.153, -46.441, 37.909, 10, 1, 0.28 }, lod = { 1, 4 }, pal = { { 255, 120, 0, 255 } } }
    },
    submaterials = { { index = 2, state = "lowbeam", on = "models/modernlyrp/bugatti_tourbillon/lights_on", off = "models/modernlyrp/bugatti_tourbillon/f_lamps",
    parts = nil }, { index = 3, state = "drl", on = "models/modernlyrp/bugatti_tourbillon/lights_on", off = "models/modernlyrp/bugatti_tourbillon/orange_ems_round_op15", parts = nil }, { index = 4, state = "tail", on = "models/modernlyrp/bugatti_tourbillon/r_lights_on", off = "models/modernlyrp/bugatti_tourbillon/r_lights", parts = nil }, { index = 19, state = "dashboard", on = "models/modernlyrp/bugatti_tourbillon/bugatti_tourbillon_2026_interiora_ems_transparent_on", off = "models/modernlyrp/bugatti_tourbillon/bugatti_tourbillon_2026_interiora_ems_transparent", parts = { 5 } }, { index = 0, state = "signal_left_blink", on = "models/modernlyrp/bugatti_tourbillon/flashum_on", off = nil, parts = nil }, { index = 1, state = "signal_right_blink", on = "models/modernlyrp/bugatti_tourbillon/flashum_on", off = nil, parts = nil } }, parts = { { model = "models/modernlyrp/bugatti_tourbillon/bugatti_tourbillon_part.mdl", pos = { 0, 0, 0 }, ang = { 0, 0, 0 }, paint = false, color = { 255, 255, 255, 255 } } },
    dynLights = { { state = "brake", pos = { -83.277, 0, 50.201 }, color = { 255, 30, 0 }, size = 90 },
        { state = "reverse", pos = { -126.501, 0, 12.591 }, color = { 255, 255, 255 }, size = 80 },
        { state = "signal_left_seq", pos = { -117.088, 30.272, 40.333 }, color = { 255, 120, 0 }, size = 70 },
        { state = "signal_right_seq", pos = { -117.088, -30.272, 40.333 }, color = { 255, 120, 0 }, size = 70 } },
    dash = { speed = { pos = { 26.7844, 19.3915, 36.712 }, ang = { 0, 270, 74.2858 }, scale = 0.01 }, gear = { pos = { 26.7846, 20.2661, 36.7492 }, ang = { 0, 270, 74.7501 }, scale = 0.006 } }, idle = { full = "modernlyrp/bugatti_tourbillon/idle.wav", loop = "modernlyrp/bugatti_tourbillon/idle_loop.wav", intro = 14.4, introHold = 4.5, pitch = 0.95 }, pops = { set = "S2G.bugatti_tourbillon.Pop", sounds = { "modernlyrp/bugatti_tourbillon/pop_and_bang.wav", "glide/engines/back_fire_pop_4.wav", "glide/engines/back_fire_pop_6.wav" } }
}

for _, p in ipairs( ENT.S2G.parts ) do p.pos = Vector( unpack( p.pos ) ) p.ang = Angle( unpack( p.ang ) ) p.color = Color( unpack( p.color ) ) end
for _, l in ipairs( ENT.S2G.dynLights ) do l.pos = Vector( unpack( l.pos ) ) l.color = Color( unpack( l.color ) ) end
for _, d in pairs( ENT.S2G.dash ) do d.pos = Vector( unpack( d.pos ) ) d.ang = Angle( unpack( d.ang ) ) end

ENT.CameraOffset = Vector( -250, 0, 68 )
ENT.CameraAngleOffset = Angle( 4, 0, 0 )

 
 
function ENT:GetFirstPersonOffset( _seatIndex, localEyePos )
    localEyePos[1] = -8
    localEyePos[3] = localEyePos[3] + 2
    return localEyePos
end


 
ENT.HornSound = "glide/horns/car_horn_med_3.wav"
 
ENT.StartSound = ""
ENT.StartTailSound = ""

ENT.TurboBlowoffSound = "modernlyrp/bugatti_tourbillon/blowoff.wav"
 
ENT.ExhaustPopSound = "S2G.bugatti_tourbillon.Pop"

ENT.ExhaustAlpha = 20
ENT.ExhaustOffsets = {
    { pos = Vector( -118.297, 24.445, 23.887 ), scale = 1.5 },
    { pos = Vector( -119.03, 15.501, 24.024 ), scale = 1.5 },
    { pos = Vector( -118.297, -24.445, 23.887 ), scale = 1.5 },
    { pos = Vector( -119.03, -15.501, 24.024 ), scale = 1.5 },
}

ENT.EngineSmokeStrips = {
    { offset = Vector( -43.6, 0, 40.64 ), angle = Angle( -20, 0, 0 ), width = 35 },
}
ENT.EngineFireOffsets = {
    { offset = Vector( -43.6, 0, 40.64 ), angle = Angle( 0, 90, 0 ) },
}

 
ENT.Headlights = {
    { offset = Vector( 92.346, 48.1, 28.784 ), color = Color( 215, 240, 255 ) },
    { offset = Vector( 92.346, -48.1, 28.784 ), color = Color( 215, 240, 255 ) },
}
ENT.LightSprites = {}

 
local STREAM = "{\"kv\":{\"pitch\":1,\"volume\":1,\"fadeDist\":2500,\"redlineFrequency\":55,\"redlineStrength\":0.2},\"layers\":{\"b_low_off\":{\"path\":\"modernlyrp/bugatti_tourbillon/low.wav\",\"controllers\":[[\"throttle\",0,1,\"volume\",1,0],[\"rpmFraction\",0,1,\"volume\",0.25,0.5],[\"rpmFraction\",0,1,\"pitch\",0.263,1.567]]},\"c_low_on\":{\"path\":\"modernlyrp/bugatti_tourbillon/low.wav\",\"controllers\":[[\"throttle\",0,1,\"volume\",0,1],[\"rpmFraction\",0.049,0.301,\"volume\",1,0],[\"rpmFraction\",0,1,\"pitch\",0.263,1.567]]},\"d_high\":{\"path\":\"modernlyrp/bugatti_tourbillon/mid.wav\",\"redline\":true,\"controllers\":[[\"throttle\",0,1,\"volume\",0,1],[\"rpmFraction\",0.126,0.235,\"volume\",0,1],[\"rpmFraction\",0,1,\"pitch\",0.281,1.672]]}}}"

function ENT:OnCreateEngineStream( stream )
    stream.offset = Vector( -43.6, 0, 40.64 )
    stream:LoadJSON( STREAM )
end

include( "cl_s2g.lua" )
include( "cl_tourbillon.lua" )

