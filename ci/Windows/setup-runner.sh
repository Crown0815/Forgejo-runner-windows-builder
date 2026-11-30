#!/usr/bin/env bash
set -euo pipefail
echo "DOCKER_HOST=npipe:////./pipe/podman-machine-default" >> "$GITHUB_ENV"
echo "TEMP=${RUNNER_TEMP}" >> "$GITHUB_ENV"  # Shorter temp path reduces the chance of exceeding Windows MAX_PATH
echo "TMP=${RUNNER_TEMP}" >> "$GITHUB_ENV"
export DOCKER_HOST=npipe:////./pipe/podman-machine-default

docker run -d --name forgejo \
  -p 3000:3000 \
  -e USER_UID=1000 \
  -e USER_GID=1000 \
  -e FORGEJO__security__INSTALL_LOCK=true \
  -e FORGEJO__server__DOMAIN=localhost \
  -e FORGEJO__server__ROOT_URL="${FORGEJO_ROOT_URL}" \
  codeberg.org/forgejo/forgejo:11.0-rootless

curl --silent --show-error --fail --retry 30 --retry-all-errors --retry-delay 5 --output /dev/null "${FORGEJO_ROOT_URL}"  # empty replies happen while Forgejo is still starting

docker exec forgejo forgejo admin user create --admin --username admin_user --password admin_password --email root@example.com
docker exec forgejo forgejo forgejo-cli actions register --labels docker --name therunner --secret "${FORGEJO_RUNNER_SECRET}"

cat > temporaryConfig.yml <<'EOF'
log:
  level: debug
runner:
  labels:
    - windows:host
    - docker:docker://node:20
EOF

go run main.go create-runner-file --config temporaryConfig.yml --instance "${FORGEJO_ROOT_URL}" --secret "${FORGEJO_RUNNER_SECRET}" --name "windows-test-runner"
