#!/bin/bash
# renovate: datasource=docker depName=ghcr.io/falcondev-oss/actions-runner
export ARC_VERSION=2.339.0
# Publish a distinct tag without moving the existing 2.339.0 release tags.
export VERSION=${ARC_VERSION%%-*}-rclone.1
