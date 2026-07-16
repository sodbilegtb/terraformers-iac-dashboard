# Zwei Security Groups:
# 1. ALB: HTTP 80 aus dem Internet
# 2. EC2: HTTP 80 NUR vom ALB (kein SSH, kein direkter Zugriff)

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "HTTP aus dem Internet zum Load Balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP von ueberall"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Alles ausgehend erlaubt"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-ec2-sg"
  description = "HTTP nur vom ALB, kein SSH"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP nur von der ALB Security Group"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Egress noetig fuer: ECR Pull, S3 Config, dnf install docker
  egress {
    description = "Alles ausgehend erlaubt"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}
