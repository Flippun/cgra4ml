# Expected variables set by the caller (vitis_build_flow.tcl):
#   XSA_PATH   - path to .xsa hardware handoff (Windows path)
#   WS_PATH    - Vitis workspace directory (must be on Windows filesystem)
#   SCRIPT_DIR - directory of the flow script (for locating WSL source/headers)

set APP      cgra4ml_app
set SRC_C    [file normalize "$SCRIPT_DIR/../../deepsocflow/c/xilinx_example.c"]
set INC_WORK $SCRIPT_DIR
set INC_C    [file normalize "$SCRIPT_DIR/../../deepsocflow/c"]

setws $WS_PATH

# ---- cleanup if reusing names (ignore errors) ----
catch { app remove $APP }
catch { domain remove a53_standalone }
catch { platform remove plat }

# ---- create platform and app ----
platform create -name plat -hw $XSA_PATH -proc psu_cortexa53_0 -os standalone
platform generate
domain create -name a53_standalone -os standalone -proc psu_cortexa53_0 -arch 64-bit
app create -name $APP -platform plat -domain a53_standalone -template {Hello World} -lang C

# ---- configure compiler ----
app config -name $APP -add include-path $INC_WORK
app config -name $APP -add include-path $INC_C
app config -name $APP -set compiler-optimization {Optimize most (-O3)}
app config -name $APP -add libraries m

# ---- replace hello world stub with cgra4ml entry point ----
file delete -force "$WS_PATH/$APP/src/helloworld.c"
file copy -force $SRC_C "$WS_PATH/$APP/src/xilinx_example.c"

# ---- build ----
app build -name $APP
puts "ELF: $WS_PATH/$APP/Debug/$APP.elf"
