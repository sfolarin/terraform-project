#VPC
resource "aws_vpc" "shola-vpc" {
  cidr_block = var.vpc-cidr
}


# Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.shola-vpc.id

  tags = {
    Name = "main"
  }
}

# Creating Route Table for Public Subnet
resource "aws_route_table" "test" {
  vpc_id = aws_vpc.shola-vpc.id
}

#Subnet Association

resource "aws_route" "internet_access" {
  route_table_id         = aws_route_table.test.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.gw.id
}

resource "aws_route_table_association" "public_subnet" {
  subnet_id      = aws_subnet.pub-sub-1.id
  route_table_id = aws_route_table.test.id
}

resource "aws_route_table_association" "public_subnet_2" {
  subnet_id      = aws_subnet.pub-sub-3.id
  route_table_id = aws_route_table.test.id
}

# Data Source Availability Zone
# Declare the data source
data "aws_availability_zones" "available" {
  state = "available"
}

 
# Creating Subnet
resource "aws_subnet" "pub-sub-1" {
  vpc_id     = aws_vpc.shola-vpc.id
  cidr_block = var.sub-pub1
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "Public_Subnet"
  }
}

resource "aws_subnet" "pub-sub-3" {
  vpc_id                  = aws_vpc.shola-vpc.id
  cidr_block              = var.sub-pub2
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "Public_Subnet_2"
  }
}


resource "aws_subnet" "priv-sub-2" {
  vpc_id     = aws_vpc.shola-vpc.id
  cidr_block = var.sub-priv1
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "Private_Subnet"
  }
}
