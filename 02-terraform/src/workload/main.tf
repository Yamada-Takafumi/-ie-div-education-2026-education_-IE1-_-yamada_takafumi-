# EC2
resource "aws_instance" "this" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  subnet_id              = data.terraform_remote_state.network.outputs.private_subnet_id
  vpc_security_group_ids = aws_security_group.ec2.id #FIXME
  iam_instance_profile   = aws_iam_instance_profile.this.name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name = var.name
  }
}

# セキュリティグループ(EC2用)
resource "aws_security_group" "ec2" {
  name        = "${var.name}-ec2"
  description = "Security group for EC2"
  vpc_id      = aws_vpc.this.id #FIXME

  # すべてのトラフィックを許可
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # すべてのアウトバウンドトラフィックを許可
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name}-ec2"
  }
}

# IAMロール
resource "aws_iam_role" "this" {
  name = "${var.name}-EC2Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = var.name
  }
}

# IAMポリシーのアタッチ
resource "aws_iam_role_policy_attachment" "this" {
  role_arn   = aws_iam_role.this.name #FIXME
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# インスタンスプロファイル
resource "aws_iam_instance_profile" "this" {
  name = var.name
  role = aws_iam_role.this.id

  tags = {
    Name = var.name
  }
}
