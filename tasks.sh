hot-recompile() {
    watchexec -e go,js,css,html -r -- '
        env GOOS=js GOARCH=wasm go build -o frontend/static/ragin-mages.wasm ./cmd/game &&
        go build -o ragin-mages-server ./cmd/server/ &&
        ./ragin-mages-server
    '
}

publish-image() {
    docker build --platform=linux/amd64 -t benrw/ragin-mages-server:latest -t benrw/ragin-mages-server:0.1.3 . &&
    docker push benrw/ragin-mages-server --all-tags
}
