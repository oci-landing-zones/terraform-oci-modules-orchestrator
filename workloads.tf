# Copyright (c) 2024 Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

module "oci_lz_compute" {
  depends_on = [module.oci_lz_zpr] # instances_configuration may have ZPR attributes that must exist up front.
  count      = var.instances_configuration != null ? 1 : 0
  source     = "git::https://github.com/oci-landing-zones/terraform-oci-modules-workloads.git//cis-compute-storage?ref=v0.2.9"
  providers = {
    oci                                  = oci
    oci.block_volumes_replication_region = oci
  }
  tenancy_ocid            = var.tenancy_ocid
  instances_configuration = var.instances_configuration
  storage_configuration   = var.storage_configuration
  compartments_dependency = local.compartments_dependency
  network_dependency      = local.network_foundation_dependency
  kms_dependency          = local.kms_dependency
  #  instances_dependency    = TBD
  #  file_system_dependency  = TBD
}

module "oci_lz_oke" {
  depends_on              = [module.oci_lz_zpr] # clusters_configuration may have ZPR attributes that must exist up front.
  count                   = var.oke_clusters_configuration != null || var.oke_workers_configuration != null ? 1 : 0
  source                  = "git::https://github.com/oci-landing-zones/terraform-oci-modules-workloads.git//cis-oke?ref=v0.2.9"
  clusters_configuration  = var.oke_clusters_configuration
  workers_configuration   = var.oke_workers_configuration
  compartments_dependency = local.compartments_dependency
  network_dependency      = local.network_dependency
  kms_dependency          = local.kms_dependency
}

module "oci_lz_oke_v2" {
  for_each                = { for k in(var.oke_configuration == null ? [] : keys(var.oke_configuration)) : k => var.oke_configuration[k] }
  source                  = "git::https://github.com/oci-landing-zones/terraform-oci-modules-workloads.git//cis-oke?ref=v0.3.0"
  providers               = { oci = oci }
  tenancy_id              = var.tenancy_ocid
  cluster_configuration   = each.value.cluster_configuration
  workers_configuration   = try(each.value.workers_configuration, null)
  compartments_dependency = local.compartments_dependency
  network_dependency      = local.network_foundation_dependency
  kms_dependency          = local.kms_dependency
}

module "oci_lz_ocvs" {
  depends_on              = [module.oci_lz_zpr] # ocvs_configuration may have ZPR attributes that must exist up front.
  count                   = var.ocvs_configuration != null ? 1 : 0
  source                  = "git::https://github.com/oci-landing-zones/terraform-oci-workloads-ocvs.git//ocvs/modules/ocvs?ref=v1.1.0"
  tenancy_ocid            = var.tenancy_ocid
  ocvs_configuration      = var.ocvs_configuration
  compartments_dependency = local.compartments_dependency
  network_dependency      = local.ocvs_network_dependency
}

module "oci_lz_autonomous_recovery_service" {
  count  = var.autonomous_recovery_service_configuration != null ? 1 : 0
  source = "git::https://github.com/oci-landing-zones/terraform-oci-modules-exadata.git//autonomous-recovery-service?ref=release-1.2.0"
  providers = {
    oci      = oci
    oci.home = oci.home
  }

  autonomous_recovery_service_configuration = var.autonomous_recovery_service_configuration
  compartments_dependency                   = local.compartments_dependency
  network_dependency                        = local.network_foundation_dependency
}

module "oci_lz_cloud_exadata_database" {
  depends_on = [module.oci_lz_zpr] # cloud_exadata_database_configuration may have ZPR attributes that must exist up front.
  count      = var.cloud_exadata_database_configuration != null ? 1 : 0
  source     = "git::https://github.com/oci-landing-zones/terraform-oci-modules-oracle-database.git//exadata-database?ref=exascale-v1"

  cloud_exadata_infrastructures_configuration = try(var.cloud_exadata_database_configuration.cloud_exadata_infrastructures_configuration, null)
  cloud_vm_clusters_configuration             = try(var.cloud_exadata_database_configuration.cloud_vm_clusters_configuration, null)
  exascale_db_storage_vaults_configuration    = try(var.cloud_exadata_database_configuration.exascale_db_storage_vaults_configuration, null)
  cloud_db_homes_configuration                = try(var.cloud_exadata_database_configuration.cloud_db_homes_configuration, null)
  databases_configuration                     = try(var.cloud_exadata_database_configuration.databases_configuration, null)
  pluggable_databases_configuration           = try(var.cloud_exadata_database_configuration.pluggable_databases_configuration, null)
  default_compartment_id                      = try(var.cloud_exadata_database_configuration.default_compartment_id, null)
  default_defined_tags                        = try(var.cloud_exadata_database_configuration.default_defined_tags, {})
  default_freeform_tags                       = try(var.cloud_exadata_database_configuration.default_freeform_tags, {})
  compartments_dependency                     = local.compartments_dependency
  subscription_dependency                     = local.subscription_dependency
  network_dependency                          = local.network_dependency
  kms_dependency                              = local.kms_dependency
  exadata_database_dependency                 = local.exadata_database_dependency
  recovery_service_dependency                 = local.recovery_service_dependency
}

module "oci_lz_exadb_xs" {
  depends_on = [module.oci_lz_zpr]
  count      = var.exadb_xs_configuration != null ? 1 : 0
  source     = "git::https://github.com/oci-landing-zones/terraform-oci-modules-oracle-database.git//exadb-xs?ref=exascale-v1"

  exadb_xs_configuration            = var.exadb_xs_configuration
  cloud_db_homes_configuration      = try(var.exadb_xs_configuration.cloud_db_homes_configuration, null)
  databases_configuration           = try(var.exadb_xs_configuration.databases_configuration, null)
  pluggable_databases_configuration = try(var.exadb_xs_configuration.pluggable_databases_configuration, null)

  compartments_dependency     = local.compartments_dependency
  subscription_dependency     = local.subscription_dependency
  network_dependency          = local.network_foundation_dependency
  exadb_xs_dependency         = local.exadb_xs_dependency
  kms_dependency              = local.kms_dependency
  recovery_service_dependency = local.recovery_service_dependency
}

module "oci_lz_autonomous_databases" {
  depends_on = [module.oci_lz_zpr] # autonomous_databases_configuration may have ZPR attributes that must exist up front.
  count      = var.autonomous_databases_configuration != null ? 1 : 0
  source     = "git::https://github.com/oci-landing-zones/terraform-oci-modules-exadata.git//autonomous-database?ref=release-1.2.0"
  providers = {
    oci      = oci
    oci.home = oci.home
  }

  tenancy_ocid                       = var.tenancy_ocid
  autonomous_databases_configuration = var.autonomous_databases_configuration
  compartments_dependency            = local.compartments_dependency
  network_dependency                 = local.network_foundation_dependency
  kms_dependency                     = local.kms_dependency
  vaults_dependency                  = local.vaults_dependency
  databases_dependency               = local.databases_dependency
}
