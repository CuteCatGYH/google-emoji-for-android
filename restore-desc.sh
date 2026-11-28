#!/system/bin/sh
#
# 本脚本会被复制到 /data/adb/service.d/oneui_google_emoji.sh，
# 在模块被禁用（存在 disable 标记）时把简介恢复成原始内容，
# 避免卡片一直停留在“群友已加载”的旧状态。
# 只恢复 description 行，不影响模块的其它字段。

MODDIR=/data/adb/modules/oneui_google_emoji
PROP="$MODDIR/module.prop"
ORIG="$MODDIR/module.prop.orig"

[ -d "$MODDIR" ] && [ -f "$MODDIR/disable" ] && [ -f "$ORIG" ] || exit 0

desc=$(awk '/^description=/{sub(/^description=/,"");print;exit}' "$ORIG" 2>/dev/null)
[ -n "$desc" ] || exit 0

cur=$(awk '/^description=/{sub(/^description=/,"");print;exit}' "$PROP" 2>/dev/null)
[ "$cur" = "$desc" ] && exit 0

tmp="$PROP.tmp"
awk -v d="$desc" '
  /^description=/ { print "description=" d; found=1; next }
  { print }
  END { if (!found) print "description=" d }
' "$PROP" > "$tmp" 2>/dev/null || { rm -f "$tmp"; exit 0; }
chmod 0644 "$tmp" 2>/dev/null
mv -f "$tmp" "$PROP" 2>/dev/null
