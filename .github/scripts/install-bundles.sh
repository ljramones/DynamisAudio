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
    sh "$directory/install.sh" "-Dmaven.repo.local=$MAVEN_REPOSITORY"
}

install_bundle ljramones/dynamis-parent v1.0.0 dynamis-parent-1.0.0 aa59dbece47f3cfc6355a8394d5295f3a96a9f95dde858fb4f503e001b824606
install_bundle ljramones/dynamis-parent v1.0.1 dynamis-parent-1.0.1 255cb2855ca4829ac965c10b99d61c046fd1b9b4b0f46ddaaade1c54ed761bff
install_bundle ljramones/DynamisCore maven-1.0.0 dynamis-core-1.0.0 427f3e8d4a4adb637089de4dfa851701ba54cd9265f84851ed55fa51e5674702
install_bundle ljramones/vectrix v4.1.0 vectrix-4.1.0 ec7321e0e8c98859a84167aec7307f6880d1246f1b096841cee627be6c47abc8
install_bundle ljramones/MeshForge v1.3.0 meshforge-1.3.0 74b535df7f3503427d4c56349f0954869d05a3dafc634c706d812e9ab15d1f06
install_bundle ljramones/DynamisCollision v1.1.2 dynamis-collision-1.1.2 e8a8ccf5c5d3d397e3485a160e6b05f46231d4c8553ebe658257a664980e7b4a
install_bundle ljramones/animis v1.0.1 animis-1.0.1 f591315bb94a20d4a2a6acd9685b596f5ccb6935efa91c01f723f464ae9d8bea
install_bundle ljramones/DynamisPhysics v0.3.1 dynamisphysics-0.3.1 7344574fa845b6ad5c4bbc6fc5c9d56f5820175dd04715c337a0fdc298198a53
install_bundle ljramones/DynamisECS v1.0.0 dynamis-ecs-1.0.0 41b40db706bf3873cc773b7291feaac3070b12af7b8157c11cea3ba26904054e
install_bundle ljramones/DynamisContent v1.0.0 dynamis-content-1.0.0 fb922855324ecf9821706ef56d71ebca01b25f2b94bb6793911279ec4653e397
install_bundle ljramones/DynamisSceneGraph v1.0.0 dynamis-scenegraph-1.0.0 642f4b279fbfc92c9e6b26e832b62b095fa47212e4b2b1ab2bc6717e4166f0c5
install_bundle ljramones/DynamisSession v1.0.0 dynamis-session-1.0.0 ffe715b554c029c2748a5609dccec50c911bf14e88757df578d66200b3904fd4
install_bundle ljramones/DynamisWorldEngine v1.0.0 dynamis-worldengine-1.0.0 99307162be1556f6e2836b143d8355d2b34979d0da150fa3234f40b5ac3cd33d
