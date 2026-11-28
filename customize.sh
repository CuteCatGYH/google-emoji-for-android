#!/system/bin/sh

ui_print "- 开始安装 Google Noto Color Emoji..."

# 本模块内置的 Noto Color Emoji 使用 COLRv1 彩色字体格式，
# Android 13 (API 33) 以下无法渲染，检测到低版本直接拒绝安装。
ui_print "- 正在检查系统版本..."
API_LEVEL="${API:-}"
[ -n "$API_LEVEL" ] || API_LEVEL="$(getprop ro.build.version.sdk 2>/dev/null)"
ANDROID_VER="$(getprop ro.build.version.release 2>/dev/null)"
case "$API_LEVEL" in
  ''|*[!0-9]*) API_LEVEL=0 ;;
esac

if [ "$API_LEVEL" -eq 0 ]; then
  ui_print "! 无法检测到当前系统的 Android API 版本"
  abort "! 安装已中止：无法识别系统版本"
fi

if [ "$API_LEVEL" -lt 33 ]; then
  ui_print "! 检测到当前系统：Android ${ANDROID_VER:-未知} (API $API_LEVEL)"
  ui_print "! 系统版本过低，本模块需要 Android 13 (API 33) 及以上系统"
  ui_print "! 内置 Noto Color Emoji 为 COLRv1 格式，Android 12 及以下无法渲染"
  abort "! 安装已中止：系统版本过低，需要 Android 13+"
fi

ui_print "- 系统版本检查通过：Android ${ANDROID_VER:-13+} (API $API_LEVEL)"

ui_print "- 正在校验模块内置字体文件..."
SRC_ORIG="$MODPATH/system/fonts/NotoColorEmoji.ttf"
SRC_TMP="$TMPDIR/NotoColorEmoji_source.ttf"

if [ ! -f "$SRC_ORIG" ]; then
  ui_print "! 模块压缩包内未找到源字体 NotoColorEmoji.ttf，压缩包可能已损坏"
  abort "! 安装已中止：缺少源字体文件"
fi

# 先将源字体移至临时目录，避免在不需要该文件名的设备上产生冗余文件
if ! mv -f "$SRC_ORIG" "$SRC_TMP"; then
  ui_print "! 无法将源字体移动至临时目录 $TMPDIR"
  abort "! 安装已中止：临时目录写入失败"
fi

EMOJI_NAMES="
SamsungColorEmoji.ttf
NotoColorEmoji.ttf
NotoColorEmojiLegacy.ttf
NotoColorEmojiFlags.ttf
HwColorEmoji.ttf
LGColorEmoji.ttf
AndroidEmoji-htc.ttf
ColorUniEmoji.ttf
DcmColorEmoji.ttf
CombinedColorEmoji.ttf
"

REPLACED_COUNT=0
REPLACED_TARGETS=""

# 1. 扫描并覆盖 /system/fonts
ui_print "- 正在扫描并匹配 /system/fonts..."
for name in $EMOJI_NAMES; do
  if [ -f "/system/fonts/$name" ] && [ ! -L "/system/fonts/$name" ]; then
    mkdir -p "$MODPATH/system/fonts"
    cp -f "$SRC_TMP" "$MODPATH/system/fonts/$name"
    ui_print "  · 已替换 /system/fonts/$name"
    REPLACED_COUNT=$((REPLACED_COUNT + 1))
    REPLACED_TARGETS="$REPLACED_TARGETS system/fonts/$name"
  fi
done

# 2. 扫描并覆盖 /product/fonts（兼容 Magisk / KernelSU / APatch）
if [ -d "/product/fonts" ]; then
  ui_print "- 正在扫描并匹配 /product/fonts..."
  for name in $EMOJI_NAMES; do
    if [ -f "/product/fonts/$name" ] && [ ! -L "/product/fonts/$name" ]; then
      mkdir -p "$MODPATH/system/product/fonts"
      cp -f "$SRC_TMP" "$MODPATH/system/product/fonts/$name"
      ui_print "  · 已替换 /product/fonts/$name"
      REPLACED_COUNT=$((REPLACED_COUNT + 1))
      REPLACED_TARGETS="$REPLACED_TARGETS system/product/fonts/$name"
    fi
  done
fi

if [ "$REPLACED_COUNT" -eq 0 ]; then
  rm -f "$SRC_TMP"
  ui_print "! 未在 /system/fonts 或 /product/fonts 中找到已知的 Emoji 字体"
  ui_print "! 为避免生成无效空模块，已终止安装"
  abort "! 安装已中止：未匹配到系统 Emoji 字体"
fi

# 记录字体指纹与替换目标：service.sh 开机后据此判断字体是否真的生效
ui_print "- 正在计算字体校验指纹（共匹配 $REPLACED_COUNT 个目标）..."
FONT_SIZE=$(stat -c '%s' "$SRC_TMP" 2>/dev/null || wc -c < "$SRC_TMP" | tr -d ' \t')
if command -v sha256sum >/dev/null 2>&1; then
  ALGO=sha256
  DIGEST=$(sha256sum "$SRC_TMP" | awk '{print $1}')
elif [ -x /system/bin/sha256sum ]; then
  ALGO=sha256
  DIGEST=$(/system/bin/sha256sum "$SRC_TMP" | awk '{print $1}')
elif command -v md5sum >/dev/null 2>&1; then
  ALGO=md5
  DIGEST=$(md5sum "$SRC_TMP" | awk '{print $1}')
else
  ALGO=size
  DIGEST=$FONT_SIZE
fi

{
  echo "algo=$ALGO"
  echo "digest=$DIGEST"
  echo "size=$FONT_SIZE"
  for t in $REPLACED_TARGETS; do
    echo "target=$t"
  done
} > "$MODPATH/state.conf"

rm -f "$SRC_TMP"

ui_print "- 正在配置动态简介与停用恢复脚本..."
# 备份原始简介，供运行时改写、停用时恢复
cp -f "$MODPATH/module.prop" "$MODPATH/module.prop.orig"

# 安装后先置为未生效状态，待重启后由 service.sh 校验并刷新动态简介
DESC_INIT='[🐖🐖🐖]未生效，请检查元模块/是否重启'
PROP_TMP="$MODPATH/module.prop.tmp"
if awk -v d="$DESC_INIT" '
  /^description=/ { print "description=" d; found=1; next }
  { print }
  END { if (!found) print "description=" d }
' "$MODPATH/module.prop" > "$PROP_TMP" 2>/dev/null; then
  mv -f "$PROP_TMP" "$MODPATH/module.prop"
else
  rm -f "$PROP_TMP"
fi

# 模块被禁用后自身脚本不会执行，用模块目录外的脚本还原简介
if [ -d /data/adb ]; then
  mkdir -p /data/adb/service.d
  cp -f "$MODPATH/restore-desc.sh" /data/adb/service.d/oneui_google_emoji.sh
  chmod 0755 /data/adb/service.d/oneui_google_emoji.sh
fi

ui_print "- 正在设置文件权限..."
set_perm_recursive "$MODPATH" 0 0 0755 0644
ui_print "- 安装完成！共替换 $REPLACED_COUNT 个字体文件，请重启设备以生效"
ui_print "- 提示：KernelSU / APatch 用户需配合元模块（如 meta-overlayfs / magic_mount）挂载才能生效，重启后可在模块简介查看状态"
