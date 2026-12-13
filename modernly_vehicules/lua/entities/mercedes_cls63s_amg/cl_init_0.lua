-- oink.industries
-- lua source: addons/modernly_vehicules/lua/entities/mercedes_cls63s_amg/cl_init.lua
 
 
 

include( "shared.lua" )

local P = "models/mustanskiy/mercedes_cls63s_amg/"

ENT.S2G = {
    class = "mercedes_cls63s_amg",
     
    groups = {
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 108.706, 39.844, 25.945 }, seq = false, s = { 106.706, 39.83, 25.632, 60.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 108.706, -39.844, 25.945 }, seq = false, s = { 106.706, -39.83, 25.632, 60.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 115.564, 32.391, 21.998 }, seq = false, s = { 113.369, 31.84, 21.914, 20.5, 1, 113.564, 32.574, 22.225, 5.5, 1, 113.142, 32.613, 21.594, 5.5, 1, 111.925, 34.477, 22.497, 5.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 114.121, 35.768, 22.696 }, seq = false, s = { 111.925, 34.791, 22.517, 20.5, 1, 111.698, 35.564, 22.196, 5.5, 1, 110.274, 37.358, 22.844, 5.5, 1, 110.666, 37.673, 23.495, 5.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 112.666, 38.095, 23.149 }, seq = false, s = { 110.483, 37.673, 23.222, 20.5, 1, 110.274, 38.425, 22.844, 5.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 113.925, -37.544, 23.072 }, seq = false, s = { 110.483, -38.047, 23.222, 20.5, 1, 110.666, -37.358, 23.495, 5.5, 1, 110.274, -37.358, 22.844, 5.5, 1, 111.925, -35.541, 22.563, 5.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 115.564, -34.204, 22.324 }, seq = false, s = { 111.925, -35.164, 22.54, 20.5, 1, 111.698, -34.5, 22.13, 5.5, 1, 113.564, -32.574, 22.225, 5.5, 1, 113.142, -32.236, 21.57, 5.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "lowbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 115.564, -31.815, 21.92 }, seq = false, s = { 113.369, -32.213, 21.937, 20.5, 1, 113.142, -31.549, 21.527, 5.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 112.325, 34.456, 24.561 }, seq = false, s = { 110.325, 34.07, 24.459, 45.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "highbeam", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 112.325, -34.456, 24.561 }, seq = false, s = { 110.164, -34.83, 24.663, 45.5, 1 }, lod = { 1 }, pal = { { 180, 200, 255, 255 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -126.132, 27.454, 30.041 }, seq = false, s = { -124.132, 25.454, 29.636, 13, 1, -123.729, 27.591, 29.573, 13, 1, -123.243, 28.179, 31.644, 13, 1, -123.099, 30.078, 29.55, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -124.946, 31.502, 31.195 }, seq = false, s = { -122.946, 28.785, 31.996, 13, 1, -122.595, 31.325, 29.551, 13, 1, -121.054, 34.047, 29.574, 13, 1, -120.817, 32.363, 33.577, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -122.582, 35.033, 32.339 }, seq = false, s = { -120.582, 34.625, 29.608, 13, 1, -120.346, 32.936, 33.781, 13, 1, -118.119, 37.35, 29.953, 13, 1, -117.636, 35.67, 34.748, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -119.506, 38.263, 32.97 }, seq = false, s = { -117.506, 37.904, 30.042, 13, 1, -117.106, 36.115, 34.851, 13, 1, -113.525, 38.584, 35.512, 13, 1, -113.492, 40.202, 31.567, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -114.89, 40.314, 34.48 }, seq = false, s = { -112.89, 38.913, 35.597, 13, 1, -112.834, 40.426, 31.919, 13, 1, -110.603, 40.067, 35.805, 13, 1, -109.638, 41.306, 33.724, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -110.872, 41.445, 35.376 }, seq = false, s = { -108.872, 41.463, 34.206, 13, 1, -105.941, 41.763, 35.846, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -126.132, -27.454, 30.041 }, seq = false, s = { -124.132, -25.454, 29.636, 13, 1, -123.729, -27.591, 29.573, 13, 1, -123.243, -28.179, 31.644, 13, 1, -123.099, -30.078, 29.55, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -124.946, -31.502, 31.195 }, seq = false, s = { -122.946, -28.785, 31.996, 13, 1, -122.595, -31.325, 29.551, 13, 1, -121.054, -34.047, 29.574, 13, 1, -120.817, -32.363, 33.577, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -122.582, -35.033, 32.339 }, seq = false, s = { -120.582, -34.625, 29.608, 13, 1, -120.346, -32.936, 33.781, 13, 1, -118.119, -37.35, 29.953, 13, 1, -117.636, -35.67, 34.748, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -119.506, -38.263, 32.97 }, seq = false, s = { -117.506, -37.904, 30.042, 13, 1, -117.106, -36.115, 34.851, 13, 1, -113.525, -38.584, 35.512, 13, 1, -113.492, -40.202, 31.567, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -114.89, -40.314, 34.48 }, seq = false, s = { -112.89, -38.913, 35.597, 13, 1, -112.834, -40.426, 31.919, 13, 1, -110.603, -40.067, 35.805, 13, 1, -109.638, -41.306, 33.724, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "tail", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -110.872, -41.445, 35.376 }, seq = false, s = { -108.872, -41.463, 34.206, 13, 1, -105.941, -41.763, 35.846, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -132.169, -5.953, 11.858 }, seq = false, s = { -130.169, -7.74, 11.858, 13, 2, -130.169, -5.658, 11.858, 13, 2, -130.169, -4.583, 11.858, 13, 2, -130.169, -3.548, 11.858, 13, 2 }, lod = { 1 }, pal = { { 255, 95, 0, 200 }, { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -132.169, -1.059, 11.858 }, seq = false, s = { -130.169, -3.548, 11.858, 10, 1, -130.169, -2.487, 11.858, 13, 2, -130.169, -0.77, 11.858, 10, 1, -130.169, 1.176, 11.858, 10, 1 }, lod = { 2 }, pal = { { 255, 95, 0, 200 }, { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -132.169, 3.392, 11.858 }, seq = false, s = { -130.169, 1.637, 11.858, 13, 1, -130.169, 2.48, 11.858, 13, 1, -130.169, 3.447, 11.858, 13, 1, -130.169, 5.121, 11.858, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 }, { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -132.169, 6.9, 11.835 }, seq = false, s = { -130.169, 6.046, 11.858, 13, 2, -130.169, 7.094, 11.831, 13, 2, -130.169, 8.019, 11.817, 13, 2 }, lod = { 1 }, pal = { { 255, 95, 0, 200 }, { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -99.623, -10.669, 47.021 }, seq = false, s = { -97.082, -12.91, 47.021, 10, 1, -97.24, -11.86, 47.021, 10, 1, -97.41, -10.528, 47.021, 10, 1, -97.623, -8.425, 47.021, 10, 1 }, lod = { 1 }, pal = { { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -99.896, -5.951, 47.021 }, seq = false, s = { -97.642, -8.095, 47.021, 10, 1, -97.788, -6.098, 47.021, 10, 1, -97.856, -4.791, 47.021, 10, 1, -97.896, -3.806, 47.021, 10, 1 }, lod = { 1 }, pal = { { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -99.957, -1.389, 47.021 }, seq = false, s = { -97.896, -3.432, 47.021, 10, 1, -97.92, -1.545, 47.021, 10, 1, -97.95, -0.325, 47.021, 10, 1, -97.953, 0.613, 47.021, 10, 1 }, lod = { 1 }, pal = { { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -99.934, 2.983, 47.021 }, seq = false, s = { -97.934, 0.928, 47.021, 10, 1, -97.904, 2.136, 47.021, 10, 1, -97.903, 3.126, 47.021, 10, 1, -97.836, 5.13, 47.021, 10, 1 }, lod = { 1 }, pal = { { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -99.813, 7.614, 47.021 }, seq = false, s = { -97.813, 5.442, 47.021, 10, 1, -97.731, 6.771, 47.021, 10, 1, -97.661, 7.802, 47.021, 10, 1, -97.508, 9.852, 47.021, 10, 1 }, lod = { 1 }, pal = { { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -99.463, 11.531, 47.021 }, seq = false, s = { -97.463, 10.18, 47.021, 10, 1, -97.292, 11.499, 47.021, 10, 1, -97.082, 12.91, 47.021, 10, 1 }, lod = { 1 }, pal = { { 255, 95, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -126.132, 27.454, 30.041 }, seq = false, s = { -124.132, 25.454, 29.636, 13, 1, -123.729, 27.591, 29.573, 13, 1, -123.243, 28.179, 31.644, 13, 1, -123.099, 30.078, 29.55, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -124.946, 31.502, 31.195 }, seq = false, s = { -122.946, 28.785, 31.996, 13, 1, -122.595, 31.325, 29.551, 13, 1, -121.054, 34.047, 29.574, 13, 1, -120.817, 32.363, 33.577, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -122.582, 35.033, 32.339 }, seq = false, s = { -120.582, 34.625, 29.608, 13, 1, -120.346, 32.936, 33.781, 13, 1, -118.119, 37.35, 29.953, 13, 1, -117.636, 35.67, 34.748, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -119.506, 38.263, 32.97 }, seq = false, s = { -117.506, 37.904, 30.042, 13, 1, -117.106, 36.115, 34.851, 13, 1, -113.525, 38.584, 35.512, 13, 1, -113.492, 40.202, 31.567, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -114.89, 40.314, 34.48 }, seq = false, s = { -112.89, 38.913, 35.597, 13, 1, -112.834, 40.426, 31.919, 13, 1, -110.603, 40.067, 35.805, 13, 1, -109.638, 41.306, 33.724, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -110.872, 41.445, 35.376 }, seq = false, s = { -108.872, 41.463, 34.206, 13, 1, -105.941, 41.763, 35.846, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -126.132, -27.454, 30.041 }, seq = false, s = { -124.132, -25.454, 29.636, 13, 1, -123.729, -27.591, 29.573, 13, 1, -123.243, -28.179, 31.644, 13, 1, -123.099, -30.078, 29.55, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -124.946, -31.502, 31.195 }, seq = false, s = { -122.946, -28.785, 31.996, 13, 1, -122.595, -31.325, 29.551, 13, 1, -121.054, -34.047, 29.574, 13, 1, -120.817, -32.363, 33.577, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -122.582, -35.033, 32.339 }, seq = false, s = { -120.582, -34.625, 29.608, 13, 1, -120.346, -32.936, 33.781, 13, 1, -118.119, -37.35, 29.953, 13, 1, -117.636, -35.67, 34.748, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -119.506, -38.263, 32.97 }, seq = false, s = { -117.506, -37.904, 30.042, 13, 1, -117.106, -36.115, 34.851, 13, 1, -113.525, -38.584, 35.512, 13, 1, -113.492, -40.202, 31.567, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -114.89, -40.314, 34.48 }, seq = false, s = { -112.89, -38.913, 35.597, 13, 1, -112.834, -40.426, 31.919, 13, 1, -110.603, -40.067, 35.805, 13, 1, -109.638, -41.306, 33.724, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "brake", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -110.872, -41.445, 35.376 }, seq = false, s = { -108.872, -41.463, 34.206, 13, 1, -105.941, -41.763, 35.846, 13, 1 }, lod = { 1 }, pal = { { 255, 20, 0, 200 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -123.923, 33.664, 31.836 }, seq = false, s = { -121.923, 31.151, 31.194, 17.5, 1, -121.085, 32.83, 32.172, 17.5, 1, -120.159, 34.445, 31.264, 17.5, 1, -118.55, 35.74, 32.972, 17.5, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -120.376, 37.743, 32.817 }, seq = false, s = { -118.376, 36.233, 32.364, 17.5, 1, -116.279, 37.896, 32.049, 17.5, 1, -115.977, 38.069, 33.807, 17.5, 1, -114.338, 39.153, 33.936, 17.5, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -116.23, 39.565, 33.553 }, seq = false, s = { -114.23, 39.288, 32.932, 17.5, 1, -112.787, 39.945, 33.79, 17.5, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -123.923, -33.664, 31.836 }, seq = false, s = { -121.923, -31.151, 31.194, 17.5, 1, -121.085, -32.83, 32.172, 17.5, 1, -120.159, -34.445, 31.264, 17.5, 1, -118.55, -35.74, 32.972, 17.5, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -120.376, -37.743, 32.817 }, seq = false, s = { -118.376, -36.233, 32.364, 17.5, 1, -116.279, -37.896, 32.049, 17.5, 1, -115.977, -38.069, 33.807, 17.5, 1, -114.338, -39.153, 33.936, 17.5, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "reverse", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -116.23, -39.565, 33.553 }, seq = false, s = { -114.23, -39.288, 32.932, 17.5, 1, -112.787, -39.945, 33.79, 17.5, 1 }, lod = { 1 }, pal = { { 200, 200, 255, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 104.263, 42.04, 30.084 }, seq = false, s = { 99.499, 42.441, 30.131, 11, 1, 100.822, 42.023, 30.074, 11, 1, 101.737, 41.827, 30.052, 11, 1, 102.263, 41.697, 30.015, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 107.183, 41.151, 29.865 }, seq = false, s = { 102.827, 41.571, 29.987, 11, 1, 103.252, 41.461, 29.953, 11, 1, 104.064, 41.186, 29.876, 11, 1, 105.183, 40.632, 29.716, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 109.948, 39.368, 29.321 }, seq = false, s = { 105.499, 40.412, 29.657, 11, 1, 106.318, 39.785, 29.461, 11, 1, 106.759, 39.392, 29.336, 11, 1, 107.948, 38.233, 28.939, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 111.98, 36.799, 28.451 }, seq = false, s = { 108.342, 37.834, 28.802, 11, 1, 108.948, 37.156, 28.561, 11, 1, 109.232, 36.795, 28.447, 11, 1, 109.98, 35.761, 28.091, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 113.73, 34.384, 27.595 }, seq = false, s = { 110.161, 35.45, 27.995, 11, 1, 110.933, 34.397, 27.611, 11, 1, 111.469, 33.66, 27.327, 11, 1, 111.73, 33.254, 27.157, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 115.597, 31.868, 26.357 }, seq = false, s = { 111.923, 32.923, 27.015, 11, 1, 112.783, 31.817, 26.391, 11, 1, 113.08, 31.468, 26.117, 11, 1, 113.597, 30.953, 25.602, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 116.952, 30.089, 24.499 }, seq = false, s = { 113.777, 30.743, 25.379, 11, 1, 114.461, 30.104, 24.552, 11, 1, 114.631, 29.849, 24.212, 11, 1, 114.952, 29.423, 23.531, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 117.973, 28.64, 22.276 }, seq = false, s = { 115.113, 29.187, 23.182, 11, 1, 115.595, 28.554, 22.133, 11, 1, 115.973, 28.053, 21.282, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 22.214, 56.081, 44.786 }, seq = false, s = { 21.931, 54.081, 44.425, 8, 1, 22.336, 54.076, 44.83, 8, 1, 22.336, 54.016, 45.284, 8, 1, 22.691, 54.043, 44.425, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 23.069, 56.043, 44.876 }, seq = false, s = { 22.697, 54.043, 44.83, 8, 1, 22.697, 53.983, 45.284, 8, 1, 23.424, 53.928, 44.425, 8, 1, 23.43, 53.868, 45.284, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 23.839, 55.928, 44.874 }, seq = false, s = { 23.43, 53.928, 44.83, 8, 1, 23.43, 53.868, 45.284, 8, 1, 24.081, 53.79, 44.42, 8, 1, 24.086, 53.731, 45.278, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 24.961, 55.662, 44.81 }, seq = false, s = { 24.425, 53.662, 44.42, 8, 1, 24.502, 53.621, 45.239, 8, 1, 25.306, 53.085, 45.421, 8, 1, 25.565, 52.868, 44.407, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 26.197, 54.774, 45.013 }, seq = false, s = { 25.694, 52.774, 45.448, 8, 1, 25.919, 52.467, 44.387, 8, 1, 26.534, 51.752, 44.374, 8, 1, 26.613, 51.741, 45.514, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 27.206, 53.404, 45.053 }, seq = false, s = { 26.833, 51.404, 44.374, 8, 1, 26.875, 51.378, 45.53, 8, 1, 27.404, 50.728, 44.367, 8, 1, 27.653, 50.434, 45.592, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 28.089, 52.394, 44.882 }, seq = false, s = { 27.668, 50.394, 44.354, 8, 1, 27.932, 50.079, 45.587, 8, 1, 28.384, 49.37, 44.341, 8, 1, 28.406, 49.381, 45.596, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 29.008, 50.989, 44.328 }, seq = false, s = { 28.657, 48.989, 44.335, 8, 1, 29.318, 48.103, 44.328, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -125.301, 29.233, 30.716 }, seq = false, s = { -123.301, 27.496, 30.273, 12, 1, -122.687, 29.155, 31.265, 12, 1, -122.363, 30.951, 30.245, 12, 1, -122.207, 30.321, 31.872, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -124.126, 32.385, 31.402 }, seq = false, s = { -122.126, 31.453, 30.251, 12, 1, -121.8, 31.084, 32.21, 12, 1, -120.553, 32.915, 32.964, 12, 1, -120.451, 34.282, 30.297, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -122.283, 35.05, 32.167 }, seq = false, s = { -120.283, 33.263, 33.089, 12, 1, -120.156, 34.728, 30.353, 12, 1, -118.423, 36.668, 30.548, 12, 1, -118.081, 35.767, 33.83, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -120.006, 37.539, 32.57 }, seq = false, s = { -118.006, 37.002, 30.632, 12, 1, -117.766, 36.069, 33.909, 12, 1, -115.474, 38.945, 31.429, 12, 1, -115.395, 38.036, 34.441, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -116.977, 39.379, 33.663 }, seq = false, s = { -114.977, 39.225, 31.665, 12, 1, -114.957, 38.339, 34.523, 12, 1, -113.174, 40.045, 32.607, 12, 1, -112.168, 39.875, 34.902, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_left", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -114.07, 40.693, 34.523 }, seq = false, s = { -112.07, 40.388, 33.19, 12, 1, -111.196, 40.324, 34.955, 12, 1, -108.868, 41.096, 35.188, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 104.263, -42.04, 30.084 }, seq = false, s = { 99.499, -42.441, 30.131, 11, 1, 100.822, -42.023, 30.074, 11, 1, 101.737, -41.827, 30.052, 11, 1, 102.263, -41.697, 30.015, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 107.183, -41.151, 29.865 }, seq = false, s = { 102.827, -41.571, 29.987, 11, 1, 103.252, -41.461, 29.953, 11, 1, 104.064, -41.186, 29.876, 11, 1, 105.183, -40.632, 29.716, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 109.948, -39.368, 29.321 }, seq = false, s = { 105.499, -40.412, 29.657, 11, 1, 106.318, -39.785, 29.461, 11, 1, 106.759, -39.392, 29.336, 11, 1, 107.948, -38.233, 28.939, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 111.98, -36.799, 28.451 }, seq = false, s = { 108.342, -37.834, 28.802, 11, 1, 108.948, -37.156, 28.561, 11, 1, 109.232, -36.795, 28.447, 11, 1, 109.98, -35.761, 28.091, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 113.73, -34.384, 27.595 }, seq = false, s = { 110.161, -35.45, 27.995, 11, 1, 110.933, -34.397, 27.611, 11, 1, 111.469, -33.66, 27.327, 11, 1, 111.73, -33.254, 27.157, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 115.597, -31.868, 26.357 }, seq = false, s = { 111.923, -32.923, 27.015, 11, 1, 112.783, -31.817, 26.391, 11, 1, 113.08, -31.468, 26.117, 11, 1, 113.597, -30.953, 25.602, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 116.952, -30.089, 24.499 }, seq = false, s = { 113.777, -30.743, 25.379, 11, 1, 114.461, -30.104, 24.552, 11, 1, 114.631, -29.849, 24.212, 11, 1, 114.952, -29.423, 23.531, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 117.973, -28.64, 22.276 }, seq = false, s = { 115.113, -29.187, 23.182, 11, 1, 115.595, -28.554, 22.133, 11, 1, 115.973, -28.053, 21.282, 11, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 22.214, -56.081, 44.786 }, seq = false, s = { 21.931, -54.081, 44.425, 8, 1, 22.336, -54.076, 44.83, 8, 1, 22.336, -54.016, 45.284, 8, 1, 22.691, -54.043, 44.425, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 23.069, -56.043, 44.876 }, seq = false, s = { 22.697, -54.043, 44.83, 8, 1, 22.697, -53.983, 45.284, 8, 1, 23.424, -53.928, 44.425, 8, 1, 23.43, -53.868, 45.284, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 23.839, -55.928, 44.874 }, seq = false, s = { 23.43, -53.928, 44.83, 8, 1, 23.43, -53.868, 45.284, 8, 1, 24.081, -53.79, 44.42, 8, 1, 24.086, -53.731, 45.278, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 24.961, -55.662, 44.81 }, seq = false, s = { 24.425, -53.662, 44.42, 8, 1, 24.502, -53.621, 45.239, 8, 1, 25.306, -53.085, 45.421, 8, 1, 25.565, -52.868, 44.407, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 26.197, -54.774, 45.013 }, seq = false, s = { 25.694, -52.774, 45.448, 8, 1, 25.919, -52.467, 44.387, 8, 1, 26.534, -51.752, 44.374, 8, 1, 26.613, -51.741, 45.514, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 27.206, -53.404, 45.053 }, seq = false, s = { 26.833, -51.404, 44.374, 8, 1, 26.875, -51.378, 45.53, 8, 1, 27.404, -50.728, 44.367, 8, 1, 27.653, -50.434, 45.592, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 28.089, -52.394, 44.882 }, seq = false, s = { 27.668, -50.394, 44.354, 8, 1, 27.932, -50.079, 45.587, 8, 1, 28.384, -49.37, 44.341, 8, 1, 28.406, -49.381, 45.596, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { 29.008, -50.989, 44.328 }, seq = false, s = { 28.657, -48.989, 44.335, 8, 1, 29.318, -48.103, 44.328, 8, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -125.301, -29.233, 30.716 }, seq = false, s = { -123.301, -27.496, 30.273, 12, 1, -122.687, -29.155, 31.265, 12, 1, -122.363, -30.951, 30.245, 12, 1, -122.207, -30.321, 31.872, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -124.126, -32.385, 31.402 }, seq = false, s = { -122.126, -31.453, 30.251, 12, 1, -121.8, -31.084, 32.21, 12, 1, -120.553, -32.915, 32.964, 12, 1, -120.451, -34.282, 30.297, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -122.283, -35.05, 32.167 }, seq = false, s = { -120.283, -33.263, 33.089, 12, 1, -120.156, -34.728, 30.353, 12, 1, -118.423, -36.668, 30.548, 12, 1, -118.081, -35.767, 33.83, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -120.006, -37.539, 32.57 }, seq = false, s = { -118.006, -37.002, 30.632, 12, 1, -117.766, -36.069, 33.909, 12, 1, -115.474, -38.945, 31.429, 12, 1, -115.395, -38.036, 34.441, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -116.977, -39.379, 33.663 }, seq = false, s = { -114.977, -39.225, 31.665, 12, 1, -114.957, -38.339, 34.523, 12, 1, -113.174, -40.045, 32.607, 12, 1, -112.168, -39.875, 34.902, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } },
        { state = "signal_right", mat = "models/modernlyrp/mercedes_cls63s_amg/light_ignorez_new", bone = nil, anchor = { -114.07, -40.693, 34.523 }, seq = false, s = { -112.07, -40.388, 33.19, 12, 1, -111.196, -40.324, 34.955, 12, 1, -108.868, -41.096, 35.188, 12, 1 }, lod = { 1 }, pal = { { 255, 120, 0, 255 } } }
    },
    submaterials = {
        { index = 25, state = "rear_lit", on = P .. "lights_rear_on", off = P .. "rear_lights", parts = nil },
        { index = 26, state = "reverse", on = P .. "zad_xod_on", off = P .. "zad_xod", parts = nil },
        { index = 11, state = "dashboard", on = P .. "int_emsv", off = "mustanskiy/shared/glass_100_int", parts = nil },
        { index = 28, state = "signal_left_blink", on = P .. "rear_lights_on", off = nil, parts = nil },
        { index = 27, state = "signal_right_blink", on = P .. "rear_lights_on", off = nil, parts = nil }
    },
     
    parts = { { model = "models/modernlyrp/mercedes_cls63s_amg/mercedes_cls63s_amg_engine.mdl", pos = { 0, 0, 0 }, ang = { 0, -90, 0 }, paint = false, color = { 255, 255, 255, 255 } } },
    dynLights = { { state = "brake", pos = { -120, 0, 33 }, color = { 255, 30, 0 }, size = 90 },
        { state = "reverse", pos = { -124, 0, 32 }, color = { 255, 255, 255 }, size = 80 },
        { state = "signal_left", pos = { -120, 36, 32 }, color = { 255, 120, 0 }, size = 70 },
        { state = "signal_right", pos = { -120, -36, 32 }, color = { 255, 120, 0 }, size = 70 } },
    idle = { full = "modernlyrp/mercedes_cls63s_amg/idle.wav", loop = "modernlyrp/mercedes_cls63s_amg/idle_loop.wav", intro = 4.644, introHold = 4.6, pitch = 1 },
    pops = { set = "S2G.mercedes_cls63s_amg.Pop", sounds = { "modernlyrp/mercedes_cls63s_amg/pop.wav", "glide/engines/back_fire_pop_4.wav", "glide/engines/back_fire_pop_6.wav" } }
}

