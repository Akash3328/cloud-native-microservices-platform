# Remote state is optional until you create the S3 bucket and DynamoDB table
# in infrastructure/backend.
#
# After those resources exist:
#   1. Copy backend.hcl.example to backend.hcl (do not commit backend.hcl).
#   2. Fill in your unique bucket name, region, and lock table.
#   3. Uncomment the block below.
#   4. Run: terraform init -backend-config=backend.hcl
#
# Do not replace this with a fabricated bucket or account ID.
#
# terraform {
#   backend "s3" {}
# }
