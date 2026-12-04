# Azure deployments: manual steps

How the Onsite Live web and API, and the Ontrak Customer API, were deployed by hand to AKS, and how scripts are run against the production database. Merged from `Azure/Onsitelive UAT Deployment` (May 2026), `Azure/Onsitelive PROD Deployment` (Oct 2026) and `Azure/Kubernetes-CUstomerAPI` (May 2026).

Today UAT and production releases normally go through `Azure/k8s/deploy.ps1` in the Onsite Live repo (the `uat-deploy` skill), with database scripts applied before the images. The manual steps below are the fallback and explain what that script does.

## Container registry

All images go to `acronsite.azurecr.io`. Sign in with your Azure account rather than the registry admin password:

```powershell
az acr login --name acronsite
```

The registry admin password used in the old notes is not kept here; get it from the Azure portal (Container registry > Access keys) if ever needed.

## Onsite Live web and API (UAT)

1. Set `environment.production.ts` for the target (UAT or Prod), then `npm run build:prod`.
2. Build and push the images from the repo root. Tag with the date and environment:

```powershell
# API
docker build -t acronsite.azurecr.io/onsitelive-api:20260511-uat -f OnsiteLiveV2/OnsiteLiveV2.Web.Api/Dockerfile ./OnsiteLiveV2
docker push acronsite.azurecr.io/onsitelive-api:20260511-uat

# Web
docker build -t acronsite.azurecr.io/onsitelive-web:20260511-uat -f Web/fuse-angular/Dockerfile ./Web/fuse-angular
docker push acronsite.azurecr.io/onsitelive-web:20260511-uat
```

The earliest notes used floating tags (`onsitelive-api:uat`, `onsitelive-web:uat`); dated tags replaced them so a pod restart cannot silently pick up a different build.

3. Apply the deployments (from the k8s folder):

```powershell
kubectl apply -f ./web-deployment.yaml
kubectl apply -f ./api-deployment.yaml
```

## Onsite Live production (on-prem IIS)

Production web is on-prem IIS, not AKS.

- Set `environment.production.ts` for Prod and run `npm run build:prod`.
- When copying the build to the server, do not change `.well-known` or `web.config`.

### Running SQL scripts against the production database

Prompt for the `azontraksvc` password into an environment variable, use it, then remove it. Never paste the password into the command itself.

```powershell
$env:SQLCMDPASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR((Read-Host 'azontraksvc password' -AsSecureString)))

sqlcmd -S sql08mi.5cffef9f4244.database.windows.net -d onsitelive-db-prod -U azontraksvc -I -b -f 65001 -i "<path>\script.sql"
# for tabular checks add: -W -s "|"

Remove-Item Env:SQLCMDPASSWORD
```

`-I` turns on QUOTED_IDENTIFIER (needed for filtered indexes), `-b` stops on error, `-f 65001` reads the file as UTF-8. ESG scripts live in `OnsiteLiveV2/db-scripts/esg/`.

## Ontrak Customer API (AKS)

```powershell
docker build -t acronsite.azurecr.io/customerapi:20260507 .
docker push acronsite.azurecr.io/customerapi:20260507

kubectl apply -f ./namespace.yaml
kubectl apply -f ./configmap.yaml
kubectl apply -f ./secret.yaml
kubectl apply -f ./ssl.yaml
kubectl apply -f ./deployment.yaml
kubectl apply -f ./service.yaml
kubectl apply -f ./ingress.yaml
kubectl apply -f ./hpa.yaml
kubectl apply -f ./kustomization.yaml
```

For a new image only, re-apply `deployment.yaml`. The Nov 2026 APIM security review of this API is in [../projects/ontrak-customer-api-apim-review.md](../projects/ontrak-customer-api-apim-review.md).
