#!/bin/sh
# Helper script to coordinate packaging

usage() {
    echo "Usage: $0 <bundle|run|test|nuke>"
    exit 1
}

if [ $# -ne 1 ]; then
    usage
fi

# Install swipl-wasm
if [ ! -d node_modules ]; then
    npm install
fi

# Bundle web outputs into pkg/
bundle() {
    if [ ! -d pkg ]; then
        mkdir pkg
        cp LICENSE pkg/
        cp src/*.pl pkg/
        cp -r packs pkg/
        cp www/* pkg/
        cp node_modules/swipl-wasm/LICENSE.txt pkg/swipl-LICENSE 
        cp node_modules/swipl-wasm/dist/swipl/swipl-bundle.js pkg/
        echo "[build.sh] Outputs bundled in pkg/ ready for use:"
        ls -lh pkg
    else
        echo "Error: pkg directory already exists"
        exit 1
    fi
}

# Host local web server to test outputs
web() {
    echo "[build.sh] Hosting outputs locally on http://0.0.0.0:8080"
    npm run serve
}

# Use the cli version to test
cli() {
    echo "[build.sh] Running CLI version"
    swipl -g main src/cli.pl
}

# Remove bundled outputs
nuke() {
    if [ -d pkg ]; then
        echo "[build.sh] Removing pkg/"
        rm -rf pkg
    fi
}

case "$1" in
    bundle) bundle ;;
    run) web ;;
    test) cli ;;
    nuke) nuke ;;
    rerun) nuke; bundle; web ;;
    *) usage ;;
esac
