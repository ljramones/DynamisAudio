#!/usr/bin/env bash
set -euo pipefail
: "${MAVEN_REPOSITORY:?Expected an isolated Maven repository}"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"

install_bundle() {
    local slug=$1 tag=$2 directory=$3 sha=$4
    local archive="$directory-maven.zip"
    curl -fsSL --retry 3 -o "$archive" "https://github.com/$slug/releases/download/$tag/$archive"
    echo "$sha  $archive" | shasum -a 256 -c -
    unzip -q "$archive"
    cp -R "$directory/repository/." "$MAVEN_REPOSITORY/"
}

install_bundle ljramones/dynamis-parent v1.0.0 dynamis-parent-1.0.0 aa59dbece47f3cfc6355a8394d5295f3a96a9f95dde858fb4f503e001b824606
install_bundle ljramones/dynamis-parent v1.0.1 dynamis-parent-1.0.1 255cb2855ca4829ac965c10b99d61c046fd1b9b4b0f46ddaaade1c54ed761bff
install_bundle ljramones/DynamisCore maven-1.0.1 dynamis-core-1.0.1 763cba617671dcee53579637ff43522618444ff76edfdafe8f12738b13de4625
install_bundle ljramones/vectrix v4.1.0 vectrix-4.1.0 ec7321e0e8c98859a84167aec7307f6880d1246f1b096841cee627be6c47abc8
install_bundle ljramones/MeshForge v1.3.0 meshforge-1.3.0 74b535df7f3503427d4c56349f0954869d05a3dafc634c706d812e9ab15d1f06
install_bundle ljramones/DynamisCollision v1.1.2 dynamis-collision-1.1.2 e8a8ccf5c5d3d397e3485a160e6b05f46231d4c8553ebe658257a664980e7b4a
install_bundle ljramones/animis v1.0.1 animis-1.0.1 f591315bb94a20d4a2a6acd9685b596f5ccb6935efa91c01f723f464ae9d8bea
install_bundle ljramones/DynamisPhysics v0.3.1 dynamisphysics-0.3.1 7344574fa845b6ad5c4bbc6fc5c9d56f5820175dd04715c337a0fdc298198a53
