# Expected variables set by the caller (vitis_run_flow.tcl):
#   WS_PATH  - Vitis workspace directory (Windows path)
#   WBX_PATH - path to wbx.bin weights/biases/activations binary

set APP cgra4ml_app

setws $WS_PATH
connect
targets -set -filter {name =~ "Cortex-A53*#0"}
rst -processor
dow "$WS_PATH/$APP/Debug/$APP.elf"
dow -data $WBX_PATH 0x20000000
con
