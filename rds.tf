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
  family      = "postgres16" # Adjust based on your PostgreSQL version
  description = "Custom parameter group for PostgreSQL RDS instance"

  # Add any custom parameters here if needed
  # parameter {
  #   name  = "log_connections"
  #   value = "1"
  # }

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
  engine_version    = "16.4"        # Adjust to match your local version
  instance_class    = "db.t3.micro" # Cheapest option
  allocated_storage = 20

  # Database configuration
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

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
  multi_az = false # No multi-AZ as per requirements

  # Storage
  storage_type      = "gp2"
  storage_encrypted = true

  # Deletion protection
  skip_final_snapshot       = true # Set to false in production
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