#Setting target library
set target_library {uk65lscllmvbbr_108c125_wc.db}

#Linking library
set link_library    {uk65lscllmvbbr_108c125_wc.db\
                     u065gioll25mvir_25_wc.db\
                dw_foundation.sldb\
 }

# setting both max and min libraries for worst case timing analysis
set_min_library /home/vlsi54_local/UMC65_req/inline/synopsys/uk65lscllmvbbr_108c125_wc.db  -min_version /home/vlsi54_local/UMC65_req/inline/synopsys/uk65lscllmvbbr_132c-40_bc.db

# setting the layer map and tluplus files
set_tlu_plus_files -max_tluplus ./tech/pdk/map/G-DF-LOGIC_MIXED_MODE65N-LL_LOW_K_MAP.txt

#set_tlu_plus_files -max_tluplus ./tech/pdk/map/G-DF-LOGIC_MIXED_MODE65N-LL_LOW_K_MAP.txt


