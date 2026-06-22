resource "aws_ebs_volume" "unencrypted_volume" {
  availability_zone = "us-west-2a"
  size     = 40
  encrypted         = false
  invalid_attribute = "this_does_not_exist"
}
