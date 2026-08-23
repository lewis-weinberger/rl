#!/bin/sh
# Helper script to coordinate packaging

usage() {
    echo "Usage: $0 <bundle|run|test|nuke>"
    exit 1
}

if [ $# -ne 1 ]; then
    usage
fi

if [ ! -d node_modules ]; then
    npm install
fi

case "$1" in
    bundle)
        # Install swipl-wasm and bundle outputs into pkg/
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
        ;;
    run)
        # Host local web server to test outputs 
        echo "[build.sh] Hosting outputs locally on http://0.0.0.0:8080"
        npm run serve
        ;;
    test)
        # Use the cli version to test
        echo "[build.sh] Running CLI version"
        swipl -g main src/cli.pl
        ;;
    nuke)
        # Remove bundled outputs
        if [ -d pkg ]; then
            echo "[build.sh] Removing pkg/"
            rm -rf pkg
        fi
        ;;
    *)
        usage
        ;;
esac
