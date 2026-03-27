# Static Storybook output from `npm run storybook:build` (requires prior `npm run build && npm run dist`).
# Build: from this directory, with .www present:
#   export NODE_OPTIONS=--openssl-legacy-provider   # Node 17+ / OpenSSL 3
#   npm run build && npm run dist && npm run storybook:build
#   docker build -t slds-storybook:local .

FROM nginx:1.27-alpine

COPY docker/nginx-default.conf /etc/nginx/conf.d/default.conf
COPY .www /usr/share/nginx/html

EXPOSE 80
