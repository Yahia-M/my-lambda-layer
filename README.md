```markdown
Flux "Tout avec Terraform"

- Le workflow CI exécute 2 phases Terraform :
  1) bootstrap/: terraform apply - crée le bucket backend (state), la table DynamoDB et le bucket de stockage des zips.
  2) lambda/: terraform init (avec backendConfig pointant vers le bucket créé), terraform plan/apply.

- Lors du apply pour lambda/, Terraform :
  - exécute des provisioners local-exec pour construire layer.zip et function.zip (pip install dans python/... et zip),
  - crée aws_s3_bucket_object pour uploader ces zips dans le bucket créé par le bootstrap,
  - crée aws_lambda_layer_version et aws_lambda_function qui pointent vers ces objets S3.

Prérequis pour le runner :
- python3 + pip (le workflow installe Python 3.11)
- zip, bash
- credentials AWS (secrets GitHub)
```