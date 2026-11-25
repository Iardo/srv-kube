#!/bin/bash
set -e
set -o pipefail

fullpath=$(dirname "$0")

if [ ! -d $fullpath/../data/project ]; then
  echo "Creating: /data/project ..."
  mkdir -p $fullpath/../data/project
fi