for _, p in ipairs( ENT.S2G.parts ) do p.pos = Vector( unpack( p.pos ) ) p.ang = Angle( unpack( p.ang ) ) p.color = Color( unpack( p.color ) ) end
for _, l in ipairs( ENT.S2G.dynLights ) do l.pos = Vector( unpack( l.pos ) ) l.color = Color( unpack( l.color ) ) end

ENT.CameraOffset = Vector( -265, 0, 74 )
ENT.CameraAngleOffset = Angle( 4, 0, 0 )

 
 
 
function ENT:GetFirstPersonOffset( seatIndex, localEyePos )
    localEyePos[1] = seatIndex <= 2 and -13 or -54
    return localEyePos
end

 
ENT.HornSound = "glide/horns/car_horn_med_2.wav"
 
ENT.StartSound = ""
ENT.StartTailSound = ""

ENT.TurboBlowoffSound = "modernlyrp/mercedes_cls63s_amg/blowoff.wav"
ENT.ExhaustPopSound = "S2G.mercedes_cls63s_amg.Pop"

 
ENT.ExhaustAlpha = 20
ENT.ExhaustOffsets = {
    { pos = Vector( -123.517, -32.705, 9.285 ), scale = 1.2 },
    { pos = Vector( -125.465, -26.442, 9.272 ), scale = 1.2 },
    { pos = Vector( -123.517, 32.705, 9.285 ), scale = 1.2 },
    { pos = Vector( -125.465, 26.442, 9.272 ), scale = 1.2 },
}

