resource "aws_launch_template" "authentication_template" {
  name = "authentication_template"
  image_id = "ami-02b8269d5e85954ef"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.allow_all.id]
  key_name = "anu"
  user_data = filebase64("${path.module}/user_data.sh")
  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "test"
    }
  }
}