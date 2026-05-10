#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <dockerhub-username> [tag]"
  exit 1
fi

DOCKERHUB_USER="$1"
TAG="${2:-latest}"

echo "Building and pushing images with tag: ${TAG}"

docker build -t "${DOCKERHUB_USER}/urlshortener-go:${TAG}" ./go-service
docker push "${DOCKERHUB_USER}/urlshortener-go:${TAG}"

docker build -t "${DOCKERHUB_USER}/urlshortener-python:${TAG}" ./python-service
docker push "${DOCKERHUB_USER}/urlshortener-python:${TAG}"

docker build -t "${DOCKERHUB_USER}/urlshortener-node:${TAG}" ./node-service
docker push "${DOCKERHUB_USER}/urlshortener-node:${TAG}"

echo "Done pushing images."
