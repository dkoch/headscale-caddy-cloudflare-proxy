#!/usr/bin/env bash
# Build the multi-arch image and push it to Docker Hub.
#
# Usage: ./release-to-dockerhub.sh [--test] [IMAGE_TAG]
#   IMAGE_TAG  Docker Hub tag to push. Default: TAILSCALE_VERSION from the Dockerfile.
#   --test     Push only IMAGE_TAG: no :latest, no git commit, tag or push.
#
# Without --test, :latest is pushed as well and the working tree is committed,
# tagged as dockerhub-IMAGE_TAG and pushed. Normally called by ../test-and-release.sh.
set -euo pipefail
cd "$(dirname "$0")"

# docker hub username
USERNAME=dieterkoch
# image name
IMAGE=headscale-caddy-cloudflare-proxy
# platforms
# PLATFORM=linux/arm64,linux/amd64,linux/arm/v7
PLATFORM=linux/amd64
# bump version
version=`awk -F "=" '/TAILSCALE_VERSION=/{print $NF}' Dockerfile`
echo "Building version: $version"
# run build
docker buildx build --platform $PLATFORM -t $USERNAME/$IMAGE:latest -t $USERNAME/$IMAGE:$version --push .
