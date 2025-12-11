variable "student_id" {
    description = "학번"
    type        = string
}

variable "root_disk_size" {
    description = "루트 디스크 크기 (GB)"
    type        = number
    default     = 20
}

variable "worker_instance_count" {
    description = "워커 노드 인스턴스 수"
    type        = number
    default     = 2
}