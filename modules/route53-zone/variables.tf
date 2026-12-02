variable "zone_name" {
  description = "Delegated sub-zone, e.g. aws.cloudcortex.in."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
