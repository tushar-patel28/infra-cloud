# Generate random password for RDS
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# RDS Subnet Group (uses private subnets)
resource "aws_db_subnet_group" "main" {
  name       = "${var.vpc_name}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-db-subnet-group"
    }
  )
}

# Custom RDS Parameter Group for PostgreSQL
resource "aws_db_parameter_group" "postgres" {
  name        = "${var.vpc_name}-postgres-params"
  family      = "postgres16"
  description = "Custom parameter group for PostgreSQL RDS instance"

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-postgres-params"
    }
  )
}

# RDS Instance (PostgreSQL)
resource "aws_db_instance" "main" {
  identifier        = "csye6225"
  engine            = "postgres"
  engine_version    = "16"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  # Database configuration
  db_name  = var.db_name
  username = var.db_username
  password = random_password.db_password.result # Use random password

  # Force password update immediately
  apply_immediately = true

  # Network configuration
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false

  # Parameter group (custom, not default)
  parameter_group_name = aws_db_parameter_group.postgres.name

  # Backup and maintenance
  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "mon:04:00-mon:05:00"

  # High availability
  multi_az = false

  # Storage with KMS encryption
  storage_type      = "gp2"
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds.arn

  # Deletion protection
  skip_final_snapshot       = true
  final_snapshot_identifier = "${var.vpc_name}-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  deletion_protection       = false

  # Performance Insights (optional)
  enabled_cloudwatch_logs_exports = ["postgresql"]

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-rds-instance"
    }
  )
}