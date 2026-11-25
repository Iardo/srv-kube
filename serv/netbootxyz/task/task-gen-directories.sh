#!/bin/bash
set -e
set -o pipefail

fullpath=$(dirname "$0")

if [ ! -d $fullpath/../conf ]; then
  echo "Creating: /conf ..."
  mkdir -p $fullpath/../conf
fi

if [ ! -d $fullpath/../data/assets ]; then
  echo "Creating: /data/assets ..."
  mkdir -p $fullpath/../data/assets
fi
