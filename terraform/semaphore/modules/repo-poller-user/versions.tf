terraform {
  required_version = "1.11.3"

  required_providers {
    semaphoreui = {
      source  = "semaphoreui/semaphore"
      version = "0.3.10"
    }
  }
}
