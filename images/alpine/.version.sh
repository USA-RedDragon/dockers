#!/bin/bash
# renovate: datasource=docker depName=alpine
export ALPINE_VERSION=3.25.0
export VERSION=${ALPINE_VERSION%%-*}