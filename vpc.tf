# VPC resources will be defined here when network infrastructure is implemented.
resource "aws_vpc" "muyu" {
  cidr_block = "10.4.0.0/16"

  tags = {
    Name = "muyu"
  }
}

# Public subnet resources will be added here for internet-facing components.
resource "aws_subnet" "public-subnet-1" {
  vpc_id     = aws_vpc.muyu.id
  cidr_block = "10.4.1.0/24"
}

resource "aws_subnet" "public-subnet-2" {
  vpc_id     = aws_vpc.muyu.id
  cidr_block = "10.4.2.0/24"
}

# Private subnet resources will be added here for internal components.
resource "aws_subnet" "private-subnet-1" {
  vpc_id     = aws_vpc.muyu.id
  cidr_block = "10.4.3.0/24"
}

resource "aws_subnet" "private-subnet-2" {
  vpc_id     = aws_vpc.muyu.id
  cidr_block = "10.4.4.0/24"
}

# Internet Gateway resources will be added here for public internet access.

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.muyu.id
}

# Route Tables will be added here for public and private subnet routing.
resource "aws_route_table" "rt-public" {
  vpc_id = aws_vpc.muyu.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  #   route {
  #     ipv6_cidr_block        = "::/0"
  #     egress_only_gateway_id = aws_egress_only_internet_gateway.example.id
  #   }

}

resource "aws_route_table" "rt-private" {
  vpc_id = aws_vpc.muyu.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat_gw.id
  }

  #   route {
  #     ipv6_cidr_block        = "::/0"
  #     egress_only_gateway_id = aws_egress_only_internet_gateway.example.id
  #   }

}

# Route Table Associations will be added here to attach subnets to routes.

resource "aws_route_table_association" "public-subnet-1-associacion" {
  subnet_id      = aws_subnet.public-subnet-1.id
  route_table_id = aws_route_table.rt-public.id
}

resource "aws_route_table_association" "public-subnet-2-associacion" {
  subnet_id      = aws_subnet.public-subnet-2.id
  route_table_id = aws_route_table.rt-public.id
}

resource "aws_route_table_association" "private-subnet-1-associacion" {
  subnet_id      = aws_subnet.private-subnet-1.id
  route_table_id = aws_route_table.rt-private.id
}

resource "aws_route_table_association" "private-subnet-2-associacion" {
  subnet_id      = aws_subnet.private-subnet-2.id
  route_table_id = aws_route_table.rt-private.id
}

# NAT GATEWAY
resource "aws_eip" "nat_eip" {
  domain = "vpc"
  #   depends_on = [aws_internet_gateway.igw] # Recommended to avoid creation race conditions

}

# 5. CREATE THE NAT GATEWAY
resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public-subnet-1.id # Must be placed in a public subnet

  # To ensure proper ordering, it is recommended to add an explicit dependency
  depends_on = [aws_internet_gateway.igw]
}
