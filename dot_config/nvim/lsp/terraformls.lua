--- https://github.com/hashicorp/terraform-ls
return {
  cmd = { "terraform-ls", "serve" },
  filetypes = { "terraform", "tf" },
  root_markers = { ".terraform", ".terraform.lock.hcl", ".git" },
}
