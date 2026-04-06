terraform {
  required_version = ">= 1.0"
  
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  # Це налаштування для збереження стану в хмарі (state)
  backend "gcs" {
    bucket  = "domets-tfstate-bucket" 
    prefix  = "terraform/state"
  }
}

provider "google" {
  project = "utility-time-490314-r9"
  region  = "europe-central2"
}