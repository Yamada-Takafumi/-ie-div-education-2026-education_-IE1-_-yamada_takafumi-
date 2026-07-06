resource "aws_default_network_acl" "allow_all" {

  default_network_acl_id = aws_vpc.main.default_network_acl_id

  ingress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  subnet_ids = [
    aws_subnet.public0.id,
    aws_subnet.public1.id,
    aws_subnet.private0.id,
    aws_subnet.private1.id,
    aws_subnet.private2.id,
  ]

  tags = {
    Name = "${var.system}-${var.env}-default-network-acl-${var.region}"
  }
}
