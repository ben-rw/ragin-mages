FROM --platform=linux/amd64 debian:stable-slim

COPY ragin-mages-server /bin/ragin-mages-server

CMD ["/bin/ragin-mages-server"]
