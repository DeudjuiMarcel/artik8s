
#!/bin/bash


echo "-------------------build des images de artik8s avec le tag $TAG---------------------"

docker build -t "deudjuimarcel/artik8s-backend-read:$TAG" apps/backend-read/
docker build -t "deudjuimarcel/artik8s-backend-write:$TAG" apps/backend-write/
docker build -t "deudjuimarcel/artik8s-frontend:$TAG" apps/frontend/


echo "-------------------push des images de artik8s---------------------------------------"
docker push "deudjuimarcel/artik8s-backend-read:$TAG"
docker push  "deudjuimarcel/artik8s-backend-write:$TAG"
docker push "deudjuimarcel/artik8s-frontend:$TAG"

echo " Build and push termined"
