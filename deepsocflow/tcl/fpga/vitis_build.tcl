# Expected variables set by the caller (vitis_build_flow.tcl):
#   XSA_PATH   - path to .xsa hardware handoff (Windows path)
#   WS_PATH    - Vitis workspace directory (must be on Windows filesystem)
#   SRC_DIR    - directory containing C source files
#   CFG_FW_H   - full path to config_fw.h
#   SCRIPT_DIR - directory of the flow script

set APP cgra4ml_app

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
app config -name $APP -add include-path "$WS_PATH/$APP/src"
app config -name $APP -set compiler-optimization {Optimize most (-O3)}
app config -name $APP -add libraries m

# ---- stage source files ----
# xilinx_example.c must always be copied into the project src dir to be compiled.
# Headers: on WSL, GCC subprocesses cannot access //wsl.localhost/ paths, so they
# must also be copied to the Windows workspace. On native Windows they are already
# accessible, so we just add the source directories as extra include paths instead.
set SRC_DEST "$WS_PATH/$APP/src"
file delete -force "$SRC_DEST/helloworld.c"

if {![file exists "$SRC_DIR/xilinx_example.c"]} { error "Source not found: $SRC_DIR/xilinx_example.c" }
file copy -force "$SRC_DIR/xilinx_example.c" "$SRC_DEST/xilinx_example.c"
if {![file exists "$SRC_DEST/xilinx_example.c"]} { error "Copy failed: xilinx_example.c -> $SRC_DEST" }
puts "  copied xilinx_example.c"

if {[string match "//*" $SRC_DIR]} {
    # WSL mode: copy headers to Windows workspace so GCC subprocesses can find them
    foreach {src dst} [list \
        "$SRC_DIR/deepsocflow_xilinx.h"  "$SRC_DEST/deepsocflow_xilinx.h"  \
        "$SRC_DIR/runtime.h"             "$SRC_DEST/runtime.h"             \
        "$CFG_FW_H"                      "$SRC_DEST/config_fw.h"           \
    ] {
        if {![file exists $src]} { error "Source not found: $src" }
        file copy -force $src $dst
        if {![file exists $dst]} { error "Copy failed: $src -> $dst" }
        puts "  copied [file tail $dst]"
    }
} else {
    # Native Windows: source dirs are already accessible — add them as include paths
    app config -name $APP -add include-path $SRC_DIR
    app config -name $APP -add include-path [file dirname $CFG_FW_H]
    puts "  include paths added (native Windows)"
}

# ---- build ----
# First call finishes BSP generation; second call compiles application sources.
app build -name $APP
app build -name $APP

set elf_path "$WS_PATH/$APP/Debug/$APP.elf"
if {[file exists $elf_path]} {
    puts "SUCCESS: ELF at $elf_path"
} else {
    puts "ERROR: ELF not found at $elf_path"
}
puts "ELF: $elf_path"
