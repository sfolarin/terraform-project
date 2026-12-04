output "vpc-id" {
  value = aws_vpc.shola-vpc.id
}

output "pub1-id" {
  value = aws_subnet.pub-sub-1.id
}


output "pub2-id" {
  value = aws_subnet.pub-sub-3.id
}


output "priv-id" {
  value = aws_subnet.priv-sub-2.id
}