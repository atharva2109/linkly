terraform {
  backend "s3" {
    bucket       = "linkly-tfstate-atharva2109"
    key          = "bootstrap/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}