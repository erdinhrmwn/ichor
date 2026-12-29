bun test || exit 1
! grep -rnwE "getUser" src test README.md | grep -v "api\.getUser" || exit 1
grep -q loadUser README.md && grep -q loadUser test/user.test.ts || exit 1
grep -q '"getUser"' api.json && grep -c '`getUser`' CHANGELOG.md | grep -qx 2
