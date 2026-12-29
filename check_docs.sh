#!/usr/bin/env bash
# DOC1.md〜DOC5.md の整備状況を検査する。
# 不足があれば列挙して終了コード1、なければ終了コード0を返す。
cd "$(dirname "$0")" || exit 1

errors=0
ng() {
  echo "NG: $1"
  errors=$((errors + 1))
}

# README.md の「## ドキュメント一覧」の節だけを取り出す
list=$(awk '/^## /{in_list = ($0 == "## ドキュメント一覧")} in_list' README.md)

for i in 1 2 3 4 5; do
  doc="DOC$i.md"
  if [ -f "$doc" ]; then
    for heading in "## 概要" "## まとめ"; do
      grep -qxF -- "$heading" "$doc" || ng "$doc に見出し「$heading」がない"
    done
  else
    ng "$doc が存在しない"
  fi
  grep -qF -- "]($doc)" <<<"$list" || ng "README.md の一覧に $doc へのリンクがない"
done

if [ "$errors" -gt 0 ]; then
  echo "不合格: 不足 $errors 件"
  exit 1
fi
echo "合格: すべてのドキュメントが揃っています"
