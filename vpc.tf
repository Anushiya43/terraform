terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "ap-south-1"
}

# Create a VPC
resource "aws_vpc" "webserver-vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"
  enable_dns_hostnames = true

  tags = {
    Name = "webserver-vpc"
    dep = "dev"
    owner = "anushiya"
  }
}

#create four subnets two public two private
resource "aws_subnet" "public-sub-ap-south-1a" {
  vpc_id     = aws_vpc.webserver-vpc.id
  cidr_block = "10.0.0.0/24"
  availability_zone = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-sub-ap-south-1a"
    dep = "dev"
    owner = "anushiya"
  }
}

resource "aws_subnet" "private-sub-ap-south-1a" {
  vpc_id     = aws_vpc.webserver-vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-south-1a"

  tags = {
    Name = "private-sub-ap-south-1a"
    dep = "dev"
    owner = "anushiya"
  }
}

resource "aws_subnet" "public-sub-ap-south-1b" {
  vpc_id     = aws_vpc.webserver-vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "ap-south-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-sub-ap-south-1b"
    dep = "dev"
    owner = "anushiya"
  }
}

resource "aws_subnet" "private-sub-ap-south-1b" {
  vpc_id     = aws_vpc.webserver-vpc.id
  cidr_block = "10.0.3.0/24"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "private-sub-ap-south-1b"
    dep = "dev"
    owner = "anushiya"
  }
}

resource "aws_subnet" "private-sub-ap-south-1c" {
  vpc_id     = aws_vpc.webserver-vpc.id
  cidr_block = "10.0.4.0/24"
  availability_zone = "ap-south-1c"

  tags = {
    Name = "private-sub-ap-south-1c"
    dep = "dev"
    owner = "anushiya"
  }
}

# create internet gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.webserver-vpc.id

  tags = {
    Name = "igw"
    dep = "dev"
    owner = "anushiya"
  }
}

#create public route table
resource "aws_route_table" "public-route-table" {
  vpc_id = aws_vpc.webserver-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  
  tags = {
    Name = "public-route-table"
    dep = "dev"
    owner = "anushiya"
  }
}

# associate route table with public soubnet
resource "aws_route_table_association" "public1" {
  subnet_id      = aws_subnet.public-sub-ap-south-1a.id
  route_table_id = aws_route_table.public-route-table.id
}

resource "aws_route_table_association" "public2" {
  subnet_id      = aws_subnet.public-sub-ap-south-1b.id
  route_table_id = aws_route_table.public-route-table.id
}

# create elastic ip for nat
resource "aws_eip" "nat_ip" {
  domain = "vpc"
}
#create nat gateway
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_ip.id
  subnet_id     = aws_subnet.public-sub-ap-south-1a.id

  tags = {
    Name = "nat"
    dep = "dev"
    owner = "anushiya"
  }
  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  #depends_on = [aws_internet_gateway.igw]
}

#create route table for private subnet
resource "aws_route_table" "private-route-table" {
  vpc_id = aws_vpc.webserver-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  
  tags = {
    Name = "private-route-table"
    dep = "dev"
    owner = "anushiya"
  }
}

# associate private route table with private subnets
resource "aws_route_table_association" "private1" {
  subnet_id      = aws_subnet.private-sub-ap-south-1a.id
  route_table_id = aws_route_table.private-route-table.id
}

resource "aws_route_table_association" "private2" {
  subnet_id      = aws_subnet.private-sub-ap-south-1b.id
  route_table_id = aws_route_table.private-route-table.id
}

#route table for database subnet
resource "aws_route_table" "private-route-table-for-db" {
  vpc_id = aws_vpc.webserver-vpc.id

  tags = {
    Name = "private-route-table-for-db"
    dep = "dev"
    owner = "anushiya"
  }
}
# route table association for database subnet
resource "aws_route_table_association" "private-db" {
  subnet_id      = aws_subnet.private-sub-ap-south-1c.id
  route_table_id = aws_route_table.private-route-table-for-db.id
}

#security group
# security group for ec2 instance
resource "aws_security_group" "allow_all" {
  name        = "allow_tls"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.webserver-vpc.id

  ingress{
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }
  ingress{
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }
  ingress{
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }  

  tags = {
    Name = "allow_all"
  }
} 

#security group for aurora postgres
resource "aws_security_group" "allow_for_postgres" {
  name        = "allow_postgres"
  description = "Allow traffic postgres"
  vpc_id      = aws_vpc.webserver-vpc.id

  ingress{
    from_port        = 5432
    to_port          = 5432
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }  

  tags = {
    Name = "allow_for-postgres"
  }
} 


