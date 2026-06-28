terraform {
  required_providers {
    routeros = {
      source = "terraform-routeros/routeros"
    }
    netbox = {
      source  = "e-breuninger/netbox"
      version = ">=4.2.0"
    }
    xenorchestra = {
      source = "vatesfr/xenorchestra"
    }
  }
}