ENT.EngineSmokeStrips = {
    { offset = Vector( 70.6, 0, 28 ), angle = Angle( -20, 0, 0 ), width = 35 },
}
ENT.EngineFireOffsets = {
    { offset = Vector( 70.6, 0, 28 ), angle = Angle( 0, 90, 0 ) },
}

 
ENT.Headlights = {
    { offset = Vector( 106.776, 39.885, 25.947 ), color = Color( 215, 240, 255 ) },
    { offset = Vector( 106.776, -39.885, 25.947 ), color = Color( 215, 240, 255 ) },
}
ENT.LightSprites = {}

 
 
local STREAM = "{\"kv\":{\"pitch\":1,\"volume\":1,\"fadeDist\":2500,\"redlineFrequency\":55,\"redlineStrength\":0.2},\"layers\":{\"b_low_off\":{\"path\":\"modernlyrp/mercedes_cls63s_amg/low.wav\",\"controllers\":[[\"throttle\",0,1,\"volume\",1,0],[\"rpmFraction\",0,1,\"volume\",0.25,0.5],[\"rpmFraction\",0,1,\"pitch\",0.256,1.44]]},\"c_low_on\":{\"path\":\"modernlyrp/mercedes_cls63s_amg/low.wav\",\"controllers\":[[\"throttle\",0,1,\"volume\",0,1],[\"rpmFraction\",0.095,0.405,\"volume\",1,0],[\"rpmFraction\",0,1,\"pitch\",0.256,1.44]]},\"d_high\":{\"path\":\"modernlyrp/mercedes_cls63s_amg/mid.wav\",\"redline\":true,\"controllers\":[[\"throttle\",0,1,\"volume\",0,1],[\"rpmFraction\",0.189,0.324,\"volume\",0,1],[\"rpmFraction\",0,1,\"pitch\",0.224,1.26]]}}}"

function ENT:OnCreateEngineStream( stream )
    stream.offset = Vector( 70.6, 0, 28 )
    stream:LoadJSON( STREAM )
end

include( "cl_s2g.lua" )
include( "cl_cls63.lua" )

