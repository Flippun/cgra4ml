#!/bin/bash
# Sync cgra4ml from WSL to Windows for Vivado/Vitis use

WIN_REPO="C:/Users/fmfra/cgra4ml"

SRC="/home/flip/cgra4ml/"
DST="/mnt/c/Users/fmfra/cgra4ml/"

rsync -av --progress \
  --exclude='__pycache__/' \
  --exclude='*.egg-info/' \
  --exclude='.git/' \
  --exclude='old/' \
  --exclude='temp/' \
  --exclude='run/asic/' \
  --exclude='run/fpga/' \
  --exclude='deepsocflow/test/vectors/' \
  --exclude='deepsocflow/test/xsim/' \
  --exclude='deepsocflow/test/obj_dir/' \
  --exclude='deepsocflow/test/models/' \
  --exclude='deepsocflow/test/temp/' \
  --exclude='deepsocflow/test/xsc*' \
  --exclude='deepsocflow/test/py/' \
  --exclude='*.vcd' \
  --exclude='*.pickle' \
  --exclude='*.h5' \
  --exclude='*.keras' \
  "$SRC" "$DST"

# Rewrite Linux package paths in all generated vivado_flow.tcl files to Windows repo paths
for tcl in "${DST}"run/work*/vivado_flow.tcl; do
  [ -f "$tcl" ] || continue
  sed -i \
    -E "s|set RTL_DIR\s+\S+/deepsocflow/rtl|set RTL_DIR      ${WIN_REPO}/deepsocflow/rtl|g" \
    "$tcl"
  sed -i \
    -E "s|source \S+/deepsocflow/tcl/fpga/|source ${WIN_REPO}/deepsocflow/tcl/fpga/|g" \
    "$tcl"
  echo "Patched: $tcl"
done

echo "Sync complete: $SRC -> $DST"
