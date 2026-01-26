resource "aws_db_subnet_group" "db-subnet-group" {
  name       = "main"
  subnet_ids = [
    aws_subnet.private-sub-ap-south-1c.id,
    aws_subnet.private-sub-ap-south-1b.id
    ]

  tags = {
    Name = "My DB subnet group"
  }
}

resource "aws_rds_cluster" "postgresql" {
  cluster_identifier      = "postgresql"
  engine                  = "aurora-postgresql"
  engine_version          = "17"
  database_name           = "authentication_db"
  master_username         = "postgres"
  master_password         = "postgres"
  storage_encrypted  = false
  db_subnet_group_name = aws_db_subnet_group.db-subnet-group.id
  vpc_security_group_ids = [aws_security_group.allow_for_postgres.id]
  backup_retention_period  = 0
  skip_final_snapshot      = true
}


resource "aws_rds_cluster_instance" "example" {
  cluster_identifier = aws_rds_cluster.postgresql.id
  instance_class     = "db.t3.medium"
  engine             = aws_rds_cluster.postgresql.engine
  engine_version     = aws_rds_cluster.postgresql.engine_version
}
