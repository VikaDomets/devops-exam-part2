# Віртуальна приватна хмара (VPC)
resource "google_compute_network" "vpc_network" {
  name                    = "domets-vpc"
  auto_create_subnetworks = false
}

# Підмережа 
resource "google_compute_subnetwork" "subnet" {
  name          = "domets-subnet"
  ip_cidr_range = "10.10.10.0/24"
  region        = "europe-central2"
  network       = google_compute_network.vpc_network.id
}

# 2. Налаштування фаєрволу
resource "google_compute_firewall" "firewall" {
  name    = "domets-firewall"
  network = google_compute_network.vpc_network.name

  # Вхідні підключення
  allow {
    protocol = "tcp"
    ports    = ["22", "80", "443", "8000", "8001", "8002", "8003"]
  }

  source_ranges = ["0.0.0.0/0"] # Дозволяємо доступ звідусіль
}

# Вихідні підключення
resource "google_compute_firewall" "allow_outbound" {
  name    = "domets-firewall-outbound"
  network = google_compute_network.vpc_network.name
  direction = "EGRESS"

  allow {
    protocol = "all"
  }
  
  destination_ranges = ["0.0.0.0/0"]
}

# 3. Віртуальна машина (ВМ)
resource "google_compute_instance" "vm_instance" {
  name         = "domets-node"
  machine_type = "e2-medium" # 2 vCPU, 4GB RAM — підходить для Minikube
  zone         = "europe-central2-a"

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64" # Ubuntu 24
      size  = 30 # Гб для Minikube
    }
  }

  network_interface {
    network    = google_compute_network.vpc_network.name
    subnetwork = google_compute_subnetwork.subnet.name
    access_config {
      # Порожній блок означає надати зовнішню IP-адресу
    }
  }
}

# 4. Сховище для об'єктів (Бакет)
resource "google_storage_bucket" "bucket" {
  name          = "domets-bucket-unique-123" # Назви бакетів мають бути унікальними в усьому світі
  location      = "europe-central2"
  force_destroy = true # Дозволити видалення, якщо всередині є файли

  public_access_prevention = "enforced"
}