output "api_url" {
  value = "${aws_api_gateway_stage.api.invoke_url}/events"
}

output "work_queue_url" {
  value = aws_sqs_queue.work.url
}

output "dead_letter_queue_url" {
  value = aws_sqs_queue.dead_letter.url
}
