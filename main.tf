data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "poc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_internet_gateway" "poc" {
  vpc_id = aws_vpc.poc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.poc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.poc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.poc.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "poc_sg" {
  name        = "${var.project_name}-sg"
  description = "Allow SSH (22) and HTTP app port for Phase 1 POC"
  vpc_id      = aws_vpc.poc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "ubuntu_poc" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.poc_sg.id]

  user_data = templatefile("${path.module}/user_data.sh", {
    app_port = var.app_port
  })

  tags = {
    Name = "${var.project_name}-ubuntu"
  }
}
# --- Réseau privé pour RDS ---
resource "aws_subnet" "rds_private_a" {
  vpc_id            = aws_vpc.poc.id
  cidr_block        = var.private_subnet_a_cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "${var.project_name}-rds-subnet-a"
  }
}

resource "aws_subnet" "rds_private_b" {
  vpc_id            = aws_vpc.poc.id
  cidr_block        = var.private_subnet_b_cidr
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "${var.project_name}-rds-subnet-b"
  }
}

resource "aws_db_subnet_group" "rds_subnets" {
  name       = "${var.project_name}-rds-subnet-group"
  subnet_ids = [aws_subnet.rds_private_a.id, aws_subnet.rds_private_b.id]

  tags = {
    Name = "${var.project_name}-rds-subnet-group"
  }
}

resource "aws_security_group" "rds_sg" {
  name        = "${var.project_name}-rds-sg"
  description = "Allow MySQL 3306 from EC2 security group"
  vpc_id      = aws_vpc.poc.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.poc_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

# --- Base de données RDS MySQL ---
resource "aws_db_instance" "students_db" {
  identifier             = "${var.project_name}-mysql-db"
  engine                 = "mysql"
  instance_class         = var.db_instance_class
  allocated_storage      = var.db_allocated_storage
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.rds_subnets.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false

  tags = {
    Name = "${var.project_name}-mysql-db"
  }
}

# --- Nouvelle instance EC2 (Phase 2) branchée sur RDS / Secrets Manager ---
resource "aws_instance" "ubuntu_p2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.poc_sg.id]
  iam_instance_profile   = "LabInstanceProfile"

  user_data = templatefile("${path.module}/user_data_p2.sh", {
    app_port   = var.app_port
    aws_region = var.aws_region
  })

  tags = {
    Name = "${var.project_name}-ubuntu-p2"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.poc.id
  cidr_block              = "10.10.4.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "admissions-p3-public-subnet-2"
  }
}

resource "aws_route_table_association" "public_2_assoc" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "alb_sg" {
  name        = "admissions-p3-alb-sg"
  description = "Security group for ALB"
  vpc_id      = aws_vpc.poc.id

  ingress {
    description = "HTTP depuis Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Tout le trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "admissions-p3-alb-sg"
  }
}

# Autorise l'ALB à joindre les instances EC2 sur le port de l'application (ex. 80)
resource "aws_security_group_rule" "poc_sg_from_alb" {
  type                     = "ingress"
  from_port                = var.app_port
  to_port                  = var.app_port
  protocol                 = "tcp"
  security_group_id        = aws_security_group.poc_sg.id
  source_security_group_id = aws_security_group.alb_sg.id
  description              = "HTTP from ALB to ASG instances"
}
resource "aws_lb" "admissions_alb" {
  name               = "admissions-p3-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public.id, aws_subnet.public_2.id]

  tags = {
    Name = "admissions-p3-alb"
  }
}

resource "aws_lb_target_group" "admissions_tg" {
  name     = "admissions-p3-tg"
  port     = var.app_port
  protocol = "HTTP"
  vpc_id   = aws_vpc.poc.id

  health_check {
    path                = "/students"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "admissions-p3-tg"
  }
}

resource "aws_lb_listener" "admissions_http" {
  load_balancer_arn = aws_lb.admissions_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.admissions_tg.arn
  }
}
resource "aws_launch_template" "admissions_lt" {
  name_prefix   = "admissions-p3-lt-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = "LabInstanceProfile"
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.poc_sg.id]
  }

  user_data = base64encode(file("${path.module}/user_data_p2.sh"))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "admissions-p3-asg-instance"
    }
  }
}

resource "aws_autoscaling_group" "admissions_asg" {
  name                      = "admissions-p3-asg"
  min_size                  = var.asg_min_size
  desired_capacity          = var.asg_desired_capacity
  max_size                  = var.asg_max_size
  vpc_zone_identifier       = [aws_subnet.public.id, aws_subnet.public_2.id]
  target_group_arns         = [aws_lb_target_group.admissions_tg.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.admissions_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "admissions-p3-asg-instance"
    propagate_at_launch = true
  }
}