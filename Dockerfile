FROM mcr.microsoft.com/playwright:v1.64.1-noble

RUN npm install -g netlify-cli serve
RUN apt update && apt install jq -y