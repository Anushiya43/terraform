resource "aws_ssm_parameter" "user_name" {
  name  = "/db/user_name"
  type  = "String"
  value = aws_rds_cluster.postgresql.master_username
}
resource "aws_ssm_parameter" "password" {
  name  = "/db/password"
  type  = "SecureString"
  value = aws_rds_cluster.postgresql.master_password
}
resource "aws_ssm_parameter" "host_name" {
  name  = "/db/host"
  type  = "String"
  value = aws_rds_cluster.postgresql.endpoint
}
resource "aws_ssm_parameter" "port" {
  name  = "/db/port"
  type  = "String"
  value = tostring(aws_rds_cluster.postgresql.port)
}
