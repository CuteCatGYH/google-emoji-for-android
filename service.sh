#!/system/bin/sh
#
# 开机后校验 Noto Color Emoji 是否真正挂载生效，并据此刷新模块简介。
# 判定方式：把 /system/fonts（或 /product/fonts）里当前生效的文件与安装时
# 记录在 state.conf 里的字体指纹比对，一致才算生效。

MODDIR=${0%/*}
PROP="$MODDIR/module.prop"
ORIG="$MODDIR/module.prop.orig"
STATE="$MODDIR/state.conf"

DESC_OK='[🐖🐖🐖🐖🐖]群友已加载'
DESC_FAIL='[🐖🐖🐖]未生效，请检查元模块/是否重启'

[ -f "$PROP" ] || exit 0
[ -f "$ORIG" ] || cp -f "$PROP" "$ORIG" 2>/dev/null

size_of() {
  s=$(stat -c '%s' "$1" 2>/dev/null)
  if [ -n "$s" ]; then
    printf '%s' "$s"
  else
    wc -c < "$1" 2>/dev/null | tr -d ' \t'
  fi
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" 2>/dev/null | awk '{print $1}'
  elif [ -x /system/bin/sha256sum ]; then
    /system/bin/sha256sum "$1" 2>/dev/null | awk '{print $1}'
  fi
}

md5_of() {
  if command -v md5sum >/dev/null 2>&1; then
    md5sum "$1" 2>/dev/null | awk '{print $1}'
  elif [ -x /system/bin/md5sum ]; then
    /system/bin/md5sum "$1" 2>/dev/null | awk '{print $1}'
  fi
}

# 模块内的相对路径 -> 系统里实际生效的路径
system_path_of() {
  case "$1" in
    system/fonts/*)
      printf '/system/fonts/%s' "${1#system/fonts/}"
      ;;
    system/product/fonts/*)
      name="${1#system/product/fonts/}"
      if [ -f "/product/fonts/$name" ]; then
        printf '/product/fonts/%s' "$name"
      else
        printf '/system/product/fonts/%s' "$name"
      fi
      ;;
    *)
      printf ''
      ;;
  esac
}

# 只替换 description 行，其它字段（含用户改动）保持不变
set_description() {
  desc="$1"
  cur=$(awk '/^description=/{sub(/^description=/,"");print;exit}' "$PROP" 2>/dev/null)
  [ "$cur" = "$desc" ] && return 0
  tmp="$PROP.tmp"
  awk -v d="$desc" '
    /^description=/ { print "description=" d; found=1; next }
    { print }
    END { if (!found) print "description=" d }
  ' "$PROP" > "$tmp" 2>/dev/null || { rm -f "$tmp"; return 0; }
  chmod 0644 "$tmp" 2>/dev/null
  mv -f "$tmp" "$PROP" 2>/dev/null
}

ALGO=""
DIGEST=""
SIZE=""
LIST=""
if [ -f "$STATE" ]; then
  while IFS= read -r line; do
    case "$line" in
      algo=*)   ALGO=${line#algo=} ;;
      digest=*) DIGEST=${line#digest=} ;;
      size=*)   SIZE=${line#size=} ;;
      target=*) LIST="$LIST ${line#target=}" ;;
    esac
  done < "$STATE"
fi

ok=1
if [ -z "$ALGO" ] || [ -z "$DIGEST" ] || [ -z "$LIST" ]; then
  ok=0
fi

if [ "$ok" -eq 1 ]; then
  for rel in $LIST; do
    sys=$(system_path_of "$rel")
    if [ -z "$sys" ] || [ ! -f "$sys" ]; then
      ok=0
      break
    fi
    if [ -n "$SIZE" ] && [ "$(size_of "$sys")" != "$SIZE" ]; then
      ok=0
      break
    fi
    case "$ALGO" in
      sha256)
        h=$(sha256_of "$sys")
        if [ -z "$h" ] || [ "$h" != "$DIGEST" ]; then
          ok=0
          break
        fi
        ;;
      md5)
        h=$(md5_of "$sys")
        if [ -z "$h" ] || [ "$h" != "$DIGEST" ]; then
          ok=0
          break
        fi
        ;;
      size)
        ;;
      *)
        ok=0
        break
        ;;
    esac
  done
fi

if [ "$ok" -eq 1 ]; then
  set_description "$DESC_OK"
else
  set_description "$DESC_FAIL"
fi

exit 0
