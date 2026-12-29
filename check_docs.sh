#!/usr/bin/env bash
# すべての DOC*.md の整備状況を検査する。
# 不足があれば列挙して終了コード1、なければ終了コード0を返す。
cd "$(dirname "$0")" || exit 1
shopt -s nullglob

errors=0
ng() {
  echo "NG: $1"
  errors=$((errors + 1))
}

# README.md の「## ドキュメント一覧」の節だけを取り出す
list=$(awk '/^## /{in_list = ($0 == "## ドキュメント一覧")} in_list' README.md)

docs=(DOC*.md)
[ "${#docs[@]}" -gt 0 ] || ng "DOC*.md が1つも存在しない"

for doc in "${docs[@]}"; do
  for heading in "## 概要" "## まとめ"; do
    grep -qxF -- "$heading" "$doc" || ng "$doc に見出し「$heading」がない"
  done
  grep -qF -- "]($doc)" <<<"$list" || ng "README.md の一覧に $doc へのリンクがない"
done

# 一覧に載っているのに、ファイルが存在しないものを探す
while read -r doc; do
  [ -f "$doc" ] || ng "README.md の一覧にある $doc が存在しない"
done < <(grep -oE '\]\(DOC[^)]*\.md\)' <<<"$list" | sed 's/^](//; s/)$//' | sort -u)

if [ "$errors" -gt 0 ]; then
  echo "不合格: 不足 $errors 件"
  exit 1
fi
echo "合格: ${#docs[@]} 件のドキュメントがすべて揃っています"
