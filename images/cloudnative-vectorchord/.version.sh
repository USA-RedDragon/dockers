#!/bin/bash
# CNPG expects the PostgreSQL major version to be identifiable from the tag.
VERSION=$(sed -nE 's|^FROM ghcr\.io/tensorchord/cloudnative-vectorchord:([^@]+)@.*$|\1|p' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
[[ $VERSION =~ ^[0-9]+\.[0-9]+-[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
export VERSION
