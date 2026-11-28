#!/system/bin/sh
#
# oneui_google_emoji 卸载清理脚本
#
# customize.sh 安装时会按设备上实际存在的 emoji 字体名，把同一份
# NotoColorEmoji.ttf 复制成多个文件名（每个约 25 MB）；在卸载时把这些
# 冗余字体副本以及安装过程中可能残留的临时文件一并删除，避免占用空间。

MODID=oneui_google_emoji
MODDIR="/data/adb/modules/$MODID"

# 兜底：如果模块目录不在默认位置，且脚本确实位于模块目录内，则使用脚本所在目录
if [ ! -d "$MODDIR" ]; then
  case "$0" in
    /data/adb/modules/*) MODDIR="${0%/*}" ;;
  esac
fi

# 只处理能确认为本模块的目录，避免误删
if [ -d "$MODDIR" ] && grep -q "^id=$MODID$" "$MODDIR/module.prop" 2>/dev/null; then
  rm -rf "$MODDIR/system/fonts" \
         "$MODDIR/system/product/fonts" \
         "$MODDIR/system/product" 2>/dev/null
  rmdir "$MODDIR/system" 2>/dev/null
fi

# 中断/失败的安装可能残留在 modules_update（Magisk / KernelSU 的暂存目录）
UPDATE_DIR="/data/adb/modules_update/$MODID"
if [ -d "$UPDATE_DIR" ] && grep -q "^id=$MODID$" "$UPDATE_DIR/module.prop" 2>/dev/null; then
  rm -rf "$UPDATE_DIR" 2>/dev/null
fi

# 删除安装时写到模块目录外的“停用恢复简介”脚本
rm -f /data/adb/service.d/oneui_google_emoji.sh 2>/dev/null

# 安装时复制到临时目录的字体源文件
rm -f /dev/tmp/NotoColorEmoji_source.ttf 2>/dev/null

exit 0
