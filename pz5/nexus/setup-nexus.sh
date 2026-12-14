#!/bin/sh
# Настройка Nexus для ПЗ5 через REST API:
#  - меняет стартовый пароль admin;
#  - проверяет, что лицензионное соглашение (EULA) принято (принимает его сам человек в веб-интерфейсе);
#  - включает анонимный доступ на чтение (apt-клиенту не нужен логин);
#  - создаёт hosted APT-репозиторий syspulse (distribution stable, write policy Allow), подписанный GPG-ключом;
#  - создаёт роль с правами на этот репозиторий и пользователя deployer для CI.
# Скрипт можно запускать повторно: то, что уже сделано, пропускается.
# Переменные: NEXUS_URL, ADMIN_INIT, ADMIN_PASS, DEPLOY_PASS, OUT_DIR
set -eu
N="${NEXUS_URL:-http://nexus:8081}"
A="admin:${ADMIN_PASS}"
OUT="${OUT_DIR:-.}"

echo "== ждём Nexus"
i=0
until curl -sf "$N/service/rest/v1/status/writable" >/dev/null; do
  i=$((i+1)); [ $i -gt 90 ] && { echo "Nexus не отвечает"; exit 1; }; sleep 5
done

echo "== пароль admin"
if [ -n "${ADMIN_INIT:-}" ] && curl -sf -u "admin:${ADMIN_INIT}" "$N/service/rest/v1/status/check" >/dev/null 2>&1; then
  curl -sf -u "admin:${ADMIN_INIT}" -X PUT -H "Content-Type: text/plain" \
    --data "${ADMIN_PASS}" "$N/service/rest/v1/security/users/admin/change-password"
  echo "стартовый пароль admin заменён"
else
  echo "пароль admin уже заменён раньше"
fi

echo "== лицензионное соглашение Community Edition"
EULA=$(curl -sf -u "$A" "$N/service/rest/v1/system/eula" || echo '{"accepted":true}')
if echo "$EULA" | grep -q '"accepted" *: *false'; then
  echo "EULA_NOT_ACCEPTED"
  exit 3
fi
echo "принято"

echo "== анонимное чтение"
curl -sf -u "$A" -X PUT -H "Content-Type: application/json" "$N/service/rest/v1/security/anonymous" \
  -d '{"enabled":true,"userId":"anonymous","realmName":"NexusAuthorizingRealm"}' >/dev/null
echo "включено"

echo "== репозиторий syspulse (apt hosted)"
if curl -sf -u "$A" "$N/service/rest/v1/repositories/syspulse" >/dev/null; then
  echo "репозиторий уже есть"
else
  # GPG-ключ: Nexus подписывает им Release (получается InRelease), apt проверяет подпись
  export GNUPGHOME="$(mktemp -d)"
  gpg --batch --quiet --passphrase "" --quick-gen-key "syspulse repo <syspulse@example.com>" rsa2048 sign never
  gpg --batch --armor --export > "$OUT/syspulse-repo.asc"   # публичная часть - для apt (signed-by)
  KEY=$(gpg --batch --armor --export-secret-keys | awk '{printf "%s\\n", $0}')
  cat > /tmp/repo.json <<EOF
{"name":"syspulse","online":true,
 "storage":{"blobStoreName":"default","strictContentTypeValidation":true,"writePolicy":"allow"},
 "apt":{"distribution":"stable"},
 "aptSigning":{"keypair":"${KEY}","passphrase":""}}
EOF
  curl -sf -u "$A" -X POST -H "Content-Type: application/json" -d @/tmp/repo.json \
    "$N/service/rest/v1/repositories/apt/hosted"
  echo "репозиторий создан, публичный ключ сохранён в syspulse-repo.asc"
fi

echo "== роль и пользователь deployer"
curl -s -o /dev/null -u "$A" -X POST -H "Content-Type: application/json" "$N/service/rest/v1/security/roles" \
  -d '{"id":"syspulse-deployer","name":"syspulse-deployer","description":"deploy to apt repo syspulse","privileges":["nx-repository-view-apt-syspulse-*"],"roles":[]}'
if curl -sf -u "$A" "$N/service/rest/v1/security/users?userId=deployer" | grep -q '"deployer"'; then
  curl -sf -u "$A" -X PUT -H "Content-Type: text/plain" --data "${DEPLOY_PASS}" \
    "$N/service/rest/v1/security/users/deployer/change-password"
  echo "пользователь deployer уже был, пароль обновлён"
else
  curl -sf -u "$A" -X POST -H "Content-Type: application/json" "$N/service/rest/v1/security/users" \
    -d "{\"userId\":\"deployer\",\"firstName\":\"CI\",\"lastName\":\"Deployer\",\"emailAddress\":\"deployer@example.com\",\"password\":\"${DEPLOY_PASS}\",\"status\":\"active\",\"roles\":[\"syspulse-deployer\"]}" >/dev/null
  echo "пользователь deployer создан"
fi
echo "== готово"
