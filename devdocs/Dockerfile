FROM ruby:4.0.10-alpine

# DevDocs repository reference (branch, tag, or commit SHA)
ARG DEVDOCS_REF=main

ENV LANG=C.UTF-8
ENV ENABLE_SERVICE_WORKER=true
ENV RACK_ENV=production

WORKDIR /devdocs

RUN apk --update add nodejs build-base libstdc++ libarchive-tools git zlib-dev libcurl libwebp-tools && \
    git clone https://github.com/freeCodeCamp/devdocs.git . && \
    git checkout ${DEVDOCS_REF} && \
    gem install bundler && \
    bundle config set path.system true && \
    bundle config set without 'test' && \
    bundle install && \
    sed -i "s|set :default_docs, %w(css dom html http javascript)|set :default_docs, %w(c cpp kotlin~1.9 openjdk~21 python~3.9)|" lib/app.rb && \
    sed -i "s|set :docs_origin, '//documents.devdocs.io'|set :docs_origin, '//devdocs.io'|" lib/app.rb && \
    sed -i "s/bsdtar', '-xf'/bsdtar', '--no-xattrs', '-xf'/" lib/docs/core/archive.rb && \
    thor docs:download c cpp kotlin~1.9 openjdk~21 python~3.9 && \
    test -f public/docs/c/index.json && \
    test -f public/docs/cpp/index.json && \
    test -f public/docs/kotlin~1.9/index.json && \
    test -f public/docs/openjdk~21/index.json && \
    test -f public/docs/python~3.9/index.json && \
    thor assets:compile && \
    apk del libarchive-tools build-base git zlib-dev && \
    rm -rf /var/cache/apk/* /tmp ~/.gem /root/.bundle/cache \
    /usr/local/bundle/cache /usr/lib/node_modules

EXPOSE 9292
CMD ["rackup", "-o", "0.0.0.0"]
