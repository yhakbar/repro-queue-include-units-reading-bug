locals {
    read = read_terragrunt_config(find_in_parent_folders("sources/source.hcl"))
}
