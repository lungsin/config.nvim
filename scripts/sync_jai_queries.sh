#!/bin/bash

# This script is used to sync the jai queries with the jai tree-sitter parser repository.
# https://github.com/NickTsaizer/jai-slop-sitter

git clone -n --depth 1 --filter=tree:0 https://github.com/NickTsaizer/jai-slop-sitter.git
cd jai-slop-sitter
git sparse-checkout set --no-cone queries
git checkout
cd ..

cp -r jai-slop-sitter/queries/* queries/jai/
rm -rf jai-slop-sitter

