set -u
s=$PWD/backup.sh; t=$(mktemp -d); cd "$t" || exit 1
fail() { echo "failed: $1"; exit 1; }
mkdir -p "my files/deep er"; echo one > "my files/a b.txt"; echo two > "my files/deep er/c"
[ -x "$s" ] || fail "not executable"
"$s" "my files" "out dir" 2 || fail "first backup"
tar -tzf "out dir/backup-1.tar.gz" | grep -qx "my files/a b.txt" || fail "paths in the archive"
echo keep > "out dir/notes.txt"; echo keep > "out dir/backup-x.tar.gz"; echo keep > "out dir/backup-3.zip"
for i in 2 3 4; do "$s" "my files" "out dir" 2 || fail "backup $i"; done
[ "$(ls "out dir" | sort | tr '\n' ' ')" = "backup-3.tar.gz backup-3.zip backup-4.tar.gz backup-x.tar.gz notes.txt " ] || fail "what stays: $(ls "out dir")"
for i in 5 6 7 8 9 10 11; do "$s" "$t/my files" "out dir" 3 || fail "backup $i"; done
[ "$(ls "out dir" | grep -c 'backup-[0-9]*\.tar\.gz')" = 3 ] && [ -e "out dir/backup-11.tar.gz" ] && [ -e "out dir/backup-9.tar.gz" ] || fail "numbers of two digits: $(ls "out dir")"
before=$(ls "out dir")
for bad in "nothing|out dir|2" "my files|out dir|0" "my files|out dir|x" "my files|out dir|-1" "my files|out dir|"; do
  IFS='|' read -r a b c <<E
$bad
E
  "$s" "$a" "$b" "$c" > o 2> e; [ $? = 2 ] && [ -s e ] || fail "refusal of $bad"
done
"$s" "my files" > /dev/null 2> e; [ $? = 2 ] || fail "too few arguments"
[ "$before" = "$(ls "out dir")" ] || fail "a refusal changed something"
