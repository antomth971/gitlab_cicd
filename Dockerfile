FROM node:14 as build-stage
WORKDIR /app
COPY package*.json ./

RUN npm install
COPY . .

RUN npm run build
FROM nginx:alpine

COPY --from=build-stage /app/build /usr/share/nginx/html
COPY --from=build-stage /app/public/images /usr/share/nginx/html/images

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]