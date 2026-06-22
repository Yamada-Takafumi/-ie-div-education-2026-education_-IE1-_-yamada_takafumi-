output "vpc_id" {
  description = "VPCのID"
  value       = aws_vpc.this.id
}

output "public_subnet_id" {
  description = "パブリックサブネットのID"
  value       = リソースタイプ.リソース名.id #FIXME
}

output "private_subnet_id" {
  description = "プライベートサブネットのID"
  value       = リソースタイプ.リソース名.id #FIXME
}
