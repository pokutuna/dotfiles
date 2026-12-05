#!/bin/sh
#
# ~/.pi/agent 配下の symlink を配置する。
# 親 setup.sh から呼ばれるほか、単体でも実行できる。
#   sh pi/setup.sh [HOME_PATH] [DOTFILES_PATH]
# 引数省略時は HOME_PATH=$HOME、DOTFILES_PATH=スクリプト位置から導出する。

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

HOME_PATH=${1:-$HOME}
DOTFILES_PATH=${2:-$(dirname -- "${SCRIPT_DIR}")}
PI_SRC=${DOTFILES_PATH}/pi

mkdir -p "${HOME_PATH}/.pi/agent"
mkdir -p "${HOME_PATH}/.old_dotfiles"

# 既存のファイルを ~/.old_dotfiles に退避してから symlink を張る。
#   link <src> <dst> <退避名>
link() {
    if [ -e "$2" ] || [ -h "$2" ]; then
        bak="${HOME_PATH}/.old_dotfiles/$3"
        n=1
        while [ -e "${bak}" ] || [ -h "${bak}" ]; do
            bak="${HOME_PATH}/.old_dotfiles/$3.${n}"
            n=$((n + 1))
        done
        mv "$2" "${bak}"
    fi
    ln -s "$1" "$2"
}

## .pi/agent 直下の管理対象を個別 symlink ##
## auth.json にはシークレットを書かず、google-vertex の project/location だけを置く。
## sessions / tmp などの実行時状態は dotfiles に置かない。
for file in $(ls "${PI_SRC}")
do
    [ "${file}" = "setup.sh" ] && continue
    [ "${file}" = "extensions" ] && continue
    echo "pi/${file}"
    link "${PI_SRC}/${file}" "${HOME_PATH}/.pi/agent/${file}" "pi.${file}"
done

## extensions はディレクトリごとではなくファイル単位で symlink ##
## ~/.pi/agent/extensions には herdr などが置く拡張もあるため。
mkdir -p "${HOME_PATH}/.pi/agent/extensions"
for file in $(ls "${PI_SRC}/extensions")
do
    echo "pi/extensions/${file}"
    link "${PI_SRC}/extensions/${file}" "${HOME_PATH}/.pi/agent/extensions/${file}" "pi.extensions.${file}"
done
